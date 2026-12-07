import 'package:equatable/equatable.dart';
import 'package:expens_manage/core/utils/currency_converter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:intl/intl.dart';

/// Monthly income/expense bucket for trend charts.
class MonthlyTrendPoint extends Equatable {
  /// Creates a [MonthlyTrendPoint].
  const MonthlyTrendPoint({
    required this.monthUtc,
    required this.label,
    required this.incomeMinor,
    required this.expenseMinor,
  });

  /// First day of month in UTC.
  final DateTime monthUtc;

  /// Short label (e.g. `'Mar'`).
  final String label;

  /// Total income in minor units.
  final int incomeMinor;

  /// Total expense in minor units.
  final int expenseMinor;

  /// Net cash flow (`income - expense`).
  int get netMinor => incomeMinor - expenseMinor;

  @override
  List<Object?> get props => <Object?>[
    monthUtc,
    label,
    incomeMinor,
    expenseMinor,
  ];
}

/// Expense total for a single category.
class CategorySpendSlice extends Equatable {
  /// Creates a [CategorySpendSlice].
  const CategorySpendSlice({
    required this.categoryUid,
    required this.categoryName,
    required this.colorValue,
    required this.amountMinor,
    required this.percent,
  });

  final String categoryUid;
  final String categoryName;
  final int colorValue;
  final int amountMinor;
  final double percent;

  @override
  List<Object?> get props => <Object?>[
    categoryUid,
    categoryName,
    colorValue,
    amountMinor,
    percent,
  ];
}

/// Aggregated payee spending entry.
class PayeeTotal extends Equatable {
  /// Creates a [PayeeTotal].
  const PayeeTotal({required this.payee, required this.amountMinor});

  final String payee;
  final int amountMinor;

  @override
  List<Object?> get props => <Object?>[payee, amountMinor];
}

/// Complete report snapshot for a date range and optional account filter.
class ReportSnapshot extends Equatable {
  /// Creates a [ReportSnapshot].
  const ReportSnapshot({
    required this.displayCurrency,
    required this.filteredTransactions,
    required this.monthlyTrend,
    required this.categoryBreakdown,
    required this.accountsWithBalances,
    required this.loansWithSummary,
    required this.budgetProgress,
    required this.topPayees,
    required this.totalIncomeMinor,
    required this.totalExpenseMinor,
    required this.totalAssetsMinor,
    required this.totalBorrowedMinor,
    required this.totalLentMinor,
    this.missingRateCurrencies = const <String>{},
  });

  final String displayCurrency;
  final List<TransactionEntry> filteredTransactions;
  final List<MonthlyTrendPoint> monthlyTrend;
  final List<CategorySpendSlice> categoryBreakdown;
  final List<AccountWithBalance> accountsWithBalances;
  final List<LoanWithSummary> loansWithSummary;
  final List<BudgetProgress> budgetProgress;
  final List<PayeeTotal> topPayees;
  final int totalIncomeMinor;
  final int totalExpenseMinor;
  final int totalAssetsMinor;
  final int totalBorrowedMinor;
  final int totalLentMinor;
  final Set<String> missingRateCurrencies;

  /// Cash flow (`totalIncomeMinor - totalExpenseMinor`).
  int get netCashFlowMinor => totalIncomeMinor - totalExpenseMinor;

  /// Net worth (`totalAssetsMinor + totalLentMinor - totalBorrowedMinor`).
  int get netWorthMinor =>
      totalAssetsMinor + totalLentMinor - totalBorrowedMinor;

  @override
  List<Object?> get props => <Object?>[
    displayCurrency,
    filteredTransactions,
    monthlyTrend,
    categoryBreakdown,
    accountsWithBalances,
    loansWithSummary,
    budgetProgress,
    topPayees,
    totalIncomeMinor,
    totalExpenseMinor,
    totalAssetsMinor,
    totalBorrowedMinor,
    totalLentMinor,
    missingRateCurrencies,
  ];
}

/// Pure financial report aggregation helper.
///
/// Transfers (`TransactionType.transfer`) are always excluded from income and
/// expense totals. Multi-currency amounts are converted to [targetCurrency]
/// using [exchangeRates].
abstract final class ReportsCalculator {
  /// Computes a [ReportSnapshot] from raw domain entities.
  static ReportSnapshot build({
    required List<TransactionEntry> transactions,
    required List<AccountWithBalance> accountsWithBalances,
    required List<Category> categories,
    required List<LoanWithSummary> loansWithSummary,
    required List<Budget> budgets,
    required DateTime startDateUtc,
    required DateTime endDateUtc,
    String? accountUid,
    Set<String> categoryUids = const <String>{},
    String targetCurrency = 'USD',
    Map<String, ExchangeRateEntry> exchangeRates =
        const <String, ExchangeRateEntry>{},
  }) {
    final start = AppDateUtils.startOfDayUtc(startDateUtc);
    final end = AppDateUtils.endOfDayUtc(endDateUtc);
    final missingRates = <String>{};

    final accountCurrencyByUid = <String, String>{
      for (final a in accountsWithBalances) a.account.uid: a.account.currency,
    };

    final filtered = transactions.where((TransactionEntry tx) {
      if (tx.isDeleted) {
        return false;
      }
      if (accountUid != null && tx.accountUid != accountUid) {
        return false;
      }
      if (categoryUids.isNotEmpty && !categoryUids.contains(tx.categoryUid)) {
        return false;
      }
      return !tx.dateUtc.isBefore(start) && !tx.dateUtc.isAfter(end);
    }).toList();

    var totalIncome = 0;
    var totalExpense = 0;
    final monthlyIncome = <DateTime, int>{};
    final monthlyExpense = <DateTime, int>{};
    final categoryTotals = <String, int>{};
    final payeeTotals = <String, int>{};

    for (final tx in filtered) {
      if (tx.type == TransactionType.transfer) {
        continue;
      }
      final fromCurrency =
          accountCurrencyByUid[tx.accountUid] ?? targetCurrency;
      final conv = CurrencyConverter.convert(
        amountMinor: tx.amountMinor,
        fromCurrency: fromCurrency,
        toCurrency: targetCurrency,
        rates: exchangeRates,
      );
      if (!conv.isConverted) {
        missingRates.add(fromCurrency);
      }

      final monthKey = DateTime.utc(tx.dateUtc.year, tx.dateUtc.month, 1);
      if (tx.type == TransactionType.income) {
        totalIncome += conv.minorUnits;
        monthlyIncome[monthKey] =
            (monthlyIncome[monthKey] ?? 0) + conv.minorUnits;
      } else if (tx.type == TransactionType.expense) {
        totalExpense += conv.minorUnits;
        monthlyExpense[monthKey] =
            (monthlyExpense[monthKey] ?? 0) + conv.minorUnits;
        categoryTotals[tx.categoryUid] =
            (categoryTotals[tx.categoryUid] ?? 0) + conv.minorUnits;
        final payeeName = tx.payee.trim().isEmpty
            ? 'Unspecified'
            : tx.payee.trim();
        payeeTotals[payeeName] =
            (payeeTotals[payeeName] ?? 0) + conv.minorUnits;
      }
    }

    final monthKeys = <DateTime>{
      ...monthlyIncome.keys,
      ...monthlyExpense.keys,
    }.toList()..sort();

    final trend = monthKeys.map((DateTime month) {
      return MonthlyTrendPoint(
        monthUtc: month,
        label: DateFormat.MMM().format(month),
        incomeMinor: monthlyIncome[month] ?? 0,
        expenseMinor: monthlyExpense[month] ?? 0,
      );
    }).toList();

    final catsByUid = <String, Category>{for (final c in categories) c.uid: c};
    final slices =
        categoryTotals.entries.map((MapEntry<String, int> e) {
          final cat = catsByUid[e.key];
          final pct = totalExpense <= 0
              ? 0.0
              : (e.value / totalExpense) * 100.0;
          return CategorySpendSlice(
            categoryUid: e.key,
            categoryName: cat?.name ?? 'Other',
            colorValue: cat?.colorValue ?? 0xFF90A4AE,
            amountMinor: e.value,
            percent: pct,
          );
        }).toList()..sort(
          (CategorySpendSlice a, CategorySpendSlice b) =>
              b.amountMinor.compareTo(a.amountMinor),
        );

    final topPayees =
        payeeTotals.entries
            .map(
              (MapEntry<String, int> e) =>
                  PayeeTotal(payee: e.key, amountMinor: e.value),
            )
            .toList()
          ..sort(
            (PayeeTotal a, PayeeTotal b) =>
                b.amountMinor.compareTo(a.amountMinor),
          );

    final scopedAccounts = accountUid == null
        ? accountsWithBalances
        : accountsWithBalances
              .where((AccountWithBalance a) => a.account.uid == accountUid)
              .toList();

    var totalAssets = 0;
    for (final a in scopedAccounts) {
      final conv = CurrencyConverter.convert(
        amountMinor: a.balanceMinor,
        fromCurrency: a.account.currency,
        toCurrency: targetCurrency,
        rates: exchangeRates,
      );
      if (!conv.isConverted) {
        missingRates.add(a.account.currency);
      }
      totalAssets += conv.minorUnits;
    }

    var totalBorrowed = 0;
    var totalLent = 0;
    for (final loanSummary in loansWithSummary) {
      if (loanSummary.loan.direction == LoanDirection.borrowed) {
        totalBorrowed += loanSummary.outstandingPrincipalMinor;
      } else {
        totalLent += loanSummary.outstandingPrincipalMinor;
      }
    }

    final budgetProgress = budgets
        .map(
          (Budget b) => BudgetCalculator.evaluate(
            budget: b,
            transactions: transactions,
            referenceDateUtc: end,
          ),
        )
        .toList();

    return ReportSnapshot(
      displayCurrency: targetCurrency,
      filteredTransactions: filtered,
      monthlyTrend: trend,
      categoryBreakdown: slices,
      accountsWithBalances: scopedAccounts,
      loansWithSummary: loansWithSummary,
      budgetProgress: budgetProgress,
      topPayees: topPayees.take(10).toList(),
      totalIncomeMinor: totalIncome,
      totalExpenseMinor: totalExpense,
      totalAssetsMinor: totalAssets,
      totalBorrowedMinor: totalBorrowed,
      totalLentMinor: totalLent,
      missingRateCurrencies: Set<String>.unmodifiable(missingRates),
    );
  }
}
