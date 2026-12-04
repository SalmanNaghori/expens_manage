import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/reports/domain/usecases/reports_calculator.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';

/// Supported financial statement and analytical PDF report types.
enum PdfReportType {
  monthlyFinancial('Monthly Financial Report', 'monthly_report'),
  income('Income Report', 'income_report'),
  expense('Expense Report', 'expense_report'),
  accountStatement('Account Statement', 'account_statement'),
  budget('Budget Report', 'budget_report'),
  loanEmi('Loan & EMI Report', 'loan_emi_report'),
  customDateRange('Custom Date-Range Report', 'custom_report');

  const PdfReportType(this.label, this.fileSlug);

  /// Human-readable title.
  final String label;

  /// Safe filename slug.
  final String fileSlug;
}

/// Filter and section configuration for generating a PDF report.
class PdfReportConfig extends Equatable {
  /// Creates a [PdfReportConfig].
  const PdfReportConfig({
    required this.reportType,
    required this.startDateUtc,
    required this.endDateUtc,
    this.profileName = 'Personal',
    this.accountUid,
    this.transactionType,
    this.categoryUids = const <String>{},
    this.tagUids = const <String>{},
    this.includeCharts = true,
    this.includeTransactions = true,
    this.includeAccountSummaries = true,
  });

  final PdfReportType reportType;
  final DateTime startDateUtc;
  final DateTime endDateUtc;
  final String profileName;
  final String? accountUid;
  final TransactionType? transactionType;
  final Set<String> categoryUids;
  final Set<String> tagUids;
  final bool includeCharts;
  final bool includeTransactions;
  final bool includeAccountSummaries;

  PdfReportConfig copyWith({
    PdfReportType? reportType,
    DateTime? startDateUtc,
    DateTime? endDateUtc,
    String? profileName,
    String? accountUid,
    bool clearAccount = false,
    TransactionType? transactionType,
    bool clearTransactionType = false,
    Set<String>? categoryUids,
    Set<String>? tagUids,
    bool? includeCharts,
    bool? includeTransactions,
    bool? includeAccountSummaries,
  }) {
    return PdfReportConfig(
      reportType: reportType ?? this.reportType,
      startDateUtc: startDateUtc ?? this.startDateUtc,
      endDateUtc: endDateUtc ?? this.endDateUtc,
      profileName: profileName ?? this.profileName,
      accountUid: clearAccount ? null : (accountUid ?? this.accountUid),
      transactionType: clearTransactionType
          ? null
          : (transactionType ?? this.transactionType),
      categoryUids: categoryUids ?? this.categoryUids,
      tagUids: tagUids ?? this.tagUids,
      includeCharts: includeCharts ?? this.includeCharts,
      includeTransactions: includeTransactions ?? this.includeTransactions,
      includeAccountSummaries:
          includeAccountSummaries ?? this.includeAccountSummaries,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    reportType,
    startDateUtc,
    endDateUtc,
    profileName,
    accountUid,
    transactionType,
    categoryUids,
    tagUids,
    includeCharts,
    includeTransactions,
    includeAccountSummaries,
  ];
}

/// Complete domain-computed dataset rendered into PDF pages.
class PdfReportData {
  /// Creates [PdfReportData].
  const PdfReportData({
    required this.config,
    required this.displayCurrency,
    required this.openingBalanceMinor,
    required this.closingBalanceMinor,
    required this.totalIncomeMinor,
    required this.totalExpenseMinor,
    required this.transfersInMinor,
    required this.transfersOutMinor,
    required this.netSavingsMinor,
    required this.savingsRatePercent,
    required this.monthlyTrend,
    required this.incomeCategories,
    required this.expenseCategories,
    required this.topIncomeSources,
    required this.topExpenses,
    required this.accounts,
    required this.budgets,
    required this.loans,
    required this.transactions,
    required this.accountsByUid,
    required this.categoriesByUid,
    required this.tagsByUid,
  });

  final PdfReportConfig config;
  final String displayCurrency;
  final int openingBalanceMinor;
  final int closingBalanceMinor;
  final int totalIncomeMinor;
  final int totalExpenseMinor;
  final int transfersInMinor;
  final int transfersOutMinor;
  final int netSavingsMinor;
  final double? savingsRatePercent;
  final List<MonthlyTrendPoint> monthlyTrend;
  final List<CategorySpendSlice> incomeCategories;
  final List<CategorySpendSlice> expenseCategories;
  final List<TransactionEntry> topIncomeSources;
  final List<TransactionEntry> topExpenses;
  final List<AccountWithBalance> accounts;
  final List<BudgetProgress> budgets;
  final List<LoanWithSummary> loans;
  final List<TransactionEntry> transactions;
  final Map<String, Account> accountsByUid;
  final Map<String, Category> categoriesByUid;
  final Map<String, Tag> tagsByUid;

  int get totalTransfersMinor => transfersInMinor + transfersOutMinor;

  bool get isEmpty {
    return switch (config.reportType) {
      PdfReportType.budget => budgets.isEmpty && transactions.isEmpty,
      PdfReportType.loanEmi => loans.isEmpty,
      _ => transactions.isEmpty && accounts.isEmpty,
    };
  }
}
