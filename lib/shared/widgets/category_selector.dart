import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shared theme-aware horizontal or wrap category selector.
class CategorySelector extends StatelessWidget {
  /// Creates a [CategorySelector].
  const CategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategoryUid,
    required this.onCategorySelected,
    this.onAddCategory,
    this.isWrap = false,
  });

  /// Available list of categories.
  final List<Category> categories;

  /// Currently selected category UID (or empty string if none).
  final String selectedCategoryUid;

  /// Callback when a category is selected/deselected.
  final ValueChanged<String> onCategorySelected;

  /// Optional callback for adding a new category inline.
  final VoidCallback? onAddCategory;

  /// When `true`, lays out items in a Wrap instead of a horizontal ListView.
  final bool isWrap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget buildItem(Category cat) {
      final isSelected = cat.uid == selectedCategoryUid;
      final catColor = Color(cat.colorValue);

      return GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onCategorySelected(isSelected ? '' : cat.uid);
        },
        child: SizedBox(
          width: 68,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedContainer(
                duration: disableAnimations
                    ? AppDurations.zero
                    : AppDurations.fast,
                padding: const EdgeInsets.all(AppDimens.s3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? catColor
                        : scheme.outlineVariant.withValues(alpha: 0),
                    width: AppDimens.s2,
                  ),
                ),
                child: CategoryAvatar(
                  iconName: cat.iconName,
                  colorValue: cat.colorValue,
                  size: AppDimens.avatarLg,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                cat.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: isSelected
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget buildAddButton() {
      return GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onAddCategory?.call();
        },
        child: SizedBox(
          width: 68,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: AppDimens.avatarLg + AppDimens.s6,
                height: AppDimens.avatarLg + AppDimens.s6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.surfaceContainerLow,
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Icon(
                  Icons.add_rounded,
                  size: AppDimens.iconMd,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Add',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (isWrap) {
      return Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: <Widget>[
          ...categories.map(buildItem),
          if (onAddCategory != null) buildAddButton(),
        ],
      );
    }

    return SizedBox(
      height: 82,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + (onAddCategory != null ? 1 : 0),
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: AppSpacing.ms),
        itemBuilder: (BuildContext context, int index) {
          if (index == categories.length) {
            return buildAddButton();
          }
          return buildItem(categories[index]);
        },
      ),
    );
  }
}
