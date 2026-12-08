import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_typography.dart';
import 'package:expens_manage/core/theme/font_awesome_icon_resolver.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable dynamic Font Awesome icon picker with search, style filters,
/// logical group tabs, and responsive grid layout.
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

  /// Callback when an icon is tapped/selected.
  final ValueChanged<String> onIconSelected;

  /// Optional accent color for selection highlighting.
  final Color? primaryColor;

  @override
  State<FontAwesomeIconPicker> createState() => _FontAwesomeIconPickerState();
}

class _FontAwesomeIconPickerState extends State<FontAwesomeIconPicker> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStyleFilter = 'all'; // 'all', 'solid', 'regular', 'brands'
  String _selectedGroupFilter = 'all'; // 'all', 'finance', 'food', 'shopping', etc.

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FontAwesomeIconItem> _getFilteredIcons() {
    final query = _searchQuery.trim().toLowerCase();
    return FontAwesomeIconResolver.catalog.where((FontAwesomeIconItem item) {
      // Style filter
      if (_selectedStyleFilter != 'all' && item.style != _selectedStyleFilter) {
        return false;
      }
      // Group filter
      if (_selectedGroupFilter != 'all' && item.group != _selectedGroupFilter) {
        return false;
      }
      // Search query
      if (query.isEmpty) {
        return true;
      }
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
    final filteredIcons = _getFilteredIcons();

    return Column(
      children: <Widget>[
        // Search Bar
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search icons (e.g. food, wallet, car)...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
            ),
            onChanged: (String val) => setState(() => _searchQuery = val),
          ),
        ),

        // Style Filter Chips Row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: <Widget>[
              _FilterChipItem(
                label: 'All Styles',
                isSelected: _selectedStyleFilter == 'all',
                onSelected: () => setState(() => _selectedStyleFilter = 'all'),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipItem(
                label: 'Solid',
                isSelected: _selectedStyleFilter == 'solid',
                onSelected: () =>
                    setState(() => _selectedStyleFilter = 'solid'),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipItem(
                label: 'Regular',
                isSelected: _selectedStyleFilter == 'regular',
                onSelected: () =>
                    setState(() => _selectedStyleFilter = 'regular'),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipItem(
                label: 'Brands',
                isSelected: _selectedStyleFilter == 'brands',
                onSelected: () =>
                    setState(() => _selectedStyleFilter = 'brands'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),

        // Group Filter Chips Row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: <Widget>[
              _FilterChipItem(
                label: 'All Groups',
                isSelected: _selectedGroupFilter == 'all',
                onSelected: () => setState(() => _selectedGroupFilter = 'all'),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipItem(
                label: 'Finance',
                isSelected: _selectedGroupFilter == 'finance',
                onSelected: () =>
                    setState(() => _selectedGroupFilter = 'finance'),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipItem(
                label: 'Food',
                isSelected: _selectedGroupFilter == 'food',
                onSelected: () =>
                    setState(() => _selectedGroupFilter = 'food'),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipItem(
                label: 'Shopping',
                isSelected: _selectedGroupFilter == 'shopping',
                onSelected: () =>
                    setState(() => _selectedGroupFilter = 'shopping'),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipItem(
                label: 'Home',
                isSelected: _selectedGroupFilter == 'home',
                onSelected: () =>
                    setState(() => _selectedGroupFilter = 'home'),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipItem(
                label: 'Travel',
                isSelected: _selectedGroupFilter == 'travel',
                onSelected: () =>
                    setState(() => _selectedGroupFilter = 'travel'),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipItem(
                label: 'Lifestyle',
                isSelected: _selectedGroupFilter == 'lifestyle',
                onSelected: () =>
                    setState(() => _selectedGroupFilter = 'lifestyle'),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipItem(
                label: 'Work',
                isSelected: _selectedGroupFilter == 'work',
                onSelected: () =>
                    setState(() => _selectedGroupFilter = 'work'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Icons Grid or Empty State
        Expanded(
          child: filteredIcons.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No icons found',
                  subtitle:
                      'Try adjusting your search query or filters to find an icon.',
                )
              : GridView.builder(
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
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                          onTap: () async {
                            await HapticFeedback.selectionClick();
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
                              color: isSelected
                                  ? accentColor
                                  : scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) async {
        await HapticFeedback.selectionClick();
        onSelected();
      },
      selectedColor: scheme.primaryContainer,
      labelStyle: context.fontMedium12.copyWith(
        color: isSelected
            ? scheme.onPrimaryContainer
            : scheme.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}
