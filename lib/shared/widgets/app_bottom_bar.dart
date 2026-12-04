import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Descriptor for a navigation slot in [AppBottomBar].
class AppBottomBarItem {
  /// Creates an [AppBottomBarItem].
  const AppBottomBarItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  /// Short tab label shown when selected.
  final String label;

  /// Idle outlined icon.
  final IconData icon;

  /// Active filled icon.
  final IconData selectedIcon;
}

/// Floating pill bottom navigation bar evenly distributing Home, Activity,
/// Reports, and Plan.
class AppBottomBar extends StatelessWidget {
  /// Creates an [AppBottomBar].
  const AppBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onSelectTab,
    this.onCenterAddTap,
    this.isAddOpen = false,
  });

  /// Currently active branch index (`0..3`: Home, Activity, Reports, Plan).
  final int selectedIndex;

  /// Called when one of the 4 navigation tabs is tapped.
  final ValueChanged<int> onSelectTab;

  /// Deprecated: Add action is now an independent bottom-right Hero FAB.
  final VoidCallback? onCenterAddTap;

  /// Deprecated: kept optional for test compatibility.
  final bool isAddOpen;

  static const List<AppBottomBarItem> _items = <AppBottomBarItem>[
    AppBottomBarItem(
      label: AppStrings.tabHome,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppBottomBarItem(
      label: AppStrings.tabActivity,
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long_rounded,
    ),
    AppBottomBarItem(
      label: AppStrings.tabReports,
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
    ),
    AppBottomBarItem(
      label: AppStrings.tabPlan,
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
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
        AppSpacing.ms + bottomInset,
      ),
      child: Container(
        height: AppSpacing.bottomBarHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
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

    return Expanded(
      flex: selected ? 2 : 1,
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
                padding: EdgeInsets.symmetric(
                  horizontal: selected ? AppSpacing.ms : AppSpacing.sm,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: selected ? scheme.primaryContainer : null,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AnimatedScale(
                        scale: selected ? 1.08 : 1.0,
                        duration: duration,
                        curve: AppCurves.spring,
                        child: Icon(
                          selected ? item.selectedIcon : item.icon,
                          size: AppSpacing.iconMd,
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      AnimatedSize(
                        duration: duration,
                        curve: AppCurves.emphasized,
                        alignment: Alignment.centerLeft,
                        child: selected
                            ? Padding(
                                padding: const EdgeInsets.only(
                                  left: AppSpacing.xxs,
                                ),
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.visible,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: scheme.onPrimaryContainer,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
