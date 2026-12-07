import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Typography scale built on Nunito with tabular figures for monetary amounts.
abstract final class AppTextStyles {
  static const List<FontFeature> _tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Font family name from `google_fonts` (Nunito).
  static String? get fontFamily {
    try {
      return GoogleFonts.nunito().fontFamily;
    } catch (_) {
      return null;
    }
  }

  /// Builds the Material 3 [TextTheme] for [colorScheme].
  static TextTheme buildTextTheme(ColorScheme colorScheme) {
    final base = ThemeData(
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
    ).textTheme;
    final family = fontFamily;

    return base
        .copyWith(
          displayLarge: base.displayLarge?.copyWith(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            fontFeatures: _tabularFigures,
          ),
          displayMedium: base.displayMedium?.copyWith(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            fontFeatures: _tabularFigures,
          ),
          displaySmall: base.displaySmall?.copyWith(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            fontFeatures: _tabularFigures,
          ),
          headlineLarge: base.headlineLarge?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
          headlineMedium: base.headlineMedium?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
          headlineSmall: base.headlineSmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          titleLarge: base.titleLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          titleMedium: base.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
          titleSmall: base.titleSmall?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: base.bodyLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          bodyMedium: base.bodyMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          bodySmall: base.bodySmall?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: colorScheme.onSurfaceVariant,
          ),
          labelLarge: base.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          labelMedium: base.labelMedium?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          labelSmall: base.labelSmall?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurfaceVariant,
          ),
        )
        .apply(
          fontFamily: family,
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        );
  }

  /// Display amount style (32 / w800 / tabular figures).
  static TextStyle displayAmount(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: AppDimens.sp32,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.6,
      fontFeatures: _tabularFigures,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    );
  }

  /// Title amount style (18 / w700 / tabular figures).
  static TextStyle titleAmount(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: AppDimens.sp18,
      fontWeight: FontWeight.w700,
      fontFeatures: _tabularFigures,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    );
  }

  /// Large hero balance amount style.
  static TextStyle amountHero(BuildContext context, {Color? color}) =>
      displayAmount(context, color: color);

  /// Medium card/summary amount style.
  static TextStyle amountMedium(BuildContext context, {Color? color}) =>
      titleAmount(context, color: color);

  /// Compact list row amount style.
  static TextStyle amountSmall(BuildContext context, {Color? color}) {
    final base = Theme.of(context).textTheme.titleSmall;
    return (base ?? const TextStyle(fontSize: AppDimens.sp15)).copyWith(
      fontFamily: fontFamily,
      fontWeight: FontWeight.w700,
      fontFeatures: _tabularFigures,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    );
  }
}
