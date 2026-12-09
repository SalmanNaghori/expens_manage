import 'dart:math' as math;

import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:material_ui/material_ui.dart';

/// Consistent spacing, corner radius, and component dimension constants backed
/// by [AppDimens].
abstract final class AppSpacing {
  static const double xs = AppDimens.s4;
  static const double xxs = AppDimens.s6;
  static const double sm = AppDimens.s8;
  static const double ms = AppDimens.s12;
  static const double md = AppDimens.s16;
  static const double ml = AppDimens.s20;
  static const double lg = AppDimens.s24;
  static const double xl = AppDimens.s32;

  static const double radiusSm = AppDimens.r12;
  static const double radiusMd = AppDimens.r16;
  static const double radiusLg = AppDimens.r20;
  static const double radiusXl = AppDimens.r24;
  static const double radiusSheet = AppDimens.r28;

  static const double buttonHeight = AppDimens.buttonHeight;
  static const double bottomBarHeight = AppDimens.bottomBarHeight;
  static const double centerFabSize = AppDimens.centerFabSize;
  static const double centerFabOffsetY = AppDimens.centerFabOffsetY;
  static const double quickActionSize = AppDimens.quickActionSize;
  static const double pillTabHeight = AppDimens.pillTabHeight;
  static const double avatarSize = AppDimens.avatarLg;

  static const double iconSm = AppDimens.iconSm;
  static const double iconMd = AppDimens.iconMd;
  static const double iconLg = AppDimens.iconLg;

  static const double bottomBarClearance = AppDimens.bottomBarClearance;

  /// Bottom scroll clearance for tabs hosted inside the floating shell bar,
  /// accounting for Android 15 3-button / gesture navigation insets.
  static double shellBottomClearance(BuildContext context) =>
      math.max(bottomBarClearance, MediaQuery.paddingOf(context).bottom + md);

  /// Bottom padding for modal bottom sheets so action buttons stay above both
  /// the soft keyboard and the system navigation bar.
  static double sheetBottomPadding(BuildContext context) =>
      math.max(
        MediaQuery.viewInsetsOf(context).bottom,
        MediaQuery.paddingOf(context).bottom,
      ) +
      lg;
}

/// Centralized [BuildContext] spacing, radius, and icon dimensions extension.
extension AppContextDimensions on BuildContext {
  double get spacing4 => AppSpacing.xs;
  double get spacing8 => AppSpacing.sm;
  double get spacing12 => AppSpacing.ms;
  double get spacing16 => AppSpacing.md;
  double get spacing20 => AppSpacing.ml;
  double get spacing24 => AppSpacing.lg;
  double get spacing32 => AppSpacing.xl;

  double get radius8 => AppDimens.s8;
  double get radius12 => AppSpacing.radiusSm;
  double get radius16 => AppSpacing.radiusMd;
  double get radius20 => AppSpacing.radiusLg;
  double get radius24 => AppSpacing.radiusXl;

  double get iconSize16 => AppDimens.iconSm;
  double get iconSize20 => AppDimens.iconMd;
  double get iconSize24 => AppDimens.iconLg;

  EdgeInsets get pagePadding => const EdgeInsets.all(AppSpacing.md);
  EdgeInsets get cardPadding => const EdgeInsets.all(AppSpacing.md);
  double get sectionSpacing => AppSpacing.lg;
}
