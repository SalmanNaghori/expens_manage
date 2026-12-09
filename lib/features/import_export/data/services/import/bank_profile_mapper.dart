import 'package:equatable/equatable.dart';
import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/hash_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:intl/intl.dart';

/// Preview status for a single parsed statement row.
enum ImportRowStatus { ok, duplicate, error }

/// Parsed preview row produced by [BankProfileMapper].
class ImportPreviewRow extends Equatable {
  /// Creates an [ImportPreviewRow].
  const ImportPreviewRow({
    required this.rowIndex,
    required this.status,
    this.dateUtc,
    required this.narration,
    this.type,
    this.amountMinor,
    this.suggestedCategoryUid,
    this.dedupeHash,
    this.isNearDuplicate = false,
    this.errorMessage,
  });

  /// 1-based source row index.
  final int rowIndex;

  /// Row validation/dedupe status.
  final ImportRowStatus status;

  /// Parsed UTC date.
  final DateTime? dateUtc;

  /// Normalized or merged narration.
  final String narration;

  /// Inferred transaction type.
  final TransactionType? type;

  /// Positive amount in integer minor units.
  final int? amountMinor;

  /// Auto-suggested category UID based on keyword matching.
  final String? suggestedCategoryUid;

  /// Deduplication hash.
  final String? dedupeHash;

  /// True when matched by date + amount near-duplicate heuristic rather than
  /// exact `dedupeHash`.
  final bool isNearDuplicate;

  /// Row-level parse error message when [status] is [ImportRowStatus.error].
  final String? errorMessage;

  /// Returns a copy with edited fields.
  ImportPreviewRow copyWith({
    ImportRowStatus? status,
    DateTime? dateUtc,
    String? narration,
    TransactionType? type,
    int? amountMinor,
    String? suggestedCategoryUid,
    String? dedupeHash,
    bool? isNearDuplicate,
    String? errorMessage,
  }) {
    return ImportPreviewRow(
      rowIndex: rowIndex,
      status: status ?? this.status,
      dateUtc: dateUtc ?? this.dateUtc,
      narration: narration ?? this.narration,
      type: type ?? this.type,
      amountMinor: amountMinor ?? this.amountMinor,
      suggestedCategoryUid: suggestedCategoryUid ?? this.suggestedCategoryUid,
      dedupeHash: dedupeHash ?? this.dedupeHash,
      isNearDuplicate: isNearDuplicate ?? this.isNearDuplicate,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    rowIndex,
    status,
    dateUtc,
    narration,
    type,
    amountMinor,
    suggestedCategoryUid,
    dedupeHash,
    isNearDuplicate,
    errorMessage,
  ];
}

/// Maps raw 2D statement rows through a [BankProfile], merging multi-line
/// narrations, auto-categorizing, and checking duplicates.
class BankProfileMapper {
  /// Creates a [BankProfileMapper].
  const BankProfileMapper();

  static const List<String> _fallbackDateFormats = <String>[
    'dd/MM/yyyy',
    'dd-MMM-yyyy',
    'dd-MMM-yy',
    'd-MMM-yyyy',
    'dd-MM-yyyy',
    'd/M/yyyy',
    'yyyy-MM-dd',
    'MM/dd/yyyy',
  ];

  /// Maps [rawRows] using [profile] for [accountUid].
  List<ImportPreviewRow> mapRows({
    required List<List<String>> rawRows,
    required BankProfile profile,
    required String accountUid,
    required List<Category> categories,
    required List<TransactionEntry> existingTransactions,
  }) {
    final existingHashes = existingTransactions
        .where((TransactionEntry tx) => tx.dedupeHash != null)
        .map((TransactionEntry tx) => tx.dedupeHash!)
        .toSet();

    final mergedRows = _mergeMultiLineNarrations(
      rawRows: rawRows,
      profile: profile,
    );

    final preview = <ImportPreviewRow>[];
    final seenBatchHashes = <String>{};

    for (var i = 0; i < mergedRows.length; i++) {
      final row = mergedRows[i];
      final sourceRowNum = profile.skipHeaderRows + i + 1;

      final rawDate = _cell(row, profile.dateColumn);
      final narration = _cell(row, profile.narrationColumn);

      DateTime? parsedDate;
      try {
        parsedDate = _parseDate(rawDate, profile.dateFormat);
      } on AppException catch (error) {
        preview.add(
          ImportPreviewRow(
            rowIndex: sourceRowNum,
            status: ImportRowStatus.error,
            narration: narration,
            errorMessage: error.message,
          ),
        );
        continue;
      }

      final _ParsedAmount? parsedAmount;
      try {
        parsedAmount = _parseAmount(row, profile);
      } on AppException catch (error) {
        preview.add(
          ImportPreviewRow(
            rowIndex: sourceRowNum,
            status: ImportRowStatus.error,
            dateUtc: parsedDate,
            narration: narration,
            errorMessage: error.message,
          ),
        );
        continue;
      }

      if (parsedAmount == null) {
        preview.add(
          ImportPreviewRow(
            rowIndex: sourceRowNum,
            status: ImportRowStatus.error,
            dateUtc: parsedDate,
            narration: narration,
            errorMessage: 'Missing transaction amount.',
          ),
        );
        continue;
      }

      final hash = HashUtils.dedupeHash(
        accountId: accountUid,
        dateUtc: parsedDate,
        amountMinor: parsedAmount.amountMinor,
        narration: narration,
      );

      final isExactDup =
          existingHashes.contains(hash) || seenBatchHashes.contains(hash);
      final isNearDup =
          !isExactDup &&
          _hasNearMatch(
            existingTransactions: existingTransactions,
            accountUid: accountUid,
            dateUtc: parsedDate,
            amountMinor: parsedAmount.amountMinor,
          );
      seenBatchHashes.add(hash);

      final suggestedCategoryUid = _suggestCategoryUid(
        narration: narration,
        rawCategory: profile.categoryColumn == null
            ? ''
            : _cell(row, profile.categoryColumn!),
        type: parsedAmount.type,
        categories: categories,
      );

      preview.add(
        ImportPreviewRow(
          rowIndex: sourceRowNum,
          status: (isExactDup || isNearDup)
              ? ImportRowStatus.duplicate
              : ImportRowStatus.ok,
          dateUtc: parsedDate,
          narration: narration,
          type: parsedAmount.type,
          amountMinor: parsedAmount.amountMinor,
          suggestedCategoryUid: suggestedCategoryUid,
          dedupeHash: hash,
          isNearDuplicate: isNearDup,
        ),
      );
    }

    return preview;
  }

  List<List<String>> _mergeMultiLineNarrations({
    required List<List<String>> rawRows,
    required BankProfile profile,
  }) {
    if (rawRows.length <= profile.skipHeaderRows) {
      return const <List<String>>[];
    }

    final merged = <List<String>>[];
    for (var i = profile.skipHeaderRows; i < rawRows.length; i++) {
      final row = List<String>.from(rawRows[i]);
      if (_isNonTransactionSectionStart(row)) {
        // Stop once a summary/budget/loan-tracker section begins after
        // transaction rows (common in multi-page dashboard PDFs).
        if (merged.isNotEmpty) {
          break;
        }
        continue;
      }
      if (StatementColumnDetector.isTransactionHeaderRow(row)) {
        // Skip repeated page headers in multi-page PDF statements.
        continue;
      }

      final normalizedRow = _normalizeMergedCells(row, profile);
      final dateText = _cell(normalizedRow, profile.dateColumn);
      final narrationText = _cell(normalizedRow, profile.narrationColumn);
      final hasAmount = _hasAnyAmountCell(normalizedRow, profile);

      // Continuation line: no date and no amount, but has narration text.
      if (dateText.isEmpty && !hasAmount && narrationText.isNotEmpty) {
        if (merged.isNotEmpty && profile.narrationColumn < merged.last.length) {
          final prev = merged.last[profile.narrationColumn];
          merged.last[profile.narrationColumn] = prev.isEmpty
              ? narrationText
              : '$prev $narrationText';
        }
        continue;
      }

      // Skip footer/summary rows that lack an amount and narration.
      if (!hasAmount && (dateText.isEmpty || narrationText.isEmpty)) {
        continue;
      }

      merged.add(normalizedRow);
    }
    return merged;
  }

  /// Splits merged `<date> <bank>` or `<amount> <mode>` cells that can occur in
  /// tight PDF table exports when adjacent columns have small horizontal gaps.
  List<String> _normalizeMergedCells(List<String> row, BankProfile profile) {
    final result = List<String>.from(row);
    if (profile.dateColumn == 0 &&
        profile.narrationColumn >= 2 &&
        result.isNotEmpty) {
      final first = result[0].trim();
      final match = RegExp(
        r'^(\d{1,2}[-/][A-Za-z0-9]{2,3}[-/]\d{2,4}|\d{4}-\d{2}-\d{2})\s+(.+)$',
      ).firstMatch(first);
      if (match != null) {
        result[0] = match.group(1)!.trim();
        result.insert(1, match.group(2)!.trim());
      }
    }
    if (profile.amountColumn != null && profile.amountColumn! < result.length) {
      final idx = profile.amountColumn!;
      final amtCell = result[idx].trim();
      final match = RegExp(
        r'^([₹$€£]?\s*[+-]?\d[\d,]*(?:\.\d+)?)\s+([A-Za-z].+)$',
      ).firstMatch(amtCell);
      if (match != null) {
        final trailing = match.group(2)!.trim();
        final lowerTrailing = trailing.toLowerCase();
        if (lowerTrailing != 'dr' && lowerTrailing != 'cr') {
          result[idx] = match.group(1)!.trim();
          result.insert(idx + 1, trailing);
        }
      }
    }
    return result;
  }

  bool _isNonTransactionSectionStart(List<String> row) {
    final normalized = row.map((String c) => c.trim().toLowerCase()).toList();
    final joined = normalized.join(' ');
    if (joined.contains('monthly summary') ||
        joined.contains('monthly budget') ||
        joined.contains('loan tracker') ||
        joined.contains('expense & loan dashboard') ||
        joined.contains('recommended new category')) {
      return true;
    }
    final hasMonthNo = normalized.any((String c) => c == 'month no');
    final hasPaymentDate = normalized.any((String c) => c == 'payment date');
    if (hasMonthNo && hasPaymentDate) {
      return true;
    }
    final hasCategories = normalized.any((String c) => c == 'categories');
    final hasOpeningBalance = normalized.any(
      (String c) => c.startsWith('opening balance'),
    );
    if (hasCategories && hasOpeningBalance) {
      return true;
    }
    return false;
  }

  bool _hasAnyAmountCell(List<String> row, BankProfile profile) {
    if (profile.amountColumn != null &&
        _cell(row, profile.amountColumn!).isNotEmpty) {
      return true;
    }
    if (profile.debitColumn != null &&
        _cell(row, profile.debitColumn!).isNotEmpty) {
      return true;
    }
    if (profile.creditColumn != null &&
        _cell(row, profile.creditColumn!).isNotEmpty) {
      return true;
    }
    return false;
  }

  String _cell(List<String> row, int index) {
    if (index < 0 || index >= row.length) {
      return '';
    }
    return row[index].trim();
  }

  DateTime _parseDate(String raw, String preferredFormat) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const ParseException('Missing transaction date.');
    }

    final formats = <String>[
      preferredFormat,
      ..._fallbackDateFormats.where((String f) => f != preferredFormat),
    ];

    final candidates = <String>[
      trimmed,
      if (trimmed.contains(' ')) trimmed.split(RegExp(r'\s+')).first,
    ];

    for (final candidate in candidates) {
      for (final pattern in formats) {
        try {
          final parsed = DateFormat(pattern).parseStrict(candidate);
          return DateTime.utc(parsed.year, parsed.month, parsed.day);
        } catch (_) {
          // Try next format.
        }
      }

      final iso = DateTime.tryParse(candidate);
      if (iso != null) {
        return DateTime.utc(iso.year, iso.month, iso.day);
      }
    }

    throw ParseException('Invalid date "$raw".');
  }

  _ParsedAmount? _parseAmount(List<String> row, BankProfile profile) {
    if (profile.debitColumn != null || profile.creditColumn != null) {
      final debitRaw = profile.debitColumn == null
          ? ''
          : _cell(row, profile.debitColumn!);
      final creditRaw = profile.creditColumn == null
          ? ''
          : _cell(row, profile.creditColumn!);

      if (debitRaw.isNotEmpty) {
        final minor = _parseNumericMinor(debitRaw).abs();
        if (minor > 0) {
          return _ParsedAmount(
            type: TransactionType.expense,
            amountMinor: minor,
          );
        }
      }
      if (creditRaw.isNotEmpty) {
        final minor = _parseNumericMinor(creditRaw).abs();
        if (minor > 0) {
          return _ParsedAmount(
            type: TransactionType.income,
            amountMinor: minor,
          );
        }
      }
    }

    if (profile.amountColumn != null) {
      final raw = _cell(row, profile.amountColumn!);
      if (raw.isEmpty) {
        return null;
      }
      final lower = raw.toLowerCase();
      final isCreditSuffix = lower.endsWith('cr');
      final isDebitSuffix = lower.endsWith('dr');
      final stripped = raw
          .replaceAll(RegExp(r'\s*(dr|cr)$', caseSensitive: false), '')
          .trim();
      final minor = _parseNumericMinor(stripped);
      if (minor == 0) {
        return null;
      }

      final TransactionType type;
      final explicitType = profile.typeColumn == null
          ? null
          : _parseExplicitType(_cell(row, profile.typeColumn!));
      if (explicitType != null) {
        type = explicitType;
      } else if (isCreditSuffix) {
        type = TransactionType.income;
      } else if (isDebitSuffix || minor < 0) {
        type = TransactionType.expense;
      } else {
        type = TransactionType.income;
      }
      return _ParsedAmount(type: type, amountMinor: minor.abs());
    }

    return null;
  }

  TransactionType? _parseExplicitType(String raw) {
    final normalized = raw.trim().toLowerCase();
    if (normalized.isEmpty) {
      return null;
    }
    if (normalized.contains('income') ||
        normalized == 'credit' ||
        normalized == 'cr') {
      return TransactionType.income;
    }
    if (normalized.contains('transfer') || normalized == 'contra') {
      return TransactionType.transfer;
    }
    if (normalized.contains('expense') ||
        normalized.contains('emi') ||
        normalized == 'debit' ||
        normalized == 'dr') {
      return TransactionType.expense;
    }
    return null;
  }

  int _parseNumericMinor(String raw) {
    final stripped = raw.replaceAll(',', '').trim();
    final match = RegExp(r'[+-]?\d+(?:\.\d+)?').firstMatch(stripped);
    if (match != null) {
      return MoneyUtils.parseToMinorUnits(match.group(0)!);
    }
    final cleaned = raw.replaceAll(RegExp(r'[^\d.,+-]'), '').trim();
    return MoneyUtils.parseToMinorUnits(cleaned);
  }

  bool _hasNearMatch({
    required List<TransactionEntry> existingTransactions,
    required String accountUid,
    required DateTime dateUtc,
    required int amountMinor,
  }) {
    final targetDay = AppDateUtils.startOfDayUtc(dateUtc);
    for (final tx in existingTransactions) {
      if (tx.isDeleted || tx.accountUid != accountUid) {
        continue;
      }
      if (tx.amountMinor == amountMinor &&
          AppDateUtils.startOfDayUtc(tx.dateUtc) == targetDay) {
        return true;
      }
    }
    return false;
  }

  String? _suggestCategoryUid({
    required String narration,
    String rawCategory = '',
    required TransactionType type,
    required List<Category> categories,
  }) {
    final targetType = type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;

    final catQuery = rawCategory.trim().toLowerCase();
    if (catQuery.isNotEmpty) {
      for (final cat in categories) {
        if (cat.type == targetType &&
            cat.name.trim().toLowerCase() == catQuery) {
          return cat.uid;
        }
      }
      for (final cat in categories) {
        final name = cat.name.trim().toLowerCase();
        if (cat.type == targetType &&
            (name.contains(catQuery) || catQuery.contains(name))) {
          return cat.uid;
        }
      }
      final stem = _categorySynonym(catQuery);
      if (stem != null) {
        for (final cat in categories) {
          final name = cat.name.trim().toLowerCase();
          if (cat.type == targetType &&
              (name.contains(stem) || stem.contains(name))) {
            return cat.uid;
          }
        }
      }
    }

    final normalized = HashUtils.normalizeNarration(narration);

    for (final cat in categories) {
      if (cat.type != targetType) {
        continue;
      }
      for (final keyword in cat.keywords) {
        if (keyword.isNotEmpty && normalized.contains(keyword.toLowerCase())) {
          return cat.uid;
        }
      }
    }

    for (final cat in categories) {
      if (cat.type == targetType) {
        return cat.uid;
      }
    }
    return categories.isNotEmpty ? categories.first.uid : null;
  }

  String? _categorySynonym(String query) {
    if (query.contains('grocery') || query.contains('grocer')) {
      return 'grocer';
    }
    if (query.contains('medical') ||
        query.contains('doctor') ||
        query.contains('pharmacy') ||
        query.contains('clinic')) {
      return 'health';
    }
    if (query.contains('travel') ||
        query.contains('petrol') ||
        query.contains('scooter') ||
        query.contains('fuel') ||
        query.contains('bus')) {
      return 'transport';
    }
    if (query.contains('emi') || query.contains('loan')) {
      return 'emi';
    }
    if (query.contains('utilit') ||
        query.contains('mobile') ||
        query.contains('internet') ||
        query.contains('maintain')) {
      return 'bills';
    }
    if (query.contains('food') ||
        query.contains('fruit') ||
        query.contains('vegetable') ||
        query.contains('daily')) {
      return 'food';
    }
    if (query.contains('bank charge') || query.contains('fee')) {
      return 'bills';
    }
    if (query == 'other') {
      return 'other';
    }
    return null;
  }
}

class _ParsedAmount {
  const _ParsedAmount({required this.type, required this.amountMinor});

  final TransactionType type;
  final int amountMinor;
}

/// Auto-detects header row, column indices, and date format from raw
/// statement rows (CSV, XLSX, or PDF).
abstract final class StatementColumnDetector {
  static const List<String> _dateFormats = <String>[
    'dd-MMM-yyyy',
    'dd/MM/yyyy',
    'dd-MM-yyyy',
    'yyyy-MM-dd',
    'dd-MMM-yy',
    'd-MMM-yyyy',
    'd/M/yyyy',
    'MM/dd/yyyy',
  ];

  /// Returns `true` when [row] looks like a transaction table header row.
  static bool isTransactionHeaderRow(List<String> row) {
    return _scoreHeaderRow(row) >= 6;
  }

  /// Inspects [rawRows] for a transaction table header and returns an updated
  /// [BankProfile] with detected column indices, `skipHeaderRows`, and
  /// `dateFormat`. Returns [fallback] unchanged when no header is found.
  static BankProfile detect(
    List<List<String>> rawRows, {
    required BankProfile fallback,
  }) {
    var bestRowIndex = -1;
    var bestScore = 0;

    for (var i = 0; i < rawRows.length; i++) {
      final score = _scoreHeaderRow(rawRows[i]);
      if (score > bestScore) {
        bestScore = score;
        bestRowIndex = i;
        if (score >= 9) {
          break;
        }
      }
    }

    if (bestRowIndex < 0 || bestScore < 6) {
      return fallback;
    }

    final header = rawRows[bestRowIndex];
    int? dateCol;
    int? narrationCol;
    int? debitCol;
    int? creditCol;
    int? amountCol;
    int? balanceCol;
    int? typeCol;
    int? categoryCol;

    for (var col = 0; col < header.length; col++) {
      final cell = header[col].trim().toLowerCase();
      if (cell.isEmpty) {
        continue;
      }
      if (dateCol == null && _isDateHeader(cell)) {
        dateCol = col;
      } else if (narrationCol == null && _isNarrationHeader(cell)) {
        narrationCol = col;
      } else if (debitCol == null && _isDebitHeader(cell)) {
        debitCol = col;
      } else if (creditCol == null && _isCreditHeader(cell)) {
        creditCol = col;
      } else if (amountCol == null && _isAmountHeader(cell)) {
        amountCol = col;
      } else if (typeCol == null && _isTypeHeader(cell)) {
        typeCol = col;
      } else if (categoryCol == null && _isCategoryHeader(cell)) {
        categoryCol = col;
      } else if (balanceCol == null && _isBalanceHeader(cell)) {
        balanceCol = col;
      }
    }

    if (dateCol == null) {
      return fallback;
    }

    final useSplitColumns = debitCol != null || creditCol != null;
    final detectedDateFormat = _detectDateFormat(
      rawRows: rawRows,
      startIndex: bestRowIndex + 1,
      dateCol: dateCol,
      fallbackFormat: fallback.dateFormat,
    );

    return BankProfile(
      uid: fallback.uid,
      userId: fallback.userId,
      createdAt: fallback.createdAt,
      updatedAt: fallback.updatedAt,
      deletedAt: fallback.deletedAt,
      syncStatus: fallback.syncStatus,
      version: fallback.version,
      deviceId: fallback.deviceId,
      name: fallback.name,
      dateColumn: dateCol,
      narrationColumn: narrationCol ?? fallback.narrationColumn,
      debitColumn: useSplitColumns ? debitCol : null,
      creditColumn: useSplitColumns ? creditCol : null,
      amountColumn: useSplitColumns
          ? null
          : (amountCol ?? fallback.amountColumn),
      balanceColumn: balanceCol,
      typeColumn: typeCol,
      categoryColumn: categoryCol,
      dateFormat: detectedDateFormat,
      skipHeaderRows: bestRowIndex + 1,
      delimiter: fallback.delimiter,
    );
  }

  static int _scoreHeaderRow(List<String> row) {
    final cells = row.map((String c) => c.trim().toLowerCase()).toList();
    if (cells.any((String c) => c == 'month no') ||
        cells.any((String c) => c == 'payment date') ||
        cells.any((String c) => c == 'categories')) {
      return 0;
    }

    var score = 0;
    if (cells.any(_isDateHeader)) score += 3;
    if (cells.any(_isNarrationHeader)) score += 3;
    if (cells.any(_isAmountHeader) ||
        cells.any(_isDebitHeader) ||
        cells.any(_isCreditHeader)) {
      score += 3;
    }
    if (cells.any(_isTypeHeader)) score += 1;
    if (cells.any(_isCategoryHeader)) score += 1;
    return score;
  }

  static bool _isDateHeader(String c) =>
      c == 'date' ||
      c == 'txn date' ||
      c == 'transaction date' ||
      c == 'value date' ||
      c == 'posting date' ||
      c == 'dt';

  static bool _isNarrationHeader(String c) =>
      c == 'description' ||
      c == 'narration' ||
      c == 'particulars' ||
      c == 'details' ||
      c == 'remarks' ||
      c == 'memo' ||
      c == 'title';

  static bool _isDebitHeader(String c) =>
      c == 'debit' ||
      c == 'withdrawal' ||
      c == 'withdrawals' ||
      c == 'dr' ||
      c == 'paid out' ||
      c.startsWith('debit ') ||
      c.startsWith('debit(');

  static bool _isCreditHeader(String c) =>
      c == 'credit' ||
      c == 'deposit' ||
      c == 'deposits' ||
      c == 'cr' ||
      c == 'paid in' ||
      c.startsWith('credit amount') ||
      c.startsWith('credit(');

  static bool _isAmountHeader(String c) =>
      c == 'amount' ||
      c == 'txn amount' ||
      c.startsWith('amount ') ||
      c.startsWith('amount(');

  static bool _isTypeHeader(String c) =>
      c == 'type' || c == 'txn type' || c == 'transaction type' || c == 'dr/cr';

  static bool _isCategoryHeader(String c) => c == 'category' || c == 'cat';

  static bool _isBalanceHeader(String c) =>
      c == 'balance' ||
      c == 'closing balance' ||
      c == 'available balance' ||
      c.startsWith('balance(') ||
      c.startsWith('balance ');

  static String _detectDateFormat({
    required List<List<String>> rawRows,
    required int startIndex,
    required int dateCol,
    required String fallbackFormat,
  }) {
    final limit = (startIndex + 10) < rawRows.length
        ? (startIndex + 10)
        : rawRows.length;
    for (var i = startIndex; i < limit; i++) {
      final row = rawRows[i];
      if (dateCol >= row.length) {
        continue;
      }
      var cell = row[dateCol].trim();
      if (cell.isEmpty) {
        continue;
      }
      if (cell.contains(' ')) {
        cell = cell.split(RegExp(r'\s+')).first;
      }
      for (final pattern in _dateFormats) {
        try {
          DateFormat(pattern).parseStrict(cell);
          return pattern;
        } catch (_) {
          // Try next format.
        }
      }
    }
    return fallbackFormat;
  }
}
