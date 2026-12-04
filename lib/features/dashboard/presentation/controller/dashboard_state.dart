import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/goals/domain/usecases/goal_usecases.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';

/// Upcoming unpaid EMI paired with its parent loan name.
class UpcomingEmi extends Equatable {
  /// Creates an [UpcomingEmi].
  const UpcomingEmi({required this.loan, required this.payment});

  final Loan loan;
  final LoanPayment payment;

  @override
  List<Object?> get props => <Object?>[loan, payment];
}

/// Base state for [DashboardCubit].
sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state before dashboard loads.
final class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

/// Loading dashboard metrics.
final class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

/// Dashboard loaded successfully.
final class DashboardSuccess extends DashboardState {
  const DashboardSuccess({
    required this.displayCurrency,
    required this.totalBalanceMinor,
    required this.monthIncomeMinor,
    required this.monthExpenseMinor,
    required this.accounts,
    required this.categories,
    required this.budgets,
    required this.upcomingEmis,
    required this.recentTransactions,
    required this.hideBalances,
    this.goals = const <GoalWithProgress>[],
    this.tags = const <Tag>[],
    this.activeLoansCount = 0,
    this.totalLoansRemainingMinor = 0,
    this.selectedMonthUtc,
    this.selectedAccountUid,
    this.missingRateCurrencies = const <String>{},
  });

  final String displayCurrency;
  final int totalBalanceMinor;
  final int monthIncomeMinor;
  final int monthExpenseMinor;
  final List<AccountWithBalance> accounts;
  final List<Category> categories;
  final List<BudgetProgress> budgets;
  final List<UpcomingEmi> upcomingEmis;
  final List<TransactionEntry> recentTransactions;
  final bool hideBalances;
  final List<GoalWithProgress> goals;
  final List<Tag> tags;
  final int activeLoansCount;
  final int totalLoansRemainingMinor;
  final DateTime? selectedMonthUtc;
  final String? selectedAccountUid;
  final Set<String> missingRateCurrencies;

  DashboardSuccess copyWith({bool? hideBalances}) {
    return DashboardSuccess(
      displayCurrency: displayCurrency,
      totalBalanceMinor: totalBalanceMinor,
      monthIncomeMinor: monthIncomeMinor,
      monthExpenseMinor: monthExpenseMinor,
      accounts: accounts,
      categories: categories,
      budgets: budgets,
      upcomingEmis: upcomingEmis,
      recentTransactions: recentTransactions,
      hideBalances: hideBalances ?? this.hideBalances,
      goals: goals,
      tags: tags,
      activeLoansCount: activeLoansCount,
      totalLoansRemainingMinor: totalLoansRemainingMinor,
      selectedMonthUtc: selectedMonthUtc,
      selectedAccountUid: selectedAccountUid,
      missingRateCurrencies: missingRateCurrencies,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    displayCurrency,
    totalBalanceMinor,
    monthIncomeMinor,
    monthExpenseMinor,
    accounts,
    categories,
    budgets,
    upcomingEmis,
    recentTransactions,
    hideBalances,
    goals,
    tags,
    activeLoansCount,
    totalLoansRemainingMinor,
    selectedMonthUtc,
    selectedAccountUid,
    missingRateCurrencies,
  ];
}

/// Dashboard loading failed.
final class DashboardError extends DashboardState {
  const DashboardError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
