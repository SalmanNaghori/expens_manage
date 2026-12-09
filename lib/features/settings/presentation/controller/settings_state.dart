import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// State for [SettingsCubit].
class SettingsState extends Equatable {
  /// Creates a [SettingsState].
  const SettingsState({
    required this.themeMode,
    required this.defaultCurrency,
    this.localeCode = 'system',
    this.debugLogsUnlocked = false,
  });

  /// Active Material theme mode.
  final ThemeMode themeMode;

  /// Default ISO-4217 currency code.
  final String defaultCurrency;

  /// Active locale code ('system', 'en', 'hi', 'gu').
  final String localeCode;

  /// Whether the hidden Debug Logs entry has been unlocked.
  final bool debugLogsUnlocked;

  SettingsState copyWith({
    ThemeMode? themeMode,
    String? defaultCurrency,
    String? localeCode,
    bool? debugLogsUnlocked,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      localeCode: localeCode ?? this.localeCode,
      debugLogsUnlocked: debugLogsUnlocked ?? this.debugLogsUnlocked,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    themeMode,
    defaultCurrency,
    localeCode,
    debugLogsUnlocked,
  ];
}
