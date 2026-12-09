import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/shared/widgets/category_selection_chip.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shared theme-aware category selector supporting both wrap chip layout
/// and horizontal scroll tile layout backed by [CategorySelectionChip] & [CategorySelectionTile].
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

  /// When `true`, lays out items as compact single-select chips in a Wrap.
  final bool isWrap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget buildAddButton() {
      return GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onAddCategory?.call();
        },
        child: SizedBox(
          width: AppDimens.categoryTileWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: AppDimens.categoryIconContainerSize,
                height: AppDimens.categoryIconContainerSize,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    AppDimens.categoryTileRadius,
                  ),
                  color: scheme.surfaceContainerLow,
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Icon(
                  Icons.add_rounded,
                  size: AppDimens.categoryIconSize,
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

    Widget buildAddChip() {
      return Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.categoryTileRadius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimens.categoryTileRadius),
          onTap: () {
            HapticFeedback.selectionClick();
            onAddCategory?.call();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppDimens.categoryTilePadding,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.add_rounded,
                  size: AppDimens.categoryIconSize,
                  color: scheme.primary,
                ),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  'Add',
                  style: textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (isWrap) {
      return Wrap(
        spacing: AppDimens.categoryGridSpacing,
        runSpacing: AppDimens.categoryGridSpacing,
        children: <Widget>[
          ...categories.map((Category cat) {
            final isSelected = cat.uid == selectedCategoryUid;
            return CategorySelectionChip(
              category: cat,
              isSelected: isSelected,
              onTap: () => onCategorySelected(isSelected ? '' : cat.uid),
            );
          }),
          if (onAddCategory != null) buildAddChip(),
        ],
      );
    }

    return SizedBox(
      height: AppDimens.categoryTileHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + (onAddCategory != null ? 1 : 0),
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: AppDimens.categoryGridSpacing),
        itemBuilder: (BuildContext context, int index) {
          if (index == categories.length) {
            return buildAddButton();
          }
          final cat = categories[index];
          final isSelected = cat.uid == selectedCategoryUid;
          return CategorySelectionTile(
            category: cat,
            isSelected: isSelected,
            onTap: () => onCategorySelected(isSelected ? '' : cat.uid),
          );
        },
      ),
    );
  }
}
