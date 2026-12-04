import 'dart:io';

import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/hash_utils.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/import_export/data/services/import/bank_profile_mapper.dart';
import 'package:expens_manage/features/import_export/data/services/import/csv_parser.dart';
import 'package:expens_manage/features/import_export/data/services/import/pdf_row_grouper.dart';
import 'package:expens_manage/features/import_export/data/services/import/xlsx_parser.dart';
import 'package:expens_manage/features/import_export/data/services/xlsx_codec.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 3, 1);

  final categories = <Category>[
    Category(
      uid: 'cat-food',
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: 'dev-1',
      name: 'Food & Dining',
      type: CategoryType.expense,
      iconName: 'restaurant',
      colorValue: 0xFFE57373,
      keywords: const <String>['swiggy', 'zomato'],
    ),
    Category(
      uid: 'cat-salary',
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: 'dev-1',
      name: 'Salary',
      type: CategoryType.income,
      iconName: 'payments',
      colorValue: 0xFF4CAF50,
      keywords: const <String>['salary', 'payroll'],
    ),
  ];

  group('StatementCsvParser & BankProfileMapper', () {
    test(
      'parses sample_statement.csv fixture, merges multi-line narration, '
      'handles commas, formats, auto-categorizes, and detects duplicates',
      () async {
        final bytes = await File(
          'test/fixtures/sample_statement.csv',
        ).readAsBytes();
        const parser = StatementCsvParser();
        final rows = await parser.parse(bytes);

        expect(rows.length, greaterThanOrEqualTo(5));

        final profile = BankProfile(
          uid: 'prof-1',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: 'dev-1',
          name: 'Demo CSV',
          dateColumn: 0,
          narrationColumn: 1,
          debitColumn: 2,
          creditColumn: 3,
          balanceColumn: 4,
          dateFormat: 'dd/MM/yyyy',
          skipHeaderRows: 2,
        );

        final existingDup = TransactionEntry(
          uid: 'tx-existing',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'dev-1',
          accountUid: 'acc-1',
          categoryUid: 'cat-food',
          type: TransactionType.expense,
          amountMinor: 34500,
          dateUtc: DateTime.utc(2026, 3, 3),
          dedupeHash: HashUtils.dedupeHash(
            accountId: 'acc-1',
            dateUtc: DateTime.utc(2026, 3, 3),
            amountMinor: 34500,
            narration: 'UBER TRIP BANGALORE',
          ),
        );

        const mapper = BankProfileMapper();
        final preview = mapper.mapRows(
          rawRows: rows,
          profile: profile,
          accountUid: 'acc-1',
          categories: categories,
          existingTransactions: <TransactionEntry>[existingDup],
        );

        // 3 data rows after merging continuation line & skipping footer
        expect(preview.length, 3);

        // Row 1: Swiggy + merged "LUNCH DELIVERY", comma amount 1,250.50 -> 125050
        expect(preview[0].status, ImportRowStatus.ok);
        expect(preview[0].narration, 'SWIGGY ORDER #1234 LUNCH DELIVERY');
        expect(preview[0].amountMinor, 125050);
        expect(preview[0].type, TransactionType.expense);
        expect(preview[0].suggestedCategoryUid, 'cat-food');

        // Row 2: dd-MMM-yy fallback + Salary credit 50,000.00 -> 5000000
        expect(preview[1].status, ImportRowStatus.ok);
        expect(preview[1].dateUtc, DateTime.utc(2026, 3, 2));
        expect(preview[1].amountMinor, 5000000);
        expect(preview[1].type, TransactionType.income);
        expect(preview[1].suggestedCategoryUid, 'cat-salary');

        // Row 3: exact dedupeHash duplicate
        expect(preview[2].status, ImportRowStatus.duplicate);
        expect(preview[2].isNearDuplicate, isFalse);
      },
    );

    test('handles single amount column with Dr/Cr suffix', () {
      final profile = BankProfile(
        uid: 'prof-drcr',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
        version: 1,
        deviceId: 'dev-1',
        name: 'Single Amount Dr/Cr',
        dateColumn: 0,
        narrationColumn: 1,
        amountColumn: 2,
        dateFormat: 'dd/MM/yyyy',
      );

      const mapper = BankProfileMapper();
      final preview = mapper.mapRows(
        rawRows: const <List<String>>[
          <String>['Date', 'Narration', 'Amount'],
          <String>['05/03/2026', 'Coffee Shop', '250.00 Dr'],
          <String>['06/03/2026', 'Refund', '1,000.00 Cr'],
        ],
        profile: profile,
        accountUid: 'acc-1',
        categories: categories,
        existingTransactions: const <TransactionEntry>[],
      );

      expect(preview.length, 2);
      expect(preview[0].type, TransactionType.expense);
      expect(preview[0].amountMinor, 25000);
      expect(preview[1].type, TransactionType.income);
      expect(preview[1].amountMinor, 100000);
    });
  });

  group('StatementXlsxParser', () {
    test('parses generated XLSX workbook bytes', () async {
      final bytes = XlsxCodec.encodeSheets(<String, List<List<String>>>{
        'Statement': <List<String>>[
          <String>['Date', 'Narration', 'Debit', 'Credit'],
          <String>['10/03/2026', 'METRO CARD', '150.00', ''],
        ],
      });

      const parser = StatementXlsxParser();
      final rows = await parser.parse(bytes);

      expect(rows.length, 2);
      expect(rows[1], <String>['10/03/2026', 'METRO CARD', '150.00', '']);
    });
  });

  group('PdfRowGrouper', () {
    test('groups characters by Y-coordinate and splits columns by X-gaps', () {
      List<PdfPositionedChar> word(
        String text, {
        required double startX,
        required double y,
      }) {
        return List<PdfPositionedChar>.generate(text.length, (int i) {
          final left = startX + (i * 6.0);
          return PdfPositionedChar(
            char: text[i],
            left: left,
            right: left + 5.0,
            bottom: y,
            top: y + 10.0,
          );
        });
      }

      final chars = <PdfPositionedChar>[
        ...word('01/03/2026', startX: 10, y: 700),
        ...word('COFFEE', startX: 110, y: 701),
        ...word('120.00', startX: 250, y: 700),
        ...word('02/03/2026', startX: 10, y: 680),
        ...word('SALARY', startX: 110, y: 680),
        ...word('5000.00', startX: 250, y: 680),
      ];

      final rows = PdfRowGrouper.groupCharsIntoRows(chars);
      expect(rows.length, 2);
      expect(rows[0], <String>['01/03/2026', 'COFFEE', '120.00']);
      expect(rows[1], <String>['02/03/2026', 'SALARY', '5000.00']);
    });
  });
}
