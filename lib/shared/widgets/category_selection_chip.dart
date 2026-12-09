import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/font_awesome_icon_resolver.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Shared, reusable category selection chip component adhering to Section 52 & 53 specs:
/// - Radius: 12 logical pixels ([AppDimens.categoryTileRadius]).
/// - Sizing: Centralized shared dimensions from [AppDimens].
/// - Unselected: Font Awesome icon and text rendered in the saved category color over neutral surface.
/// - Selected: Smooth animated transition to saved category color background with both icon and text turning white.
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
    final border = isSelected ? selectedBg : catColor.withValues(alpha: 0.35);

    final iconData = FontAwesomeIconResolver.resolveIcon(category.iconName);
    final borderRadius = BorderRadius.circular(AppDimens.categoryTileRadius);

    return AnimatedScale(
      scale: isSelected ? 1.04 : 1.0,
      duration: duration,
      curve: AppCurves.emphasized,
      child: AnimatedContainer(
        duration: duration,
        curve: AppCurves.emphasized,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: borderRadius,
          border: Border.all(color: border, width: isSelected ? 1.5 : 1.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? AppSpacing.xs : AppSpacing.md,
                vertical: compact
                    ? AppSpacing.xs
                    : AppDimens.categoryTilePadding,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconTheme(
                    data: IconThemeData(
                      color: fg,
                      size: AppDimens.categoryIconSize,
                    ),
                    child: FaIcon(
                      iconData,
                      size: AppDimens.categoryIconSize,
                      color: fg,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AnimatedDefaultTextStyle(
                    duration: duration,
                    curve: AppCurves.emphasized,
                    style:
                        (Theme.of(context).textTheme.labelMedium ??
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

/// Tile style for horizontal category selectors with 20% expanded dimensions,
/// exactly 12px border radius, and explicit white icon/text selected state.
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

    final iconData = FontAwesomeIconResolver.resolveIcon(category.iconName);
    final tileRadius = BorderRadius.circular(AppDimens.categoryTileRadius);

    return SizedBox(
      width: AppDimens.categoryTileWidth,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedScale(
              scale: isSelected ? 1.05 : 1.0,
              duration: duration,
              curve: AppCurves.emphasized,
              child: AnimatedContainer(
                duration: duration,
                curve: AppCurves.emphasized,
                width: AppDimens.categoryIconContainerSize,
                height: AppDimens.categoryIconContainerSize,
                decoration: BoxDecoration(
                  borderRadius: tileRadius,
                  color: bg,
                  border: Border.all(
                    color: border,
                    width: isSelected ? 2.0 : 1.0,
                  ),
                ),
                alignment: Alignment.center,
                child: IconTheme(
                  data: IconThemeData(
                    color: fg,
                    size: AppDimens.categoryIconSize,
                  ),
                  child: FaIcon(
                    iconData,
                    size: AppDimens.categoryIconSize,
                    color: fg,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AnimatedDefaultTextStyle(
              duration: duration,
              curve: AppCurves.emphasized,
              style:
                  (Theme.of(context).textTheme.labelSmall ?? const TextStyle())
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
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
