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
  static const Color seed = Color(0xFF8F4C32);

  /// Warm peach-sand primary surface (light).
  static const Color warmSurfaceLight = Color(0xFFFFF7F5);

  /// Warm peach-cream background (light).
  static const Color warmBgLight = Color(0xFFFCEBE4);

  /// Warm espresso background (dark).
  static const Color warmBgDark = Color(0xFF1A120F);

  /// Warm elevated dark surface.
  static const Color warmSurfaceDark = Color(0xFF231915);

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
    income: Color(0xFF15803D),
    expense: Color(0xFFBE123C),
    transfer: Color(0xFF2563EB),
    warning: Color(0xFFB45309),
    heroStart: Color(0xFF2B2420),
    heroEnd: Color(0xFF1C1715),
  );

  /// Warm charcoal dark theme semantic colors.
  static const AppColors dark = AppColors(
    income: Color(0xFF4ADE80),
    expense: Color(0xFFFB7185),
    transfer: Color(0xFF7DB4FF),
    warning: Color(0xFFFBBF24),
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

  /// Returns the active [AppSurfaces] extension.
  AppSurfaces get surfaces =>
      Theme.of(this).extension<AppSurfaces>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppSurfaces.dark
          : AppSurfaces.light);
}

/// ThemeExtension exposing surface tones from the Terracotta Sand design system.
@immutable
class AppSurfaces extends ThemeExtension<AppSurfaces> {
  /// Creates an [AppSurfaces].
  const AppSurfaces({
    required this.container,
    required this.containerHigh,
    required this.fieldInner,
    required this.card,
    required this.primaryTint,
    required this.iconCircle,
    required this.primaryDeep,
    required this.textMuted,
    required this.divider,
    required this.cardBorder,
  });

  final Color container;
  final Color containerHigh;
  final Color fieldInner;
  final Color card;
  final Color primaryTint;
  final Color iconCircle;
  final Color primaryDeep;
  final Color textMuted;
  final Color divider;
  final Color cardBorder;

  static const AppSurfaces light = AppSurfaces(
    container: Color(0xFFF1E0D9),
    containerHigh: Color(0xFFEFDED7),
    fieldInner: Color(0xFFF1E0D9),
    card: Color(0xFFFFF7F5),
    primaryTint: Color(0xFFF3DCD2),
    iconCircle: Color(0xFFECD4CA),
    primaryDeep: Color(0xFF733922),
    textMuted: Color(0xFF6F5A51),
    divider: Color(0xFFE4CFC7),
    cardBorder: Color(0xFFF2E4DE),
  );

  static const AppSurfaces dark = AppSurfaces(
    container: Color(0xFF2A1E1A),
    containerHigh: Color(0xFF332520),
    fieldInner: Color(0xFF2A1E1A),
    card: Color(0xFF231915),
    primaryTint: Color(0xFF3E261E),
    iconCircle: Color(0xFF462C23),
    primaryDeep: Color(0xFFF0B3A2),
    textMuted: Color(0xFFB9A59D),
    divider: Color(0xFF3F302A),
    cardBorder: Color(0xFF352822),
  );

  @override
  AppSurfaces copyWith({
    Color? container,
    Color? containerHigh,
    Color? fieldInner,
    Color? card,
    Color? primaryTint,
    Color? iconCircle,
    Color? primaryDeep,
    Color? textMuted,
    Color? divider,
    Color? cardBorder,
  }) {
    return AppSurfaces(
      container: container ?? this.container,
      containerHigh: containerHigh ?? this.containerHigh,
      fieldInner: fieldInner ?? this.fieldInner,
      card: card ?? this.card,
      primaryTint: primaryTint ?? this.primaryTint,
      iconCircle: iconCircle ?? this.iconCircle,
      primaryDeep: primaryDeep ?? this.primaryDeep,
      textMuted: textMuted ?? this.textMuted,
      divider: divider ?? this.divider,
      cardBorder: cardBorder ?? this.cardBorder,
    );
  }

  @override
  AppSurfaces lerp(ThemeExtension<AppSurfaces>? other, double t) {
    if (other is! AppSurfaces) return this;
    return AppSurfaces(
      container: Color.lerp(container, other.container, t)!,
      containerHigh: Color.lerp(containerHigh, other.containerHigh, t)!,
      fieldInner: Color.lerp(fieldInner, other.fieldInner, t)!,
      card: Color.lerp(card, other.card, t)!,
      primaryTint: Color.lerp(primaryTint, other.primaryTint, t)!,
      iconCircle: Color.lerp(iconCircle, other.iconCircle, t)!,
      primaryDeep: Color.lerp(primaryDeep, other.primaryDeep, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
    );
  }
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
