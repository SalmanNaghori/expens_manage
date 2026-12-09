import 'package:expens_manage/features/settings/presentation/controller/settings_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Manages user preferences (theme mode, default currency, locale, hidden debug logs).
class SettingsCubit extends Cubit<SettingsState> {
  /// Creates a [SettingsCubit].
  SettingsCubit({
    required SharedPreferences preferences,
    required Talker talker,
  }) : _preferences = preferences,
       _talker = talker,
       super(
         SettingsState(
           themeMode: _readThemeMode(preferences),
           defaultCurrency: preferences.getString(_currencyKey) ?? 'INR',
           localeCode: preferences.getString(_localeKey) ?? 'system',
           debugLogsUnlocked: preferences.getBool(_debugLogsKey) ?? false,
         ),
       );

  static const String _themeModeKey = 'expens_manage_theme_mode';
  static const String _currencyKey = 'expens_manage_default_currency';
  static const String _localeKey = 'expens_manage_locale_code';
  static const String _debugLogsKey = 'expens_manage_debug_logs_unlocked';

  final SharedPreferences _preferences;
  final Talker _talker;

  static ThemeMode _readThemeMode(SharedPreferences prefs) {
    final raw = prefs.getString(_themeModeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  /// Updates and persists [themeMode].
  Future<void> setThemeMode(ThemeMode themeMode) async {
    await _preferences.setString(_themeModeKey, themeMode.name);
    _talker.info('Updated themeMode=${themeMode.name}');
    if (!isClosed) {
      emit(state.copyWith(themeMode: themeMode));
    }
  }

  /// Updates and persists [currency].
  Future<void> setDefaultCurrency(String currency) async {
    final normalized = currency.trim().toUpperCase();
    if (normalized.isEmpty) {
      return;
    }
    await _preferences.setString(_currencyKey, normalized);
    _talker.info('Updated defaultCurrency=$normalized');
    if (!isClosed) {
      emit(state.copyWith(defaultCurrency: normalized));
    }
  }

  /// Updates and persists [localeCode].
  Future<void> setLocaleCode(String code) async {
    await _preferences.setString(_localeKey, code);
    _talker.info('Updated localeCode=$code');
    if (!isClosed) {
      emit(state.copyWith(localeCode: code));
    }
  }

  /// Unlocks the hidden Debug Logs entry.
  Future<void> unlockDebugLogs() async {
    await _preferences.setBool(_debugLogsKey, true);
    _talker.info('Debug logs unlocked');
    if (!isClosed) {
      emit(state.copyWith(debugLogsUnlocked: true));
    }
  }
}
