import 'package:expens_manage/core/bootstrap/app_initializer.dart';
import 'package:expens_manage/core/notifications/notification_service.dart';
import 'package:expens_manage/core/sync/data_refresh_notifier.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/features/accounts/data/services/account_seeder.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_usecases.dart';
import 'package:expens_manage/features/categories/data/services/category_seeder.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_cubit.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/profiles/data/services/profile_migration_service.dart';
import 'package:expens_manage/features/profiles/domain/entities/profile.dart';
import 'package:expens_manage/features/profiles/domain/repositories/profile_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _FakeDeviceIdProvider implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => 'device-init-test';
}

class _FakeProfileRepo implements ProfileRepository {
  final List<Profile> items = <Profile>[];

  @override
  Future<void> delete(String uid) async {
    items.removeWhere((Profile p) => p.uid == uid);
  }

  @override
  Future<List<Profile>> getAll({bool includeDeleted = false}) async =>
      List<Profile>.unmodifiable(items);

  @override
  Future<Profile?> getByUid(String uid) async => null;

  @override
  Future<Profile> save(Profile profile) async {
    final idx = items.indexWhere((Profile p) => p.uid == profile.uid);
    if (idx >= 0) {
      items[idx] = profile;
    } else {
      items.add(profile);
    }
    return profile;
  }
}

class _FakeProfileMigrationService implements ProfileMigrationService {
  _FakeProfileMigrationService({
    required this.profileRepo,
    required this.profileScope,
    required this.preferences,
  });

  final _FakeProfileRepo profileRepo;
  final ProfileScope profileScope;
  final SharedPreferences preferences;

  @override
  Future<Profile> migrateIfNeeded() async {
    var profiles = await profileRepo.getAll();
    Profile personal;
    if (profiles.isEmpty) {
      final now = AppDateUtils.nowUtc();
      final currency =
          preferences.getString(CurrencyCubit.defaultCurrencyKey) ?? 'INR';
      personal = await profileRepo.save(
        Profile(
          uid: 'profile-personal',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: 'device-init-test',
          name: 'Personal',
          type: ProfileType.personal,
          mainCurrency: currency,
          colorValue: 0xFFC77C69,
        ),
      );
      profiles = <Profile>[personal];
    } else {
      personal = profiles.first;
    }
    profileScope.activeProfileUid = personal.uid;
    return personal;
  }
}

class _ScopedAccountRepo implements AccountRepository {
  _ScopedAccountRepo(this.scope, this.notifier);
  final ProfileScope scope;
  final DataRefreshNotifier notifier;
  final List<Account> _items = <Account>[];

  @override
  Future<void> delete(String uid) async {
    _items.removeWhere((Account a) => a.uid == uid);
    notifier.notify();
  }

  @override
  Future<List<Account>> getAll({bool includeArchived = false}) async {
    final activeUid = scope.activeProfileUid ?? '';
    return _items
        .where((Account a) => a.profileUid == activeUid || a.profileUid.isEmpty)
        .toList();
  }

  @override
  Future<Account?> getByUid(String uid) async => null;

  @override
  Future<Account> save(Account account) async {
    final activeUid = scope.activeProfileUid ?? '';
    final scoped = account.profileUid.isEmpty && activeUid.isNotEmpty
        ? account.copyWith(profileUid: activeUid)
        : account;
    final idx = _items.indexWhere((Account a) => a.uid == scoped.uid);
    if (idx >= 0) {
      _items[idx] = scoped;
    } else {
      _items.add(scoped);
    }
    notifier.notify();
    return scoped;
  }
}

class _ScopedCategoryRepo implements CategoryRepository {
  _ScopedCategoryRepo(this.scope, this.notifier);
  final ProfileScope scope;
  final DataRefreshNotifier notifier;
  final List<Category> _items = <Category>[];

  @override
  Future<void> delete(String uid) async {
    _items.removeWhere((Category c) => c.uid == uid);
    notifier.notify();
  }

  @override
  Future<List<Category>> getAll() async {
    final activeUid = scope.activeProfileUid ?? '';
    return _items
        .where(
          (Category c) => c.profileUid == activeUid || c.profileUid.isEmpty,
        )
        .toList();
  }

  @override
  Future<Category?> getByUid(String uid) async => null;

  @override
  Future<Category> save(Category category) async {
    final activeUid = scope.activeProfileUid ?? '';
    final scoped = category.profileUid.isEmpty && activeUid.isNotEmpty
        ? category.copyWith(profileUid: activeUid)
        : category;
    _items.add(scoped);
    notifier.notify();
    return scoped;
  }
}

class _ScopedTransactionRepo implements TransactionRepository {
  _ScopedTransactionRepo(this.scope, this.notifier);
  final ProfileScope scope;
  final DataRefreshNotifier notifier;
  final List<TransactionEntry> _items = <TransactionEntry>[];

  @override
  Future<void> delete(String uid) async {
    final idx = _items.indexWhere((TransactionEntry t) => t.uid == uid);
    if (idx >= 0) {
      _items[idx] = _items[idx].copyWith(deletedAt: AppDateUtils.nowUtc());
    }
    notifier.notify();
  }

  @override
  Future<List<TransactionEntry>> getAll() async {
    final activeUid = scope.activeProfileUid ?? '';
    return _items
        .where(
          (TransactionEntry t) =>
              !t.isDeleted &&
              (t.profileUid == activeUid || t.profileUid.isEmpty),
        )
        .toList();
  }

  @override
  Future<TransactionEntry?> getByUid(String uid) async => null;

  @override
  Future<TransactionEntry> save(TransactionEntry transaction) async {
    final activeUid = scope.activeProfileUid ?? '';
    final scoped = transaction.profileUid.isEmpty && activeUid.isNotEmpty
        ? transaction.copyWith(profileUid: activeUid)
        : transaction;
    final idx = _items.indexWhere((TransactionEntry t) => t.uid == scoped.uid);
    if (idx >= 0) {
      _items[idx] = scoped;
    } else {
      _items.add(scoped);
    }
    notifier.notify();
    return scoped;
  }
}

class _EmptyBudgetRepo implements BudgetRepository {
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Budget>> getAll() async => const <Budget>[];
  @override
  Future<Budget?> getByUid(String uid) async => null;
  @override
  Future<Budget> save(Budget budget) async => budget;
}

class _EmptyLoanRepo implements LoanRepository {
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Loan>> getAll() async => const <Loan>[];
  @override
  Future<Loan?> getByUid(String uid) async => null;
  @override
  Future<Loan> save(Loan loan) async => loan;
}

class _EmptyLoanPaymentRepo implements LoanPaymentRepository {
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<LoanPayment?> getByUid(String uid) async => null;
  @override
  Future<List<LoanPayment>> getByLoanUid(String loanUid) async =>
      const <LoanPayment>[];
  @override
  Future<LoanPayment> save(LoanPayment payment) async => payment;
}

class _FakeNotificationService extends Mock implements NotificationService {}

void main() {
  test(
    'First-launch initialization sets INR defaults, is idempotent, and preserves user overrides',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final talker = Talker();
      final scope = ProfileScope();
      final notifier = DataRefreshNotifier();
      final profileRepo = _FakeProfileRepo();
      final accountRepo = _ScopedAccountRepo(scope, notifier);
      final categoryRepo = _ScopedCategoryRepo(scope, notifier);

      final activeProfileCubit = ActiveProfileCubit(
        profileRepository: profileRepo,
        preferences: prefs,
        profileScope: scope,
        deviceIdProvider: _FakeDeviceIdProvider(),
      );

      final initializer = AppInitializer(
        preferences: prefs,
        profileMigrationService: _FakeProfileMigrationService(
          profileRepo: profileRepo,
          profileScope: scope,
          preferences: prefs,
        ),
        activeProfileCubit: activeProfileCubit,
        accountSeeder: AccountSeeder(
          accountRepository: accountRepo,
          preferences: prefs,
          deviceIdProvider: _FakeDeviceIdProvider(),
          talker: talker,
        ),
        categorySeeder: CategorySeeder(
          categoryRepository: categoryRepo,
          preferences: prefs,
          deviceIdProvider: _FakeDeviceIdProvider(),
          talker: talker,
        ),
        talker: talker,
      );

      await initializer.initialize();

      expect(prefs.getBool(AppInitializer.initializedKey), isTrue);
      expect(prefs.getString(CurrencyCubit.defaultCurrencyKey), 'INR');
      expect(profileRepo.items.length, 1);
      expect(profileRepo.items.first.name, 'Personal');
      expect(profileRepo.items.first.mainCurrency, 'INR');

      final accounts = await accountRepo.getAll();
      expect(accounts.length, 1);
      expect(accounts.first.name, 'Cash');
      expect(accounts.first.type, AccountType.cash);
      expect(accounts.first.currency, 'INR');
      expect(accounts.first.openingBalanceMinor, 0);

      final categories = await categoryRepo.getAll();
      expect(categories.length, greaterThanOrEqualTo(10));

      // User changes currency and theme; repeated initialization must NOT overwrite or duplicate.
      final settingsCubit = SettingsCubit(preferences: prefs, talker: talker);
      final currencyCubit = CurrencyCubit(preferences: prefs, talker: talker);
      expect(settingsCubit.state.defaultCurrency, 'INR');
      expect(settingsCubit.state.themeMode, ThemeMode.system);
      expect(currencyCubit.state.defaultCurrency, 'INR');

      await currencyCubit.setDefaultCurrency('USD');
      await settingsCubit.setThemeMode(ThemeMode.dark);

      await initializer.initialize();

      expect(profileRepo.items.length, 1);
      expect((await accountRepo.getAll()).length, 1);
      expect((await categoryRepo.getAll()).length, categories.length);
      expect(prefs.getString(CurrencyCubit.defaultCurrencyKey), 'USD');

      await settingsCubit.close();
      await currencyCubit.close();
      await activeProfileCubit.close();
      await notifier.dispose();
    },
  );

  test(
    'CurrencyFormatter and AppDateUtils enforce Indian formatting and dd MMM yyyy',
    () {
      expect(
        CurrencyFormatter.format(12345678, currencyCode: 'INR'),
        contains('₹'),
      );
      expect(
        CurrencyFormatter.format(12345678, currencyCode: 'INR'),
        contains('1,23,456.78'),
      );
      expect(
        AppDateUtils.formatShortDate(DateTime.utc(2026, 5, 4, 12)),
        '04 May 2026',
      );
    },
  );

  test(
    'DataRefreshNotifier + DashboardCubit stay synchronized on create, edit, delete, and profile switch',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final talker = Talker();
      final scope = ProfileScope()..activeProfileUid = 'p1';
      final notifier = DataRefreshNotifier();
      final accountRepo = _ScopedAccountRepo(scope, notifier);
      final categoryRepo = _ScopedCategoryRepo(scope, notifier);
      final txRepo = _ScopedTransactionRepo(scope, notifier);
      final currencyCubit = CurrencyCubit(preferences: prefs, talker: talker);

      final now = AppDateUtils.nowUtc();
      await accountRepo.save(
        Account(
          uid: 'acc-cash',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: 'd1',
          name: 'Cash',
          bankName: 'Wallet',
          type: AccountType.cash,
          currency: 'INR',
          openingBalanceMinor: 10000,
          colorValue: 0xFF4A9B74,
        ),
      );

      final dashboardCubit = DashboardCubit(
        getAccountsWithBalances: GetAccountsWithBalancesUseCase(
          accountRepository: accountRepo,
          transactionRepository: txRepo,
        ),
        transactionRepository: txRepo,
        categoryRepository: categoryRepo,
        getBudgetsWithProgress: GetBudgetsWithProgressUseCase(
          budgetRepository: _EmptyBudgetRepo(),
          transactionRepository: txRepo,
          notificationService: _FakeNotificationService(),
        ),
        getLoansWithSummary: GetLoansWithSummaryUseCase(
          loanRepository: _EmptyLoanRepo(),
          loanPaymentRepository: _EmptyLoanPaymentRepo(),
        ),
        refreshNotifier: notifier,
        currencyCubit: currencyCubit,
        preferences: prefs,
        talker: talker,
      );

      await dashboardCubit.load();
      expect(
        (dashboardCubit.state as DashboardSuccess).totalBalanceMinor,
        10000,
      );

      // Adding an expense triggers DataRefreshNotifier -> DashboardCubit reloads.
      await txRepo.save(
        TransactionEntry(
          uid: 'tx-1',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: 'd1',
          accountUid: 'acc-cash',
          categoryUid: 'cat-food',
          type: TransactionType.expense,
          amountMinor: 2500,
          dateUtc: now,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      var state = dashboardCubit.state as DashboardSuccess;
      expect(state.totalBalanceMinor, 7500);
      expect(state.monthExpenseMinor, 2500);

      // Soft-deleting the transaction removes it from active summaries.
      await txRepo.delete('tx-1');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      state = dashboardCubit.state as DashboardSuccess;
      expect(state.totalBalanceMinor, 10000);
      expect(state.monthExpenseMinor, 0);

      // Switching profile isolates accounts & transactions.
      scope.activeProfileUid = 'p2';
      notifier.notify();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      state = dashboardCubit.state as DashboardSuccess;
      expect(state.accounts, isEmpty);
      expect(state.totalBalanceMinor, 0);

      await dashboardCubit.close();
      await currencyCubit.close();
      await notifier.dispose();
    },
  );
}
