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
    'dd-MMM-yy',
    'dd-MMM-yyyy',
    'dd-MM-yyyy',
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
      final dateText = _cell(row, profile.dateColumn);
      final narrationText = _cell(row, profile.narrationColumn);
      final hasAmount = _hasAnyAmountCell(row, profile);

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

      merged.add(row);
    }
    return merged;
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

    for (final pattern in formats) {
      try {
        final parsed = DateFormat(pattern).parseStrict(trimmed);
        return DateTime.utc(parsed.year, parsed.month, parsed.day);
      } catch (_) {
        // Try next format.
      }
    }

    final iso = DateTime.tryParse(trimmed);
    if (iso != null) {
      return DateTime.utc(iso.year, iso.month, iso.day);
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
      if (isCreditSuffix) {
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

  int _parseNumericMinor(String raw) {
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
    required TransactionType type,
    required List<Category> categories,
  }) {
    final normalized = HashUtils.normalizeNarration(narration);
    final targetType = type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;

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
}

class _ParsedAmount {
  const _ParsedAmount({required this.type, required this.amountMinor});

  final TransactionType type;
  final int amountMinor;
}
