import 'package:bloc_test/bloc_test.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/theme/app_theme.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_state.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/usecases/transaction_filter.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:expens_manage/features/transactions/presentation/screens/add_transaction_screen.dart';
import 'package:expens_manage/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/quick_add_transaction_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockTransactionsCubit extends MockCubit<TransactionsState>
    implements TransactionsCubit {}

class _MockCurrencyCubit extends MockCubit<CurrencyState>
    implements CurrencyCubit {}

void main() {
  late _MockTransactionsCubit txCubit;
  late _MockCurrencyCubit currencyCubit;
  final now = DateTime.utc(2026, 12, 3, 12);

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
      currency: 'INR',
      openingBalanceMinor: 50000,
      colorValue: 0xFF65B78F,
    ),
  ];

  final categories = <Category>[
    Category(
      uid: 'c1',
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: 'd',
      name: 'Food',
      type: CategoryType.expense,
      iconName: 'restaurant',
      colorValue: 0xFFC77C69,
    ),
  ];

  final txs = <TransactionEntry>[
    TransactionEntry(
      uid: 't1',
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: 'd',
      accountUid: 'a1',
      categoryUid: 'c1',
      type: TransactionType.expense,
      amountMinor: 25000,
      payee: 'Cafe Mocha',
      note: 'Lunch',
      dateUtc: now,
    ),
  ];

  setUp(() {
    txCubit = _MockTransactionsCubit();
    currencyCubit = _MockCurrencyCubit();
    when(
      () => currencyCubit.state,
    ).thenReturn(const CurrencyState(defaultCurrency: 'INR'));
    when(() => txCubit.state).thenReturn(
      TransactionsSuccess(
        groups: <TransactionDayGroup>[
          TransactionDayGroup(
            dayLocal: DateTime(2026, 12, 3),
            transactions: txs,
            netMinor: -25000,
          ),
        ],
        allTransactions: txs,
        accounts: accounts,
        categories: categories,
        filter: const TransactionFilter(),
        selectedUids: const <String>{},
      ),
    );
  });

  testWidgets(
    'TransactionsScreen renders grouped ledger and detail sheet in light/dark',
    (WidgetTester tester) async {
      for (final theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<CurrencyCubit>.value(value: currencyCubit),
              BlocProvider<TransactionsCubit>.value(value: txCubit),
            ],
            child: MaterialApp(theme: theme, home: const TransactionsScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Activity'), findsOneWidget);
        expect(find.text('Cafe Mocha'), findsOneWidget);
        expect(find.text('Account'), findsOneWidget);
        expect(find.text('Category'), findsOneWidget);

        await tester.tap(find.text('Cafe Mocha'));
        await tester.pumpAndSettle();
        expect(find.text('Edit'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);

        Navigator.of(tester.element(find.text('Edit'))).pop();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets('QuickAddTransactionSheet renders warm keypad and categories', (
    WidgetTester tester,
  ) async {
    for (final theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<CurrencyCubit>.value(value: currencyCubit),
            BlocProvider<TransactionsCubit>.value(value: txCubit),
          ],
          child: MaterialApp(
            theme: theme,
            home: Scaffold(
              body: QuickAddTransactionSheet(
                accounts: accounts,
                categories: categories,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Food'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Save & add another'), findsOneWidget);
    }
  });

  testWidgets(
    'AddTransactionScreen supports Hero tag, keypad, keyboard toggle, light/dark',
    (WidgetTester tester) async {
      for (final width in <double>[360, 411]) {
        for (final theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
          await tester.binding.setSurfaceSize(Size(width, 800));
          await tester.pumpWidget(
            MultiBlocProvider(
              providers: <BlocProvider<dynamic>>[
                BlocProvider<CurrencyCubit>.value(value: currencyCubit),
                BlocProvider<TransactionsCubit>.value(value: txCubit),
              ],
              child: MaterialApp(
                key: UniqueKey(),
                theme: theme,
                home: AddTransactionScreen(
                  accounts: accounts,
                  categories: categories,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(Hero), findsOneWidget);
          expect(find.text('Add Transaction'), findsOneWidget);
          expect(find.text('Food'), findsOneWidget);
          expect(find.text('7'), findsOneWidget);

          await tester.tap(find.text('7'));
          await tester.pumpAndSettle();
          expect(find.text('₹7'), findsOneWidget);

          final keyboardBtn = find.text('Use keyboard');
          if (keyboardBtn.evaluate().isNotEmpty) {
            await tester.ensureVisible(keyboardBtn);
            await tester.tap(keyboardBtn, warnIfMissed: false);
            await tester.pumpAndSettle();
          }
        }
      }
      await tester.binding.setSurfaceSize(null);
    },
  );
}
