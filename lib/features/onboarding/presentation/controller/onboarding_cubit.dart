import 'package:expens_manage/core/bootstrap/app_initializer.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/onboarding/presentation/controller/onboarding_state.dart';
import 'package:expens_manage/features/profiles/domain/repositories/profile_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Manages the first-launch essential onboarding setup and persists completion
/// without overwriting existing user data.
class OnboardingCubit extends Cubit<OnboardingState> {
  /// Creates an [OnboardingCubit].
  OnboardingCubit({
    required SharedPreferences preferences,
    required ProfileRepository profileRepository,
    required ActiveProfileCubit activeProfileCubit,
    required AccountRepository accountRepository,
    required CurrencyCubit currencyCubit,
    required SettingsCubit settingsCubit,
    required Talker talker,
  }) : _preferences = preferences,
       _profileRepository = profileRepository,
       _activeProfileCubit = activeProfileCubit,
       _accountRepository = accountRepository,
       _currencyCubit = currencyCubit,
       _settingsCubit = settingsCubit,
       _talker = talker,
       super(const OnboardingState());

  final SharedPreferences _preferences;
  final ProfileRepository _profileRepository;
  final ActiveProfileCubit _activeProfileCubit;
  final AccountRepository _accountRepository;
  final CurrencyCubit _currencyCubit;
  final SettingsCubit _settingsCubit;
  final Talker _talker;

  void goToSetup() => emit(state.copyWith(step: 1));

  void updateName(String value) =>
      emit(state.copyWith(name: value, clearError: true));

  void updateCurrency(String code) =>
      emit(state.copyWith(currencyCode: code, clearError: true));

  void updateMonthlyIncome(String value) => emit(
    state.copyWith(
      monthlyIncomeText: value,
      clearIncomeError: true,
      clearError: true,
    ),
  );

  void updateAccountName(String value) => emit(
    state.copyWith(
      accountName: value,
      clearAccountError: true,
      clearError: true,
    ),
  );

  /// Validates and persists essential setup preferences, then marks onboarding
  /// complete. Returns `true` when navigation to Home can proceed.
  Future<bool> completeOnboarding({bool skipOptional = false}) async {
    if (state.isSaving) {
      return false;
    }

    final trimmedAccount = state.accountName.trim();
    if (!skipOptional && trimmedAccount.isEmpty) {
      emit(
        state.copyWith(accountNameError: 'Primary account name is required.'),
      );
      return false;
    }

    int? parsedIncomeMinor;
    final rawIncome = state.monthlyIncomeText.trim();
    if (!skipOptional && rawIncome.isNotEmpty) {
      try {
        final digits = CurrencyFormatter.decimalDigitsFor(state.currencyCode);
        final minor = MoneyUtils.parseToMinorUnits(
          rawIncome,
          decimalDigits: digits,
        );
        if (minor <= 0) {
          emit(state.copyWith(incomeError: 'Enter an amount greater than 0.'));
          return false;
        }
        parsedIncomeMinor = minor;
      } catch (_) {
        emit(state.copyWith(incomeError: 'Enter a valid numeric amount.'));
        return false;
      }
    }

    emit(
      state.copyWith(
        isSaving: true,
        clearAccountError: true,
        clearIncomeError: true,
        clearError: true,
      ),
    );

    try {
      final currency = state.currencyCode.trim().toUpperCase().isEmpty
          ? AppInitializer.defaultCurrencyCode
          : state.currencyCode.trim().toUpperCase();
      final userName = skipOptional ? '' : state.name.trim();
      final finalAccountName = trimmedAccount.isEmpty ? 'Cash' : trimmedAccount;

      await _currencyCubit.setDefaultCurrency(currency);
      await _settingsCubit.setDefaultCurrency(currency);

      if (userName.isNotEmpty) {
        await _preferences.setString(AppStrings.profileNamePrefsKey, userName);
      }
      if (parsedIncomeMinor != null) {
        await _preferences.setInt(
          AppInitializer.monthlyIncomeMinorKey,
          parsedIncomeMinor,
        );
      }

      // Update the default Personal profile name & mainCurrency if present.
      final activeProfile = _activeProfileCubit.state.activeProfile;
      if (activeProfile != null) {
        final updatedProfile = activeProfile.copyWith(
          name: userName.isNotEmpty ? userName : activeProfile.name,
          mainCurrency: currency,
        );
        await _profileRepository.save(updatedProfile);
        await _activeProfileCubit.load();
      }

      // Update the primary Cash account name & currency without touching
      // any user-created accounts.
      final accounts = await _accountRepository.getAll(includeArchived: true);
      if (accounts.isNotEmpty) {
        final primary = accounts.first;
        if (primary.name != finalAccountName || primary.currency != currency) {
          await _accountRepository.save(
            primary.copyWith(name: finalAccountName, currency: currency),
          );
        }
      } else {
        // Fallback safety if no account existed yet.
        await _accountRepository.save(
          Account(
            uid: 'acc-primary-${DateTime.now().millisecondsSinceEpoch}',
            createdAt: DateTime.now().toUtc(),
            updatedAt: DateTime.now().toUtc(),
            syncStatus: activeProfile?.syncStatus ?? SyncStatus.pending,
            version: 1,
            deviceId: activeProfile?.deviceId ?? 'local',
            profileUid: activeProfile?.uid ?? '',
            name: finalAccountName,
            bankName: 'Wallet',
            type: AccountType.cash,
            currency: currency,
            openingBalanceMinor: 0,
            colorValue: 0xFF287A5B,
          ),
        );
      }

      await _preferences.setBool(AppInitializer.onboardingCompletedKey, true);
      _talker.info('Onboarding completed currency=$currency');
      if (!isClosed) {
        emit(state.copyWith(isSaving: false));
      }
      return true;
    } catch (error, stack) {
      _talker.handle(error, stack, 'OnboardingCubit.completeOnboarding');
      if (!isClosed) {
        emit(
          state.copyWith(
            isSaving: false,
            errorMessage: 'Unable to save setup preferences. Please try again.',
          ),
        );
      }
      return false;
    }
  }
}
