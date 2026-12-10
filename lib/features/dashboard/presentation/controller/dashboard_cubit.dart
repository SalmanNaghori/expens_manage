import 'dart:async';

import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/data_refresh_notifier.dart';
import 'package:expens_manage/core/utils/currency_converter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_usecases.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/features/goals/domain/usecases/goal_usecases.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Loads dashboard summary: total balance, selected month's income/expense,
/// accounts, budgets, savings goals, upcoming EMIs, and recent transactions.
class DashboardCubit extends Cubit<DashboardState> {
  /// Creates a [DashboardCubit].
  DashboardCubit({
    required GetAccountsWithBalancesUseCase getAccountsWithBalances,
    required TransactionRepository transactionRepository,
    required CategoryRepository categoryRepository,
    required GetBudgetsWithProgressUseCase getBudgetsWithProgress,
    required GetLoansWithSummaryUseCase getLoansWithSummary,
    GetGoalsWithProgressUseCase? getGoalsWithProgress,
    DataRefreshNotifier? refreshNotifier,
    required CurrencyCubit currencyCubit,
    required SharedPreferences preferences,
    required Talker talker,
  }) : _getAccountsWithBalances = getAccountsWithBalances,
       _transactionRepository = transactionRepository,
       _categoryRepository = categoryRepository,
       _getBudgetsWithProgress = getBudgetsWithProgress,
       _getLoansWithSummary = getLoansWithSummary,
       _getGoalsWithProgress = getGoalsWithProgress,
       _currencyCubit = currencyCubit,
       _preferences = preferences,
       _talker = talker,
       super(const DashboardInitial()) {
    _refreshSub = refreshNotifier?.stream.listen((_) {
      if (!isClosed) {
        load();
      }
    });
  }

  static const String _hideBalancesKey = 'expens_manage_hide_balances';

  final GetAccountsWithBalancesUseCase _getAccountsWithBalances;
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;
  final GetBudgetsWithProgressUseCase _getBudgetsWithProgress;
  final GetLoansWithSummaryUseCase _getLoansWithSummary;
  final GetGoalsWithProgressUseCase? _getGoalsWithProgress;
  final CurrencyCubit _currencyCubit;
  final SharedPreferences _preferences;
  final Talker _talker;
  StreamSubscription<void>? _refreshSub;

  @override
  Future<void> close() async {
    await _refreshSub?.cancel();
    return super.close();
  }

  DateTime _selectedMonthUtc = _currentMonthUtc();
  String? _selectedAccountUid;
  int _loadSeq = 0;

  static DateTime _currentMonthUtc() {
    final now = AppDateUtils.nowUtc();
    return DateTime.utc(now.year, now.month, 15);
  }

  /// Shifts the active month by [deltaMonths] and reloads.
  Future<void> changeMonth(int deltaMonths) async {
    _selectedMonthUtc = DateTime.utc(
      _selectedMonthUtc.year,
      _selectedMonthUtc.month + deltaMonths,
      15,
    );
    await load();
  }

  /// Sets the selected month/year date and reloads the dashboard.
  Future<void> setMonth(DateTime date) async {
    _selectedMonthUtc = DateTime.utc(date.year, date.month, 15);
    await load();
  }

  /// Filters the dashboard by [accountUid] (`null` = all accounts) and reloads.
  Future<void> selectAccount(String? accountUid) async {
    _selectedAccountUid = accountUid;
    await load();
  }

  /// Loads all dashboard sections converted to the active default currency.
  Future<void> load() async {
    final seq = ++_loadSeq;
    emit(const DashboardLoading());
    try {
      final accounts = await _getAccountsWithBalances();
      final transactions = await _transactionRepository.getAll();
      final categories = await _categoryRepository.getAll();
      final budgets = await _getBudgetsWithProgress(
        referenceDateUtc: _selectedMonthUtc,
      );
      final loans = await _getLoansWithSummary();
      final allGoals = _getGoalsWithProgress == null
          ? const <GoalWithProgress>[]
          : await _getGoalsWithProgress();
      if (isClosed || seq != _loadSeq) {
        return;
      }

      if (_selectedAccountUid != null &&
          !accounts.any((a) => a.account.uid == _selectedAccountUid)) {
        _selectedAccountUid = null;
      }

      final goals = _selectedAccountUid == null
          ? allGoals
          : allGoals
                .where(
                  (GoalWithProgress g) =>
                      g.goal.defaultAccountUid == null ||
                      g.goal.defaultAccountUid == _selectedAccountUid,
                )
                .toList();

      final currencyState = _currencyCubit.state;
      final targetCurrency = currencyState.defaultCurrency;
      final rates = currencyState.exchangeRates;
      final missingRates = <String>{};

      final accountCurrencyByUid = <String, String>{
        for (final a in accounts) a.account.uid: a.account.currency,
      };

      var totalBalance = 0;
      for (final a in accounts) {
        if (_selectedAccountUid != null &&
            a.account.uid != _selectedAccountUid) {
          continue;
        }
        final conv = CurrencyConverter.convert(
          amountMinor: a.balanceMinor,
          fromCurrency: a.account.currency,
          toCurrency: targetCurrency,
          rates: rates,
        );
        if (!conv.isConverted) {
          missingRates.add(a.account.currency);
        }
        totalBalance += conv.minorUnits;
      }

      final monthStart = DateTime.utc(
        _selectedMonthUtc.year,
        _selectedMonthUtc.month,
        1,
      );
      final monthEnd = AppDateUtils.endOfDayUtc(
        DateTime.utc(_selectedMonthUtc.year, _selectedMonthUtc.month + 1, 0),
      );

      var monthIncome = 0;
      var monthExpense = 0;
      final filteredTx = <TransactionEntry>[];
      for (final tx in transactions) {
        if (tx.isDeleted) {
          continue;
        }
        if (_selectedAccountUid != null &&
            tx.accountUid != _selectedAccountUid &&
            tx.toAccountUid != _selectedAccountUid) {
          continue;
        }
        filteredTx.add(tx);
        if (tx.type == TransactionType.transfer) {
          continue;
        }
        if (!tx.dateUtc.isBefore(monthStart) && !tx.dateUtc.isAfter(monthEnd)) {
          final fromCurrency =
              accountCurrencyByUid[tx.accountUid] ?? targetCurrency;
          final conv = CurrencyConverter.convert(
            amountMinor: tx.amountMinor,
            fromCurrency: fromCurrency,
            toCurrency: targetCurrency,
            rates: rates,
          );
          if (!conv.isConverted) {
            missingRates.add(fromCurrency);
          }
          if (tx.type == TransactionType.income) {
            monthIncome += conv.minorUnits;
          } else if (tx.type == TransactionType.expense) {
            monthExpense += conv.minorUnits;
          }
        }
      }

      final upcoming = <UpcomingEmi>[];
      var activeLoansCount = 0;
      var totalLoansRemainingMinor = 0;
      for (final item in loans) {
        if (_selectedAccountUid != null &&
            item.loan.linkedAccountUid != _selectedAccountUid) {
          continue;
        }
        if (item.outstandingPrincipalMinor > 0) {
          activeLoansCount++;
          totalLoansRemainingMinor += item.outstandingPrincipalMinor;
        }
        for (final LoanPayment p in item.payments) {
          if (!p.isPaid) {
            upcoming.add(UpcomingEmi(loan: item.loan, payment: p));
            break;
          }
        }
      }
      upcoming.sort(
        (UpcomingEmi a, UpcomingEmi b) =>
            a.payment.dueDateUtc.compareTo(b.payment.dueDateUtc),
      );

      filteredTx.sort(
        (TransactionEntry a, TransactionEntry b) =>
            b.dateUtc.compareTo(a.dateUtc),
      );

      final hideBalances = _preferences.getBool(_hideBalancesKey) ?? false;

      _talker.info(
        'Dashboard loaded accounts=${accounts.length} '
        'budgets=${budgets.length} goals=${goals.length} '
        'upcomingEmis=${upcoming.length}',
      );
      emit(
        DashboardSuccess(
          displayCurrency: targetCurrency,
          totalBalanceMinor: totalBalance,
          monthIncomeMinor: monthIncome,
          monthExpenseMinor: monthExpense,
          accounts: accounts,
          categories: categories,
          budgets: budgets,
          upcomingEmis: upcoming.take(5).toList(),
          recentTransactions: filteredTx
              .where((TransactionEntry t) => !t.isHidden)
              .take(5)
              .toList(),
          hideBalances: hideBalances,
          goals: goals,
          activeLoansCount: activeLoansCount,
          totalLoansRemainingMinor: totalLoansRemainingMinor,
          selectedMonthUtc: _selectedMonthUtc,
          selectedAccountUid: _selectedAccountUid,
          missingRateCurrencies: Set<String>.unmodifiable(missingRates),
        ),
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'DashboardCubit.load');
      if (!isClosed) {
        emit(DashboardError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'DashboardCubit.load');
      if (!isClosed) {
        emit(const DashboardError('Unable to load dashboard.'));
      }
    }
  }

  /// Toggles balance visibility and persists the preference.
  Future<void> toggleHideBalances() async {
    final current = state;
    if (current is! DashboardSuccess) {
      return;
    }
    final next = !current.hideBalances;
    await _preferences.setBool(_hideBalancesKey, next);
    if (!isClosed) {
      emit(current.copyWith(hideBalances: next));
    }
  }
}
