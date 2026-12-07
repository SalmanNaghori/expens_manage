import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 warm neutral light and dark theme definitions for Expense Manager.
abstract final class AppTheme {
  /// Primary seed color.
  static const Color seed = AppColors.seed;

  /// Builds the Material 3 light theme.
  static ThemeData light({ColorScheme? dynamicColorScheme}) =>
      _build(Brightness.light, AppColors.light, dynamicColorScheme);

  /// Builds the Material 3 dark theme.
  static ThemeData dark({ColorScheme? dynamicColorScheme}) =>
      _build(Brightness.dark, AppColors.dark, dynamicColorScheme);

  static ThemeData _build(
    Brightness brightness,
    AppColors colors,
    ColorScheme? dynamicColorScheme,
  ) {
    final isLight = brightness == Brightness.light;
    final scheme =
        dynamicColorScheme ??
        ColorScheme.fromSeed(seedColor: seed, brightness: brightness);

    final bg = isLight ? const Color(0xFFE8DFDA) : const Color(0xFF161311);
    final surface = isLight ? const Color(0xFFF6F1ED) : const Color(0xFF211C19);
    final field = isLight ? const Color(0xFFEFE7E2) : const Color(0xFF2A2420);
    final surfaceHigh = isLight
        ? const Color(0xFFE1D6CF)
        : const Color(0xFF332C27);
    final onSurface = isLight
        ? const Color(0xFF171412)
        : const Color(0xFFF4EFEA);
    final onSurfaceVariant = isLight
        ? const Color(0xFF6B625D)
        : const Color(0xFFB0A59E);
    final outlineVariant = isLight
        ? const Color(0xFFDCD3CD)
        : const Color(0xFF3A322D);

    final primaryColor = isLight
        ? const Color(0xFFC77C69)
        : const Color(0xFFD98C7A);
    final onPrimaryColor = isLight
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF171412);
    final primaryContainer = isLight
        ? const Color(0xFFF7E8E4)
        : const Color(0xFF4A2A22);
    final onPrimaryContainer = isLight
        ? const Color(0xFF3E1D15)
        : const Color(0xFFFADAD3);

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: const Color(0x00000000),
      statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
      statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: const Color(0x00000000),
      systemNavigationBarIconBrightness: isLight
          ? Brightness.dark
          : Brightness.light,
      systemNavigationBarContrastEnforced: false,
    );

    final effectiveScheme = scheme.copyWith(
      primary: primaryColor,
      onPrimary: onPrimaryColor,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: colors.transfer,
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: isLight
          ? const Color(0xFFE8EEF3)
          : const Color(0xFF2B3A48),
      onSecondaryContainer: isLight
          ? const Color(0xFF1E2B37)
          : const Color(0xFFD0E1F0),
      tertiary: colors.income,
      onTertiary: const Color(0xFFFFFFFF),
      tertiaryContainer: isLight
          ? const Color(0xFFE2F2EA)
          : const Color(0xFF1B422F),
      onTertiaryContainer: isLight
          ? const Color(0xFF143825)
          : const Color(0xFFC2E8D5),
      error: colors.expense,
      onError: const Color(0xFFFFFFFF),
      errorContainer: isLight
          ? const Color(0xFFFCEBE8)
          : const Color(0xFF5A251B),
      onErrorContainer: isLight
          ? const Color(0xFF4A1910)
          : const Color(0xFFFADAD3),
      surface: bg,
      surfaceContainerLow: surface,
      surfaceContainer: field,
      surfaceContainerHigh: surfaceHigh,
      surfaceContainerHighest: isLight
          ? const Color(0xFFD8CCC5)
          : const Color(0xFF3D342E),
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      outline: isLight ? const Color(0xFFBDB3AC) : const Color(0xFF756A63),
      outlineVariant: outlineVariant,
    );

    final textTheme = AppTextStyles.buildTextTheme(effectiveScheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: effectiveScheme,
      scaffoldBackgroundColor: bg,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[colors],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlayStyle,
        foregroundColor: onSurface,
        iconTheme: IconThemeData(color: onSurface),
        actionsIconTheme: IconThemeData(color: onSurface),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: BorderSide(color: outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: field,
        labelStyle: TextStyle(color: onSurfaceVariant),
        hintStyle: TextStyle(color: onSurfaceVariant),
        prefixIconColor: onSurfaceVariant,
        suffixIconColor: onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          backgroundColor: primaryColor,
          foregroundColor: onPrimaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          foregroundColor: onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          side: BorderSide(color: outlineVariant),
          textStyle: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: outlineVariant),
        backgroundColor: surface,
        disabledColor: field,
        selectedColor: primaryContainer,
        secondarySelectedColor: primaryContainer,
        labelStyle: textTheme.labelMedium?.copyWith(color: onSurface),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: onPrimaryContainer,
        ),
        iconTheme: IconThemeData(color: onSurfaceVariant),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: primaryContainer,
          selectedForegroundColor: onPrimaryContainer,
          foregroundColor: onSurfaceVariant,
          side: BorderSide(color: outlineVariant),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primaryColor,
        unselectedLabelColor: onSurfaceVariant,
        indicatorColor: primaryColor,
        dividerColor: outlineVariant,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: true,
        backgroundColor: surface,
        dragHandleColor: onSurfaceVariant,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusSheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: onSurface,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: onSurfaceVariant,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        textStyle: textTheme.bodyMedium?.copyWith(color: onSurface),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: onPrimaryColor,
        elevation: 2,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isLight
            ? const Color(0xFF211C19)
            : const Color(0xFFF6F1ED),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isLight ? const Color(0xFFF4EFEA) : const Color(0xFF171412),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
      ),
      dividerTheme: DividerThemeData(color: outlineVariant, space: 1),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
    );
  }
}
