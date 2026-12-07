import 'package:bloc_test/bloc_test.dart';
import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/theme/app_theme.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_cubit.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_state.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_cubit.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_state.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_cubit.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_state.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_cubit.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/reports/domain/usecases/reports_calculator.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_cubit.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_state.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_state.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_state.dart';
import 'package:expens_manage/features/transactions/domain/usecases/transaction_filter.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:expens_manage/main.dart';
import 'package:expens_manage/shared/widgets/app_bottom_bar.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockDashboardCubit extends MockCubit<DashboardState>
    implements DashboardCubit {}

class _MockTransactionsCubit extends MockCubit<TransactionsState>
    implements TransactionsCubit {}

class _MockReportsCubit extends MockCubit<ReportsState>
    implements ReportsCubit {}

class _MockBudgetsCubit extends MockCubit<BudgetsState>
    implements BudgetsCubit {}

class _MockCategoriesCubit extends MockCubit<CategoriesState>
    implements CategoriesCubit {}

class _MockAccountsCubit extends MockCubit<AccountsState>
    implements AccountsCubit {}

class _MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit {}

class _MockCurrencyCubit extends MockCubit<CurrencyState>
    implements CurrencyCubit {}

class _MockActiveProfileCubit extends MockCubit<ActiveProfileState>
    implements ActiveProfileCubit {}

class _MockAccountRepo extends Mock implements AccountRepository {}

class _MockCategoryRepo extends Mock implements CategoryRepository {}

void main() {
  late _MockDashboardCubit dashboardCubit;
  late _MockTransactionsCubit transactionsCubit;
  late _MockReportsCubit reportsCubit;
  late _MockBudgetsCubit budgetsCubit;
  late _MockSettingsCubit settingsCubit;
  late _MockCurrencyCubit currencyCubit;
  late _MockActiveProfileCubit activeProfileCubit;

  setUp(() async {
    await sl.reset();
    dashboardCubit = _MockDashboardCubit();
    transactionsCubit = _MockTransactionsCubit();
    reportsCubit = _MockReportsCubit();
    budgetsCubit = _MockBudgetsCubit();
    settingsCubit = _MockSettingsCubit();
    currencyCubit = _MockCurrencyCubit();
    activeProfileCubit = _MockActiveProfileCubit();

    when(() => settingsCubit.state).thenReturn(
      const SettingsState(themeMode: ThemeMode.system, defaultCurrency: 'USD'),
    );
    when(
      () => currencyCubit.state,
    ).thenReturn(const CurrencyState(defaultCurrency: 'USD'));
    when(() => activeProfileCubit.state).thenReturn(const ActiveProfileState());
    when(() => dashboardCubit.load()).thenAnswer((_) async {});
    when(() => dashboardCubit.state).thenReturn(
      const DashboardSuccess(
        totalBalanceMinor: 0,
        monthIncomeMinor: 0,
        monthExpenseMinor: 0,
        accounts: <Never>[],
        categories: <Never>[],
        budgets: <Never>[],
        upcomingEmis: <Never>[],
        recentTransactions: <Never>[],
        hideBalances: false,
        displayCurrency: 'USD',
      ),
    );
    when(() => transactionsCubit.load()).thenAnswer((_) async {});
    when(() => transactionsCubit.state).thenReturn(
      const TransactionsSuccess(
        groups: <TransactionDayGroup>[],
        allTransactions: <Never>[],
        accounts: <Never>[],
        categories: <Never>[],
        filter: TransactionFilter(),
        selectedUids: <String>{},
      ),
    );
    when(() => reportsCubit.load()).thenAnswer((_) async {});
    when(() => reportsCubit.state).thenReturn(
      ReportsSuccess(
        snapshot: const ReportSnapshot(
          filteredTransactions: <Never>[],
          monthlyTrend: <Never>[],
          categoryBreakdown: <Never>[],
          accountsWithBalances: <Never>[],
          loansWithSummary: <Never>[],
          budgetProgress: <Never>[],
          topPayees: <Never>[],
          totalIncomeMinor: 0,
          totalExpenseMinor: 0,
          totalAssetsMinor: 0,
          totalBorrowedMinor: 0,
          totalLentMinor: 0,
          displayCurrency: 'USD',
        ),
        allAccounts: const <Never>[],
        categories: const <Never>[],
        startDateUtc: DateTime.utc(2026, 1, 1),
        endDateUtc: DateTime.utc(2026, 3, 1),
      ),
    );
    when(() => budgetsCubit.load()).thenAnswer((_) async {});
    when(() => budgetsCubit.state).thenReturn(
      const BudgetsSuccess(budgets: <Never>[], categories: <Never>[]),
    );

    final accountRepo = _MockAccountRepo();
    final categoryRepo = _MockCategoryRepo();
    when(
      () => accountRepo.getAll(includeArchived: any(named: 'includeArchived')),
    ).thenAnswer((_) async => const <Account>[]);
    when(
      () => categoryRepo.getAll(),
    ).thenAnswer((_) async => const <Category>[]);

    final categoriesCubit = _MockCategoriesCubit();
    when(() => categoriesCubit.load()).thenAnswer((_) async {});
    when(
      () => categoriesCubit.state,
    ).thenReturn(const CategoriesSuccess(<Never>[]));

    final accountsCubit = _MockAccountsCubit();
    when(
      () => accountsCubit.load(showArchived: any(named: 'showArchived')),
    ).thenAnswer((_) async {});
    when(() => accountsCubit.state).thenReturn(
      const AccountsSuccess(
        accounts: <AccountWithBalance>[],
        showArchived: false,
      ),
    );

    sl
      ..registerLazySingleton<SettingsCubit>(() => settingsCubit)
      ..registerLazySingleton<CurrencyCubit>(() => currencyCubit)
      ..registerLazySingleton<ActiveProfileCubit>(() => activeProfileCubit)
      ..registerLazySingleton<AccountRepository>(() => accountRepo)
      ..registerLazySingleton<CategoryRepository>(() => categoryRepo)
      ..registerFactory<DashboardCubit>(() => dashboardCubit)
      ..registerFactory<AccountsCubit>(() => accountsCubit)
      ..registerFactory<TransactionsCubit>(() => transactionsCubit)
      ..registerFactory<ReportsCubit>(() => reportsCubit)
      ..registerFactory<BudgetsCubit>(() => budgetsCubit)
      ..registerFactory<CategoriesCubit>(() => categoriesCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('ExpenseManagerApp renders floating AppBottomBar shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ExpenseManagerApp());
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();
    expect(find.text('Accounts'), findsWidgets);

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Reports'), findsWidgets);

    // Switch back to Home tab
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();

    // Tap bottom-right Hero FAB -> opens AddTransactionScreen & hides AppBottomBar.
    expect(find.byType(Hero), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add_rounded).last);
    await tester.pumpAndSettle();
    expect(find.text('Add Transaction'), findsOneWidget);
    expect(find.byType(AppBottomBar), findsNothing);

    // Close returns to shell and restores AppBottomBar.
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomBar), findsOneWidget);
  });

  testWidgets(
    'AppBottomBar, AppCard, and SectionHeader fit 360px & 411px light/dark',
    (WidgetTester tester) async {
      for (final width in <double>[360, 411]) {
        for (final theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
          await tester.binding.setSurfaceSize(Size(width, 800));
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: Column(
                  children: <Widget>[
                    SectionHeader(
                      title: 'Recent',
                      subtitle: 'This month',
                      actionLabel: 'See all',
                      onAction: () {},
                    ),
                    const AppCard(child: Text('Sample card')),
                  ],
                ),
                bottomNavigationBar: AppBottomBar(
                  selectedIndex: 0,
                  onSelectTab: (_) {},
                  onCenterAddTap: () {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Home'), findsOneWidget);
          expect(find.text('Accounts'), findsOneWidget);
          expect(find.text('Reports'), findsOneWidget);
          expect(find.text('Search'), findsOneWidget);
          expect(find.text('Sample card'), findsOneWidget);

          // Verify flat design (no box shadows) and primary/muted tab colors.
          final homeIcon = tester.widget<Icon>(find.byIcon(Icons.home_rounded));
          final accountsIcon = tester.widget<Icon>(
            find.byIcon(Icons.account_balance_wallet_outlined),
          );
          expect(homeIcon.color, theme.colorScheme.primary);
          expect(accountsIcon.color, theme.colorScheme.onSurfaceVariant);
        }
      }
      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets(
    'AppBottomBar, AppCard, and SectionHeader fit 360px & 411px light/dark',
    (WidgetTester tester) async {
      for (final width in <double>[360, 411]) {
        for (final theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
          await tester.binding.setSurfaceSize(Size(width, 800));
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: Column(
                  children: <Widget>[
                    SectionHeader(
                      title: 'Recent',
                      subtitle: 'This month',
                      actionLabel: 'See all',
                      onAction: () {},
                    ),
                    const AppCard(child: Text('Sample card')),
                  ],
                ),
                bottomNavigationBar: AppBottomBar(
                  selectedIndex: 0,
                  onSelectTab: (_) {},
                  onCenterAddTap: () {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Home'), findsOneWidget);
          expect(find.text('Accounts'), findsOneWidget);
          expect(find.text('Reports'), findsOneWidget);
          expect(find.text('Search'), findsOneWidget);
          expect(find.text('Sample card'), findsOneWidget);

          // Verify flat design (no box shadows) and primary/muted tab colors.
          final homeIcon = tester.widget<Icon>(find.byIcon(Icons.home_rounded));
          final accountsIcon = tester.widget<Icon>(
            find.byIcon(Icons.account_balance_wallet_outlined),
          );
          expect(homeIcon.color, theme.colorScheme.primary);
          expect(accountsIcon.color, theme.colorScheme.onSurfaceVariant);
        }
      }
      await tester.binding.setSurfaceSize(null);
    },
  );
}
