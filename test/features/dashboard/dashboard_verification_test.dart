import 'package:expens_manage/core/notifications/notification_service.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/theme/app_theme.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_usecases.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_cubit.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:expens_manage/features/goals/domain/entities/goal.dart';
import 'package:expens_manage/features/goals/domain/entities/goal_contribution.dart';
import 'package:expens_manage/features/goals/domain/repositories/goal_repository.dart';
import 'package:expens_manage/features/goals/domain/usecases/goal_usecases.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/profiles/domain/entities/profile.dart';
import 'package:expens_manage/features/profiles/domain/repositories/profile_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _FakeAccountRepo implements AccountRepository {
  _FakeAccountRepo(this.items);
  final List<Account> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Account>> getAll({bool includeArchived = false}) async => items;
  @override
  Future<Account?> getByUid(String uid) async => null;
  @override
  Future<Account> save(Account account) async => account;
}

class _FakeTxRepo implements TransactionRepository {
  _FakeTxRepo(this.items);
  final List<TransactionEntry> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<TransactionEntry>> getAll() async => items;
  @override
  Future<TransactionEntry?> getByUid(String uid) async => null;
  @override
  Future<TransactionEntry> save(TransactionEntry tx) async => tx;
}

class _FakeCatRepo implements CategoryRepository {
  _FakeCatRepo(this.items);
  final List<Category> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Category>> getAll() async => items;
  @override
  Future<Category?> getByUid(String uid) async => null;
  @override
  Future<Category> save(Category category) async => category;
}

class _FakeBudgetRepo implements BudgetRepository {
  _FakeBudgetRepo(this.items);
  final List<Budget> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Budget>> getAll() async => items;
  @override
  Future<Budget?> getByUid(String uid) async => null;
  @override
  Future<Budget> save(Budget budget) async => budget;
}

class _FakeLoanRepo implements LoanRepository {
  _FakeLoanRepo(this.items);
  final List<Loan> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Loan>> getAll() async => items;
  @override
  Future<Loan?> getByUid(String uid) async => null;
  @override
  Future<Loan> save(Loan loan) async => loan;
}

class _FakeLoanPaymentRepo implements LoanPaymentRepository {
  _FakeLoanPaymentRepo(this.items);
  final List<LoanPayment> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<LoanPayment?> getByUid(String uid) async => null;
  @override
  Future<List<LoanPayment>> getByLoanUid(String loanUid) async =>
      items.where((LoanPayment p) => p.loanUid == loanUid).toList();
  @override
  Future<LoanPayment> save(LoanPayment payment) async => payment;
}

class _FakeGoalRepo implements GoalRepository {
  _FakeGoalRepo(this.items);
  final List<Goal> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Goal>> getAll() async => items;
  @override
  Future<Goal?> getByUid(String uid) async => null;
  @override
  Future<Goal> save(Goal goal) async => goal;
}

class _FakeGoalContribRepo implements GoalContributionRepository {
  _FakeGoalContribRepo(this.items);
  final List<GoalContribution> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<GoalContribution>> getByGoalUid(String goalUid) async =>
      items.where((GoalContribution c) => c.goalUid == goalUid).toList();
  @override
  Future<GoalContribution> save(GoalContribution c) async => c;
}

class _FakeProfileRepo implements ProfileRepository {
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Profile>> getAll({bool includeDeleted = false}) async =>
      const <Profile>[];
  @override
  Future<Profile?> getByUid(String uid) async => null;
  @override
  Future<Profile> save(Profile profile) async => profile;
}

class _FakeDeviceIdProvider implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => 'test-device';
}

class _FakeNotificationService implements NotificationService {
  @override
  Future<void> cancelAllReminders() async {}
  @override
  Future<void> cancelReminder(String id) async {}
  @override
  Future<void> initialize() async {}
  @override
  Future<void> scheduleEmiReminder({
    required String loanUid,
    required String loanName,
    required DateTime dueDateUtc,
  }) async {}
  @override
  Future<void> scheduleRecurringReminder({
    required String ruleUid,
    required String title,
    required DateTime nextRunUtc,
  }) async {}
  @override
  Future<void> showBudgetAlert({
    required String budgetUid,
    required String budgetName,
    required int usedPercent,
  }) async {}
}

void main() {
  late SharedPreferences prefs;
  late Talker talker;
  late CurrencyCubit currencyCubit;
  late ActiveProfileCubit activeProfileCubit;

  final now = DateTime.now().toUtc();
  final thisMonthDay = DateTime.utc(now.year, now.month, 10, 12);
  final prevMonthDay = DateTime.utc(now.year, now.month - 1, 10, 12);

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
    talker = Talker();
    currencyCubit = CurrencyCubit(preferences: prefs, talker: talker);
    activeProfileCubit = ActiveProfileCubit(
      profileRepository: _FakeProfileRepo(),
      preferences: prefs,
      profileScope: ProfileScope(),
      deviceIdProvider: _FakeDeviceIdProvider(),
    );
  });

  DashboardCubit buildCubit({
    required List<Account> accounts,
    required List<TransactionEntry> transactions,
    List<Budget> budgets = const <Budget>[],
    List<Loan> loans = const <Loan>[],
    List<LoanPayment> payments = const <LoanPayment>[],
    List<Goal> goals = const <Goal>[],
    List<GoalContribution> contributions = const <GoalContribution>[],
  }) {
    final accRepo = _FakeAccountRepo(accounts);
    final txRepo = _FakeTxRepo(transactions);
    final budgetRepo = _FakeBudgetRepo(budgets);
    final loanRepo = _FakeLoanRepo(loans);
    final paymentRepo = _FakeLoanPaymentRepo(payments);
    final goalRepo = _FakeGoalRepo(goals);
    final contribRepo = _FakeGoalContribRepo(contributions);

    return DashboardCubit(
      getAccountsWithBalances: GetAccountsWithBalancesUseCase(
        accountRepository: accRepo,
        transactionRepository: txRepo,
      ),
      transactionRepository: txRepo,
      categoryRepository: _FakeCatRepo(const <Category>[]),
      getBudgetsWithProgress: GetBudgetsWithProgressUseCase(
        budgetRepository: budgetRepo,
        transactionRepository: txRepo,
        notificationService: _FakeNotificationService(),
      ),
      getLoansWithSummary: GetLoansWithSummaryUseCase(
        loanRepository: loanRepo,
        loanPaymentRepository: paymentRepo,
      ),
      getGoalsWithProgress: GetGoalsWithProgressUseCase(
        goalRepository: goalRepo,
        contributionRepository: contribRepo,
      ),
      currencyCubit: currencyCubit,
      preferences: prefs,
      talker: talker,
    );
  }

  group('DashboardCubit financial & filtering verification', () {
    test(
      'excludes transfers from income/expense and filters month + account',
      () async {
        final accounts = <Account>[
          Account(
            uid: 'a1',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'd',
            name: 'Cash',
            bankName: 'Wallet',
            type: AccountType.cash,
            currency: 'USD',
            openingBalanceMinor: 10000,
            colorValue: 0xFF0F766E,
          ),
          Account(
            uid: 'a2',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'd',
            name: 'Bank',
            bankName: 'HDFC',
            type: AccountType.savings,
            currency: 'USD',
            openingBalanceMinor: 50000,
            colorValue: 0xFF2563EB,
          ),
        ];

        final txs = <TransactionEntry>[
          // Current month: +20000 income on a1, -5000 expense on a2, transfer 3000 a2->a1
          TransactionEntry(
            uid: 't1',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'd',
            accountUid: 'a1',
            categoryUid: 'c1',
            type: TransactionType.income,
            amountMinor: 20000,
            dateUtc: thisMonthDay,
          ),
          TransactionEntry(
            uid: 't2',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'd',
            accountUid: 'a2',
            categoryUid: 'c2',
            type: TransactionType.expense,
            amountMinor: 5000,
            dateUtc: thisMonthDay,
          ),
          TransactionEntry(
            uid: 't3',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'd',
            accountUid: 'a2',
            toAccountUid: 'a1',
            categoryUid: '',
            type: TransactionType.transfer,
            amountMinor: 3000,
            dateUtc: thisMonthDay,
          ),
          TransactionEntry(
            uid: 't3_in',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'd',
            accountUid: 'a1',
            categoryUid: '',
            type: TransactionType.transfer,
            amountMinor: 3000,
            dateUtc: thisMonthDay,
          ),
          // Previous month: -8000 expense on a1
          TransactionEntry(
            uid: 't4',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'd',
            accountUid: 'a1',
            categoryUid: 'c2',
            type: TransactionType.expense,
            amountMinor: 8000,
            dateUtc: prevMonthDay,
          ),
        ];

        final loans = <Loan>[
          Loan(
            uid: 'l1',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'd',
            name: 'Car Loan',
            direction: LoanDirection.borrowed,
            principalMinor: 100000,
            interestRateBps: 800,
            tenureMonths: 12,
            emiMinor: 9000,
            startDateUtc: now,
            linkedAccountUid: 'a2',
            status: LoanStatus.active,
          ),
        ];
        final payments = <LoanPayment>[
          LoanPayment(
            uid: 'p1',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'd',
            loanUid: 'l1',
            installmentNumber: 1,
            dueDateUtc: thisMonthDay,
            principalMinor: 8300,
            interestMinor: 700,
            totalMinor: 9000,
          ),
        ];
        final goals = <Goal>[
          Goal(
            uid: 'g1',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'd',
            name: 'Trip',
            iconName: 'flight',
            targetAmountMinor: 10000,
            defaultAccountUid: 'a1',
            colorValue: 0xFF0F766E,
          ),
        ];
        final contribs = <GoalContribution>[
          GoalContribution(
            uid: 'gc1',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'd',
            goalUid: 'g1',
            accountUid: 'a1',
            amountMinor: 4000,
            dateUtc: thisMonthDay,
          ),
        ];

        final cubit = buildCubit(
          accounts: accounts,
          transactions: txs,
          loans: loans,
          payments: payments,
          goals: goals,
          contributions: contribs,
        );

        await cubit.load();
        var state = cubit.state as DashboardSuccess;
        // Current balances: a1 = 10000+20000+3000-8000 = 25000, a2 = 50000-5000-3000 = 42000
        expect(state.totalBalanceMinor, 67000);
        expect(state.monthIncomeMinor, 20000);
        expect(state.monthExpenseMinor, 5000); // transfer 3000 excluded
        expect(state.goals.single.percent, 40);
        expect(state.upcomingEmis.single.payment.totalMinor, 9000);

        // Filter to account a1: totalBalance = 25000, EMI on a2 hidden, Goal on a1 kept
        await cubit.selectAccount('a1');
        state = cubit.state as DashboardSuccess;
        expect(state.totalBalanceMinor, 25000);
        expect(state.monthIncomeMinor, 20000);
        expect(state.monthExpenseMinor, 0);
        expect(state.upcomingEmis, isEmpty);
        expect(state.goals.length, 1);

        // Switch to previous month while filtered to a1: totalBalance stays 25000, prev month expense = 8000
        await cubit.changeMonth(-1);
        state = cubit.state as DashboardSuccess;
        expect(state.totalBalanceMinor, 25000);
        expect(state.monthIncomeMinor, 0);
        expect(state.monthExpenseMinor, 8000);
      },
    );
  });

  group('DashboardScreen empty states & light/dark themes', () {
    testWidgets('renders empty states cleanly in light and dark themes', (
      WidgetTester tester,
    ) async {
      await GetIt.instance.reset();
      GetIt.instance.registerSingleton<SharedPreferences>(prefs);

      final cubit = buildCubit(
        accounts: const <Account>[],
        transactions: const <TransactionEntry>[],
      );
      await cubit.load();

      for (final theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<CurrencyCubit>.value(value: currencyCubit),
              BlocProvider<ActiveProfileCubit>.value(value: activeProfileCubit),
              BlocProvider<DashboardCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              key: ValueKey<Brightness>(theme.brightness),
              theme: theme,
              home: const DashboardScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Total Balance'), findsOneWidget);
        expect(find.text('Finance Tools'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Recent Activity'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Recent Activity'), findsOneWidget);
        expect(find.text('Planning & Upcoming'), findsNothing);
      }

      await GetIt.instance.reset();
    });
  });
}
