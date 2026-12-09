import 'dart:async';
import 'dart:math' as math;

import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/reports/domain/usecases/reports_calculator.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_cubit.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_state.dart';
import 'package:expens_manage/features/reports/presentation/widgets/chart_card.dart';
import 'package:expens_manage/features/reports/presentation/widgets/chart_legend.dart';
import 'package:expens_manage/features/reports/presentation/widgets/period_selector.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_state.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_date_picker_sheet.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:expens_manage/shared/widgets/category_filter_sheet.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:expens_manage/shared/widgets/staggered_entrance.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Reports screen with [PeriodSelector], 3-card summary row, and 7 styled
/// `ChartCard`s (Income vs Expense, Trend, Category Breakdown, Net Worth,
/// Budget vs Actual, Top Payees, Cash Flow) with PDF/XLSX export.
class ReportsScreen extends StatefulWidget {
  /// Creates a [ReportsScreen].
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final ValueNotifier<ReportPeriodPreset> _presetNotifier =
      ValueNotifier<ReportPeriodPreset>(ReportPeriodPreset.m6);

  @override
  void dispose() {
    _presetNotifier.dispose();
    super.dispose();
  }

  Future<void> _onPresetSelected(
    BuildContext context,
    ReportPeriodPreset preset,
    ReportsSuccess state,
  ) async {
    if (preset == ReportPeriodPreset.custom) {
      final range = await AppDatePickerSheet.showRange(
        context,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
        initialRange: DateTimeRange(
          start: state.startDateUtc.toLocal(),
          end: state.endDateUtc.toLocal(),
        ),
        title: 'Report Date Range',
      );
      if (range != null && context.mounted) {
        _presetNotifier.value = ReportPeriodPreset.custom;
        await context.read<ReportsCubit>().load(
          startDateUtc: range.start.toUtc(),
          endDateUtc: range.end.toUtc(),
        );
      }
      return;
    }

    final now = AppDateUtils.nowUtc();
    final monthsBack = switch (preset) {
      ReportPeriodPreset.m1 => 0,
      ReportPeriodPreset.m3 => 2,
      ReportPeriodPreset.m6 => 5,
      ReportPeriodPreset.y1 => 11,
      ReportPeriodPreset.custom => 5,
    };
    final start = DateTime.utc(now.year, now.month - monthsBack, 1);
    _presetNotifier.value = preset;
    await context.read<ReportsCubit>().load(
      startDateUtc: start,
      endDateUtc: now,
    );
  }

  Future<void> _export(BuildContext context, String format) async {
    if (format == 'pdf') {
      await context.push(AppRoutes.pdfExport);
      return;
    }
    final path = await context.read<ReportsCubit>().exportReport(format);
    if (path != null && context.mounted) {
      await SharePlus.instance.share(ShareParams(files: <XFile>[XFile(path)]));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CurrencyCubit, CurrencyState>(
      listener: (BuildContext context, CurrencyState currencyState) {
        context.read<ReportsCubit>().load();
      },
      child: BlocBuilder<ReportsCubit, ReportsState>(
        builder: (BuildContext context, ReportsState state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text(AppStrings.tabReports),
              actions: <Widget>[
                PopupMenuButton<String>(
                  tooltip: 'Export report',
                  icon: const Icon(Icons.ios_share_rounded),
                  onSelected: (String format) => _export(context, format),
                  itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'pdf',
                      child: Text('Export PDF'),
                    ),
                    const PopupMenuItem<String>(
                      value: 'xlsx',
                      child: Text('Export XLSX'),
                    ),
                  ],
                ),
              ],
            ),
            body: switch (state) {
              ReportsInitial() ||
              ReportsLoading() => const ShimmerLoader(itemCount: 4),
              ReportsError(:final message) => EmptyState(
                icon: Icons.analytics_outlined,
                title: 'Could not load reports',
                subtitle: message,
                actionLabel: AppStrings.retryLabel,
                onAction: () => context.read<ReportsCubit>().load(),
              ),
              ReportsSuccess() => ValueListenableBuilder<ReportPeriodPreset>(
                valueListenable: _presetNotifier,
                builder: (BuildContext context, ReportPeriodPreset preset, _) {
                  return _ReportsBody(
                    state: state,
                    preset: preset,
                    onPresetSelected: (ReportPeriodPreset p) =>
                        _onPresetSelected(context, p, state),
                    onExport: (String format) => _export(context, format),
                  );
                },
              ),
            },
          );
        },
      ),
    );
  }
}

class _ReportsBody extends StatelessWidget {
  const _ReportsBody({
    required this.state,
    required this.preset,
    required this.onPresetSelected,
    required this.onExport,
  });

  final ReportsSuccess state;
  final ReportPeriodPreset preset;
  final ValueChanged<ReportPeriodPreset> onPresetSelected;
  final ValueChanged<String> onExport;

  @override
  Widget build(BuildContext context) {
    final snapshot = state.snapshot;
    final previous = state.previousSnapshot;
    final currency = snapshot.displayCurrency;
    final appColors = context.appColors;
    final subtitle =
        '${AppDateUtils.formatShortDate(state.startDateUtc)} – '
        '${AppDateUtils.formatShortDate(state.endDateUtc)}';

    return RefreshIndicator(
      onRefresh: () => context.read<ReportsCubit>().load(),
      child: ListView(
        padding: EdgeInsets.only(
          top: AppSpacing.xs,
          bottom: AppSpacing.shellBottomClearance(context),
        ),
        children: <Widget>[
          PeriodSelector(
            selectedPreset: preset,
            onPresetSelected: onPresetSelected,
            accounts: state.allAccounts,
            selectedAccountUid: state.selectedAccountUid,
            onAccountSelected: (String? uid) {
              context.read<ReportsCubit>().load(
                accountUid: uid,
                clearAccount: uid == null,
              );
            },
          ),
          if (state.categories.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  FilterChip(
                    avatar: Icon(
                      Icons.category_outlined,
                      size: AppDimens.iconSm,
                      color: state.selectedCategoryUids.isNotEmpty
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    label: Text(
                      state.selectedCategoryUids.isEmpty
                          ? 'All categories'
                          : state.selectedCategoryUids.length == 1
                          ? state.categories
                                    .cast<Category?>()
                                    .firstWhere(
                                      (Category? c) =>
                                          c?.uid ==
                                          state.selectedCategoryUids.first,
                                      orElse: () => null,
                                    )
                                    ?.name ??
                                '1 category'
                          : '${state.selectedCategoryUids.length} categories',
                    ),
                    selected: state.selectedCategoryUids.isNotEmpty,
                    onSelected: (_) async {
                      unawaited(HapticFeedback.selectionClick());
                      final result = await CategoryFilterSheet.show(
                        context,
                        categories: state.categories,
                        selectedCategoryUids: state.selectedCategoryUids,
                      );
                      if (result != null && context.mounted) {
                        unawaited(
                          context.read<ReportsCubit>().load(
                            categoryUids: result,
                            clearCategories: result.isEmpty,
                          ),
                        );
                      }
                    },
                  ),
                  if (state.selectedCategoryUids.isNotEmpty)
                    ActionChip(
                      label: const Text(AppStrings.filterClear),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        context.read<ReportsCubit>().load(
                          clearCategories: true,
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: _SummaryStatsRow(
              snapshot: snapshot,
              previous: previous,
              currency: currency,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              children: <Widget>[
                StaggeredEntrance(
                  index: 0,
                  child: _IncomeVsExpenseCard(
                    snapshot: snapshot,
                    subtitle: subtitle,
                    currency: currency,
                    onExportPdf: () => onExport('pdf'),
                    onExportXlsx: () => onExport('xlsx'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StaggeredEntrance(
                  index: 1,
                  child: _TrendLineCard(
                    snapshot: snapshot,
                    previous: previous,
                    subtitle: subtitle,
                    currency: currency,
                    onExportPdf: () => onExport('pdf'),
                    onExportXlsx: () => onExport('xlsx'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StaggeredEntrance(
                  index: 2,
                  child: _CategoryBreakdownCard(
                    snapshot: snapshot,
                    categories: state.categories,
                    subtitle: subtitle,
                    currency: currency,
                    onExportPdf: () => onExport('pdf'),
                    onExportXlsx: () => onExport('xlsx'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StaggeredEntrance(
                  index: 3,
                  child: _NetWorthAreaCard(
                    snapshot: snapshot,
                    subtitle: subtitle,
                    currency: currency,
                    onExportPdf: () => onExport('pdf'),
                    onExportXlsx: () => onExport('xlsx'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StaggeredEntrance(
                  index: 4,
                  child: _BudgetVsActualCard(
                    budgets: snapshot.budgetProgress,
                    subtitle: subtitle,
                    currency: currency,
                    appColors: appColors,
                    onExportPdf: () => onExport('pdf'),
                    onExportXlsx: () => onExport('xlsx'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StaggeredEntrance(
                  index: 5,
                  child: _TopPayeesCard(
                    payees: snapshot.topPayees,
                    totalExpenseMinor: snapshot.totalExpenseMinor,
                    subtitle: subtitle,
                    currency: currency,
                    onExportPdf: () => onExport('pdf'),
                    onExportXlsx: () => onExport('xlsx'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StaggeredEntrance(
                  index: 6,
                  child: _CashFlowCard(
                    snapshot: snapshot,
                    subtitle: subtitle,
                    currency: currency,
                    onExportPdf: () => onExport('pdf'),
                    onExportXlsx: () => onExport('xlsx'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStatsRow extends StatelessWidget {
  const _SummaryStatsRow({
    required this.snapshot,
    required this.previous,
    required this.currency,
  });

  final ReportSnapshot snapshot;
  final ReportSnapshot? previous;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Row(
      children: <Widget>[
        Expanded(
          child: _StatTile(
            label: 'Income',
            amountMinor: snapshot.totalIncomeMinor,
            previousMinor: previous?.totalIncomeMinor,
            currency: currency,
            color: appColors.income,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatTile(
            label: 'Expense',
            amountMinor: snapshot.totalExpenseMinor,
            previousMinor: previous?.totalExpenseMinor,
            currency: currency,
            color: appColors.expense,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatTile(
            label: 'Net',
            amountMinor: snapshot.netCashFlowMinor,
            previousMinor: previous?.netCashFlowMinor,
            currency: currency,
            color: snapshot.netCashFlowMinor >= 0
                ? appColors.income
                : appColors.expense,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.amountMinor,
    required this.previousMinor,
    required this.currency,
    required this.color,
  });

  final String label;
  final int amountMinor;
  final int? previousMinor;
  final String currency;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    String? deltaLabel;
    if (previousMinor != null && previousMinor != 0) {
      final pct =
          (((amountMinor - previousMinor!) / previousMinor!.abs()) * 100)
              .round();
      deltaLabel = pct >= 0 ? '+$pct%' : '$pct%';
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.ms),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AnimatedCounter(
              amountMinor: amountMinor,
              currencyCode: currency,
              style: AppTextStyles.amountSmall(context),
              color: color,
            ),
          ),
          if (deltaLabel != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              '$deltaLabel vs prev',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _IncomeVsExpenseCard extends StatelessWidget {
  const _IncomeVsExpenseCard({
    required this.snapshot,
    required this.subtitle,
    required this.currency,
    required this.onExportPdf,
    required this.onExportXlsx,
  });

  final ReportSnapshot snapshot;
  final String subtitle;
  final String currency;
  final VoidCallback onExportPdf;
  final VoidCallback onExportXlsx;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final points = snapshot.monthlyTrend;
    final scale = math
        .pow(10, CurrencyFormatter.decimalDigitsFor(currency))
        .toDouble();

    final maxMinor = points.fold<int>(
      1,
      (int maxVal, MonthlyTrendPoint p) =>
          math.max(maxVal, math.max(p.incomeMinor, p.expenseMinor)),
    );
    final maxY = (maxMinor / scale) * 1.18;
    final net = snapshot.netCashFlowMinor;

    Widget chart = BarChart(
      duration: disableAnimations ? AppDurations.zero : AppDurations.chart,
      BarChartData(
        maxY: maxY <= 0 ? 100 : maxY,
        minY: 0,
        borderData: FlBorderData(show: false),
        gridData: _dashedHorizontalGrid(scheme),
        titlesData: _buildAxisTitles(
          context,
          currency: currency,
          scale: scale,
          bottomLabels: points.map((MonthlyTrendPoint p) => p.label).toList(),
        ),
        barTouchData: BarTouchData(
          touchCallback: (FlTouchEvent event, BarTouchResponse? response) {
            if (event is FlTapDownEvent && response?.spot != null) {
              HapticFeedback.selectionClick();
            }
          },
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => scheme.surfaceContainerHigh,
            tooltipBorderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            getTooltipItem:
                (
                  BarChartGroupData group,
                  int groupIndex,
                  BarChartRodData rod,
                  int rodIndex,
                ) {
                  final p = points[group.x];
                  final isIncome = rodIndex == 0;
                  final valMinor = isIncome ? p.incomeMinor : p.expenseMinor;
                  return BarTooltipItem(
                    '${p.label} · ${isIncome ? 'Income' : 'Expense'}\n'
                    '${CurrencyFormatter.formatCompact(valMinor, currencyCode: currency)}',
                    textTheme.labelSmall!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  );
                },
          ),
        ),
        barGroups: List<BarChartGroupData>.generate(points.length, (int i) {
          final p = points[i];
          return BarChartGroupData(
            x: i,
            barsSpace: AppDimens.s4,
            barRods: <BarChartRodData>[
              BarChartRodData(
                toY: p.incomeMinor / scale,
                width: AppDimens.chartBarWidth / 1.4,
                color: appColors.income,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppDimens.r6),
                ),
              ),
              BarChartRodData(
                toY: p.expenseMinor / scale,
                width: AppDimens.chartBarWidth / 1.4,
                color: appColors.expense,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppDimens.r6),
                ),
              ),
            ],
          );
        }),
      ),
    );

    if (points.length > 6) {
      chart = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: points.length * 64.0, child: chart),
      );
    }

    return ChartCard(
      title: 'Income vs Expense',
      subtitle: subtitle,
      isEmpty: points.every(
        (MonthlyTrendPoint p) => p.incomeMinor == 0 && p.expenseMinor == 0,
      ),
      onExportPdf: onExportPdf,
      onExportXlsx: onExportXlsx,
      headerBottom: StatusChip(
        label:
            'Net ${net >= 0 ? '+' : ''}${CurrencyFormatter.formatCompact(net, currencyCode: currency)}',
        color: net >= 0 ? appColors.income : appColors.expense,
      ),
      footer: ChartLegend(
        items: <ChartLegendItem>[
          ChartLegendItem(
            label: 'Income',
            color: appColors.income,
            value: CurrencyFormatter.formatCompact(
              snapshot.totalIncomeMinor,
              currencyCode: currency,
            ),
          ),
          ChartLegendItem(
            label: 'Expense',
            color: appColors.expense,
            value: CurrencyFormatter.formatCompact(
              snapshot.totalExpenseMinor,
              currencyCode: currency,
            ),
          ),
        ],
      ),
      child: SizedBox(height: AppDimens.chartHeight, child: chart),
    );
  }
}

class _TrendLineCard extends StatelessWidget {
  const _TrendLineCard({
    required this.snapshot,
    required this.previous,
    required this.subtitle,
    required this.currency,
    required this.onExportPdf,
    required this.onExportXlsx,
  });

  final ReportSnapshot snapshot;
  final ReportSnapshot? previous;
  final String subtitle;
  final String currency;
  final VoidCallback onExportPdf;
  final VoidCallback onExportXlsx;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final points = snapshot.monthlyTrend;
    final prevPoints = previous?.monthlyTrend ?? const <MonthlyTrendPoint>[];
    final scale = math
        .pow(10, CurrencyFormatter.decimalDigitsFor(currency))
        .toDouble();

    final maxMinor = points.fold<int>(
      1,
      (int m, MonthlyTrendPoint p) => math.max(m, p.expenseMinor),
    );
    final maxY = (maxMinor / scale) * 1.2;

    return ChartCard(
      title: 'Spending Trend',
      subtitle: subtitle,
      isEmpty: points.every((MonthlyTrendPoint p) => p.expenseMinor == 0),
      emptyIcon: Icons.show_chart_rounded,
      onExportPdf: onExportPdf,
      onExportXlsx: onExportXlsx,
      footer: ChartLegend(
        items: <ChartLegendItem>[
          ChartLegendItem(label: 'Current period', color: scheme.primary),
          if (prevPoints.isNotEmpty)
            ChartLegendItem(
              label: 'Previous period',
              color: scheme.onSurfaceVariant,
              isDashed: true,
            ),
        ],
      ),
      child: SizedBox(
        height: AppDimens.chartHeight,
        child: LineChart(
          duration: disableAnimations ? AppDurations.zero : AppDurations.chart,
          LineChartData(
            minY: 0,
            maxY: maxY <= 0 ? 100 : maxY,
            borderData: FlBorderData(show: false),
            gridData: _dashedHorizontalGrid(scheme),
            titlesData: _buildAxisTitles(
              context,
              currency: currency,
              scale: scale,
              bottomLabels: points
                  .map((MonthlyTrendPoint p) => p.label)
                  .toList(),
            ),
            lineTouchData: LineTouchData(
              touchCallback: (FlTouchEvent event, LineTouchResponse? resp) {
                if (event is FlTapDownEvent && resp?.lineBarSpots != null) {
                  HapticFeedback.selectionClick();
                }
              },
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => scheme.surfaceContainerHigh,
                tooltipBorderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                getTooltipItems: (List<LineBarSpot> spots) {
                  return spots.map((LineBarSpot spot) {
                    final idx = spot.x.toInt().clamp(0, points.length - 1);
                    final label = points[idx].label;
                    final minor = (spot.y * scale).round();
                    return LineTooltipItem(
                      '$label: ${CurrencyFormatter.formatCompact(minor, currencyCode: currency)}',
                      textTheme.labelSmall!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
            lineBarsData: <LineChartBarData>[
              if (prevPoints.isNotEmpty)
                LineChartBarData(
                  spots: List<FlSpot>.generate(
                    math.min(points.length, prevPoints.length),
                    (int i) => FlSpot(
                      i.toDouble(),
                      prevPoints[i].expenseMinor / scale,
                    ),
                  ),
                  isCurved: true,
                  curveSmoothness: 0.25,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
                  barWidth: 2,
                  dashArray: <int>[6, 4],
                  dotData: const FlDotData(show: false),
                ),
              LineChartBarData(
                spots: List<FlSpot>.generate(
                  points.length,
                  (int i) =>
                      FlSpot(i.toDouble(), points[i].expenseMinor / scale),
                ),
                isCurved: true,
                curveSmoothness: 0.25,
                color: scheme.primary,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      scheme.primary.withValues(alpha: 0.25),
                      scheme.primary.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryBreakdownCard extends StatefulWidget {
  const _CategoryBreakdownCard({
    required this.snapshot,
    required this.categories,
    required this.subtitle,
    required this.currency,
    required this.onExportPdf,
    required this.onExportXlsx,
  });

  final ReportSnapshot snapshot;
  final List<Category> categories;
  final String subtitle;
  final String currency;
  final VoidCallback onExportPdf;
  final VoidCallback onExportXlsx;

  @override
  State<_CategoryBreakdownCard> createState() => _CategoryBreakdownCardState();
}

class _CategoryBreakdownCardState extends State<_CategoryBreakdownCard> {
  final ValueNotifier<int?> _touchedIndexNotifier = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _touchedIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppChartPalette.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final slices = widget.snapshot.categoryBreakdown;

    return ValueListenableBuilder<int?>(
      valueListenable: _touchedIndexNotifier,
      builder: (BuildContext context, int? touchedIndex, _) {
        final selectedSlice =
            touchedIndex != null && touchedIndex < slices.length
            ? slices[touchedIndex]
            : null;

        return ChartCard(
          title: 'Category Breakdown',
          subtitle: widget.subtitle,
          isEmpty: slices.isEmpty,
          emptyIcon: Icons.pie_chart_outline_rounded,
          onExportPdf: widget.onExportPdf,
          onExportXlsx: widget.onExportXlsx,
          footer: Column(
            children: List<Widget>.generate(slices.length, (int i) {
              final slice = slices[i];
              final color = AppColors.resolveColor(
                slice.colorValue,
                fallback: palette[i % palette.length],
              );
              Category? category;
              for (final c in widget.categories) {
                if (c.uid == slice.categoryUid) {
                  category = c;
                  break;
                }
              }
              return InkWell(
                onTap: () => context.go(AppRoutes.transactions),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          CategoryAvatar(
                            iconName: category?.iconName ?? 'category',
                            colorValue: color.toARGB32(),
                            size: AppDimens.avatarMd,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              slice.categoryName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${(slice.percent * 100).toStringAsFixed(0)}%',
                            style: textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          AmountText(
                            amountMinor: slice.amountMinor,
                            currencyCode: widget.currency,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppDimens.r6),
                        child: LinearProgressIndicator(
                          value: slice.percent.clamp(0.0, 1.0),
                          minHeight: AppDimens.s4,
                          color: color,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          child: SizedBox(
            height: AppDimens.chartHeight,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                PieChart(
                  PieChartData(
                    centerSpaceRadius: 70,
                    sectionsSpace: 3,
                    pieTouchData: PieTouchData(
                      touchCallback:
                          (FlTouchEvent event, PieTouchResponse? response) {
                            if (event is FlTapDownEvent) {
                              HapticFeedback.selectionClick();
                            }
                            final idx =
                                response?.touchedSection?.touchedSectionIndex;
                            _touchedIndexNotifier.value =
                                idx != null && idx >= 0 ? idx : null;
                          },
                    ),
                    sections: List<PieChartSectionData>.generate(
                      slices.length,
                      (int i) {
                        final slice = slices[i];
                        final isTouched = i == touchedIndex;
                        final color = AppColors.resolveColor(
                          slice.colorValue,
                          fallback: palette[i % palette.length],
                        );
                        return PieChartSectionData(
                          value: slice.amountMinor.toDouble(),
                          color: color,
                          radius: isTouched ? 36 : 28,
                          showTitle: false,
                        );
                      },
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      selectedSlice?.categoryName ?? 'Total',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    AnimatedCounter(
                      amountMinor:
                          selectedSlice?.amountMinor ??
                          widget.snapshot.totalExpenseMinor,
                      currencyCode: widget.currency,
                      style: AppTextStyles.amountSmall(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NetWorthAreaCard extends StatelessWidget {
  const _NetWorthAreaCard({
    required this.snapshot,
    required this.subtitle,
    required this.currency,
    required this.onExportPdf,
    required this.onExportXlsx,
  });

  final ReportSnapshot snapshot;
  final String subtitle;
  final String currency;
  final VoidCallback onExportPdf;
  final VoidCallback onExportXlsx;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final points = snapshot.monthlyTrend;
    final scale = math
        .pow(10, CurrencyFormatter.decimalDigitsFor(currency))
        .toDouble();

    // Reconstruct monthly net worth trajectory leading to current netWorthMinor.
    final series = <double>[];
    var running = snapshot.netWorthMinor.toDouble();
    for (var i = points.length - 1; i >= 0; i--) {
      series.insert(0, running / scale);
      running -= points[i].netMinor;
    }
    final changeMinor = points.fold<int>(
      0,
      (int sum, MonthlyTrendPoint p) => sum + p.netMinor,
    );

    final minY = series.isEmpty
        ? 0.0
        : series.reduce(math.min) * (series.reduce(math.min) < 0 ? 1.15 : 0.85);
    final maxY = series.isEmpty ? 100.0 : series.reduce(math.max) * 1.15;

    return ChartCard(
      title: 'Net Worth',
      subtitle: subtitle,
      isEmpty: series.isEmpty,
      emptyIcon: Icons.account_balance_outlined,
      onExportPdf: onExportPdf,
      onExportXlsx: onExportXlsx,
      headerBottom: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          AnimatedCounter(
            amountMinor: snapshot.netWorthMinor,
            currencyCode: currency,
            style: AppTextStyles.amountMedium(context),
          ),
          StatusChip(
            label:
                '${changeMinor >= 0 ? '+' : ''}${CurrencyFormatter.formatCompact(changeMinor, currencyCode: currency)}',
            color: changeMinor >= 0 ? appColors.income : appColors.expense,
          ),
        ],
      ),
      child: SizedBox(
        height: AppDimens.chartHeight,
        child: LineChart(
          duration: disableAnimations ? AppDurations.zero : AppDurations.chart,
          LineChartData(
            minY: minY == maxY ? minY - 10 : minY,
            maxY: minY == maxY ? maxY + 10 : maxY,
            borderData: FlBorderData(show: false),
            gridData: _dashedHorizontalGrid(scheme),
            titlesData: _buildAxisTitles(
              context,
              currency: currency,
              scale: scale,
              bottomLabels: points
                  .map((MonthlyTrendPoint p) => p.label)
                  .toList(),
            ),
            lineBarsData: <LineChartBarData>[
              LineChartBarData(
                spots: List<FlSpot>.generate(
                  series.length,
                  (int i) => FlSpot(i.toDouble(), series[i]),
                ),
                isCurved: true,
                curveSmoothness: 0.25,
                color: appColors.transfer,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      appColors.transfer.withValues(alpha: 0.25),
                      appColors.transfer.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetVsActualCard extends StatelessWidget {
  const _BudgetVsActualCard({
    required this.budgets,
    required this.subtitle,
    required this.currency,
    required this.appColors,
    required this.onExportPdf,
    required this.onExportXlsx,
  });

  final List<BudgetProgress> budgets;
  final String subtitle;
  final String currency;
  final AppColors appColors;
  final VoidCallback onExportPdf;
  final VoidCallback onExportXlsx;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ChartCard(
      title: 'Budget vs Actual',
      subtitle: subtitle,
      isEmpty: budgets.isEmpty,
      emptyMessage: 'Create a budget in Plan to compare spending',
      emptyIcon: Icons.pie_chart_outline_rounded,
      onExportPdf: onExportPdf,
      onExportXlsx: onExportXlsx,
      child: Column(
        children: budgets.map((BudgetProgress b) {
          final color = switch (b.health) {
            BudgetHealthStatus.green => appColors.income,
            BudgetHealthStatus.amber => appColors.warning,
            BudgetHealthStatus.red => appColors.expense,
          };
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.ms),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        b.budget.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${CurrencyFormatter.formatCompact(b.spentMinor, currencyCode: currency)} / '
                      '${CurrencyFormatter.formatCompact(b.effectiveLimitMinor, currencyCode: currency)}',
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimens.r6),
                  child: LinearProgressIndicator(
                    value: b.clampedRatio,
                    minHeight: AppDimens.s10,
                    color: color,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TopPayeesCard extends StatelessWidget {
  const _TopPayeesCard({
    required this.payees,
    required this.totalExpenseMinor,
    required this.subtitle,
    required this.currency,
    required this.onExportPdf,
    required this.onExportXlsx,
  });

  final List<PayeeTotal> payees;
  final int totalExpenseMinor;
  final String subtitle;
  final String currency;
  final VoidCallback onExportPdf;
  final VoidCallback onExportXlsx;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final maxMinor = payees.isEmpty ? 1 : payees.first.amountMinor;

    return ChartCard(
      title: 'Top Payees',
      subtitle: subtitle,
      isEmpty: payees.isEmpty,
      emptyMessage: 'No payee expenses recorded in this period',
      emptyIcon: Icons.storefront_outlined,
      onExportPdf: onExportPdf,
      onExportXlsx: onExportXlsx,
      child: Column(
        children: List<Widget>.generate(payees.length, (int i) {
          final payee = payees[i];
          final share = maxMinor <= 0 ? 0.0 : payee.amountMinor / maxMinor;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.ms),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      '#${i + 1}',
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        payee.payee,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AmountText(
                      amountMinor: payee.amountMinor,
                      currencyCode: currency,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimens.r6),
                  child: LinearProgressIndicator(
                    value: share.clamp(0.0, 1.0),
                    minHeight: AppDimens.s6,
                    color: scheme.primary,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _CashFlowCard extends StatelessWidget {
  const _CashFlowCard({
    required this.snapshot,
    required this.subtitle,
    required this.currency,
    required this.onExportPdf,
    required this.onExportXlsx,
  });

  final ReportSnapshot snapshot;
  final String subtitle;
  final String currency;
  final VoidCallback onExportPdf;
  final VoidCallback onExportXlsx;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final scale = math
        .pow(10, CurrencyFormatter.decimalDigitsFor(currency))
        .toDouble();

    final income = snapshot.totalIncomeMinor / scale;
    final expense = snapshot.totalExpenseMinor / scale;
    final net = snapshot.netCashFlowMinor / scale;
    final maxY = math.max(
      10.0,
      math.max(income, math.max(expense, net.abs())) * 1.2,
    );
    final minY = net < 0 ? net * 1.2 : 0.0;

    return ChartCard(
      title: 'Cash Flow',
      subtitle: subtitle,
      isEmpty:
          snapshot.totalIncomeMinor == 0 && snapshot.totalExpenseMinor == 0,
      emptyIcon: Icons.swap_vert_rounded,
      onExportPdf: onExportPdf,
      onExportXlsx: onExportXlsx,
      child: SizedBox(
        height: AppDimens.chartHeight,
        child: BarChart(
          duration: disableAnimations ? AppDurations.zero : AppDurations.chart,
          BarChartData(
            minY: minY,
            maxY: maxY,
            borderData: FlBorderData(show: false),
            gridData: _dashedHorizontalGrid(scheme),
            titlesData: _buildAxisTitles(
              context,
              currency: currency,
              scale: scale,
              bottomLabels: const <String>['Income', 'Expense', 'Net'],
            ),
            barGroups: <BarChartGroupData>[
              BarChartGroupData(
                x: 0,
                barRods: <BarChartRodData>[
                  BarChartRodData(
                    toY: income,
                    width: AppDimens.s24,
                    color: appColors.income,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppDimens.r6),
                    ),
                  ),
                ],
              ),
              BarChartGroupData(
                x: 1,
                barRods: <BarChartRodData>[
                  BarChartRodData(
                    toY: expense,
                    width: AppDimens.s24,
                    color: appColors.expense,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppDimens.r6),
                    ),
                  ),
                ],
              ),
              BarChartGroupData(
                x: 2,
                barRods: <BarChartRodData>[
                  BarChartRodData(
                    toY: net,
                    width: AppDimens.s24,
                    color: net >= 0 ? appColors.transfer : appColors.expense,
                    borderRadius: BorderRadius.vertical(
                      top: net >= 0
                          ? const Radius.circular(AppDimens.r6)
                          : Radius.zero,
                      bottom: net < 0
                          ? const Radius.circular(AppDimens.r6)
                          : Radius.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

FlGridData _dashedHorizontalGrid(ColorScheme scheme) {
  return FlGridData(
    show: true,
    drawVerticalLine: false,
    getDrawingHorizontalLine: (double value) => FlLine(
      color: scheme.outlineVariant.withValues(alpha: 0.4),
      strokeWidth: 1,
      dashArray: <int>[4, 4],
    ),
  );
}

FlTitlesData _buildAxisTitles(
  BuildContext context, {
  required String currency,
  required double scale,
  required List<String> bottomLabels,
}) {
  final scheme = Theme.of(context).colorScheme;
  final textTheme = Theme.of(context).textTheme;
  final step = math.max(1, (bottomLabels.length / 6).ceil());

  return FlTitlesData(
    topTitles: const AxisTitles(),
    rightTitles: const AxisTitles(),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: AppDimens.s32 + AppDimens.s20,
        getTitlesWidget: (double value, TitleMeta meta) {
          if (value == meta.min && value == 0) {
            return const SizedBox.shrink();
          }
          return Text(
            CurrencyFormatter.formatCompact(
              (value * scale).round(),
              currencyCode: currency,
            ),
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: 1,
        getTitlesWidget: (double value, TitleMeta meta) {
          final idx = value.toInt();
          if (idx < 0 || idx >= bottomLabels.length || idx % step != 0) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              bottomLabels[idx],
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          );
        },
      ),
    ),
  );
}
