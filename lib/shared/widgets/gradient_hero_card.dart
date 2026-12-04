import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Hero gradient card using `context.appColors.heroStart -> heroEnd` with
/// subtle decorative glass accents.
class GradientHeroCard extends StatelessWidget {
  /// Creates a [GradientHeroCard].
  const GradientHeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppSpacing.radiusXl,
    this.onTap,
  });

  /// Inner content.
  final Widget child;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  /// Corner radius.
  final double radius;

  /// Optional tap callback.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );

    final inner = Stack(
      children: <Widget>[
        Positioned(
          right: -AppDimens.s32,
          top: -AppDimens.s32,
          child: Container(
            width: AppDimens.budgetCardWidth,
            height: AppDimens.budgetCardWidth,
            decoration: const BoxDecoration(
              color: AppColors.heroDecor,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          right: AppDimens.s24,
          bottom: -AppDimens.s32 - AppDimens.s16,
          child: Container(
            width: AppDimens.emptyBadgeSize,
            height: AppDimens.emptyBadgeSize,
            decoration: const BoxDecoration(
              color: AppColors.heroDecor,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Padding(padding: padding, child: child),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[appColors.heroStart, appColors.heroEnd],
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppDimens.shadowBlur,
            offset: Offset(0, AppDimens.shadowOffsetY),
          ),
        ],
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

/// Tonal pill status chip with a colored status dot.
class StatusChip extends StatelessWidget {
  /// Creates a [StatusChip].
  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    this.onTap,
  });

  /// Chip text.
  final String label;

  /// Accent color for the dot and text.
  final Color color;

  /// Optional tap callback.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.ms,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSheet),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: AppDimens.dotSm,
            height: AppDimens.dotSm,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return content;
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSheet),
      child: content,
    );
  }
}
