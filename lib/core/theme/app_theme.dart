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
      brightness: brightness,
      colorScheme: effectiveScheme,
      fontFamily: AppTextStyles.fontFamily,
      scaffoldBackgroundColor: bg,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: onSurface),
      primaryIconTheme: IconThemeData(color: onPrimaryColor),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primaryColor,
        selectionColor: primaryColor.withValues(alpha: 0.28),
        selectionHandleColor: primaryColor,
      ),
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
        titleTextStyle: textTheme.headlineLarge?.copyWith(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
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
        floatingLabelStyle: TextStyle(color: primaryColor),
        hintStyle: TextStyle(color: onSurfaceVariant),
        helperStyle: TextStyle(color: onSurfaceVariant),
        errorStyle: TextStyle(color: colors.expense),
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
          minimumSize: const Size(0, AppSpacing.buttonHeight),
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
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.buttonHeight),
          backgroundColor: surface,
          foregroundColor: primaryColor,
          elevation: 1,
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
          minimumSize: const Size(0, AppSpacing.buttonHeight),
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
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: onSurface,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: isLight
            ? const Color(0xFFD8CCC5)
            : const Color(0xFF3D342E),
        circularTrackColor: isLight
            ? const Color(0xFFD8CCC5)
            : const Color(0xFF3D342E),
      ),
      chipTheme: ChipThemeData(
        brightness: brightness,
        shape: const StadiumBorder(),
        side: WidgetStateBorderSide.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return BorderSide(color: primaryColor, width: 1.5);
          }
          return BorderSide(color: outlineVariant);
        }),
        backgroundColor: surface,
        disabledColor: field,
        selectedColor: primaryContainer,
        secondarySelectedColor: primaryContainer,
        checkmarkColor: onPrimaryContainer,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: onSurface,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: onSurfaceVariant),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.disabled)) {
            return onSurfaceVariant.withValues(alpha: 0.38);
          }
          if (states.contains(WidgetState.selected)) {
            return primaryColor;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll<Color>(onPrimaryColor),
        side: WidgetStateBorderSide.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return BorderSide(color: primaryColor, width: 2);
          }
          return BorderSide(color: onSurfaceVariant, width: 1.75);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.xs),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return primaryColor;
          }
          return onSurfaceVariant;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return onPrimaryColor;
          }
          return onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return primaryColor;
          }
          return surfaceHigh;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return primaryColor;
          }
          return outlineVariant;
        }),
      ),
      listTileTheme: ListTileThemeData(
        textColor: onSurface,
        iconColor: onSurfaceVariant,
        titleTextStyle: textTheme.bodyLarge?.copyWith(
          color: onSurface,
          fontWeight: FontWeight.w500,
        ),
        subtitleTextStyle: textTheme.bodySmall?.copyWith(
          color: onSurfaceVariant,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((
          Set<WidgetState> states,
        ) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? onPrimaryContainer : onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((
          Set<WidgetState> states,
        ) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected ? onPrimaryContainer : onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: textTheme.bodyMedium?.copyWith(color: onSurface),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll<Color>(surface),
        ),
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
