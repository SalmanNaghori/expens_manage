import 'dart:math' as math;

import 'package:animations/animations.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_cubit.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_state.dart';
import 'package:expens_manage/features/budgets/presentation/screens/budget_detail_screen.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:expens_manage/shared/widgets/staggered_entrance.dart';
import 'package:expens_manage/shared/widgets/status_chip.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the Add/Edit budget modal bottom sheet over the root navigator so the
/// floating bottom bar stays hidden.
Future<void> openBudgetFormSheet(
  BuildContext context, {
  required List<Category> categories,
  Budget? existing,
  String? suggestedName,
  String? suggestedCategoryUid,
}) async {
  final cubit = context.read<BudgetsCubit>();
  await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return BlocProvider<BudgetsCubit>.value(
        value: cubit,
        child: _BudgetFormSheet(
          categories: categories,
          existing: existing,
          suggestedName: suggestedName,
          suggestedCategoryUid: suggestedCategoryUid,
        ),
      );
    },
  );
}

/// Standalone Budgets route wrapper.
class BudgetsScreen extends StatelessWidget {
  /// Creates a [BudgetsScreen].
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BudgetsCubit, BudgetsState>(
      builder: (BuildContext context, BudgetsState state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.tabBudgets),
            actions: <Widget>[
              if (state is BudgetsSuccess)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: IconButton.filledTonal(
                    tooltip: AppStrings.addBudgetLabel,
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () => openBudgetFormSheet(
                      context,
                      categories: state.categories,
                    ),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: BudgetsBody(
              bottomPadding: AppSpacing.shellBottomClearance(context),
            ),
          ),
        );
      },
    );
  }
}

/// Embedded Budgets view used inside the Plan tab and [BudgetsScreen].
class BudgetsBody extends StatelessWidget {
  /// Creates a [BudgetsBody].
  const BudgetsBody({
    super.key,
    this.bottomPadding = AppSpacing.bottomBarClearance,
  });

  /// Bottom scroll clearance (defaults to floating bottom bar clearance).
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BudgetsCubit, BudgetsState>(
      builder: (BuildContext context, BudgetsState state) {
        return switch (state) {
          BudgetsInitial() ||
          BudgetsLoading() => const ShimmerLoader(itemCount: 4),
          BudgetsError(:final message) => EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load budgets',
            subtitle: message,
            actionLabel: AppStrings.retryLabel,
            onAction: () => context.read<BudgetsCubit>().load(),
          ),
          BudgetsSuccess() => _BudgetsSuccessBody(
            state: state,
            bottomPadding: bottomPadding,
          ),
        };
      },
    );
  }
}

class _BudgetsSuccessBody extends StatelessWidget {
  const _BudgetsSuccessBody({required this.state, required this.bottomPadding});

  final BudgetsSuccess state;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final month = state.selectedMonthUtc ?? AppDateUtils.nowUtc();
    final budgets = state.budgets;
    final categories = state.categories;

    if (budgets.isEmpty) {
      return ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          bottomPadding,
        ),
        children: <Widget>[
          _MonthSwitcherRow(monthUtc: month),
          const SizedBox(height: AppSpacing.md),
          EmptyState(
            icon: Icons.pie_chart_outline_rounded,
            title: 'No budgets yet',
            subtitle:
                'Set monthly spending limits per category to stay on pace.',
            actionLabel: 'Create budget',
            onAction: () =>
                openBudgetFormSheet(context, categories: categories),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: <String>['Food', 'Transport', 'Shopping'].map((
                String label,
              ) {
                final match = _matchCategoryByKeyword(categories, label);
                return ActionChip(
                  avatar: CategoryAvatar(
                    iconName: match?.iconName ?? 'category',
                    colorValue: match?.colorValue,
                    size: AppDimens.avatarSm,
                  ),
                  label: Text(label),
                  onPressed: () => openBudgetFormSheet(
                    context,
                    categories: categories,
                    suggestedName: label,
                    suggestedCategoryUid: match?.uid,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<BudgetsCubit>().load(),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          bottomPadding,
        ),
        children: <Widget>[
          _MonthSwitcherRow(monthUtc: month),
          const SizedBox(height: AppSpacing.sm),
          StaggeredEntrance(
            index: 0,
            child: _BudgetSummaryHero(budgets: budgets, monthUtc: month),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Categories', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ...List<Widget>.generate(budgets.length, (int index) {
            final item = budgets[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: StaggeredEntrance(
                index: index + 1,
                child: _BudgetCategoryCard(
                  item: item,
                  categories: categories,
                  referenceMonthUtc: month,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MonthSwitcherRow extends StatelessWidget {
  const _MonthSwitcherRow({required this.monthUtc});

  final DateTime monthUtc;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final locale = Localizations.maybeLocaleOf(context)?.languageCode;
    final label = AppDateUtils.formatFullMonthYear(monthUtc, locale: locale);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        IconButton(
          tooltip: 'Previous month',
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: () => context.read<BudgetsCubit>().changeMonth(-1),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: disableAnimations ? AppDurations.zero : AppDurations.fast,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: Text(
              label,
              key: ValueKey<String>(label),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Next month',
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: () => context.read<BudgetsCubit>().changeMonth(1),
        ),
      ],
    );
  }
}

class _BudgetSummaryHero extends StatelessWidget {
  const _BudgetSummaryHero({required this.budgets, required this.monthUtc});

  final List<BudgetProgress> budgets;
  final DateTime monthUtc;

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;
    final appColors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final totalLimit = budgets.fold<int>(
      0,
      (int sum, BudgetProgress b) => sum + b.effectiveLimitMinor,
    );
    final totalSpent = budgets.fold<int>(
      0,
      (int sum, BudgetProgress b) => sum + b.spentMinor,
    );
    final remaining = totalLimit - totalSpent;
    final ratio = totalLimit <= 0
        ? 0.0
        : (totalSpent / totalLimit).clamp(0.0, 1.0);
    final usedPercent = totalLimit <= 0
        ? 0
        : ((totalSpent * 100) / totalLimit).round();

    final avgAlert = budgets.isEmpty
        ? 80
        : (budgets.fold<int>(
                    0,
                    (int sum, BudgetProgress b) =>
                        sum + b.budget.alertThresholdPercent,
                  ) /
                  budgets.length)
              .round();

    final Color ringColor;
    if (remaining < 0) {
      ringColor = AppColors.heroExpenseIcon;
    } else if (usedPercent >= avgAlert) {
      ringColor = appColors.warning;
    } else {
      ringColor = AppColors.heroIncomeIcon;
    }

    final daysLeft = _remainingDaysInMonth(monthUtc);
    final safePerDay = remaining > 0 ? (remaining / daysLeft).round() : 0;

    return GradientHeroCard(
      child: Row(
        children: <Widget>[
          AnimatedProgressRing(
            progress: ratio,
            color: ringColor,
            trackColor: AppColors.heroOverlay,
            size: AppDimens.emptyBadgeSize,
            strokeWidth: AppDimens.s8,
            center: Text(
              '$usedPercent%',
              style: AppTextStyles.amountSmall(
                context,
              ).copyWith(color: AppColors.onHero),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Remaining Budget',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.onHeroMuted,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.heroOverlay,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusXl,
                        ),
                      ),
                      child: Text(
                        '$daysLeft d left',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.onHero,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                AnimatedCounter(
                  amountMinor: remaining,
                  currencyCode: currency,
                  style: AppTextStyles.amountHero(context),
                  color: AppColors.onHero,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Spent ${CurrencyFormatter.formatCompact(totalSpent, currencyCode: currency)} '
                  'of ${CurrencyFormatter.formatCompact(totalLimit, currencyCode: currency)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.onHeroMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Safe to spend today: ${CurrencyFormatter.format(safePerDay, currencyCode: currency)}',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.onHero,
                    fontWeight: FontWeight.w600,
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

class _BudgetCategoryCard extends StatelessWidget {
  const _BudgetCategoryCard({
    required this.item,
    required this.categories,
    required this.referenceMonthUtc,
  });

  final BudgetProgress item;
  final List<Category> categories;
  final DateTime referenceMonthUtc;

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final cubit = context.read<BudgetsCubit>();

    final category = _findCategory(categories, item.budget.categoryUid);
    final barColor = switch (item.health) {
      BudgetHealthStatus.green => appColors.income,
      BudgetHealthStatus.amber => appColors.warning,
      BudgetHealthStatus.red => appColors.expense,
    };

    final statusLabel = item.remainingMinor < 0
        ? 'Over by ${CurrencyFormatter.formatCompact(item.remainingMinor.abs(), currencyCode: currency)}'
        : item.health == BudgetHealthStatus.amber
        ? '${item.usedPercent}% used'
        : 'On track';

    final paceRatio = _paceRatio(item.window, referenceMonthUtc);

    return OpenContainer(
      useRootNavigator: true,
      closedElevation: 0,
      openElevation: 0,
      closedColor: scheme.surfaceContainerLow,
      openColor: scheme.surface,
      transitionDuration: disableAnimations
          ? AppDurations.zero
          : AppDurations.normal,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      openBuilder: (BuildContext ctx, VoidCallback action) {
        return BlocProvider<BudgetsCubit>.value(
          value: cubit,
          child: BudgetDetailScreen(
            budgetUid: item.budget.uid,
            onEditRequested:
                (BuildContext detailCtx, List<Category> cats, Budget existing) {
                  return openBudgetFormSheet(
                    detailCtx,
                    categories: cats,
                    existing: existing,
                  );
                },
          ),
        );
      },
      closedBuilder: (BuildContext ctx, VoidCallback openContainer) {
        return Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: openContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      CategoryAvatar(
                        iconName: category?.iconName ?? 'pie_chart',
                        colorValue: category?.colorValue,
                        size: AppDimens.avatarLg,
                      ),
                      const SizedBox(width: AppSpacing.ms),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.budget.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium,
                            ),
                            Row(
                              children: <Widget>[
                                AmountText(
                                  amountMinor: item.spentMinor,
                                  currencyCode: currency,
                                  style: textTheme.bodySmall,
                                  color: scheme.onSurfaceVariant,
                                ),
                                Text(
                                  ' / ',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                AmountText(
                                  amountMinor: item.effectiveLimitMinor,
                                  currencyCode: currency,
                                  style: textTheme.bodySmall,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      StatusChip(label: statusLabel, color: barColor),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.ms),
                  _AnimatedPaceProgressBar(
                    ratio: item.clampedRatio,
                    paceRatio: paceRatio,
                    barColor: barColor,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedPaceProgressBar extends StatelessWidget {
  const _AnimatedPaceProgressBar({
    required this.ratio,
    required this.paceRatio,
    required this.barColor,
  });

  final double ratio;
  final double paceRatio;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    const barHeight = AppDimens.s10;

    Widget buildBar(double value) {
      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final width = constraints.maxWidth;
          final fillWidth = (width * value.clamp(0.0, 1.0))
              .clamp(0.0, width)
              .toDouble();
          final paceX = (width * paceRatio.clamp(0.0, 1.0))
              .clamp(0.0, math.max(0.0, width - AppDimens.s2))
              .toDouble();

          return SizedBox(
            height: barHeight + AppDimens.s4,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: <Widget>[
                Container(
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppDimens.r6),
                  ),
                ),
                Container(
                  width: fillWidth,
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(AppDimens.r6),
                  ),
                ),
                Positioned(
                  left: paceX,
                  child: Container(
                    width: AppDimens.s2,
                    height: barHeight + AppDimens.s4,
                    decoration: BoxDecoration(
                      color: scheme.onSurface.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(AppDimens.s2),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    if (disableAnimations) {
      return buildBar(ratio);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: ratio),
      duration: AppDurations.chart,
      curve: AppCurves.emphasized,
      builder: (BuildContext context, double value, Widget? _) {
        return buildBar(value);
      },
    );
  }
}

class _BudgetFormSheet extends StatefulWidget {
  const _BudgetFormSheet({
    required this.categories,
    this.existing,
    this.suggestedName,
    this.suggestedCategoryUid,
  });

  final List<Category> categories;
  final Budget? existing;
  final String? suggestedName;
  final String? suggestedCategoryUid;

  @override
  State<_BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends State<_BudgetFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _limitController;
  late final ValueNotifier<_BudgetFormStateData> _formNotifier;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(
      text: existing?.name ?? widget.suggestedName ?? '',
    );
    _limitController = TextEditingController(
      text: existing == null
          ? ''
          : MoneyUtils.toDecimalString(existing.limitMinor),
    );
    _formNotifier = ValueNotifier<_BudgetFormStateData>(
      _BudgetFormStateData(
        period: existing?.period ?? BudgetPeriod.monthly,
        categoryUid: existing?.categoryUid ?? widget.suggestedCategoryUid,
        startDateUtc: existing?.startDateUtc ?? AppDateUtils.nowUtc(),
        endDateUtc: existing?.endDateUtc,
        alertPercent: (existing?.alertThresholdPercent ?? 80).toDouble().clamp(
          50,
          100,
        ),
        rollover: existing?.rolloverEnabled ?? false,
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    _formNotifier.dispose();
    super.dispose();
  }

  int _daysForPeriod(_BudgetFormStateData form) {
    return switch (form.period) {
      BudgetPeriod.weekly => 7,
      BudgetPeriod.monthly => 30,
      BudgetPeriod.custom =>
        form.endDateUtc != null
            ? math.max(
                1,
                form.endDateUtc!.difference(form.startDateUtc).inDays + 1,
              )
            : 30,
    };
  }

  Future<void> _submit() async {
    _formNotifier.value = _formNotifier.value.copyWith(
      clearError: true,
      submitting: true,
    );

    final int limitMinor;
    try {
      limitMinor = MoneyUtils.parseToMinorUnits(_limitController.text);
    } catch (_) {
      _formNotifier.value = _formNotifier.value.copyWith(
        errorText: 'Enter a valid budget limit.',
        submitting: false,
      );
      return;
    }

    final form = _formNotifier.value;
    final ok = await context.read<BudgetsCubit>().saveBudget(
      existing: widget.existing,
      name: _nameController.text,
      categoryUid: form.categoryUid,
      limitMinor: limitMinor,
      period: form.period,
      startDateUtc: form.startDateUtc,
      endDateUtc: form.endDateUtc,
      alertThresholdPercent: form.alertPercent.round(),
      rolloverEnabled: form.rollover,
    );

    if (!mounted) {
      return;
    }
    if (ok) {
      await HapticFeedback.lightImpact();
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } else {
      _formNotifier.value = _formNotifier.value.copyWith(submitting: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ValueListenableBuilder<_BudgetFormStateData>(
        valueListenable: _formNotifier,
        builder: (context, form, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        widget.existing == null
                            ? AppStrings.addBudgetLabel
                            : 'Edit Budget',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('Category', style: textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: <Widget>[
                          ChoiceChip(
                            avatar: const Icon(
                              Icons.all_inclusive_rounded,
                              size: AppDimens.iconSm,
                            ),
                            label: const Text('Overall'),
                            selected: form.categoryUid == null,
                            onSelected: (_) {
                              _formNotifier.value = form.copyWith(
                                clearCategory: true,
                              );
                            },
                          ),
                          ...widget.categories.map((Category c) {
                            final selected = form.categoryUid == c.uid;
                            return ChoiceChip(
                              avatar: CategoryAvatar(
                                iconName: c.iconName,
                                colorValue: c.colorValue,
                                size: AppDimens.avatarSm,
                              ),
                              label: Text(c.name),
                              selected: selected,
                              onSelected: (_) {
                                if (_nameController.text.trim().isEmpty) {
                                  _nameController.text = c.name;
                                }
                                _formNotifier.value = form.copyWith(
                                  categoryUid: c.uid,
                                );
                              },
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Budget Name',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ListenableBuilder(
                        listenable: _limitController,
                        builder: (context, _) {
                          int? parsedMinor;
                          try {
                            if (_limitController.text.trim().isNotEmpty) {
                              parsedMinor = MoneyUtils.parseToMinorUnits(
                                _limitController.text,
                              );
                            }
                          } catch (_) {
                            parsedMinor = null;
                          }
                          final perDayMinor =
                              parsedMinor != null && parsedMinor > 0
                              ? (parsedMinor / _daysForPeriod(form)).round()
                              : null;
                          return TextField(
                            controller: _limitController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: AppTextStyles.amountMedium(context),
                            decoration: InputDecoration(
                              labelText: 'Budget Limit',
                              prefixText:
                                  '${CurrencyFormatter.symbolFor(currency)} ',
                              helperText: perDayMinor == null
                                  ? null
                                  : '${CurrencyFormatter.format(perDayMinor, currencyCode: currency)} / day',
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SegmentedButton<BudgetPeriod>(
                        segments: const <ButtonSegment<BudgetPeriod>>[
                          ButtonSegment<BudgetPeriod>(
                            value: BudgetPeriod.monthly,
                            label: Text('Monthly'),
                          ),
                          ButtonSegment<BudgetPeriod>(
                            value: BudgetPeriod.weekly,
                            label: Text('Weekly'),
                          ),
                          ButtonSegment<BudgetPeriod>(
                            value: BudgetPeriod.custom,
                            label: Text('Custom'),
                          ),
                        ],
                        selected: <BudgetPeriod>{form.period},
                        onSelectionChanged: (Set<BudgetPeriod> s) {
                          _formNotifier.value = form.copyWith(period: s.first);
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text('Alert threshold', style: textTheme.labelLarge),
                          Text(
                            '${form.alertPercent.round()}%',
                            style: textTheme.labelLarge?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: form.alertPercent,
                        min: 50,
                        max: 100,
                        divisions: 10,
                        label: '${form.alertPercent.round()}%',
                        onChanged: (double v) {
                          _formNotifier.value = form.copyWith(alertPercent: v);
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: form.rollover,
                        onChanged: (bool v) {
                          _formNotifier.value = form.copyWith(rollover: v);
                        },
                        title: const Text('Rollover unused balance'),
                      ),
                      if (form.errorText != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          form.errorText!,
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: FilledButton(
                    onPressed: form.submitting ? null : _submit,
                    child: Text(
                      form.submitting ? 'Saving...' : AppStrings.saveLabel,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BudgetFormStateData {
  const _BudgetFormStateData({
    required this.period,
    required this.categoryUid,
    required this.startDateUtc,
    required this.endDateUtc,
    required this.alertPercent,
    required this.rollover,
    this.errorText,
    this.submitting = false,
  });

  final BudgetPeriod period;
  final String? categoryUid;
  final DateTime startDateUtc;
  final DateTime? endDateUtc;
  final double alertPercent;
  final bool rollover;
  final String? errorText;
  final bool submitting;

  _BudgetFormStateData copyWith({
    BudgetPeriod? period,
    String? categoryUid,
    bool clearCategory = false,
    DateTime? startDateUtc,
    DateTime? endDateUtc,
    double? alertPercent,
    bool? rollover,
    String? errorText,
    bool clearError = false,
    bool? submitting,
  }) {
    return _BudgetFormStateData(
      period: period ?? this.period,
      categoryUid: clearCategory ? null : (categoryUid ?? this.categoryUid),
      startDateUtc: startDateUtc ?? this.startDateUtc,
      endDateUtc: endDateUtc ?? this.endDateUtc,
      alertPercent: alertPercent ?? this.alertPercent,
      rollover: rollover ?? this.rollover,
      errorText: clearError ? null : (errorText ?? this.errorText),
      submitting: submitting ?? this.submitting,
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

Category? _matchCategoryByKeyword(List<Category> categories, String keyword) {
  final lower = keyword.toLowerCase();
  for (final c in categories) {
    if (c.name.toLowerCase().contains(lower)) {
      return c;
    }
  }
  return null;
}

int _remainingDaysInMonth(DateTime monthUtc) {
  final now = AppDateUtils.nowUtc();
  final lastDay = DateTime.utc(monthUtc.year, monthUtc.month + 1, 0).day;
  if (monthUtc.year == now.year && monthUtc.month == now.month) {
    return math.max(1, lastDay - now.day + 1);
  }
  return math.max(1, lastDay);
}

double _paceRatio(BudgetPeriodWindow window, DateTime referenceUtc) {
  final totalSeconds = window.endUtc.difference(window.startUtc).inSeconds;
  if (totalSeconds <= 0) {
    return 0;
  }
  final elapsed = referenceUtc.difference(window.startUtc).inSeconds;
  return (elapsed / totalSeconds).clamp(0.0, 1.0);
}
