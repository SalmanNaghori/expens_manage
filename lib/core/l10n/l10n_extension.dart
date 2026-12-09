import 'package:expens_manage/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// Extension for convenient access to [AppLocalizations].
extension AppLocalizationsX on BuildContext {
  /// Returns the nearest [AppLocalizations] instance.
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
