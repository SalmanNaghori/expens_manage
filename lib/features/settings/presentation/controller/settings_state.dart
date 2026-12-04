import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// State for [SettingsCubit].
class SettingsState extends Equatable {
  /// Creates a [SettingsState].
  const SettingsState({
    required this.themeMode,
    required this.defaultCurrency,
    this.debugLogsUnlocked = false,
  });

  /// Active Material theme mode.
  final ThemeMode themeMode;

  /// Default ISO-4217 currency code.
  final String defaultCurrency;

  /// Whether the hidden Debug Logs entry has been unlocked.
  final bool debugLogsUnlocked;

  SettingsState copyWith({
    ThemeMode? themeMode,
    String? defaultCurrency,
    bool? debugLogsUnlocked,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      debugLogsUnlocked: debugLogsUnlocked ?? this.debugLogsUnlocked,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    themeMode,
    defaultCurrency,
    debugLogsUnlocked,
  ];
}
