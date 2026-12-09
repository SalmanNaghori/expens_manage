import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Centralized [BuildContext] typography extensions reading directly from
/// active [ThemeData] / [ColorScheme].
extension AppTypographyContext on BuildContext {
  /// Theme color scheme shortcut.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Global TextTheme shortcut.
  TextTheme get textTheme => Theme.of(this).textTheme;

  String? get _family => AppTextStyles.fontFamily;

  static const List<FontFeature> _tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  TextStyle get fontRegular12 => TextStyle(
    fontFamily: _family,
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w400,
    color: colorScheme.onSurface,
  );

  TextStyle get fontRegular14 => TextStyle(
    fontFamily: _family,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: colorScheme.onSurface,
  );

  TextStyle get fontRegular16 => TextStyle(
    fontFamily: _family,
    fontSize: 16,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: colorScheme.onSurface,
  );

  TextStyle get fontMedium12 => TextStyle(
    fontFamily: _family,
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: colorScheme.onSurface,
  );

  TextStyle get fontMedium14 => TextStyle(
    fontFamily: _family,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: colorScheme.onSurface,
  );

  TextStyle get fontMedium16 => TextStyle(
    fontFamily: _family,
    fontSize: 16,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: colorScheme.onSurface,
  );

  TextStyle get fontSemiBold14 => TextStyle(
    fontFamily: _family,
    fontSize: 14,
    height: 1.35,
    fontWeight: FontWeight.w600,
    color: colorScheme.onSurface,
  );

  TextStyle get fontSemiBold16 => TextStyle(
    fontFamily: _family,
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w600,
    color: colorScheme.onSurface,
  );

  TextStyle get fontSemiBold18 => TextStyle(
    fontFamily: _family,
    fontSize: 18,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: colorScheme.onSurface,
  );

  TextStyle get fontBold12 => TextStyle(
    fontFamily: _family,
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w700,
    color: colorScheme.onSurface,
  );

  TextStyle get fontBold14 => TextStyle(
    fontFamily: _family,
    fontSize: 14,
    height: 1.35,
    fontWeight: FontWeight.w700,
    color: colorScheme.onSurface,
  );

  TextStyle get fontBold16 => TextStyle(
    fontFamily: _family,
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w700,
    color: colorScheme.onSurface,
  );

  TextStyle get fontBold18 => TextStyle(
    fontFamily: _family,
    fontSize: 18,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: colorScheme.onSurface,
  );

  TextStyle get fontBold20 => TextStyle(
    fontFamily: _family,
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: colorScheme.onSurface,
  );

  TextStyle get fontBold24 => TextStyle(
    fontFamily: _family,
    fontSize: 24,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: colorScheme.onSurface,
  );

  TextStyle get fontBold28 => TextStyle(
    fontFamily: _family,
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w800,
    color: colorScheme.onSurface,
  );

  TextStyle get fontBold32 => TextStyle(
    fontFamily: _family,
    fontSize: 32,
    height: 1.12,
    fontWeight: FontWeight.w800,
    color: colorScheme.onSurface,
  );

  TextStyle get fontAmount14 =>
      fontBold18.copyWith(fontSize: 14, fontFeatures: _tabularFigures);

  TextStyle get fontAmount18 =>
      fontBold18.copyWith(fontFeatures: _tabularFigures);

  TextStyle get fontAmount32 =>
      fontBold32.copyWith(letterSpacing: -0.6, fontFeatures: _tabularFigures);
}
