import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Backward-compatible facade over [AppColors] and [AppSpacing].
@Deprecated('Use AppSpacing and AppColors directly.')
abstract final class AppTokens {
  /// Seed color used when Android dynamic color is unavailable.
  static const Color seedColor = AppColors.seed;

  /// Spacing scale (in logical pixels).
  static const double spaceXs = AppSpacing.xs;
  static const double spaceSm = AppSpacing.sm;
  static const double spaceMd = AppSpacing.md;
  static const double spaceLg = AppSpacing.lg;
  static const double spaceXl = AppSpacing.xl;

  /// Corner radii.
  static const double radiusSm = AppSpacing.radiusSm;
  static const double radiusMd = AppSpacing.radiusMd;
  static const double radiusLg = AppSpacing.radiusLg;
}
