import 'package:bloc_test/bloc_test.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/theme/app_theme.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_cubit.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_state.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/reports/domain/usecases/reports_calculator.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:expens_manage/features/transactions/presentation/screens/add_transaction_screen.dart';
import 'package:expens_manage/shared/widgets/category_filter_sheet.dart';
import 'package:expens_manage/shared/widgets/color_picker_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _MockTransactionsCubit extends MockCubit<TransactionsState>
    implements TransactionsCubit {}

class _MockCategoriesCubit extends MockCubit<CategoriesState>
    implements CategoriesCubit {}

void main() {
  test(
    'AppTheme dark and light expose readable foreground & checkbox colors',
    () {
      final light = AppTheme.light();
      final dark = AppTheme.dark();

      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);

      // Dark theme text and icons must be light on dark surfaces (never black).
      expect(dark.textTheme.bodyMedium?.color, dark.colorScheme.onSurface);
      expect(dark.textTheme.titleLarge?.color, dark.colorScheme.onSurface);
      expect(dark.iconTheme.color, dark.colorScheme.onSurface);
      expect(dark.colorScheme.onSurface.computeLuminance(), greaterThan(0.5));

      // Checkboxes use primary when selected and readable check mark.
      final selectedFill = dark.checkboxTheme.fillColor?.resolve(<WidgetState>{
        WidgetState.selected,
      });
      expect(selectedFill, dark.colorScheme.primary);
      expect(
        dark.checkboxTheme.checkColor?.resolve(<WidgetState>{}),
        dark.colorScheme.onPrimary,
      );
    },
  );

  test(
    'SettingsCubit persists light, dark, and system theme across restarts',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final talker = Talker();

      final first = SettingsCubit(preferences: prefs, talker: talker);
      expect(first.state.themeMode, ThemeMode.system);

      await first.setThemeMode(ThemeMode.dark);
      expect(first.state.themeMode, ThemeMode.dark);
      await first.close();

      final second = SettingsCubit(preferences: prefs, talker: talker);
      expect(second.state.themeMode, ThemeMode.dark);

      await second.setThemeMode(ThemeMode.light);
      await second.close();

      final third = SettingsCubit(preferences: prefs, talker: talker);
      expect(third.state.themeMode, ThemeMode.light);
      await third.close();
    },
  );

  testWidgets(
    'AddTransactionScreen renders Expense/Income/Transfer without tags in light & dark themes on 360px & 411px',
    (WidgetTester tester) async {
      final now = DateTime.utc(2026, 6, 1);
      final accounts = <Account>[
        Account(
          uid: 'acc-cash',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'd1',
          name: 'Cash',
          bankName: 'Cash',
          type: AccountType.cash,
          currency: 'INR',
          openingBalanceMinor: 50000,
          colorValue: 0xFF4A9B74,
        ),
        Account(
          uid: 'acc-bank',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'd1',
          name: 'Bank',
          bankName: 'HDFC',
          type: AccountType.savings,
          currency: 'INR',
          openingBalanceMinor: 250000,
          colorValue: 0xFF65819A,
        ),
      ];
      final categories = <Category>[
        Category(
          uid: 'cat-food',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'd1',
          name: 'Food',
          type: CategoryType.expense,
          iconName: 'restaurant',
          colorValue: 0xFFC77C69,
        ),
        Category(
          uid: 'cat-salary',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'd1',
          name: 'Salary',
          type: CategoryType.income,
          iconName: 'work',
          colorValue: 0xFF4A9B74,
        ),
      ];

      final txCubit = _MockTransactionsCubit();
      final catCubit = _MockCategoriesCubit();
      when(() => txCubit.state).thenReturn(const TransactionsInitial());
      when(() => catCubit.state).thenReturn(CategoriesSuccess(categories));

      for (final width in <double>[360, 411]) {
        for (final isDark in <bool>[false, true]) {
          tester.view.physicalSize = Size(width, 820);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);

          await tester.pumpWidget(
            MultiBlocProvider(
              providers: <BlocProvider<dynamic>>[
                BlocProvider<TransactionsCubit>.value(value: txCubit),
                BlocProvider<CategoriesCubit>.value(value: catCubit),
              ],
              child: MaterialApp(
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
                home: AddTransactionScreen(
                  accounts: accounts,
                  categories: categories,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Tags'), findsNothing);
          expect(find.text('New tag'), findsNothing);
          expect(find.byType(FilledButton), findsOneWidget);

          // Switch to Income -> shows Salary category.
          await tester.tap(find.text('Income').first);
          await tester.pumpAndSettle();
          expect(find.byType(FilledButton), findsOneWidget);

          // Switch to Transfer -> shows To Account and hides categories.
          await tester.tap(find.text('Transfer').first);
          await tester.pumpAndSettle();
          expect(find.text('To Account'), findsOneWidget);
          expect(find.byType(FilledButton), findsOneWidget);
        }
      }
    },
  );

  testWidgets(
    'ColorPickerWidget preserves custom category color when editing',
    (WidgetTester tester) async {
      const customColor = 0xFF123456;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: ColorPickerWidget(
              selectedColorValue: customColor,
              onColorSelected: (_) {},
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    },
  );

  testWidgets('CategoryFilterSheet toggles checkboxes and applies selection', (
    WidgetTester tester,
  ) async {
    final now = DateTime.utc(2026, 6, 1);
    final categories = <Category>[
      Category(
        uid: 'c1',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'Food',
        type: CategoryType.expense,
        iconName: 'restaurant',
        colorValue: 0xFFC77C69,
      ),
      Category(
        uid: 'c2',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'Salary',
        type: CategoryType.income,
        iconName: 'work',
        colorValue: 0xFF4A9B74,
      ),
    ];

    Set<String>? applied;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) {
              return FilledButton(
                onPressed: () async {
                  applied = await CategoryFilterSheet.show(
                    context,
                    categories: categories,
                    selectedCategoryUids: const <String>{'c1'},
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salary'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Apply (2)'));
    await tester.pumpAndSettle();

    expect(applied, <String>{'c1', 'c2'});
  });

  test(
    'ReportsCalculator filters by multiple categories and excludes transfers',
    () {
      final now = DateTime.utc(2026, 6, 10);
      final acc = Account(
        uid: 'a1',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'Cash',
        bankName: 'Cash',
        type: AccountType.cash,
        currency: 'INR',
        openingBalanceMinor: 100000,
        colorValue: 0xFF4A9B74,
      );
      final txs = <TransactionEntry>[
        TransactionEntry(
          uid: 't1',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'd1',
          accountUid: 'a1',
          categoryUid: 'c-food',
          type: TransactionType.expense,
          amountMinor: 5000,
          dateUtc: now,
        ),
        TransactionEntry(
          uid: 't2',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'd1',
          accountUid: 'a1',
          categoryUid: 'c-travel',
          type: TransactionType.expense,
          amountMinor: 3000,
          dateUtc: now,
        ),
        TransactionEntry(
          uid: 't3',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'd1',
          accountUid: 'a1',
          categoryUid: 'c-rent',
          type: TransactionType.expense,
          amountMinor: 20000,
          dateUtc: now,
        ),
        TransactionEntry(
          uid: 't4',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'd1',
          accountUid: 'a1',
          toAccountUid: 'a2',
          categoryUid: '',
          type: TransactionType.transfer,
          amountMinor: 10000,
          dateUtc: now,
        ),
      ];

      final snapshot = ReportsCalculator.build(
        transactions: txs,
        accountsWithBalances: <AccountWithBalance>[
          AccountWithBalance(account: acc, balanceMinor: 100000),
        ],
        categories: const <Category>[],
        loansWithSummary: const <LoanWithSummary>[],
        budgets: const <Budget>[],
        startDateUtc: DateTime.utc(2026, 6, 1),
        endDateUtc: DateTime.utc(2026, 6, 30),
        categoryUids: const <String>{'c-food', 'c-travel'},
        targetCurrency: 'INR',
      );

      expect(snapshot.totalExpenseMinor, 8000);
      expect(snapshot.totalIncomeMinor, 0);
      expect(snapshot.filteredTransactions.length, 2);
    },
  );
}
