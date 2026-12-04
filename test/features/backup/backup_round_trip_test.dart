import 'dart:typed_data';

import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/backup/data/services/local_file_backup_service.dart';
import 'package:expens_manage/features/backup/domain/services/backup_service.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/import_export/data/services/export/export_service.dart';
import 'package:expens_manage/features/import_export/data/services/import/bank_profile_mapper.dart';
import 'package:expens_manage/features/import_export/data/services/import/csv_parser.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/import_export/domain/repositories/import_export_repository.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _MemAccountRepo implements AccountRepository {
  final Map<String, Account> items = <String, Account>{};
  @override
  Future<void> delete(String uid) async => items.remove(uid);
  @override
  Future<List<Account>> getAll({bool includeArchived = false}) async =>
      items.values.toList();
  @override
  Future<Account?> getByUid(String uid) async => items[uid];
  @override
  Future<Account> save(Account account) async => items[account.uid] = account;
}

class _MemTransactionRepo implements TransactionRepository {
  final Map<String, TransactionEntry> items = <String, TransactionEntry>{};
  @override
  Future<void> delete(String uid) async => items.remove(uid);
  @override
  Future<List<TransactionEntry>> getAll() async => items.values.toList();
  @override
  Future<TransactionEntry?> getByUid(String uid) async => items[uid];
  @override
  Future<TransactionEntry> save(TransactionEntry tx) async =>
      items[tx.uid] = tx;
}

class _MemCategoryRepo implements CategoryRepository {
  final Map<String, Category> items = <String, Category>{};
  @override
  Future<void> delete(String uid) async => items.remove(uid);
  @override
  Future<List<Category>> getAll() async => items.values.toList();
  @override
  Future<Category?> getByUid(String uid) async => items[uid];
  @override
  Future<Category> save(Category c) async => items[c.uid] = c;
}

class _MemLoanRepo implements LoanRepository {
  final Map<String, Loan> items = <String, Loan>{};
  @override
  Future<void> delete(String uid) async => items.remove(uid);
  @override
  Future<List<Loan>> getAll() async => items.values.toList();
  @override
  Future<Loan?> getByUid(String uid) async => items[uid];
  @override
  Future<Loan> save(Loan l) async => items[l.uid] = l;
}

class _MemBudgetRepo implements BudgetRepository {
  final Map<String, Budget> items = <String, Budget>{};
  @override
  Future<void> delete(String uid) async => items.remove(uid);
  @override
  Future<List<Budget>> getAll() async => items.values.toList();
  @override
  Future<Budget?> getByUid(String uid) async => items[uid];
  @override
  Future<Budget> save(Budget b) async => items[b.uid] = b;
}

class _MemBankProfileRepo implements BankProfileRepository {
  final Map<String, BankProfile> items = <String, BankProfile>{};
  @override
  Future<void> delete(String uid) async => items.remove(uid);
  @override
  Future<List<BankProfile>> getAll() async => items.values.toList();
  @override
  Future<BankProfile?> getByUid(String uid) async => items[uid];
  @override
  Future<BankProfile> save(BankProfile p) async => items[p.uid] = p;
}

void main() {
  final now = DateTime.utc(2026, 3, 1);

  LocalFileBackupService makeService(
    _MemAccountRepo accounts,
    _MemTransactionRepo txs,
    _MemCategoryRepo cats,
    _MemLoanRepo loans,
    _MemBudgetRepo budgets,
    _MemBankProfileRepo profiles,
  ) {
    return LocalFileBackupService(
      accountRepository: accounts,
      transactionRepository: txs,
      categoryRepository: cats,
      loanRepository: loans,
      budgetRepository: budgets,
      bankProfileRepository: profiles,
      talker: Talker(),
    );
  }

  group('Backup & Export round trip', () {
    test(
      'JSON and XLSX full backups restore all entities identically',
      () async {
        final srcAccounts = _MemAccountRepo();
        final srcTxs = _MemTransactionRepo();
        final srcCats = _MemCategoryRepo();
        final srcLoans = _MemLoanRepo();
        final srcBudgets = _MemBudgetRepo();
        final srcProfiles = _MemBankProfileRepo();

        await srcAccounts.save(
          Account(
            uid: 'acc-1',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.synced,
            version: 1,
            deviceId: 'dev-1',
            name: 'Checking',
            bankName: 'Demo Bank',
            type: AccountType.savings,
            currency: 'USD',
            openingBalanceMinor: 100000,
            colorValue: 0xFF0F766E,
          ),
        );
        await srcCats.save(
          Category(
            uid: 'cat-1',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.synced,
            version: 1,
            deviceId: 'dev-1',
            name: 'Food',
            type: CategoryType.expense,
            iconName: 'restaurant',
            colorValue: 0xFFE57373,
            keywords: const <String>['coffee'],
          ),
        );
        await srcTxs.save(
          TransactionEntry(
            uid: 'tx-1',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.synced,
            version: 1,
            deviceId: 'dev-1',
            accountUid: 'acc-1',
            categoryUid: 'cat-1',
            type: TransactionType.expense,
            amountMinor: 450,
            payee: 'Coffee Shop',
            dateUtc: now,
          ),
        );

        final srcService = makeService(
          srcAccounts,
          srcTxs,
          srcCats,
          srcLoans,
          srcBudgets,
          srcProfiles,
        );

        final jsonString = await srcService.buildBackupJsonString(
          defaultCurrency: 'INR',
        );
        expect(
          jsonString.contains(
            '"schemaVersion":${BackupService.currentSchemaVersion}',
          ),
          isTrue,
        );
        expect(jsonString.contains('"defaultCurrency":"INR"'), isTrue);
        final Uint8List xlsxBytes = await srcService.buildBackupXlsxBytes(
          defaultCurrency: 'INR',
        );

        // Restore JSON into fresh repositories
        final dstAccounts = _MemAccountRepo();
        final dstTxs = _MemTransactionRepo();
        final dstCats = _MemCategoryRepo();
        final dstService = makeService(
          dstAccounts,
          dstTxs,
          dstCats,
          _MemLoanRepo(),
          _MemBudgetRepo(),
          _MemBankProfileRepo(),
        );

        await dstService.restoreBackupFromJsonString(jsonString);
        expect(dstAccounts.items['acc-1']?.name, 'Checking');
        expect(dstCats.items['cat-1']?.keywords, <String>['coffee']);
        expect(dstTxs.items['tx-1']?.amountMinor, 450);

        // Restore XLSX into another fresh repository set
        final xlsxAccounts = _MemAccountRepo();
        final xlsxTxs = _MemTransactionRepo();
        final xlsxCats = _MemCategoryRepo();
        final xlsxService = makeService(
          xlsxAccounts,
          xlsxTxs,
          xlsxCats,
          _MemLoanRepo(),
          _MemBudgetRepo(),
          _MemBankProfileRepo(),
        );

        await xlsxService.restoreBackupFromXlsxBytes(xlsxBytes);
        expect(xlsxAccounts.items['acc-1']?.openingBalanceMinor, 100000);
        expect(xlsxTxs.items['tx-1']?.payee, 'Coffee Shop');
      },
    );

    test(
      'old backup JSON without defaultCurrency or account currency restores with fallback',
      () async {
        const legacyJson = '''
{
  "schemaVersion": 1,
  "exportedAt": "2025-01-01T00:00:00.000Z",
  "accounts": [
    {
      "uid": "acc-old",
      "createdAt": "2025-01-01T00:00:00.000Z",
      "updatedAt": "2025-01-01T00:00:00.000Z",
      "syncStatus": "synced",
      "version": 1,
      "deviceId": "dev-old",
      "name": "Legacy Wallet",
      "bankName": "Cash",
      "type": "cash",
      "openingBalanceMinor": 5000,
      "colorValue": 4279203438,
      "isArchived": false
    }
  ],
  "categories": [],
  "transactions": [],
  "loans": [],
  "budgets": [],
  "bankProfiles": []
}
''';
        final dstAccounts = _MemAccountRepo();
        final dstService = makeService(
          dstAccounts,
          _MemTransactionRepo(),
          _MemCategoryRepo(),
          _MemLoanRepo(),
          _MemBudgetRepo(),
          _MemBankProfileRepo(),
        );

        await dstService.restoreBackupFromJsonString(
          legacyJson,
          fallbackCurrency: 'INR',
        );
        expect(dstAccounts.items['acc-old']?.name, 'Legacy Wallet');
        expect(dstAccounts.items['acc-old']?.currency, 'INR');
      },
    );

    test(
      'CSV export re-imports cleanly through StatementCsvParser and mapper',
      () async {
        final account = Account(
          uid: 'acc-1',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'dev-1',
          name: 'Checking',
          bankName: 'Demo',
          type: AccountType.savings,
          currency: 'USD',
          openingBalanceMinor: 0,
          colorValue: 0xFF0F766E,
        );
        final category = Category(
          uid: 'cat-1',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'dev-1',
          name: 'Groceries',
          type: CategoryType.expense,
          iconName: 'shopping_cart',
          colorValue: 0xFF81C784,
        );
        final tx = TransactionEntry(
          uid: 'tx-1',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'dev-1',
          accountUid: 'acc-1',
          categoryUid: 'cat-1',
          type: TransactionType.expense,
          amountMinor: 2599,
          payee: 'Supermarket',
          dateUtc: now,
        );

        const exporter = ExportService();
        final csvBytes = await exporter.exportTransactionsCsv(
          transactions: <TransactionEntry>[tx],
          accountsByUid: <String, Account>{account.uid: account},
          categoriesByUid: <String, Category>{category.uid: category},
        );

        const parser = StatementCsvParser();
        final rows = await parser.parse(csvBytes);
        expect(rows.first, contains('Currency'));
        expect(rows[1], contains('USD'));

        final profile = BankProfile(
          uid: 'round-trip',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: 'dev-1',
          name: 'Exported CSV',
          dateColumn: 0,
          narrationColumn: 1,
          debitColumn: 2,
          creditColumn: 3,
          dateFormat: 'yyyy-MM-dd',
          skipHeaderRows: 1,
        );

        const mapper = BankProfileMapper();
        final preview = mapper.mapRows(
          rawRows: rows,
          profile: profile,
          accountUid: 'acc-1',
          categories: <Category>[category],
          existingTransactions: const <TransactionEntry>[],
        );

        expect(preview.length, 1);
        expect(preview.first.status, ImportRowStatus.ok);
        expect(preview.first.amountMinor, 2599);
        expect(preview.first.narration, 'Supermarket');
      },
    );
  });
}
