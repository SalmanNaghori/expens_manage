import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shared multi-select category filter bottom sheet used across Activity and
/// Reports screens.
class CategoryFilterSheet extends StatefulWidget {
  /// Creates a [CategoryFilterSheet].
  const CategoryFilterSheet({
    super.key,
    required this.categories,
    required this.selectedCategoryUids,
  });

  /// All available categories.
  final List<Category> categories;

  /// Initially selected category UIDs.
  final Set<String> selectedCategoryUids;

  /// Opens the sheet and returns the updated selection, or `null` if dismissed.
  static Future<Set<String>?> show(
    BuildContext context, {
    required List<Category> categories,
    required Set<String> selectedCategoryUids,
  }) {
    return showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext ctx) => CategoryFilterSheet(
        categories: categories,
        selectedCategoryUids: selectedCategoryUids,
      ),
    );
  }

  @override
  State<CategoryFilterSheet> createState() => _CategoryFilterSheetState();
}

class _CategoryFilterSheetState extends State<CategoryFilterSheet> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.selectedCategoryUids);
  }

  void _toggle(String uid) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selected.contains(uid)) {
        _selected.remove(uid);
      } else {
        _selected.add(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final expenseCategories = widget.categories
        .where((Category c) => c.type == CategoryType.expense)
        .toList();
    final incomeCategories = widget.categories
        .where((Category c) => c.type == CategoryType.income)
        .toList();

    Widget buildTile(Category cat) {
      final isSelected = _selected.contains(cat.uid);
      return CheckboxListTile(
        value: isSelected,
        onChanged: (_) => _toggle(cat.uid),
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        secondary: CategoryAvatar(
          iconName: cat.iconName,
          colorValue: cat.colorValue,
          size: AppDimens.avatarSm,
        ),
        title: Text(
          cat.name,
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      );
    }

    return AppSheetContainer(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Filter by Categories',
                    style: textTheme.titleLarge,
                  ),
                ),
                if (_selected.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selected.clear());
                    },
                    child: const Text('Clear all'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: <Widget>[
                  if (expenseCategories.isNotEmpty) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        'Expense Categories',
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    ...expenseCategories.map(buildTile),
                  ],
                  if (incomeCategories.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        'Income Categories',
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    ...incomeCategories.map(buildTile),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(_selected),
                    child: Text(
                      _selected.isEmpty
                          ? 'Show All'
                          : 'Apply (${_selected.length})',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
