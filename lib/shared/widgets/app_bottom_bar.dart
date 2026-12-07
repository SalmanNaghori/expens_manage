import 'package:expens_manage/core/theme/app_colors.dart';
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

/// Minimal, clean 4-tab bottom navigation bar for Home, Accounts, Reports, and Search.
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
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm + bottomInset,
      ),
      child: Container(
        height: AppSpacing.bottomBarHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSheet),
          border: Border.all(color: scheme.outlineVariant),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: AppSpacing.md,
              offset: Offset(0, AppSpacing.xs),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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

    final activeBg = scheme.primaryContainer;
    final activeFg = scheme.onPrimaryContainer;
    final inactiveFg = scheme.onSurfaceVariant;

    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: item.label,
        child: Center(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              child: AnimatedContainer(
                duration: duration,
                curve: AppCurves.emphasized,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: selected ? activeBg : null,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      selected ? item.selectedIcon : item.icon,
                      size: AppSpacing.iconMd,
                      color: selected ? activeFg : inactiveFg,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: selected ? activeFg : inactiveFg,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
