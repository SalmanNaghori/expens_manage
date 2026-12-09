import 'package:material_ui/material_ui.dart';

/// Semantic financial & warm neutral brand colors exposed via [ThemeExtension].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  /// Creates an [AppColors] instance.
  const AppColors({
    required this.income,
    required this.expense,
    required this.transfer,
    required this.warning,
    required this.heroStart,
    required this.heroEnd,
  });

  /// Primary brand seed color (terracotta accent).
  static const Color seed = Color(0xFFC77C69);

  /// Warm off-white primary surface (light).
  static const Color warmSurfaceLight = Color(0xFFF6F1ED);

  /// Warm greige background (light).
  static const Color warmBgLight = Color(0xFFE8DFDA);

  /// Warm charcoal background (dark).
  static const Color warmBgDark = Color(0xFF161311);

  /// Warm elevated dark surface.
  static const Color warmSurfaceDark = Color(0xFF211C19);

  /// Color used for text/icons on dark hero cards.
  static const Color onHero = Color(0xFFFFFFFF);

  /// Muted secondary text color on dark hero cards.
  static const Color onHeroMuted = Color(0xCCF6F1ED);

  /// Subtle translucent pill overlay on dark hero cards.
  static const Color heroOverlay = Color(0x24FFFFFF);

  /// Decorative accent tint on dark hero cards.
  static const Color heroDecor = Color(0x14FFFFFF);

  /// Subtle shadow tint for floating bars.
  static const Color shadow = Color(0x14171412);

  /// Subtle card shadow tint.
  static const Color cardShadow = Color(0x0A171412);

  /// Positive / income icon tint on dark hero cards.
  static const Color heroIncomeIcon = Color(0xFF7ED4A8);

  /// Negative / expense icon tint on dark hero cards.
  static const Color heroExpenseIcon = Color(0xFFF0A290);

  /// Translucent shimmer highlight color.
  static const Color shimmerHighlight = Color(0x40FFFFFF);

  /// Calculates a high-contrast foreground color (dark charcoal or white)
  /// for a given background color [bg].
  static Color onColor(Color bg) {
    return bg.computeLuminance() > 0.45
        ? const Color(0xFF171412)
        : const Color(0xFFFFFFFF);
  }

  /// Safely resolves a stored ARGB integer [colorValue] into a fully-opaque Flutter
  /// [Color], defaulting to [fallback] if [colorValue] is null or 0.
  static Color resolveColor(int? colorValue, {Color fallback = seed}) {
    if (colorValue == null || colorValue == 0) {
      return fallback;
    }
    final val = (colorValue & 0xFF000000) == 0
        ? (colorValue | 0xFF000000)
        : colorValue;
    return Color(val);
  }

  /// Derives a readable presentation accent from [base] for the active
  /// [brightness] without altering the persisted category color.
  static Color adaptiveAccent(Color base, Brightness brightness) {
    final luminance = base.computeLuminance();
    final hsl = HSLColor.fromColor(base);
    if (brightness == Brightness.dark && luminance < 0.18) {
      return hsl.withLightness(0.62).toColor();
    }
    if (brightness == Brightness.light && luminance > 0.72) {
      return hsl.withLightness(0.36).toColor();
    }
    return base;
  }

  /// Positive / income color (sage green).
  final Color income;

  /// Negative / expense color (terracotta).
  final Color expense;

  /// Transfer color (muted slate).
  final Color transfer;

  /// Warning / alert color (muted mustard).
  final Color warning;

  /// Tonal hero card gradient start color.
  final Color heroStart;

  /// Tonal hero card gradient end color.
  final Color heroEnd;

  /// Warm neutral light theme semantic colors.
  static const AppColors light = AppColors(
    income: Color(0xFF4A9B74),
    expense: Color(0xFFC77C69),
    transfer: Color(0xFF65819A),
    warning: Color(0xFFB99A70),
    heroStart: Color(0xFF2B2420),
    heroEnd: Color(0xFF1C1715),
  );

  /// Warm charcoal dark theme semantic colors.
  static const AppColors dark = AppColors(
    income: Color(0xFF65B78F),
    expense: Color(0xFFD98C7A),
    transfer: Color(0xFF87A8C4),
    warning: Color(0xFFCCA97B),
    heroStart: Color(0xFF2A2420),
    heroEnd: Color(0xFF1D1816),
  );

  @override
  AppColors copyWith({
    Color? income,
    Color? expense,
    Color? transfer,
    Color? warning,
    Color? heroStart,
    Color? heroEnd,
  }) {
    return AppColors(
      income: income ?? this.income,
      expense: expense ?? this.expense,
      transfer: transfer ?? this.transfer,
      warning: warning ?? this.warning,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      transfer: Color.lerp(transfer, other.transfer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
    );
  }
}

/// Convenience accessor for [AppColors] from [BuildContext].
extension AppColorsX on BuildContext {
  /// Returns the active [AppColors] extension, falling back to light/dark
  /// defaults if not present on the theme.
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppColors.dark
          : AppColors.light);
}

/// 10-color warm category & chart palette for light and dark themes.
abstract final class AppChartPalette {
  /// Light theme warm category palette.
  static const List<Color> light = <Color>[
    Color(0xFFC77C69), // terracotta
    Color(0xFF65B78F), // sage green
    Color(0xFFB99A70), // muted mustard
    Color(0xFFB77D9C), // dusty pink
    Color(0xFF65819A), // slate blue
    Color(0xFFC98A5B), // warm ochre
    Color(0xFF7C9A6D), // olive
    Color(0xFF8F6D8A), // muted plum
    Color(0xFFA86454), // clay
    Color(0xFF5C534E), // warm charcoal
  ];

  /// Dark theme warm category palette.
  static const List<Color> dark = <Color>[
    Color(0xFFD98C7A),
    Color(0xFF65B78F),
    Color(0xFFCCA97B),
    Color(0xFFC891AE),
    Color(0xFF87A8C4),
    Color(0xFFD99E72),
    Color(0xFF93B383),
    Color(0xFFA988A4),
    Color(0xFFBD7B6B),
    Color(0xFF9E948E),
  ];

  /// Returns the brightness-appropriate palette.
  static List<Color> of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
