import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/font_awesome_icon_resolver.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Shared, reusable category selection chip component adhering to Section 52 specs:
/// - Unselected: Font Awesome icon and text rendered in the saved category color
///   over a neutral theme-aware background.
/// - Selected: Smooth animated transition to saved category color background with
///   both icon and text turning white.
class CategorySelectionChip extends StatelessWidget {
  /// Creates a [CategorySelectionChip].
  const CategorySelectionChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
    this.compact = false,
  });

  /// Category entity.
  final Category category;

  /// Whether this category chip is selected.
  final bool isSelected;

  /// Callback when tapped.
  final VoidCallback onTap;

  /// Whether to use compact padding.
  final bool compact;

  /// Resolves the saved category color with fallback.
  static Color resolveColor(Category category, Color defaultColor) {
    return AppColors.resolveColor(category.colorValue, fallback: defaultColor);
  }

  /// Calculates an effective selected background color that guarantees
  /// high-contrast readability for white foreground content on very light category colors.
  static Color getEffectiveSelectedBackground(Color catColor) {
    if (catColor.computeLuminance() > 0.70) {
      return Color.alphaBlend(Colors.black.withValues(alpha: 0.38), catColor);
    }
    return catColor;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnimations ? AppDurations.zero : AppDurations.fast;

    final catColor = resolveColor(category, scheme.primary);
    final selectedBg = getEffectiveSelectedBackground(catColor);
    final unselectedBg = scheme.surfaceContainerLow;

    final bg = isSelected ? selectedBg : unselectedBg;
    final fg = isSelected ? Colors.white : catColor;
    final border = isSelected
        ? selectedBg
        : catColor.withValues(alpha: 0.35);

    final iconData = FontAwesomeIconResolver.getIconData(category.iconName);

    return AnimatedScale(
      scale: isSelected ? 1.04 : 1.0,
      duration: duration,
      curve: AppCurves.emphasized,
      child: AnimatedContainer(
        duration: duration,
        curve: AppCurves.emphasized,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: border, width: isSelected ? 1.5 : 1.0),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? AppSpacing.sm : AppSpacing.md,
                vertical: compact ? AppSpacing.xs : AppSpacing.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  FaIcon(
                    iconData,
                    size: AppDimens.iconSm,
                    color: fg,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AnimatedDefaultTextStyle(
                    duration: duration,
                    curve: AppCurves.emphasized,
                    style: (Theme.of(context).textTheme.labelMedium ??
                            const TextStyle())
                        .copyWith(
                          color: fg,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                    child: Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular tile style for horizontal category selectors that maintains
/// synchronized icon and text colors in both unselected and selected states.
class CategorySelectionTile extends StatelessWidget {
  /// Creates a [CategorySelectionTile].
  const CategorySelectionTile({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  /// Category entity.
  final Category category;

  /// Whether this category tile is selected.
  final bool isSelected;

  /// Callback when tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnimations ? AppDurations.zero : AppDurations.fast;

    final catColor = CategorySelectionChip.resolveColor(
      category,
      scheme.primary,
    );
    final selectedBg = CategorySelectionChip.getEffectiveSelectedBackground(
      catColor,
    );

    final bg = isSelected ? selectedBg : scheme.surfaceContainerLow;
    final fg = isSelected ? Colors.white : catColor;
    final border = isSelected ? selectedBg : catColor.withValues(alpha: 0.35);

    final iconData = FontAwesomeIconResolver.getIconData(category.iconName);

    return SizedBox(
      width: 72,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedScale(
              scale: isSelected ? 1.06 : 1.0,
              duration: duration,
              curve: AppCurves.emphasized,
              child: AnimatedContainer(
                duration: duration,
                curve: AppCurves.emphasized,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: bg,
                  border: Border.all(
                    color: border,
                    width: isSelected ? 2.0 : 1.0,
                  ),
                ),
                alignment: Alignment.center,
                child: FaIcon(
                  iconData,
                  size: AppDimens.iconSm,
                  color: fg,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AnimatedDefaultTextStyle(
              duration: duration,
              curve: AppCurves.emphasized,
              style: (Theme.of(context).textTheme.labelSmall ??
                      const TextStyle())
                  .copyWith(
                    color: fg,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  ),
              child: Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
