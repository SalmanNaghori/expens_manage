import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/features/accounts/data/data_sources/account_local_data_source.dart';
import 'package:expens_manage/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/backup/data/services/local_file_backup_service.dart';
import 'package:expens_manage/features/backup/domain/services/backup_service.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/import_export/domain/repositories/import_export_repository.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/profiles/domain/entities/profile.dart';
import 'package:expens_manage/features/profiles/domain/repositories/profile_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/sync/domain/entities/sync_queue_item.dart';
import 'package:expens_manage/features/sync/domain/repositories/outbox_repository.dart';
import 'package:expens_manage/features/transactions/data/data_sources/transaction_local_data_source.dart';
import 'package:expens_manage/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _StubDeviceIdProvider implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => 'test-device';
}

class _FakeOutboxRepo implements OutboxRepository {
  final List<SyncQueueItem> items = <SyncQueueItem>[];
  @override
  Future<void> enqueue(SyncQueueItem item) async => items.add(item);
  @override
  Future<List<SyncQueueItem>> getPending() async => items
      .where((SyncQueueItem i) => i.syncStatus == SyncStatus.pending)
      .toList();
  @override
  Future<void> markSynced(String uid) async {}
}

class _FakeProfileRepo implements ProfileRepository {
  final Map<String, Profile> items = <String, Profile>{};
  @override
  Future<void> delete(String uid) async => items.remove(uid);
  @override
  Future<List<Profile>> getAll({bool includeDeleted = false}) async => items
      .values
      .where((Profile p) => includeDeleted || !p.isDeleted)
      .toList();
  @override
  Future<Profile?> getByUid(String uid) async => items[uid];
  @override
  Future<Profile> save(Profile profile) async => items[profile.uid] = profile;
}

class _FakeAccountDataSource implements AccountLocalDataSource {
  final Map<String, Account> items = <String, Account>{};
  @override
  Future<List<Account>> getAll({
    bool includeArchived = false,
    bool includeDeleted = false,
  }) async => items.values
      .where(
        (Account a) =>
            (includeDeleted || !a.isDeleted) &&
            (includeArchived || !a.isArchived),
      )
      .toList();
  @override
  Future<Account?> getByUid(String uid, {bool includeDeleted = false}) async {
    final a = items[uid];
    if (a == null || (!includeDeleted && a.isDeleted)) {
      return null;
    }
    return a;
  }

  @override
  Future<Account> put(Account account) async => items[account.uid] = account;
}

class _FakeTxDataSource implements TransactionLocalDataSource {
  final Map<String, TransactionEntry> items = <String, TransactionEntry>{};
  @override
  Future<List<TransactionEntry>> getAll({bool includeDeleted = false}) async =>
      items.values
          .where((TransactionEntry t) => includeDeleted || !t.isDeleted)
          .toList();
  @override
  Future<TransactionEntry?> getByUid(
    String uid, {
    bool includeDeleted = false,
  }) async {
    final t = items[uid];
    if (t == null || (!includeDeleted && t.isDeleted)) {
      return null;
    }
    return t;
  }

  @override
  Future<TransactionEntry> put(TransactionEntry transaction) async =>
      items[transaction.uid] = transaction;
}

class _EmptyCatRepo implements CategoryRepository {
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Category>> getAll() async => const <Category>[];
  @override
  Future<Category?> getByUid(String uid) async => null;
  @override
  Future<Category> save(Category c) async => c;
}

class _EmptyLoanRepo implements LoanRepository {
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Loan>> getAll() async => const <Loan>[];
  @override
  Future<Loan?> getByUid(String uid) async => null;
  @override
  Future<Loan> save(Loan l) async => l;
}

class _EmptyBudgetRepo implements BudgetRepository {
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Budget>> getAll() async => const <Budget>[];
  @override
  Future<Budget?> getByUid(String uid) async => null;
  @override
  Future<Budget> save(Budget b) async => b;
}

class _EmptyBankProfileRepo implements BankProfileRepository {
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<BankProfile>> getAll() async => const <BankProfile>[];
  @override
  Future<BankProfile?> getByUid(String uid) async => null;
  @override
  Future<BankProfile> save(BankProfile p) async => p;
}

void main() {
  late SharedPreferences prefs;
  late ProfileScope profileScope;
  late _FakeOutboxRepo outboxRepo;
  late _FakeProfileRepo profileRepo;
  late _FakeAccountDataSource accDs;
  late _FakeTxDataSource txDs;
  late AccountRepositoryImpl accountRepo;
  late TransactionRepositoryImpl txRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'default_currency': 'INR',
    });
    prefs = await SharedPreferences.getInstance();
    profileScope = ProfileScope();
    outboxRepo = _FakeOutboxRepo();
    profileRepo = _FakeProfileRepo();
    accDs = _FakeAccountDataSource();
    txDs = _FakeTxDataSource();
    final deviceId = _StubDeviceIdProvider();
    accountRepo = AccountRepositoryImpl(
      localDataSource: accDs,
      profileScope: profileScope,
      outboxRepository: outboxRepo,
      deviceIdProvider: deviceId,
    );
    txRepo = TransactionRepositoryImpl(
      localDataSource: txDs,
      profileScope: profileScope,
      outboxRepository: outboxRepo,
      deviceIdProvider: deviceId,
    );
  });

  test(
    'profile switching isolates accounts and transactions by profileUid',
    () async {
      final now = DateTime.utc(2026, 12, 3);
      final personal = Profile(
        uid: 'prof-personal',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
        version: 1,
        deviceId: 'test-device',
        name: 'Personal',
        type: ProfileType.personal,
        mainCurrency: 'INR',
        colorValue: 0xFF0F766E,
      );
      await profileRepo.save(personal);

      final cubit = ActiveProfileCubit(
        profileRepository: profileRepo,
        preferences: prefs,
        profileScope: profileScope,
        deviceIdProvider: _StubDeviceIdProvider(),
      );
      await cubit.load();
      expect(cubit.state.activeProfile?.uid, 'prof-personal');

      await accountRepo.save(
        Account(
          uid: 'acc-p',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: 'test-device',
          name: 'Personal Cash',
          bankName: 'Wallet',
          type: AccountType.cash,
          currency: 'INR',
          openingBalanceMinor: 1000,
          colorValue: 0xFF0F766E,
        ),
      );

      final biz = await cubit.createProfile(
        name: 'Business',
        type: ProfileType.business,
        mainCurrency: 'INR',
      );
      await accountRepo.save(
        Account(
          uid: 'acc-b',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: 'test-device',
          name: 'Business Current',
          bankName: 'HDFC',
          type: AccountType.current,
          currency: 'INR',
          openingBalanceMinor: 90000,
          colorValue: 0xFF2563EB,
        ),
      );

      expect((await accountRepo.getAll()).map((a) => a.uid), <String>['acc-b']);

      await cubit.selectProfile(personal.uid);
      expect((await accountRepo.getAll()).map((a) => a.uid), <String>['acc-p']);
      expect(biz.type, ProfileType.business);
    },
  );

  test(
    'soft-deleted account and transactions restore cleanly with clearDeletedAt',
    () async {
      final now = DateTime.utc(2026, 12, 3);
      profileScope.activeProfileUid = 'prof-1';

      await accountRepo.save(
        Account(
          uid: 'acc-1',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: 'test-device',
          name: 'Savings',
          bankName: 'Bank',
          type: AccountType.savings,
          currency: 'INR',
          openingBalanceMinor: 5000,
          colorValue: 0xFF0F766E,
        ),
      );
      await txRepo.save(
        TransactionEntry(
          uid: 'tx-1',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: 'test-device',
          accountUid: 'acc-1',
          categoryUid: 'cat-1',
          type: TransactionType.expense,
          amountMinor: 250,
          payee: 'Tea',
          dateUtc: now,
        ),
      );

      await txRepo.delete('tx-1');
      await accountRepo.delete('acc-1');
      expect(await accountRepo.getAll(), isEmpty);
      expect(await txRepo.getAll(), isEmpty);

      final deletedAcc = (await accDs.getByUid('acc-1', includeDeleted: true))!;
      final deletedTx = (await txDs.getByUid('tx-1', includeDeleted: true))!;
      expect(deletedAcc.isDeleted, isTrue);
      expect(deletedTx.isDeleted, isTrue);

      await accountRepo.save(deletedAcc.copyWith(clearDeletedAt: true));
      await txRepo.save(deletedTx.copyWith(clearDeletedAt: true));

      expect((await accountRepo.getAll()).length, 1);
      expect((await txRepo.getAll()).length, 1);
    },
  );

  test('backup schema v2 exports and restores profiles cleanly', () async {
    final now = DateTime.utc(2026, 12, 3);
    await profileRepo.save(
      Profile(
        uid: 'prof-export',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'Work Book',
        type: ProfileType.business,
        mainCurrency: 'INR',
        colorValue: 0xFF0F766E,
      ),
    );
    final backupService = LocalFileBackupService(
      accountRepository: accountRepo,
      transactionRepository: txRepo,
      categoryRepository: _EmptyCatRepo(),
      loanRepository: _EmptyLoanRepo(),
      budgetRepository: _EmptyBudgetRepo(),
      bankProfileRepository: _EmptyBankProfileRepo(),
      profileRepository: profileRepo,
      profileScope: profileScope,
      talker: Talker(),
    );

    final json = await backupService.buildBackupJsonString(
      defaultCurrency: 'INR',
    );
    expect(
      json.contains('"schemaVersion":${BackupService.currentSchemaVersion}'),
      isTrue,
    );
    expect(json.contains('"Work Book"'), isTrue);

    final restoredProfiles = _FakeProfileRepo();
    final restoreService = LocalFileBackupService(
      accountRepository: accountRepo,
      transactionRepository: txRepo,
      categoryRepository: _EmptyCatRepo(),
      loanRepository: _EmptyLoanRepo(),
      budgetRepository: _EmptyBudgetRepo(),
      bankProfileRepository: _EmptyBankProfileRepo(),
      profileRepository: restoredProfiles,
      profileScope: profileScope,
      talker: Talker(),
    );

    await restoreService.restoreBackupFromJsonString(json);
    expect(restoredProfiles.items['prof-export']?.name, 'Work Book');
    expect(restoredProfiles.items['prof-export']?.type, ProfileType.business);
  });
}
