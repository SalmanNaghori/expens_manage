import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Manager'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get tabActivity;

  /// No description provided for @tabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// No description provided for @tabPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get tabPlan;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @preferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesTitle;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get languageSystemDefault;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageGujarati.
  ///
  /// In en, this message translates to:
  /// **'Gujarati'**
  String get languageGujarati;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHindi;

  /// No description provided for @financialSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial Settings'**
  String get financialSettingsTitle;

  /// No description provided for @defaultCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get defaultCurrencyTitle;

  /// No description provided for @exchangeRatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rates'**
  String get exchangeRatesTitle;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage transaction categories and icons'**
  String get categoriesSubtitle;

  /// No description provided for @applicationSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get applicationSettingsTitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Reminders'**
  String get notificationsTitle;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage alerts and reminders'**
  String get notificationsSubtitle;

  /// No description provided for @importExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import & Export'**
  String get importExportTitle;

  /// No description provided for @importExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import and export your financial data'**
  String get importExportSubtitle;

  /// No description provided for @createBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Backup'**
  String get createBackupTitle;

  /// No description provided for @restoreBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get restoreBackupTitle;

  /// No description provided for @transactionImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Transactions'**
  String get transactionImportTitle;

  /// No description provided for @transactionExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Transactions'**
  String get transactionExportTitle;

  /// No description provided for @fullBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete database backup (ZIP Archive)'**
  String get fullBackupSubtitle;

  /// No description provided for @backupManifestTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup Manifest Details'**
  String get backupManifestTitle;

  /// No description provided for @checksumVerifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'SHA-256 Checksum Verified'**
  String get checksumVerifiedLabel;

  /// No description provided for @mergeReplaceExplanation.
  ///
  /// In en, this message translates to:
  /// **'Choose whether to merge data with existing records or replace current database records.'**
  String get mergeReplaceExplanation;

  /// No description provided for @replaceWarning.
  ///
  /// In en, this message translates to:
  /// **'Replacing data will overwrite existing database records. Make sure you have exported a current backup first.'**
  String get replaceWarning;

  /// No description provided for @confirmRestoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Restore'**
  String get confirmRestoreLabel;

  /// No description provided for @recycleBinTitle.
  ///
  /// In en, this message translates to:
  /// **'Recycle Bin'**
  String get recycleBinTitle;

  /// No description provided for @recycleBinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore deleted items (30 days)'**
  String get recycleBinSubtitle;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App Lock'**
  String get appLockTitle;

  /// No description provided for @comingSoonLabel.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonLabel;

  /// No description provided for @debugLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Debug Logs'**
  String get debugLogsTitle;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense Manager v1.0.0 (1)'**
  String get appVersionLabel;

  /// No description provided for @osNotificationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'OS Notification Permission'**
  String get osNotificationPermissionTitle;

  /// No description provided for @masterRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Master Reminders'**
  String get masterRemindersTitle;

  /// No description provided for @masterRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable or disable all app reminders'**
  String get masterRemindersSubtitle;

  /// No description provided for @upcomingEmiRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming EMI Reminders'**
  String get upcomingEmiRemindersTitle;

  /// No description provided for @upcomingEmiRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Remind before loan installment due dates'**
  String get upcomingEmiRemindersSubtitle;

  /// No description provided for @recurringPaymentRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring Payment Reminders'**
  String get recurringPaymentRemindersTitle;

  /// No description provided for @recurringPaymentRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify before scheduled recurring bills'**
  String get recurringPaymentRemindersSubtitle;

  /// No description provided for @budgetThresholdAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget Threshold Alerts'**
  String get budgetThresholdAlertsTitle;

  /// No description provided for @budgetThresholdAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Warn when spending approaches category limits'**
  String get budgetThresholdAlertsSubtitle;

  /// No description provided for @reminderTimingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder Timing'**
  String get reminderTimingTitle;

  /// No description provided for @sameDay.
  ///
  /// In en, this message translates to:
  /// **'On due date'**
  String get sameDay;

  /// No description provided for @oneDayBefore.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get oneDayBefore;

  /// No description provided for @threeDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'3 days before'**
  String get threeDaysBefore;

  /// No description provided for @enableLabel.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enableLabel;

  /// No description provided for @openSettingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettingsLabel;

  /// No description provided for @retryLabel.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryLabel;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// No description provided for @saveLabel.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveLabel;

  /// No description provided for @editLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editLabel;

  /// No description provided for @selectCategoryError.
  ///
  /// In en, this message translates to:
  /// **'Please select a category'**
  String get selectCategoryError;

  /// No description provided for @validAmountError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get validAmountError;

  /// No description provided for @transactionSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Transaction saved successfully'**
  String get transactionSavedMessage;

  /// No description provided for @updatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Updated successfully'**
  String get updatedMessage;

  /// No description provided for @updateLabel.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateLabel;

  /// No description provided for @saveExpenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Save Expense'**
  String get saveExpenseLabel;

  /// No description provided for @saveIncomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Save Income'**
  String get saveIncomeLabel;

  /// No description provided for @saveTransferLabel.
  ///
  /// In en, this message translates to:
  /// **'Save Transfer'**
  String get saveTransferLabel;

  /// No description provided for @savingLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get savingLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @clearLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearLabel;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @yesterdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterdayLabel;

  /// No description provided for @selectIconTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Icon'**
  String get selectIconTitle;

  /// No description provided for @searchIconsHint.
  ///
  /// In en, this message translates to:
  /// **'Search icons by name or keywords...'**
  String get searchIconsHint;

  /// No description provided for @selectedIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected Icon'**
  String get selectedIconLabel;

  /// No description provided for @noIconsFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'No icons found'**
  String get noIconsFoundMessage;

  /// No description provided for @noIconsFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try searching with different keywords'**
  String get noIconsFoundSubtitle;

  /// No description provided for @doneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneLabel;

  /// No description provided for @selectLabel.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectLabel;

  /// Number of active loans
  ///
  /// In en, this message translates to:
  /// **'{count} active loan(s)'**
  String activeLoansCount(int count);

  /// No description provided for @addLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'Add loan'**
  String get addLoanTitle;

  /// No description provided for @editLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit loan'**
  String get editLoanTitle;

  /// No description provided for @saveChangesLabel.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChangesLabel;

  /// No description provided for @saveLoanLabel.
  ///
  /// In en, this message translates to:
  /// **'Save loan'**
  String get saveLoanLabel;

  /// No description provided for @newLoanLabel.
  ///
  /// In en, this message translates to:
  /// **'New loan'**
  String get newLoanLabel;

  /// No description provided for @alreadyPayingLabel.
  ///
  /// In en, this message translates to:
  /// **'Already paying'**
  String get alreadyPayingLabel;

  /// No description provided for @alreadyPayingHelper.
  ///
  /// In en, this message translates to:
  /// **'Started earlier. Instalments paid before today are counted, and no transactions are created for them.'**
  String get alreadyPayingHelper;

  /// No description provided for @newLoanBorrowedHelper.
  ///
  /// In en, this message translates to:
  /// **'Starts now. You can add the money you received to an account.'**
  String get newLoanBorrowedHelper;

  /// No description provided for @newLoanLentHelper.
  ///
  /// In en, this message translates to:
  /// **'Starts now. You can deduct the money you lent from an account.'**
  String get newLoanLentHelper;

  /// No description provided for @summaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryLabel;

  /// No description provided for @monthlyInstalmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly instalment'**
  String get monthlyInstalmentLabel;

  /// No description provided for @totalInterestLabel.
  ///
  /// In en, this message translates to:
  /// **'Total interest'**
  String get totalInterestLabel;

  /// No description provided for @totalToRepayLabel.
  ///
  /// In en, this message translates to:
  /// **'Total to repay'**
  String get totalToRepayLabel;

  /// No description provided for @endsLabel.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get endsLabel;

  /// No description provided for @loanSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get loanSectionLabel;

  /// No description provided for @loanNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Loan name, e.g. Home loan'**
  String get loanNameLabel;

  /// No description provided for @bankOrLenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank or lender (optional)'**
  String get bankOrLenderLabel;

  /// No description provided for @borrowerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Borrower name (optional)'**
  String get borrowerNameLabel;

  /// No description provided for @descriptionOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptionalLabel;

  /// No description provided for @termsSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Terms from your lender'**
  String get termsSectionLabel;

  /// No description provided for @amountBorrowedLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount borrowed'**
  String get amountBorrowedLabel;

  /// No description provided for @amountLentLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount lent'**
  String get amountLentLabel;

  /// No description provided for @ratePerYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate (% a year)'**
  String get ratePerYearLabel;

  /// No description provided for @termMonthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Term (months)'**
  String get termMonthsLabel;

  /// No description provided for @monthlyInstalmentOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly instalment (optional)'**
  String get monthlyInstalmentOptionalLabel;

  /// No description provided for @autoCalculatedHint.
  ///
  /// In en, this message translates to:
  /// **'Auto-calculated if left blank'**
  String get autoCalculatedHint;

  /// No description provided for @firstInstalmentLabel.
  ///
  /// In en, this message translates to:
  /// **'First instalment'**
  String get firstInstalmentLabel;

  /// No description provided for @changeLabel.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeLabel;

  /// No description provided for @instalmentsPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Instalments paid'**
  String get instalmentsPaidLabel;

  /// No description provided for @stillOwedWithInterestLabel.
  ///
  /// In en, this message translates to:
  /// **'Still owed (w/ int.)'**
  String get stillOwedWithInterestLabel;

  /// No description provided for @typeAndPaymentLabel.
  ///
  /// In en, this message translates to:
  /// **'Type and payment'**
  String get typeAndPaymentLabel;

  /// No description provided for @borrowedLabel.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get borrowedLabel;

  /// No description provided for @lentLabel.
  ///
  /// In en, this message translates to:
  /// **'Lent'**
  String get lentLabel;

  /// No description provided for @interestTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Interest type'**
  String get interestTypeLabel;

  /// No description provided for @reducingBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reducing balance'**
  String get reducingBalanceLabel;

  /// No description provided for @reducingBalanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Interest calculated on remaining principal each month'**
  String get reducingBalanceSubtitle;

  /// No description provided for @flatRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Flat rate'**
  String get flatRateLabel;

  /// No description provided for @flatRateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Interest calculated on original principal for the full term'**
  String get flatRateSubtitle;

  /// No description provided for @payFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Pay from'**
  String get payFromLabel;

  /// No description provided for @receiveIntoLabel.
  ///
  /// In en, this message translates to:
  /// **'Receive into'**
  String get receiveIntoLabel;

  /// No description provided for @addLabel.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addLabel;

  /// No description provided for @interestCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Interest category'**
  String get interestCategoryLabel;

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderLabel;

  /// No description provided for @reminderDaysBeforeLabel.
  ///
  /// In en, this message translates to:
  /// **'{days} day(s) before'**
  String reminderDaysBeforeLabel(int days);

  /// No description provided for @recordAutomaticallyLabel.
  ///
  /// In en, this message translates to:
  /// **'Record automatically'**
  String get recordAutomaticallyLabel;

  /// No description provided for @recordAutomaticallySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Each instalment on its due date, from the account it is paid from, when app opens'**
  String get recordAutomaticallySubtitle;

  /// No description provided for @addAmountToAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Add the amount to this account'**
  String get addAmountToAccountLabel;

  /// No description provided for @deductAmountFromAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Deduct the amount from this account'**
  String get deductAmountFromAccountLabel;

  /// No description provided for @addAmountToAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Records the money you received into the selected account.'**
  String get addAmountToAccountSubtitle;

  /// No description provided for @deductAmountFromAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Records the money you lent from the selected account.'**
  String get deductAmountFromAccountSubtitle;

  /// No description provided for @loanNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Loan name is required.'**
  String get loanNameRequiredError;

  /// No description provided for @validLoanAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid loan amount.'**
  String get validLoanAmountError;

  /// No description provided for @validInterestRateError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid annual interest rate (%).'**
  String get validInterestRateError;

  /// No description provided for @validTenureMonthsError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid tenure in months.'**
  String get validTenureMonthsError;

  /// No description provided for @createAccountFirstError.
  ///
  /// In en, this message translates to:
  /// **'Please create an account first.'**
  String get createAccountFirstError;

  /// No description provided for @couldNotSaveLoanError.
  ///
  /// In en, this message translates to:
  /// **'Could not save loan. Please check your entries.'**
  String get couldNotSaveLoanError;

  /// No description provided for @selectDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get selectDateLabel;

  /// No description provided for @applyLabel.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyLabel;

  /// No description provided for @loansTitle.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loansTitle;

  /// No description provided for @addLoanLabel.
  ///
  /// In en, this message translates to:
  /// **'Add Loan'**
  String get addLoanLabel;

  /// No description provided for @noLoansTitle.
  ///
  /// In en, this message translates to:
  /// **'No loans yet'**
  String get noLoansTitle;

  /// No description provided for @noLoansSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track borrowed EMIs and money lent with full amortization.'**
  String get noLoansSubtitle;

  /// No description provided for @addFirstLoanLabel.
  ///
  /// In en, this message translates to:
  /// **'Add your first loan'**
  String get addFirstLoanLabel;

  /// No description provided for @couldNotLoadLoansError.
  ///
  /// In en, this message translates to:
  /// **'Could not load loans'**
  String get couldNotLoadLoansError;

  /// No description provided for @noFilteredLoansTitle.
  ///
  /// In en, this message translates to:
  /// **'No {filter} loans'**
  String noFilteredLoansTitle(String filter);

  /// No description provided for @noFilteredLoansSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch filter or add a new loan.'**
  String get noFilteredLoansSubtitle;

  /// No description provided for @loanNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Loan not found'**
  String get loanNotFoundTitle;

  /// No description provided for @loanNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This loan may have been deleted.'**
  String get loanNotFoundSubtitle;

  /// No description provided for @editLoanTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit Loan'**
  String get editLoanTooltip;

  /// No description provided for @deleteLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Loan?'**
  String get deleteLoanTitle;

  /// No description provided for @deleteLoanMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? This will remove its schedule.'**
  String deleteLoanMessage(String name);

  /// No description provided for @deleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteLabel;

  /// No description provided for @deleteLoanMenu.
  ///
  /// In en, this message translates to:
  /// **'Delete Loan'**
  String get deleteLoanMenu;

  /// No description provided for @prepayLabel.
  ///
  /// In en, this message translates to:
  /// **'Prepay'**
  String get prepayLabel;

  /// No description provided for @markEmiPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark EMI #{number} paid'**
  String markEmiPaidLabel(int number);

  /// No description provided for @confirmPrepaymentLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Prepayment'**
  String get confirmPrepaymentLabel;

  /// No description provided for @principalVsInterestTitle.
  ///
  /// In en, this message translates to:
  /// **'Principal vs Interest'**
  String get principalVsInterestTitle;

  /// No description provided for @principalLabel.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get principalLabel;

  /// No description provided for @totalPayableLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Payable'**
  String get totalPayableLabel;

  /// No description provided for @noPaymentsRecordedTitle.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded yet'**
  String get noPaymentsRecordedTitle;

  /// No description provided for @noPaymentsRecordedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paid EMIs will appear in this timeline.'**
  String get noPaymentsRecordedSubtitle;

  /// No description provided for @emiMarkedPaidMessage.
  ///
  /// In en, this message translates to:
  /// **'EMI #{number} marked paid'**
  String emiMarkedPaidMessage(int number);

  /// No description provided for @undoLabel.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoLabel;

  /// No description provided for @undoEmiTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo EMI #{number}?'**
  String undoEmiTitle(int number);

  /// No description provided for @undoEmiMessage.
  ///
  /// In en, this message translates to:
  /// **'This will mark the installment as unpaid and remove its linked transaction.'**
  String get undoEmiMessage;

  /// No description provided for @undoPaymentLabel.
  ///
  /// In en, this message translates to:
  /// **'Undo payment'**
  String get undoPaymentLabel;

  /// No description provided for @emiRevertedMessage.
  ///
  /// In en, this message translates to:
  /// **'EMI #{number} reverted to unpaid'**
  String emiRevertedMessage(int number);

  /// No description provided for @remainingPrincipalLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining Principal'**
  String get remainingPrincipalLabel;

  /// No description provided for @withInterestAmount.
  ///
  /// In en, this message translates to:
  /// **'With interest: {amount}'**
  String withInterestAmount(String amount);

  /// No description provided for @originalPrincipalLabel.
  ///
  /// In en, this message translates to:
  /// **'Original Principal'**
  String get originalPrincipalLabel;

  /// No description provided for @totalRepaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Repaid'**
  String get totalRepaidLabel;

  /// No description provided for @monthlyEmiLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly EMI'**
  String get monthlyEmiLabel;

  /// No description provided for @nextDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String nextDueLabel(String date);

  /// No description provided for @overdueSummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} Overdue ({amount})'**
  String overdueSummaryLabel(int count, String amount);

  /// No description provided for @emiPrefixLabel.
  ///
  /// In en, this message translates to:
  /// **'EMI '**
  String get emiPrefixLabel;

  /// No description provided for @installmentsPaidFraction.
  ///
  /// In en, this message translates to:
  /// **' · {paid}/{total} paid'**
  String installmentsPaidFraction(int paid, int total);

  /// No description provided for @totalWithInterestLabel.
  ///
  /// In en, this message translates to:
  /// **'Total (w/ int): {amount}'**
  String totalWithInterestLabel(String amount);

  /// No description provided for @remainingAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {amount}'**
  String remainingAmountLabel(String amount);

  /// No description provided for @prepayInstallmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepay Installments'**
  String get prepayInstallmentsTitle;

  /// No description provided for @prepayInstallmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how many upcoming EMIs to settle early:'**
  String get prepayInstallmentsSubtitle;

  /// No description provided for @remainingPayableWithInterestLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining Payable (w/ Interest)'**
  String get remainingPayableWithInterestLabel;

  /// No description provided for @principalAndInterestLine.
  ///
  /// In en, this message translates to:
  /// **'Principal: {principal} · Interest: {interest}'**
  String principalAndInterestLine(String principal, String interest);

  /// No description provided for @emiNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'EMI #{number}'**
  String emiNumberLabel(int number);

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueDateLabel(String date);

  /// No description provided for @dueAndPaidDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due {due} · Paid {paid}'**
  String dueAndPaidDateLabel(String due, String paid);

  /// No description provided for @allAccountsLabel.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get allAccountsLabel;

  /// No description provided for @filterByAccountTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter by account'**
  String get filterByAccountTooltip;

  /// No description provided for @customPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customPeriodLabel;

  /// No description provided for @saveOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Save options'**
  String get saveOptionsTitle;

  /// No description provided for @saveAndAddAnotherLabel.
  ///
  /// In en, this message translates to:
  /// **'Save and add another'**
  String get saveAndAddAnotherLabel;

  /// No description provided for @selectAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select account'**
  String get selectAccountSubtitle;

  /// No description provided for @selectCategorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategorySubtitle;

  /// No description provided for @accountSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSectionLabel;

  /// No description provided for @categorySectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categorySectionLabel;

  /// No description provided for @addTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get addTransactionTitle;

  /// No description provided for @editTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get editTransactionTitle;

  /// No description provided for @expenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseLabel;

  /// No description provided for @incomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get incomeLabel;

  /// No description provided for @transferLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferLabel;

  /// No description provided for @descriptionTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Description / Title'**
  String get descriptionTitleLabel;

  /// No description provided for @descriptionTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Grocery, Salary, Rent'**
  String get descriptionTitleHint;

  /// No description provided for @noteOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (Optional)'**
  String get noteOptionalLabel;

  /// No description provided for @addAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get addAccountLabel;

  /// No description provided for @fromAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get fromAccountLabel;

  /// No description provided for @toAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get toAccountLabel;

  /// No description provided for @swapAccountsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Swap accounts'**
  String get swapAccountsTooltip;

  /// No description provided for @selectDifferentAccountError.
  ///
  /// In en, this message translates to:
  /// **'Please select a different destination account.'**
  String get selectDifferentAccountError;

  /// No description provided for @openCalculatorTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open calculator'**
  String get openCalculatorTooltip;

  /// No description provided for @closeCalculatorTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close calculator'**
  String get closeCalculatorTooltip;

  /// No description provided for @transactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get transactionTitle;

  /// No description provided for @saveAsTemplateLabel.
  ///
  /// In en, this message translates to:
  /// **'Save as Template'**
  String get saveAsTemplateLabel;

  /// No description provided for @expenseNameHint.
  ///
  /// In en, this message translates to:
  /// **'Expense name'**
  String get expenseNameHint;

  /// No description provided for @incomeNameHint.
  ///
  /// In en, this message translates to:
  /// **'Income name'**
  String get incomeNameHint;

  /// No description provided for @transferNameHint.
  ///
  /// In en, this message translates to:
  /// **'Transfer name'**
  String get transferNameHint;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionHint;

  /// No description provided for @templateSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Template saved successfully'**
  String get templateSavedSuccess;

  /// No description provided for @templateSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save template'**
  String get templateSaveFailed;

  /// No description provided for @lendOrBorrowLabel.
  ///
  /// In en, this message translates to:
  /// **'Lend or borrow'**
  String get lendOrBorrowLabel;

  /// No description provided for @selectLendOrBorrowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select lend or borrow'**
  String get selectLendOrBorrowSubtitle;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @keypadCalculatorTooltip.
  ///
  /// In en, this message translates to:
  /// **'Keypad calculator'**
  String get keypadCalculatorTooltip;

  /// No description provided for @keyboardTooltip.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get keyboardTooltip;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'gu', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
