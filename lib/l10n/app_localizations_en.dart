// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Expense Manager';

  @override
  String get tabHome => 'Home';

  @override
  String get tabActivity => 'Activity';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabMore => 'More';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get preferencesTitle => 'Preferences';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystemDefault => 'System Default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGujarati => 'Gujarati';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get financialSettingsTitle => 'Financial Settings';

  @override
  String get defaultCurrencyTitle => 'Default Currency';

  @override
  String get exchangeRatesTitle => 'Exchange Rates';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesSubtitle => 'Manage transaction categories and icons';

  @override
  String get applicationSettingsTitle => 'Application';

  @override
  String get notificationsTitle => 'Notifications & Reminders';

  @override
  String get notificationsSubtitle => 'Manage alerts and reminders';

  @override
  String get importExportTitle => 'Import & Export';

  @override
  String get importExportSubtitle => 'Import and export your financial data';

  @override
  String get createBackupTitle => 'Create Backup';

  @override
  String get restoreBackupTitle => 'Restore Backup';

  @override
  String get transactionImportTitle => 'Import Transactions';

  @override
  String get transactionExportTitle => 'Export Transactions';

  @override
  String get fullBackupSubtitle => 'Complete database backup (ZIP Archive)';

  @override
  String get backupManifestTitle => 'Backup Manifest Details';

  @override
  String get checksumVerifiedLabel => 'SHA-256 Checksum Verified';

  @override
  String get mergeReplaceExplanation =>
      'Choose whether to merge data with existing records or replace current database records.';

  @override
  String get replaceWarning =>
      'Replacing data will overwrite existing database records. Make sure you have exported a current backup first.';

  @override
  String get confirmRestoreLabel => 'Confirm & Restore';

  @override
  String get recycleBinTitle => 'Recycle Bin';

  @override
  String get recycleBinSubtitle => 'Restore deleted items (30 days)';

  @override
  String get appLockTitle => 'App Lock';

  @override
  String get comingSoonLabel => 'Coming soon';

  @override
  String get debugLogsTitle => 'Debug Logs';

  @override
  String get appVersionLabel => 'Expense Manager v1.0.0 (1)';

  @override
  String get osNotificationPermissionTitle => 'OS Notification Permission';

  @override
  String get masterRemindersTitle => 'Master Reminders';

  @override
  String get masterRemindersSubtitle => 'Enable or disable all app reminders';

  @override
  String get upcomingEmiRemindersTitle => 'Upcoming EMI Reminders';

  @override
  String get upcomingEmiRemindersSubtitle =>
      'Remind before loan installment due dates';

  @override
  String get recurringPaymentRemindersTitle => 'Recurring Payment Reminders';

  @override
  String get recurringPaymentRemindersSubtitle =>
      'Notify before scheduled recurring bills';

  @override
  String get budgetThresholdAlertsTitle => 'Budget Threshold Alerts';

  @override
  String get budgetThresholdAlertsSubtitle =>
      'Warn when spending approaches category limits';

  @override
  String get reminderTimingTitle => 'Reminder Timing';

  @override
  String get sameDay => 'On due date';

  @override
  String get oneDayBefore => '1 day before';

  @override
  String get threeDaysBefore => '3 days before';

  @override
  String get enableLabel => 'Enable';

  @override
  String get openSettingsLabel => 'Open Settings';

  @override
  String get retryLabel => 'Retry';

  @override
  String get cancelLabel => 'Cancel';

  @override
  String get saveLabel => 'Save';

  @override
  String get editLabel => 'Edit';

  @override
  String get selectCategoryError => 'Please select a category';

  @override
  String get validAmountError => 'Please enter a valid amount';

  @override
  String get transactionSavedMessage => 'Transaction saved successfully';

  @override
  String get updatedMessage => 'Updated successfully';

  @override
  String get updateLabel => 'Update';

  @override
  String get saveExpenseLabel => 'Save Expense';

  @override
  String get saveIncomeLabel => 'Save Income';

  @override
  String get saveTransferLabel => 'Save Transfer';

  @override
  String get savingLabel => 'Saving...';

  @override
  String get amountLabel => 'Amount';

  @override
  String get clearLabel => 'Clear';

  @override
  String get todayLabel => 'Today';

  @override
  String get yesterdayLabel => 'Yesterday';

  @override
  String get selectIconTitle => 'Select Icon';

  @override
  String get searchIconsHint => 'Search icons by name or keywords...';

  @override
  String get selectedIconLabel => 'Selected Icon';

  @override
  String get noIconsFoundMessage => 'No icons found';

  @override
  String get noIconsFoundSubtitle => 'Try searching with different keywords';

  @override
  String get doneLabel => 'Done';

  @override
  String get selectLabel => 'Select';

  @override
  String activeLoansCount(int count) {
    return '$count active loan(s)';
  }

  @override
  String get addLoanTitle => 'Add loan';

  @override
  String get editLoanTitle => 'Edit loan';

  @override
  String get saveChangesLabel => 'Save changes';

  @override
  String get saveLoanLabel => 'Save loan';

  @override
  String get newLoanLabel => 'New loan';

  @override
  String get alreadyPayingLabel => 'Already paying';

  @override
  String get alreadyPayingHelper =>
      'Started earlier. Instalments paid before today are counted, and no transactions are created for them.';

  @override
  String get newLoanBorrowedHelper =>
      'Starts now. You can add the money you received to an account.';

  @override
  String get newLoanLentHelper =>
      'Starts now. You can deduct the money you lent from an account.';

  @override
  String get summaryLabel => 'Summary';

  @override
  String get monthlyInstalmentLabel => 'Monthly instalment';

  @override
  String get totalInterestLabel => 'Total interest';

  @override
  String get totalToRepayLabel => 'Total to repay';

  @override
  String get endsLabel => 'Ends';

  @override
  String get loanSectionLabel => 'Loan';

  @override
  String get loanNameLabel => 'Loan name, e.g. Home loan';

  @override
  String get bankOrLenderLabel => 'Bank or lender (optional)';

  @override
  String get borrowerNameLabel => 'Borrower name (optional)';

  @override
  String get descriptionOptionalLabel => 'Description (optional)';

  @override
  String get termsSectionLabel => 'Terms from your lender';

  @override
  String get amountBorrowedLabel => 'Amount borrowed';

  @override
  String get amountLentLabel => 'Amount lent';

  @override
  String get ratePerYearLabel => 'Rate (% a year)';

  @override
  String get termMonthsLabel => 'Term (months)';

  @override
  String get monthlyInstalmentOptionalLabel => 'Monthly instalment (optional)';

  @override
  String get autoCalculatedHint => 'Auto-calculated if left blank';

  @override
  String get firstInstalmentLabel => 'First instalment';

  @override
  String get changeLabel => 'Change';

  @override
  String get instalmentsPaidLabel => 'Instalments paid';

  @override
  String get stillOwedWithInterestLabel => 'Still owed (w/ int.)';

  @override
  String get typeAndPaymentLabel => 'Type and payment';

  @override
  String get borrowedLabel => 'Borrowed';

  @override
  String get lentLabel => 'Lent';

  @override
  String get interestTypeLabel => 'Interest type';

  @override
  String get reducingBalanceLabel => 'Reducing balance';

  @override
  String get reducingBalanceSubtitle =>
      'Interest calculated on remaining principal each month';

  @override
  String get flatRateLabel => 'Flat rate';

  @override
  String get flatRateSubtitle =>
      'Interest calculated on original principal for the full term';

  @override
  String get payFromLabel => 'Pay from';

  @override
  String get receiveIntoLabel => 'Receive into';

  @override
  String get addLabel => 'Add';

  @override
  String get interestCategoryLabel => 'Interest category';

  @override
  String get reminderLabel => 'Reminder';

  @override
  String reminderDaysBeforeLabel(int days) {
    return '$days day(s) before';
  }

  @override
  String get recordAutomaticallyLabel => 'Record automatically';

  @override
  String get recordAutomaticallySubtitle =>
      'Each instalment on its due date, from the account it is paid from, when app opens';

  @override
  String get addAmountToAccountLabel => 'Add the amount to this account';

  @override
  String get deductAmountFromAccountLabel =>
      'Deduct the amount from this account';

  @override
  String get addAmountToAccountSubtitle =>
      'Records the money you received into the selected account.';

  @override
  String get deductAmountFromAccountSubtitle =>
      'Records the money you lent from the selected account.';

  @override
  String get loanNameRequiredError => 'Loan name is required.';

  @override
  String get validLoanAmountError => 'Enter a valid loan amount.';

  @override
  String get validInterestRateError =>
      'Enter a valid annual interest rate (%).';

  @override
  String get validTenureMonthsError => 'Enter a valid tenure in months.';

  @override
  String get createAccountFirstError => 'Please create an account first.';

  @override
  String get couldNotSaveLoanError =>
      'Could not save loan. Please check your entries.';

  @override
  String get selectDateLabel => 'Date';

  @override
  String get applyLabel => 'Apply';

  @override
  String get loansTitle => 'Loans';

  @override
  String get addLoanLabel => 'Add Loan';

  @override
  String get noLoansTitle => 'No loans yet';

  @override
  String get noLoansSubtitle =>
      'Track borrowed EMIs and money lent with full amortization.';

  @override
  String get addFirstLoanLabel => 'Add your first loan';

  @override
  String get couldNotLoadLoansError => 'Could not load loans';

  @override
  String noFilteredLoansTitle(String filter) {
    return 'No $filter loans';
  }

  @override
  String get noFilteredLoansSubtitle => 'Switch filter or add a new loan.';

  @override
  String get loanNotFoundTitle => 'Loan not found';

  @override
  String get loanNotFoundSubtitle => 'This loan may have been deleted.';

  @override
  String get editLoanTooltip => 'Edit Loan';

  @override
  String get deleteLoanTitle => 'Delete Loan?';

  @override
  String deleteLoanMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? This will remove its schedule.';
  }

  @override
  String get deleteLabel => 'Delete';

  @override
  String get deleteLoanMenu => 'Delete Loan';

  @override
  String get prepayLabel => 'Prepay';

  @override
  String markEmiPaidLabel(int number) {
    return 'Mark EMI #$number paid';
  }

  @override
  String get confirmPrepaymentLabel => 'Confirm Prepayment';

  @override
  String get principalVsInterestTitle => 'Principal vs Interest';

  @override
  String get principalLabel => 'Principal';

  @override
  String get totalPayableLabel => 'Total Payable';

  @override
  String get noPaymentsRecordedTitle => 'No payments recorded yet';

  @override
  String get noPaymentsRecordedSubtitle =>
      'Paid EMIs will appear in this timeline.';

  @override
  String emiMarkedPaidMessage(int number) {
    return 'EMI #$number marked paid';
  }

  @override
  String get undoLabel => 'Undo';

  @override
  String undoEmiTitle(int number) {
    return 'Undo EMI #$number?';
  }

  @override
  String get undoEmiMessage =>
      'This will mark the installment as unpaid and remove its linked transaction.';

  @override
  String get undoPaymentLabel => 'Undo payment';

  @override
  String emiRevertedMessage(int number) {
    return 'EMI #$number reverted to unpaid';
  }

  @override
  String get remainingPrincipalLabel => 'Remaining Principal';

  @override
  String withInterestAmount(String amount) {
    return 'With interest: $amount';
  }

  @override
  String get originalPrincipalLabel => 'Original Principal';

  @override
  String get totalRepaidLabel => 'Total Repaid';

  @override
  String get monthlyEmiLabel => 'Monthly EMI';

  @override
  String nextDueLabel(String date) {
    return 'Next: $date';
  }

  @override
  String overdueSummaryLabel(int count, String amount) {
    return '$count Overdue ($amount)';
  }

  @override
  String get emiPrefixLabel => 'EMI ';

  @override
  String installmentsPaidFraction(int paid, int total) {
    return ' · $paid/$total paid';
  }

  @override
  String totalWithInterestLabel(String amount) {
    return 'Total (w/ int): $amount';
  }

  @override
  String remainingAmountLabel(String amount) {
    return 'Remaining: $amount';
  }

  @override
  String get prepayInstallmentsTitle => 'Prepay Installments';

  @override
  String get prepayInstallmentsSubtitle =>
      'Choose how many upcoming EMIs to settle early:';

  @override
  String get remainingPayableWithInterestLabel =>
      'Remaining Payable (w/ Interest)';

  @override
  String principalAndInterestLine(String principal, String interest) {
    return 'Principal: $principal · Interest: $interest';
  }

  @override
  String emiNumberLabel(int number) {
    return 'EMI #$number';
  }

  @override
  String dueDateLabel(String date) {
    return 'Due $date';
  }

  @override
  String dueAndPaidDateLabel(String due, String paid) {
    return 'Due $due · Paid $paid';
  }

  @override
  String get allAccountsLabel => 'All accounts';

  @override
  String get filterByAccountTooltip => 'Filter by account';

  @override
  String get customPeriodLabel => 'Custom';

  @override
  String get saveOptionsTitle => 'Save options';

  @override
  String get saveAndAddAnotherLabel => 'Save and add another';

  @override
  String get selectAccountSubtitle => 'Select account';

  @override
  String get selectCategorySubtitle => 'Select category';

  @override
  String get accountSectionLabel => 'Account';

  @override
  String get categorySectionLabel => 'Category';

  @override
  String get addTransactionTitle => 'Add Transaction';

  @override
  String get editTransactionTitle => 'Edit Transaction';

  @override
  String get expenseLabel => 'Expense';

  @override
  String get incomeLabel => 'Income';

  @override
  String get transferLabel => 'Transfer';

  @override
  String get descriptionTitleLabel => 'Description / Title';

  @override
  String get descriptionTitleHint => 'e.g. Grocery, Salary, Rent';

  @override
  String get noteOptionalLabel => 'Note (Optional)';

  @override
  String get addAccountLabel => 'Add Account';

  @override
  String get fromAccountLabel => 'From Account';

  @override
  String get toAccountLabel => 'To Account';

  @override
  String get swapAccountsTooltip => 'Swap accounts';

  @override
  String get selectDifferentAccountError =>
      'Please select a different destination account.';

  @override
  String get openCalculatorTooltip => 'Open calculator';

  @override
  String get closeCalculatorTooltip => 'Close calculator';

  @override
  String get transactionTitle => 'Transaction';

  @override
  String get saveAsTemplateLabel => 'Save as Template';

  @override
  String get expenseNameHint => 'Expense name';

  @override
  String get incomeNameHint => 'Income name';

  @override
  String get transferNameHint => 'Transfer name';

  @override
  String get descriptionHint => 'Description';

  @override
  String get templateSavedSuccess => 'Template saved successfully';

  @override
  String get templateSaveFailed => 'Failed to save template';

  @override
  String get lendOrBorrowLabel => 'Lend or borrow';

  @override
  String get selectLendOrBorrowSubtitle => 'Select lend or borrow';

  @override
  String get dateLabel => 'Date';

  @override
  String get timeLabel => 'Time';

  @override
  String get keypadCalculatorTooltip => 'Keypad calculator';

  @override
  String get keyboardTooltip => 'Keyboard';
}
