import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Navigation item definition for [AppBottomBar].
class AppBottomBarItem {
  /// Creates an [AppBottomBarItem].
  const AppBottomBarItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  /// Short tab label.
  final String label;

  /// Idle outlined icon.
  final IconData icon;

  /// Active filled icon.
  final IconData selectedIcon;
}

/// Clean, flat, edge-aligned 4-tab bottom navigation bar for Home, Accounts,
/// Reports, and Search.
class AppBottomBar extends StatelessWidget {
  /// Creates an [AppBottomBar].
  const AppBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onSelectTab,
    this.onCenterAddTap,
    this.isAddOpen = false,
  });

  /// Currently active branch index (`0..3`: Home, Accounts, Reports, Search).
  final int selectedIndex;

  /// Called when a navigation tab is tapped.
  final ValueChanged<int> onSelectTab;

  /// Optional parameters retained for backwards compatibility.
  final VoidCallback? onCenterAddTap;
  final bool isAddOpen;

  static const List<AppBottomBarItem> _items = <AppBottomBarItem>[
    AppBottomBarItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppBottomBarItem(
      label: 'Accounts',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
    ),
    AppBottomBarItem(
      label: 'Reports',
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
    ),
    AppBottomBarItem(
      label: 'Search',
      icon: Icons.search_outlined,
      selectedIcon: Icons.search_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Material(
      color: scheme.surfaceContainerLow,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: AppSpacing.bottomBarHeight,
            child: Row(
              children: List<Widget>.generate(_items.length, (int index) {
                return _NavSlot(
                  item: _items[index],
                  selected: selectedIndex == index,
                  disableAnimations: disableAnimations,
                  onTap: () => _handleTabTap(index),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  void _handleTabTap(int index) {
    HapticFeedback.selectionClick();
    onSelectTab(index);
  }
}

class _NavSlot extends StatelessWidget {
  const _NavSlot({
    required this.item,
    required this.selected,
    required this.disableAnimations,
    required this.onTap,
  });

  final AppBottomBarItem item;
  final bool selected;
  final bool disableAnimations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = disableAnimations ? AppDurations.zero : AppDurations.fast;

    final activeFg = scheme.primary;
    final inactiveFg = scheme.onSurfaceVariant;
    final fgColor = selected ? activeFg : inactiveFg;

    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: item.label,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.expand(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AnimatedScale(
                  scale: selected ? 1.06 : 1.0,
                  duration: duration,
                  curve: AppCurves.emphasized,
                  child: Icon(
                    selected ? item.selectedIcon : item.icon,
                    size: AppSpacing.iconMd,
                    color: fgColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AnimatedDefaultTextStyle(
                  duration: duration,
                  curve: AppCurves.emphasized,
                  style:
                      (Theme.of(context).textTheme.labelSmall ??
                              const TextStyle(fontSize: 11))
                          .copyWith(
                            color: fgColor,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: 11,
                          ),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
