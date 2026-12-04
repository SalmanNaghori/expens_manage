import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Rounded tonal surface card with consistent padding, subtle hairline border,
/// and optional tap handler.
class AppCard extends StatelessWidget {
  /// Creates an [AppCard].
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.margin,
    this.radius = AppSpacing.radiusLg,
    this.color,
    this.gradient,
    this.onTap,
    this.borderColor,
    this.showBorder = true,
  });

  /// Card content.
  final Widget child;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  /// Optional outer margin.
  final EdgeInsetsGeometry? margin;

  /// Corner radius (default 20).
  final double radius;

  /// Optional solid background color override.
  final Color? color;

  /// Optional gradient background.
  final Gradient? gradient;

  /// Optional tap callback.
  final VoidCallback? onTap;

  /// Optional border color override.
  final Color? borderColor;

  /// Whether to render a subtle 1px hairline border when [gradient] is `null`.
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final resolvedBorder =
        borderColor ??
        scheme.outlineVariant.withValues(alpha: isDark ? 0.28 : 0.35);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: gradient == null && showBorder
          ? BorderSide(color: resolvedBorder)
          : BorderSide.none,
    );

    final inner = Padding(padding: padding, child: child);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? scheme.surfaceContainerLow) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap != null ? InkWell(onTap: onTap, child: inner) : inner,
      ),
    );
  }
}
