import 'package:expens_manage/l10n/app_localizations.dart';
import 'package:expens_manage/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';

/// Extension for convenient access to [AppLocalizations].
extension AppLocalizationsX on BuildContext {
  /// Returns the nearest [AppLocalizations] instance, defaulting to [AppLocalizationsEn] if unprovided.
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? AppLocalizationsEn();
}
