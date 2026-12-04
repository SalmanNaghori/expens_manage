import 'dart:math' as math;

import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_cubit.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_state.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:expens_manage/shared/widgets/status_chip.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Detail view for a single budget showing header ring, daily spend vs
/// limit-pace bar chart, matching transactions, and edit/delete actions.
class BudgetDetailScreen extends StatelessWidget {
  /// Creates a [BudgetDetailScreen].
  const BudgetDetailScreen({
    super.key,
    required this.budgetUid,
    required this.onEditRequested,
  });

  /// UID of the budget to display.
  final String budgetUid;

  /// Callback invoked when the user taps Edit.
  final Future<void> Function(
    BuildContext context,
    List<Category> categories,
    Budget existing,
  )
  onEditRequested;

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<BudgetsCubit, BudgetsState>(
      builder: (BuildContext context, BudgetsState state) {
        if (state is! BudgetsSuccess) {
          return Scaffold(
            appBar: AppBar(title: const Text(AppStrings.tabBudgets)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        BudgetProgress? item;
        for (final b in state.budgets) {
          if (b.budget.uid == budgetUid) {
            item = b;
            break;
          }
        }

        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text(AppStrings.tabBudgets)),
            body: const EmptyState(
              icon: Icons.pie_chart_outline_rounded,
              title: 'Budget not found',
              subtitle: 'This budget may have been deleted.',
            ),
          );
        }

        final progressItem = item;
        final category = _findCategory(
          state.categories,
          progressItem.budget.categoryUid,
        );
        final statusColor = switch (progressItem.health) {
          BudgetHealthStatus.green => appColors.income,
          BudgetHealthStatus.amber => appColors.warning,
          BudgetHealthStatus.red => appColors.expense,
        };
        final statusLabel = _budgetStatusLabel(progressItem, currency);

        return Scaffold(
          appBar: AppBar(
            title: Text(progressItem.budget.name),
            actions: <Widget>[
              IconButton(
                tooltip: 'Edit budget',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => onEditRequested(
                  context,
                  state.categories,
                  progressItem.budget,
                ),
              ),
              IconButton(
                tooltip: AppStrings.deleteLabel,
                icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
                onPressed: () => _confirmDelete(context, progressItem.budget),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            children: <Widget>[
              AppCard(
                child: Row(
                  children: <Widget>[
                    AnimatedProgressRing(
                      progress: progressItem.clampedRatio,
                      color: statusColor,
                      size: AppDimens.emptyBadgeSize,
                      strokeWidth: AppDimens.s8,
                      center: Text(
                        '${progressItem.usedPercent}%',
                        style: AppTextStyles.amountSmall(
                          context,
                        ).copyWith(color: statusColor),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              if (category != null) ...<Widget>[
                                CategoryAvatar(
                                  iconName: category.iconName,
                                  colorValue: category.colorValue,
                                  size: AppDimens.avatarSm,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                              ],
                              Expanded(
                                child: Text(
                                  category?.name ?? 'All Expenses',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              StatusChip(
                                label: statusLabel,
                                color: statusColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              _MetricColumn(
                                label: 'Spent',
                                amountMinor: progressItem.spentMinor,
                                currency: currency,
                                color: statusColor,
                              ),
                              _MetricColumn(
                                label: 'Limit',
                                amountMinor: progressItem.effectiveLimitMinor,
                                currency: currency,
                              ),
                              _MetricColumn(
                                label: progressItem.remainingMinor < 0
                                    ? 'Over'
                                    : 'Left',
                                amountMinor: progressItem.remainingMinor.abs(),
                                currency: currency,
                                color: progressItem.remainingMinor < 0
                                    ? appColors.expense
                                    : appColors.income,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _DailySpendChartCard(item: progressItem, currency: currency),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Transactions (${progressItem.matchingTransactions.length})',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (progressItem.matchingTransactions.isEmpty)
                const AppCard(
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No expenses in this period',
                    subtitle: 'Expenses matching this budget will appear here.',
                  ),
                )
              else
                ...progressItem.matchingTransactions.map((TransactionEntry tx) {
                  final txCategory = _findCategory(
                    state.categories,
                    tx.categoryUid,
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.ms,
                      ),
                      child: Row(
                        children: <Widget>[
                          CategoryAvatar(
                            iconName: txCategory?.iconName ?? 'receipt_long',
                            colorValue: txCategory?.colorValue,
                            size: AppDimens.avatarMd,
                          ),
                          const SizedBox(width: AppSpacing.ms),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  tx.payee.isNotEmpty
                                      ? tx.payee
                                      : (tx.note.isNotEmpty
                                            ? tx.note
                                            : txCategory?.name ?? 'Expense'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleSmall,
                                ),
                                Text(
                                  AppDateUtils.formatShortDate(tx.dateUtc),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AmountText(
                            amountMinor: tx.amountMinor,
                            currencyCode: currency,
                            type: TransactionType.expense,
                            showSign: true,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Budget budget) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete budget?'),
          content: Text('Move "${budget.name}" to the recycle bin?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppStrings.cancelLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(AppStrings.deleteLabel),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await context.read<BudgetsCubit>().deleteBudget(budget.uid);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.amountMinor,
    required this.currency,
    this.color,
  });

  final String label;
  final int amountMinor;
  final String currency;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        AmountText(
          amountMinor: amountMinor,
          currencyCode: currency,
          color: color,
          style: AppTextStyles.amountSmall(context),
        ),
      ],
    );
  }
}

class _DailySpendChartCard extends StatelessWidget {
  const _DailySpendChartCard({required this.item, required this.currency});

  final BudgetProgress item;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final start = item.window.startUtc;
    final end = item.window.endUtc;
    final totalDays = math.max(1, end.difference(start).inDays + 1);

    final scale = math
        .pow(10, CurrencyFormatter.decimalDigitsFor(currency))
        .toDouble();
    final dailyTotals = List<double>.filled(totalDays, 0);
    for (final tx in item.matchingTransactions) {
      final dayIndex = tx.dateUtc.toUtc().difference(start).inDays;
      if (dayIndex >= 0 && dayIndex < totalDays) {
        dailyTotals[dayIndex] += tx.amountMinor / scale;
      }
    }

    final limitMajor = item.effectiveLimitMinor / scale;
    final dailyPace = totalDays > 0 ? limitMajor / totalDays : 0.0;
    final maxDaily = dailyTotals.fold<double>(
      dailyPace * 1.4,
      (double prev, double val) => math.max(prev, val),
    );
    final maxY = maxDaily <= 0 ? 100.0 : maxDaily * 1.15;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Daily Spend vs Pace',
                  style: textTheme.titleMedium,
                ),
              ),
              Text(
                'Pace: ${CurrencyFormatter.formatCompact((dailyPace * 100).round(), currencyCode: currency)}/day',
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: AppDimens.chartHeight,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                minY: 0,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (double value) => FlLine(
                    color: scheme.outlineVariant.withValues(alpha: 0.4),
                    strokeWidth: 1,
                    dashArray: <int>[4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                extraLinesData: ExtraLinesData(
                  horizontalLines: <HorizontalLine>[
                    if (dailyPace > 0)
                      HorizontalLine(
                        y: dailyPace,
                        color: appColors.warning,
                        strokeWidth: 1.5,
                        dashArray: <int>[6, 4],
                      ),
                  ],
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: AppDimens.s32 + AppDimens.s16,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        if (value == 0) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          CurrencyFormatter.formatCompact(
                            (value * 100).round(),
                            currencyCode: currency,
                          ),
                          style: textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: math.max(1, (totalDays / 5).floor()).toDouble(),
                      getTitlesWidget: (double value, TitleMeta meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= totalDays) {
                          return const SizedBox.shrink();
                        }
                        final date = start.add(Duration(days: idx));
                        return Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            '${date.day}',
                            style: textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List<BarChartGroupData>.generate(totalDays, (int i) {
                  final val = dailyTotals[i];
                  final barColor = val > dailyPace && dailyPace > 0
                      ? appColors.expense
                      : scheme.primary;
                  return BarChartGroupData(
                    x: i,
                    barRods: <BarChartRodData>[
                      BarChartRodData(
                        toY: val,
                        width: totalDays > 20 ? 5 : AppDimens.chartBarWidth,
                        color: barColor,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppDimens.r6),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Category? _findCategory(List<Category> categories, String? uid) {
  if (uid == null) {
    return null;
  }
  for (final c in categories) {
    if (c.uid == uid) {
      return c;
    }
  }
  return null;
}

String _budgetStatusLabel(BudgetProgress item, String currency) {
  if (item.remainingMinor < 0) {
    return 'Over by ${CurrencyFormatter.formatCompact(item.remainingMinor.abs(), currencyCode: currency)}';
  }
  if (item.health == BudgetHealthStatus.amber) {
    return '${item.usedPercent}% used';
  }
  return 'On track';
}
