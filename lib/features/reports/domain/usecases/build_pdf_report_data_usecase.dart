import 'package:expens_manage/core/utils/currency_converter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/reports/domain/entities/pdf_report_config.dart';
import 'package:expens_manage/features/reports/domain/usecases/reports_calculator.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:expens_manage/features/tags/domain/repositories/tag_repository.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';

/// Builds a verified [PdfReportData] dataset from live repositories without
/// performing any financial math inside PDF widgets.
class BuildPdfReportDataUseCase {
  /// Creates a [BuildPdfReportDataUseCase].
  const BuildPdfReportDataUseCase({
    required TransactionRepository transactionRepository,
    required GetAccountsWithBalancesUseCase getAccountsWithBalances,
    required CategoryRepository categoryRepository,
    required TagRepository tagRepository,
    required BudgetRepository budgetRepository,
    required GetLoansWithSummaryUseCase getLoansWithSummary,
    required CurrencyCubit currencyCubit,
  }) : _transactionRepository = transactionRepository,
       _getAccountsWithBalances = getAccountsWithBalances,
       _categoryRepository = categoryRepository,
       _tagRepository = tagRepository,
       _budgetRepository = budgetRepository,
       _getLoansWithSummary = getLoansWithSummary,
       _currencyCubit = currencyCubit;

  final TransactionRepository _transactionRepository;
  final GetAccountsWithBalancesUseCase _getAccountsWithBalances;
  final CategoryRepository _categoryRepository;
  final TagRepository _tagRepository;
  final BudgetRepository _budgetRepository;
  final GetLoansWithSummaryUseCase _getLoansWithSummary;
  final CurrencyCubit _currencyCubit;

  /// Computes [PdfReportData] for [config].
  Future<PdfReportData> call(PdfReportConfig config) async {
    final allTransactions = (await _transactionRepository.getAll())
        .where((TransactionEntry t) => !t.isDeleted)
        .toList();
    final accountsWithBalances = await _getAccountsWithBalances();
    final categories = await _categoryRepository.getAll();
    final tags = await _tagRepository.getAll();
    final budgets = await _budgetRepository.getAll();
    final loans = await _getLoansWithSummary();

    final currencyState = _currencyCubit.state;
    final targetCurrency = currencyState.defaultCurrency;
    final rates = currencyState.exchangeRates;

    final accountsByUid = <String, Account>{
      for (final a in accountsWithBalances) a.account.uid: a.account,
    };
    final categoriesByUid = <String, Category>{
      for (final c in categories) c.uid: c,
    };
    final tagsByUid = <String, Tag>{for (final t in tags) t.uid: t};

    final startUtc = AppDateUtils.startOfDayUtc(config.startDateUtc);
    final endUtc = AppDateUtils.endOfDayUtc(config.endDateUtc);

    final scopedAccounts = config.accountUid == null
        ? accountsWithBalances
        : accountsWithBalances
              .where(
                (AccountWithBalance a) => a.account.uid == config.accountUid,
              )
              .toList();

    int convertToDisplay(int minor, String fromCurrency) {
      return CurrencyConverter.convert(
        amountMinor: minor,
        fromCurrency: fromCurrency,
        toCurrency: targetCurrency,
        rates: rates,
      ).minorUnits;
    }

    // Filter transactions for the report period & optional filters.
    final filtered = allTransactions.where((TransactionEntry tx) {
      if (tx.dateUtc.isBefore(startUtc) || tx.dateUtc.isAfter(endUtc)) {
        return false;
      }
      if (config.accountUid != null &&
          tx.accountUid != config.accountUid &&
          tx.toAccountUid != config.accountUid) {
        return false;
      }
      final effectiveType = switch (config.reportType) {
        PdfReportType.income => TransactionType.income,
        PdfReportType.expense => TransactionType.expense,
        _ => config.transactionType,
      };
      if (effectiveType != null && tx.type != effectiveType) {
        return false;
      }
      if (config.categoryUids.isNotEmpty &&
          !config.categoryUids.contains(tx.categoryUid)) {
        return false;
      }
      if (config.tagUids.isNotEmpty &&
          !tx.tagUids.any(config.tagUids.contains)) {
        return false;
      }
      return true;
    }).toList()..sort((a, b) => b.dateUtc.compareTo(a.dateUtc));

    var totalIncome = 0;
    var totalExpense = 0;
    var transfersIn = 0;
    var transfersOut = 0;

    for (final tx in filtered) {
      final fromCur = accountsByUid[tx.accountUid]?.currency ?? targetCurrency;
      final amt = convertToDisplay(tx.amountMinor, fromCur);
      switch (tx.type) {
        case TransactionType.income:
          totalIncome += amt;
        case TransactionType.expense:
          totalExpense += amt;
        case TransactionType.transfer:
          if (config.accountUid != null) {
            if (tx.toAccountUid == config.accountUid) {
              transfersIn += amt;
            } else if (tx.accountUid == config.accountUid) {
              transfersOut += amt;
            }
          } else {
            transfersOut += amt;
          }
      }
    }

    // Compute exact opening & closing balances from account opening + prior
    // transactions up to startUtc / endUtc.
    var openingBalance = 0;
    for (final acc in scopedAccounts) {
      openingBalance += convertToDisplay(
        acc.account.openingBalanceMinor,
        acc.account.currency,
      );
    }
    for (final tx in allTransactions) {
      if (!tx.dateUtc.isBefore(startUtc)) {
        continue;
      }
      final fromCur = accountsByUid[tx.accountUid]?.currency ?? targetCurrency;
      final amt = convertToDisplay(tx.amountMinor, fromCur);
      if (config.accountUid != null) {
        if (tx.accountUid == config.accountUid) {
          if (tx.type == TransactionType.income) {
            openingBalance += amt;
          } else {
            openingBalance -= amt;
          }
        } else if (tx.toAccountUid == config.accountUid &&
            tx.type == TransactionType.transfer) {
          openingBalance += amt;
        }
      } else {
        if (tx.type == TransactionType.income) {
          openingBalance += amt;
        } else if (tx.type == TransactionType.expense) {
          openingBalance -= amt;
        }
      }
    }

    final netSavings = totalIncome - totalExpense;
    final closingBalance = config.accountUid != null
        ? openingBalance +
              totalIncome -
              totalExpense +
              transfersIn -
              transfersOut
        : openingBalance + netSavings;

    final savingsRate = totalIncome > 0
        ? (netSavings / totalIncome) * 100.0
        : null;

    // Monthly trend & category breakdowns via ReportsCalculator (single source of truth).
    final snapshot = ReportsCalculator.build(
      transactions: filtered,
      accountsWithBalances: scopedAccounts,
      categories: categories,
      loansWithSummary: loans,
      budgets: budgets,
      startDateUtc: startUtc,
      endDateUtc: endUtc,
      accountUid: config.accountUid,
      targetCurrency: targetCurrency,
      exchangeRates: rates,
    );

    final incomeByCat = <String, int>{};
    for (final tx in filtered) {
      if (tx.type != TransactionType.income) {
        continue;
      }
      final fromCur = accountsByUid[tx.accountUid]?.currency ?? targetCurrency;
      final amt = convertToDisplay(tx.amountMinor, fromCur);
      incomeByCat[tx.categoryUid] = (incomeByCat[tx.categoryUid] ?? 0) + amt;
    }
    final incomeSlices = incomeByCat.entries.map((MapEntry<String, int> e) {
      final cat = categoriesByUid[e.key];
      return CategorySpendSlice(
        categoryUid: e.key,
        categoryName: cat?.name ?? 'Uncategorized',
        colorValue: cat?.colorValue ?? 0xFF23865B,
        amountMinor: e.value,
        percent: totalIncome > 0 ? (e.value / totalIncome) * 100 : 0,
      );
    }).toList();
    incomeSlices.sort(
      (CategorySpendSlice a, CategorySpendSlice b) =>
          b.amountMinor.compareTo(a.amountMinor),
    );

    final topIncomes =
        filtered
            .where((TransactionEntry t) => t.type == TransactionType.income)
            .toList()
          ..sort((a, b) => b.amountMinor.compareTo(a.amountMinor));

    final topExpenses =
        filtered
            .where((TransactionEntry t) => t.type == TransactionType.expense)
            .toList()
          ..sort((a, b) => b.amountMinor.compareTo(a.amountMinor));

    // Budget progress for the reporting period end date.
    final budgetProgress = budgets
        .where((Budget b) => !b.isDeleted)
        .map(
          (Budget b) => BudgetCalculator.evaluate(
            budget: b,
            transactions: allTransactions,
            referenceDateUtc: endUtc,
          ),
        )
        .toList();

    final scopedLoans = config.accountUid == null
        ? loans
        : loans
              .where(
                (LoanWithSummary l) =>
                    l.loan.linkedAccountUid == config.accountUid,
              )
              .toList();

    return PdfReportData(
      config: config,
      displayCurrency: targetCurrency,
      openingBalanceMinor: openingBalance,
      closingBalanceMinor: closingBalance,
      totalIncomeMinor: totalIncome,
      totalExpenseMinor: totalExpense,
      transfersInMinor: transfersIn,
      transfersOutMinor: transfersOut,
      netSavingsMinor: netSavings,
      savingsRatePercent: savingsRate,
      monthlyTrend: snapshot.monthlyTrend,
      incomeCategories: incomeSlices,
      expenseCategories: snapshot.categoryBreakdown,
      topIncomeSources: topIncomes.take(5).toList(),
      topExpenses: topExpenses.take(5).toList(),
      accounts: scopedAccounts,
      budgets: budgetProgress,
      loans: scopedLoans,
      transactions: filtered,
      accountsByUid: accountsByUid,
      categoriesByUid: categoriesByUid,
      tagsByUid: tagsByUid,
    );
  }
}
