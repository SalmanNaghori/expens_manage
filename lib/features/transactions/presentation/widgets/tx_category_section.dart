import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/category_selector.dart';
import 'package:material_ui/material_ui.dart';

/// Collapsible category selector card with icon, title, subtitle, and chips.
class TxCategorySection extends StatefulWidget {
  /// Creates a [TxCategorySection].
  const TxCategorySection({
    super.key,
    required this.categories,
    required this.selectedCategoryUid,
    required this.typeAccent,
    required this.onCategorySelected,
    this.onAddCategory,
  });

  final List<Category> categories;
  final String selectedCategoryUid;
  final Color typeAccent;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback? onAddCategory;

  @override
  State<TxCategorySection> createState() => _TxCategorySectionState();
}

class _TxCategorySectionState extends State<TxCategorySection> {
  final ValueNotifier<bool> _expandedNotifier = ValueNotifier<bool>(true);

  @override
  void dispose() {
    _expandedNotifier.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    _expandedNotifier.value = !_expandedNotifier.value;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ValueListenableBuilder<bool>(
      valueListenable: _expandedNotifier,
      builder: (BuildContext context, bool expanded, _) {
        return AppCard(
          showBorder: false,
          radius: AppSpacing.radiusXl,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                onTap: _toggleExpanded,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.category_outlined,
                        size: AppDimens.iconMd,
                        color: scheme.onSurface,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.categorySectionLabel,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                            ),
                            Text(
                              l10n.selectCategorySubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
              if (expanded) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                CategorySelector(
                  categories: widget.categories,
                  selectedCategoryUid: widget.selectedCategoryUid,
                  isWrap: true,
                  onCategorySelected: widget.onCategorySelected,
                  onAddCategory: widget.onAddCategory,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
