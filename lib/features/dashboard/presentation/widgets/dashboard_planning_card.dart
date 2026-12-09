import 'package:animations/animations.dart';
import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/features/goals/domain/usecases/goal_usecases.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/loans/presentation/screens/loan_detail_screen.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _PlanningTab { budgets, goals, emis }

/// Progressive-disclosure planning card on Home combining Budgets, Goals, and
/// Upcoming EMIs with expandable preview rows.
class DashboardPlanningCard extends StatefulWidget {
  /// Creates a [DashboardPlanningCard].
  const DashboardPlanningCard({super.key, required this.state});

  final DashboardSuccess state;

  @override
  State<DashboardPlanningCard> createState() => _DashboardPlanningCardState();
}

class _DashboardPlanningCardState extends State<DashboardPlanningCard> {
  late final ValueNotifier<_PlanningTab> _tabNotifier;
  final ValueNotifier<bool> _expandedNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _tabNotifier = ValueNotifier<_PlanningTab>(
      _firstAvailableTab(widget.state),
    );
  }

  @override
  void dispose() {
    _tabNotifier.dispose();
    _expandedNotifier.dispose();
    super.dispose();
  }

  _PlanningTab _firstAvailableTab(DashboardSuccess state) {
    if (state.budgets.isNotEmpty) {
      return _PlanningTab.budgets;
    }
    if (state.goals.isNotEmpty) {
      return _PlanningTab.goals;
    }
    return _PlanningTab.emis;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final availableTabs = <_PlanningTab>[
      if (state.budgets.isNotEmpty) _PlanningTab.budgets,
      if (state.goals.isNotEmpty) _PlanningTab.goals,
      if (state.upcomingEmis.isNotEmpty) _PlanningTab.emis,
    ];

    return ValueListenableBuilder<_PlanningTab>(
      valueListenable: _tabNotifier,
      builder: (BuildContext context, _PlanningTab currentTab, _) {
        final activeTab = availableTabs.contains(currentTab)
            ? currentTab
            : availableTabs.first;
        return ValueListenableBuilder<bool>(
          valueListenable: _expandedNotifier,
          builder: (BuildContext context, bool expanded, _) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Wrap(
                            spacing: AppSpacing.xs,
                            children: availableTabs.map((_PlanningTab t) {
                              final selected = t == activeTab;
                              final label = switch (t) {
                                _PlanningTab.budgets =>
                                  'Budgets (${state.budgets.length})',
                                _PlanningTab.goals =>
                                  'Goals (${state.goals.length})',
                                _PlanningTab.emis =>
                                  'EMIs (${state.upcomingEmis.length})',
                              };
                              return ChoiceChip(
                                label: Text(label),
                                selected: selected,
                                onSelected: (_) => _tabNotifier.value = t,
                              );
                            }).toList(),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            if (activeTab == _PlanningTab.goals) {
                              context.push(AppRoutes.goals);
                            } else {
                              context.go(AppRoutes.plan);
                            }
                          },
                          child: const Text('Manage'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AnimatedSize(
                      duration: disableAnimations
                          ? AppDurations.zero
                          : AppDurations.fast,
                      curve: AppCurves.emphasized,
                      child: switch (activeTab) {
                        _PlanningTab.budgets => _buildBudgetsPreview(
                          state,
                          expanded,
                          appColors,
                          scheme,
                          textTheme,
                        ),
                        _PlanningTab.goals => _buildGoalsPreview(
                          state,
                          expanded,
                          appColors,
                          scheme,
                          textTheme,
                        ),
                        _PlanningTab.emis => _buildEmisPreview(
                          state,
                          expanded,
                          scheme,
                          textTheme,
                          disableAnimations,
                        ),
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBudgetsPreview(
    DashboardSuccess state,
    bool expanded,
    AppColors appColors,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    final visible = expanded ? state.budgets : state.budgets.take(2).toList();
    return Column(
      children: <Widget>[
        ...visible.map((BudgetProgress b) {
          final color = switch (b.health) {
            BudgetHealthStatus.green => appColors.income,
            BudgetHealthStatus.amber => appColors.warning,
            BudgetHealthStatus.red => appColors.expense,
          };
          return _ProgressPreviewRow(
            title: b.budget.name,
            percent: b.usedPercent,
            ratio: b.clampedRatio,
            color: color,
            scheme: scheme,
            textTheme: textTheme,
          );
        }),
        if (state.budgets.length > 2)
          _ExpandToggle(
            expanded: expanded,
            extraCount: state.budgets.length - 2,
            onTap: () => _expandedNotifier.value = !_expandedNotifier.value,
          ),
      ],
    );
  }

  Widget _buildGoalsPreview(
    DashboardSuccess state,
    bool expanded,
    AppColors appColors,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    final visible = expanded ? state.goals : state.goals.take(2).toList();
    return Column(
      children: <Widget>[
        ...visible.map((GoalWithProgress g) {
          final color = g.goal.isAchieved
              ? appColors.income
              : Color(g.goal.colorValue);
          return _ProgressPreviewRow(
            title: g.goal.name,
            percent: g.percent,
            ratio: g.progress,
            color: color,
            scheme: scheme,
            textTheme: textTheme,
          );
        }),
        if (state.goals.length > 2)
          _ExpandToggle(
            expanded: expanded,
            extraCount: state.goals.length - 2,
            onTap: () => _expandedNotifier.value = !_expandedNotifier.value,
          ),
      ],
    );
  }

  Widget _buildEmisPreview(
    DashboardSuccess state,
    bool expanded,
    ColorScheme scheme,
    TextTheme textTheme,
    bool disableAnimations,
  ) {
    final visible = expanded
        ? state.upcomingEmis
        : state.upcomingEmis.take(2).toList();
    return Column(
      children: <Widget>[
        ...visible.map((UpcomingEmi emi) {
          return OpenContainer(
            useRootNavigator: true,
            closedElevation: 0,
            openElevation: 0,
            closedColor: scheme.surfaceContainerLow,
            openColor: scheme.surface,
            transitionDuration: disableAnimations
                ? AppDurations.zero
                : AppDurations.normal,
            openBuilder: (BuildContext ctx, VoidCallback action) {
              return BlocProvider<LoansCubit>(
                create: (_) => sl<LoansCubit>()..load(),
                child: LoanDetailScreen(loanUid: emi.loan.uid),
              );
            },
            closedBuilder: (BuildContext ctx, VoidCallback openContainer) {
              return Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: openContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.event_repeat_rounded,
                          size: AppDimens.iconMd,
                        ),
                        const SizedBox(width: AppSpacing.ms),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                emi.loan.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall,
                              ),
                              Text(
                                'Due ${AppDateUtils.formatShortDate(emi.payment.dueDateUtc)}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AmountText(
                          amountMinor: emi.payment.totalMinor,
                          currencyCode: state.displayCurrency,
                          hide: state.hideBalances,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }),
        if (state.upcomingEmis.length > 2)
          _ExpandToggle(
            expanded: expanded,
            extraCount: state.upcomingEmis.length - 2,
            onTap: () => _expandedNotifier.value = !_expandedNotifier.value,
          ),
      ],
    );
  }
}

class _ProgressPreviewRow extends StatelessWidget {
  const _ProgressPreviewRow({
    required this.title,
    required this.percent,
    required this.ratio,
    required this.color,
    required this.scheme,
    required this.textTheme,
  });

  final String title;
  final int percent;
  final double ratio;
  final Color color;
  final ColorScheme scheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.r6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: AppDimens.s6,
              color: color,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandToggle extends StatelessWidget {
  const _ExpandToggle({
    required this.expanded,
    required this.extraCount,
    required this.onTap,
  });

  final bool expanded;
  final int extraCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
        ),
        icon: Icon(
          expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
        ),
        label: Text(expanded ? 'Show less' : 'Show $extraCount more'),
      ),
    );
  }
}
