/// Centralized user-facing strings.
///
/// Pending ND-5 confirmation (`gen-l10n` `.arb` vs constants class).
abstract final class AppStrings {
  static const String appTitle = 'Expense Manager';

  static const String tabHome = 'Home';
  static const String tabActivity = 'Activity';
  static const String tabTransactions = 'Transactions';
  static const String tabReports = 'Reports';
  static const String tabPlan = 'Plan';
  static const String tabBudgets = 'Budgets';
  static const String tabMore = 'More';

  static const String greetingMorning = 'Good morning';
  static const String greetingAfternoon = 'Good afternoon';
  static const String greetingEvening = 'Good evening';
  static const String greetingNight = 'Good night';
  static const String defaultProfileName = 'there';
  static const String profileNamePrefsKey = 'profile_name';

  static const String placeholderSubtitle = 'Coming in next step';

  // Accounts
  static const String accountsTitle = 'Accounts';
  static const String addAccount = 'Add Account';
  static const String editAccount = 'Edit Account';
  static const String accountNameLabel = 'Account Name';
  static const String bankNameLabel = 'Bank / Institution';
  static const String accountTypeLabel = 'Account Type';
  static const String currencyLabel = 'Currency (e.g. USD, INR)';
  static const String openingBalanceLabel = 'Opening Balance';
  static const String showArchived = 'Show archived';
  static const String archiveAction = 'Archive';
  static const String unarchiveAction = 'Unarchive';
  static const String archivedBadge = 'Archived';
  static const String noAccountsTitle = 'No accounts yet';
  static const String noAccountsSubtitle =
      'Add a bank, cash, or wallet account to start tracking.';
  static const String totalBalanceLabel = 'Total Balance';

  // Categories
  static const String categoriesTitle = 'Categories';
  static const String addCategory = 'Add Category';
  static const String editCategory = 'Edit Category';
  static const String categoryNameLabel = 'Category Name';
  static const String keywordsLabel = 'Keywords (comma-separated)';
  static const String noCategoriesTitle = 'No categories';

  // Transactions
  static const String expenseLabel = 'Expense';
  static const String incomeLabel = 'Income';
  static const String transferLabel = 'Transfer';
  static const String searchTransactionsHint = 'Search payee or note...';
  static const String filterAll = 'All';
  static const String filterClear = 'Clear';
  static const String noTransactionsTitle = 'No transactions yet';
  static const String noTransactionsSubtitle =
      'Tap + to record an expense, income, or transfer.';
  static const String addTransaction = 'Add Transaction';
  static const String editTransaction = 'Edit Transaction';
  static const String fromAccountLabel = 'Account';
  static const String toAccountLabel = 'To Account';
  static const String categoryLabel = 'Category';
  static const String payeeLabel = 'Payee / Merchant';
  static const String noteLabel = 'Note';
  static const String dateLabel = 'Date';
  static const String saveLabel = 'Save';
  static const String saveAndAddAnotherLabel = 'Save & add another';
  static const String transactionDeleted = 'Transaction deleted';
  static const String undoLabel = 'Undo';
  static const String deleteLabel = 'Delete';
  static const String changeCategoryLabel = 'Change Category';
  static const String retryLabel = 'Retry';
  static const String cancelLabel = 'Cancel';
  static const String createAccountFirst =
      'Create an account before adding a transaction.';

  // More
  static const String loansTitle = 'Loans';
  static const String addLoanLabel = 'Add Loan';
  static const String noLoansTitle = 'No loans yet';
  static const String addBudgetLabel = 'Add Budget';
  static const String noBudgetsTitle = 'No budgets yet';
  static const String importExportTitle = 'Import & Export';
  static const String settingsTitle = 'Settings';
}
