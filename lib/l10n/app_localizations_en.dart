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
}
