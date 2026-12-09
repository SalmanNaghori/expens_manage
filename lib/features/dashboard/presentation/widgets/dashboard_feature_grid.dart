import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Compact 2-column Finance Tools grid on the Home Dashboard with an
/// expand/collapse toggle for secondary tools.
class DashboardFeatureGrid extends StatefulWidget {
  /// Creates a [DashboardFeatureGrid].
  const DashboardFeatureGrid({super.key, required this.state});

  final DashboardSuccess state;

  @override
  State<DashboardFeatureGrid> createState() => _DashboardFeatureGridState();
}

class _DashboardFeatureGridState extends State<DashboardFeatureGrid> {
  final ValueNotifier<bool> _expandedNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _expandedNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final appColors = context.appColors;
    final state = widget.state;

    final loanSubtitle = state.activeLoansCount == 0
        ? 'No active loans'
        : state.activeLoansCount == 1
        ? '1 running loan'
        : '${state.activeLoansCount} running loans';

    final items = <_FeatureTileData>[
      _FeatureTileData(
        icon: Icons.pie_chart_outline_rounded,
        accent: appColors.expense,
        title: AppStrings.tabBudgets,
        subtitle: state.budgets.isEmpty
            ? 'No budgets yet'
            : '${state.budgets.length} active',
        onTap: () => context.push(AppRoutes.budgets),
      ),
      _FeatureTileData(
        icon: Icons.handshake_outlined,
        accent: appColors.transfer,
        title: AppStrings.loansTitle,
        subtitle: loanSubtitle,
        onTap: () => context.push(AppRoutes.loans),
      ),
      _FeatureTileData(
        icon: Icons.savings_outlined,
        accent: appColors.income,
        title: 'Savings Goals',
        subtitle: state.goals.isEmpty
            ? 'Start a goal'
            : '${state.goals.length} active',
        onTap: () => context.push(AppRoutes.goals),
      ),
      _FeatureTileData(
        icon: Icons.category_outlined,
        accent: scheme.primary,
        title: AppStrings.categoriesTitle,
        subtitle: '${state.categories.length} categories',
        onTap: () => context.push(AppRoutes.categories),
      ),
      _FeatureTileData(
        icon: Icons.account_balance_wallet_outlined,
        accent: appColors.income,
        title: AppStrings.accountsTitle,
        subtitle: '${state.accounts.length} accounts',
        onTap: () => context.push(AppRoutes.accounts),
      ),
      _FeatureTileData(
        icon: Icons.bar_chart_rounded,
        accent: appColors.expense,
        title: AppStrings.tabReports,
        subtitle: 'Spending & trends',
        onTap: () => context.go(AppRoutes.reports),
      ),
      _FeatureTileData(
        icon: Icons.import_export_rounded,
        accent: scheme.secondary,
        title: AppStrings.importExportTitle,
        subtitle: 'CSV & backups',
        onTap: () => context.push(AppRoutes.importExport),
      ),
    ];

    return ValueListenableBuilder<bool>(
      valueListenable: _expandedNotifier,
      builder: (BuildContext context, bool expanded, _) {
        final visibleItems = expanded ? items : items.take(4).toList();

        final rows = <Widget>[];
        for (var i = 0; i < visibleItems.length; i += 2) {
          final item1 = visibleItems[i];
          final item2 = (i + 1 < visibleItems.length)
              ? visibleItems[i + 1]
              : null;

          rows.add(
            Row(
              children: <Widget>[
                Expanded(child: _FeatureGridTile(data: item1)),
                const SizedBox(width: AppSpacing.ms),
                Expanded(
                  child: item2 != null
                      ? _FeatureGridTile(data: item2)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          );
          if (i + 2 < visibleItems.length) {
            rows.add(const SizedBox(height: AppSpacing.ms));
          }
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Finance Tools',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      _expandedNotifier.value = !_expandedNotifier.value;
                    },
                    icon: Icon(
                      expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: AppDimens.iconSm,
                    ),
                    label: Text(expanded ? 'Less' : 'All (${items.length})'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              AnimatedSize(
                duration: AppDurations.normal,
                curve: AppCurves.emphasized,
                child: Column(children: rows),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FeatureTileData {
  const _FeatureTileData({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

class _FeatureGridTile extends StatelessWidget {
  const _FeatureGridTile({required this.data});

  final _FeatureTileData data;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: () {
          HapticFeedback.selectionClick();
          data.onTap();
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.ms),
          child: Row(
            children: <Widget>[
              Container(
                width: AppDimens.avatarMd + AppDimens.s4,
                height: AppDimens.avatarMd + AppDimens.s4,
                decoration: BoxDecoration(
                  color: data.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(
                  data.icon,
                  size: AppDimens.iconMd,
                  color: data.accent,
                ),
              ),
              const SizedBox(width: AppSpacing.ms),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      data.title,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
