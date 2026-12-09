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
