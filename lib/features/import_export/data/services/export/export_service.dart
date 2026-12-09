import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/import_export/data/services/xlsx_codec.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Generates CSV, multi-sheet XLSX, and PDF exports in background isolates
/// (for CSV/XLSX) and formatted PDF documents.
class ExportService {
  /// Creates an [ExportService].
  const ExportService();

  /// Sanitizes text cells against spreadsheet formula injection (`=`, `+`, `-`, `@`).
  static String sanitizeCell(String val) {
    if (val.isEmpty) {
      return val;
    }
    final first = val[0];
    if (first == '=' || first == '+' || first == '@') {
      return "'$val";
    }
    if (first == '-' && double.tryParse(val) == null) {
      return "'$val";
    }
    return val;
  }

  /// Exports filtered [transactions] to UTF-8 CSV bytes in an isolate.
  ///
  /// Columns (`Date`, `Narration`, `Debit`, `Credit`, `Type`, `Category`,
  /// `Account`) are directly re-importable via `StatementCsvParser` and
  /// `BankProfileMapper`.
  Future<Uint8List> exportTransactionsCsv({
    required List<TransactionEntry> transactions,
    required Map<String, Account> accountsByUid,
    required Map<String, Category> categoriesByUid,
    String fallbackCurrency = 'USD',
  }) {
    final rows = <List<String>>[
      <String>[
        'Date',
        'Narration',
        'Debit',
        'Credit',
        'Type',
        'Category',
        'Account',
        'Currency',
      ],
      ...transactions.map((TransactionEntry tx) {
        final dateStr = AppDateUtils.formatIsoDate(tx.dateUtc);
        final narration = tx.payee.isNotEmpty ? tx.payee : tx.note;
        final debit = tx.type == TransactionType.expense
            ? MoneyUtils.toDecimalString(tx.amountMinor)
            : '';
        final credit = tx.type == TransactionType.income
            ? MoneyUtils.toDecimalString(tx.amountMinor)
            : '';
        final account = accountsByUid[tx.accountUid];
        return <String>[
          dateStr,
          narration,
          debit,
          credit,
          tx.type.name,
          categoriesByUid[tx.categoryUid]?.name ?? '',
          account?.name ?? '',
          account?.currency ?? fallbackCurrency,
        ];
      }),
    ];

    return compute(_encodeCsvInIsolate, rows);
  }

  /// Exports transactions, accounts, loans, and budgets as a multi-sheet XLSX
  /// workbook in an isolate.
  Future<Uint8List> exportMultiSheetXlsx({
    required List<TransactionEntry> transactions,
    required List<Account> accounts,
    required List<Loan> loans,
    required List<Budget> budgets,
    required Map<String, Category> categoriesByUid,
  }) {
    final accountsByUid = <String, Account>{for (final a in accounts) a.uid: a};

    final txRows = <List<String>>[
      <String>[
        'Date',
        'Narration',
        'Debit',
        'Credit',
        'Type',
        'Category',
        'Account',
        'Currency',
      ],
      ...transactions.map((TransactionEntry tx) {
        final dateStr = AppDateUtils.formatIsoDate(tx.dateUtc);
        final narration = tx.payee.isNotEmpty ? tx.payee : tx.note;
        final debit = tx.type == TransactionType.expense
            ? MoneyUtils.toDecimalString(tx.amountMinor)
            : '';
        final credit = tx.type == TransactionType.income
            ? MoneyUtils.toDecimalString(tx.amountMinor)
            : '';
        final account = accountsByUid[tx.accountUid];
        return <String>[
          dateStr,
          narration,
          debit,
          credit,
          tx.type.name,
          categoriesByUid[tx.categoryUid]?.name ?? '',
          account?.name ?? '',
          account?.currency ?? 'USD',
        ];
      }),
    ];

    final accountRows = <List<String>>[
      <String>['UID', 'Name', 'Bank', 'Type', 'Currency', 'OpeningBalance'],
      ...accounts.map(
        (Account a) => <String>[
          a.uid,
          a.name,
          a.bankName,
          a.type.name,
          a.currency,
          MoneyUtils.toDecimalString(a.openingBalanceMinor),
        ],
      ),
    ];

    final loanRows = <List<String>>[
      <String>[
        'UID',
        'Name',
        'Direction',
        'Principal',
        'RateBps',
        'TenureMonths',
        'EMI',
        'Status',
      ],
      ...loans.map(
        (Loan l) => <String>[
          l.uid,
          l.name,
          l.direction.name,
          MoneyUtils.toDecimalString(l.principalMinor),
          l.interestRateBps.toString(),
          l.tenureMonths.toString(),
          MoneyUtils.toDecimalString(l.emiMinor),
          l.status.name,
        ],
      ),
    ];

    final budgetRows = <List<String>>[
      <String>['UID', 'Name', 'Period', 'Limit', 'AlertPercent', 'Rollover'],
      ...budgets.map(
        (Budget b) => <String>[
          b.uid,
          b.name,
          b.period.name,
          MoneyUtils.toDecimalString(b.limitMinor),
          b.alertThresholdPercent.toString(),
          b.rolloverEnabled.toString(),
        ],
      ),
    ];

    return compute(
      _encodeXlsxInIsolate,
      _XlsxExportArgs(
        sheets: <String, List<List<String>>>{
          'Transactions': txRows,
          'Accounts': accountRows,
          'Loans': loanRows,
          'Budgets': budgetRows,
        },
      ),
    );
  }

  /// Generates a formatted PDF document for [transactions].
  Future<Uint8List> exportTransactionsPdf({
    required List<TransactionEntry> transactions,
    required Map<String, Account> accountsByUid,
    required Map<String, Category> categoriesByUid,
    String title = 'Expense Manager Export',
  }) async {
    final doc = pw.Document();
    final tableData = <List<String>>[
      <String>['Date', 'Payee / Note', 'Category', 'Account', 'Type', 'Amount'],
      ...transactions.map((TransactionEntry tx) {
        return <String>[
          AppDateUtils.formatShortDate(tx.dateUtc),
          tx.payee.isNotEmpty ? tx.payee : tx.note,
          categoriesByUid[tx.categoryUid]?.name ?? '-',
          accountsByUid[tx.accountUid]?.name ?? '-',
          tx.type.name,
          MoneyUtils.toDecimalString(tx.amountMinor),
        ];
      }),
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => <pw.Widget>[
          pw.Header(
            level: 0,
            child: pw.Text(
              title,
              style: const pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.TableHelper.fromTextArray(
            headers: tableData.first,
            data: tableData.skip(1).toList(),
            headerStyle: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static Uint8List _encodeCsvInIsolate(List<List<String>> rows) {
    final sanitized = rows
        .map((List<String> row) => row.map(sanitizeCell).toList())
        .toList();
    final csvString = csv.encode(sanitized);
    return Uint8List.fromList(utf8.encode(csvString));
  }

  static Uint8List _encodeXlsxInIsolate(_XlsxExportArgs args) {
    final sanitizedSheets = <String, List<List<String>>>{};
    for (final entry in args.sheets.entries) {
      sanitizedSheets[entry.key] = entry.value
          .map((List<String> row) => row.map(sanitizeCell).toList())
          .toList();
    }
    return XlsxCodec.encodeSheets(sanitizedSheets);
  }
}

class _XlsxExportArgs {
  const _XlsxExportArgs({required this.sheets});

  final Map<String, List<List<String>>> sheets;
}
