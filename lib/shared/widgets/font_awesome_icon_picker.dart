import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/font_awesome_icon_resolver.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Clean, full-catalog Font Awesome icon picker with a single search field.
class FontAwesomeIconPicker extends StatefulWidget {
  /// Creates a [FontAwesomeIconPicker].
  const FontAwesomeIconPicker({
    super.key,
    required this.selectedIconId,
    required this.onIconSelected,
    this.primaryColor,
  });

  /// Currently selected stable icon identifier e.g. 'solid:utensils'.
  final String selectedIconId;

  /// Callback when an icon is selected.
  final ValueChanged<String> onIconSelected;

  /// Optional accent color for selection highlighting.
  final Color? primaryColor;

  @override
  State<FontAwesomeIconPicker> createState() => _FontAwesomeIconPickerState();
}

class _FontAwesomeIconPickerState extends State<FontAwesomeIconPicker> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _queryNotifier = ValueNotifier<String>('');

  @override
  void dispose() {
    _searchController.dispose();
    _queryNotifier.dispose();
    super.dispose();
  }

  List<FontAwesomeIconItem> _getFilteredIcons(String searchQuery) {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return FontAwesomeIconResolver.catalog;
    }
    return FontAwesomeIconResolver.catalog.where((FontAwesomeIconItem item) {
      final matchesName = item.name.toLowerCase().contains(query);
      final matchesId = item.id.toLowerCase().contains(query);
      final matchesKeywords = item.keywords.any(
        (String k) => k.toLowerCase().contains(query),
      );
      return matchesName || matchesId || matchesKeywords;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accentColor = widget.primaryColor ?? scheme.primary;
    final l10n = context.l10n;

    return Column(
      children: <Widget>[
        // Single Search Bar
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: ValueListenableBuilder<String>(
            valueListenable: _queryNotifier,
            builder: (BuildContext context, String searchQuery, _) {
              return TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.searchIconsHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            _queryNotifier.value = '';
                          },
                        )
                      : null,
                ),
                onChanged: (String val) => _queryNotifier.value = val,
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xs),

        // Complete Catalog Grid View
        Expanded(
          child: ValueListenableBuilder<String>(
            valueListenable: _queryNotifier,
            builder: (BuildContext context, String searchQuery, _) {
              final filteredIcons = _getFilteredIcons(searchQuery);

              if (filteredIcons.isEmpty) {
                return EmptyState(
                  icon: Icons.search_off_rounded,
                  title: l10n.noIconsFoundMessage,
                  subtitle: l10n.noIconsFoundSubtitle,
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 72,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 1.0,
                ),
                itemCount: filteredIcons.length,
                itemBuilder: (BuildContext context, int index) {
                  final item = filteredIcons[index];
                  final isSelected =
                      item.id.toLowerCase() ==
                      widget.selectedIconId.trim().toLowerCase();

                  return Tooltip(
                    message: '${item.name} (${item.style})',
                    child: Material(
                      color: isSelected
                          ? accentColor.withValues(alpha: 0.16)
                          : scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          widget.onIconSelected(item.id);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                            border: Border.all(
                              color: isSelected
                                  ? accentColor
                                  : scheme.outlineVariant,
                              width: isSelected ? 2.0 : 1.0,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: FaIcon(
                            item.iconData,
                            size: 22,
                            color: isSelected ? accentColor : scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
