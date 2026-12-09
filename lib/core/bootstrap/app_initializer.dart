import 'package:expens_manage/core/notifications/notification_service.dart';
import 'package:expens_manage/features/accounts/data/services/account_seeder.dart';
import 'package:expens_manage/features/categories/data/services/category_seeder.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_cubit.dart';
import 'package:expens_manage/features/profiles/data/services/profile_migration_service.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Idempotent first-launch and upgrade initializer that establishes sensible
/// INR defaults, personal profile, Cash wallet, and default categories without
/// blocking the user behind a mandatory onboarding wizard.
class AppInitializer {
  /// Creates an [AppInitializer].
  const AppInitializer({
    required SharedPreferences preferences,
    required ProfileMigrationService profileMigrationService,
    required ActiveProfileCubit activeProfileCubit,
    required AccountSeeder accountSeeder,
    required CategorySeeder categorySeeder,
    NotificationService? notificationService,
    PermissionCubit? permissionCubit,
    CleanPreLoanTransactionsUseCase? cleanPreLoanTransactions,
    required Talker talker,
  }) : _preferences = preferences,
       _profileMigrationService = profileMigrationService,
       _activeProfileCubit = activeProfileCubit,
       _accountSeeder = accountSeeder,
       _categorySeeder = categorySeeder,
       _notificationService = notificationService,
       _permissionCubit = permissionCubit,
       _cleanPreLoanTransactions = cleanPreLoanTransactions,
       _talker = talker;

  /// SharedPreferences key marking that initial defaults were applied.
  static const String initializedKey = 'expens_manage_app_initialized_v1';

  /// SharedPreferences key marking that the user completed or skipped
  /// first-launch onboarding (or upgraded from an existing installation).
  static const String onboardingCompletedKey =
      'expens_manage_onboarding_completed_v1';

  /// SharedPreferences key for optional monthly income in minor units.
  static const String monthlyIncomeMinorKey =
      'expens_manage_monthly_income_minor_v1';

  /// Default ISO-4217 currency code for fresh installs.
  static const String defaultCurrencyCode = 'INR';

  final SharedPreferences _preferences;
  final ProfileMigrationService _profileMigrationService;
  final ActiveProfileCubit _activeProfileCubit;
  final AccountSeeder _accountSeeder;
  final CategorySeeder _categorySeeder;
  final NotificationService? _notificationService;
  final PermissionCubit? _permissionCubit;
  final CleanPreLoanTransactionsUseCase? _cleanPreLoanTransactions;
  final Talker _talker;

  /// Whether first-launch onboarding still needs to be shown.
  bool get needsOnboarding =>
      !(_preferences.getBool(onboardingCompletedKey) ?? false);

  /// Runs idempotent initialization steps in order.
  ///
  /// Existing user data and preferences are never overwritten.
  Future<void> initialize() async {
    // Detect existing installations / upgrades BEFORE seeding default keys so
    // upgrading users skip onboarding without losing or overwriting data.
    final hasExistingPrefs =
        (_preferences.getBool(initializedKey) ?? false) ||
        _preferences.containsKey(CurrencyCubit.defaultCurrencyKey);
    if (!_preferences.containsKey(onboardingCompletedKey) && hasExistingPrefs) {
      await _preferences.setBool(onboardingCompletedKey, true);
    }

    // 1. Seed default currency preference only if unset.
    if (!_preferences.containsKey(CurrencyCubit.defaultCurrencyKey)) {
      await _preferences.setString(
        CurrencyCubit.defaultCurrencyKey,
        defaultCurrencyCode,
      );
    }

    // 2. Ensure default Personal profile exists and migrate legacy records.
    await _profileMigrationService.migrateIfNeeded();

    // 3. Load active profile into ProfileScope and ActiveProfileCubit.
    await _activeProfileCubit.load();

    // 4. Ensure default Cash account exists (₹0 starting balance, INR).
    await _accountSeeder.seedIfNeeded();

    // 5. Ensure default income & expense categories are seeded.
    await _categorySeeder.seedIfNeeded();

    // 6. Remove any pre-loan historical EMI transactions from dashboard.
    final cleaned = await _cleanPreLoanTransactions?.call() ?? 0;
    if (cleaned > 0) {
      _talker.info('Cleaned pre-loan EMI transactions count=$cleaned');
    }

    // 7. Initialize notifications & permission status without requesting OS permissions.
    await _notificationService?.initialize();
    await _permissionCubit?.refreshStatus();

    // 7. Mark initialization complete only after all steps succeed.
    if (!(_preferences.getBool(initializedKey) ?? false)) {
      await _preferences.setBool(initializedKey, true);
    }
    _talker.info('AppInitializer completed successfully');
  }
}
