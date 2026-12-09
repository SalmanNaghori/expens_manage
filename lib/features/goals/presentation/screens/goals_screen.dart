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
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/goals/domain/entities/goal.dart';
import 'package:expens_manage/features/goals/domain/usecases/goal_usecases.dart';
import 'package:expens_manage/features/goals/presentation/controller/goals_cubit.dart';
import 'package:expens_manage/features/goals/presentation/controller/goals_state.dart';
import 'package:expens_manage/features/goals/presentation/screens/goal_detail_screen.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_date_picker_sheet.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:expens_manage/shared/widgets/color_picker_widget.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:expens_manage/shared/widgets/staggered_entrance.dart';
import 'package:expens_manage/shared/widgets/status_chip.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the Add/Edit Savings Goal modal bottom sheet over the root navigator.
Future<void> openGoalFormSheet(
  BuildContext context, {
  required List<Account> accounts,
  Goal? existing,
}) async {
  final cubit = context.read<GoalsCubit>();
  await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return BlocProvider<GoalsCubit>.value(
        value: cubit,
        child: _GoalFormSheet(accounts: accounts, existing: existing),
      );
    },
  );
}

/// Screen displaying flexible savings goals, progress rings, and contributions.
class GoalsScreen extends StatelessWidget {
  /// Creates a [GoalsScreen].
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;

    return BlocBuilder<GoalsCubit, GoalsState>(
      builder: (BuildContext context, GoalsState state) {
        return AppScaffold(
          appBar: AppBar(
            title: const Text('Savings Goals'),
            actions: <Widget>[
              if (state is GoalsSuccess)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: IconButton.filledTonal(
                    tooltip: 'Add goal',
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () =>
                        openGoalFormSheet(context, accounts: state.accounts),
                  ),
                ),
            ],
          ),
          body: switch (state) {
            GoalsInitial() ||
            GoalsLoading() => const ShimmerLoader(itemCount: 4),
            GoalsError(:final message) => EmptyState(
              icon: Icons.savings_outlined,
              title: 'Could not load goals',
              subtitle: message,
              actionLabel: AppStrings.retryLabel,
              onAction: () => context.read<GoalsCubit>().load(),
            ),
            GoalsSuccess(:final goals, :final accounts) when goals.isEmpty =>
              EmptyState(
                icon: Icons.savings_outlined,
                title: 'No savings goals yet',
                subtitle:
                    'Set a target and deadline to track your savings progress.',
                actionLabel: 'Create goal',
                onAction: () => openGoalFormSheet(context, accounts: accounts),
              ),
            GoalsSuccess(:final goals, :final accounts) => RefreshIndicator(
              onRefresh: () => context.read<GoalsCubit>().load(),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.shellBottomClearance(context),
                ),
                children: <Widget>[
                  StaggeredEntrance(
                    index: 0,
                    child: _GoalsSummaryHero(goals: goals, currency: currency),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ...List<Widget>.generate(goals.length, (int i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: StaggeredEntrance(
                        index: i + 1,
                        child: _GoalCard(
                          item: goals[i],
                          accounts: accounts,
                          currency: currency,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          },
        );
      },
    );
  }
}

class _GoalsSummaryHero extends StatelessWidget {
  const _GoalsSummaryHero({required this.goals, required this.currency});

  final List<GoalWithProgress> goals;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final totalSaved = goals.fold<int>(
      0,
      (int sum, GoalWithProgress g) => sum + g.savedMinor,
    );
    final totalTarget = goals.fold<int>(
      0,
      (int sum, GoalWithProgress g) => sum + g.goal.targetAmountMinor,
    );
    final ratio = totalTarget <= 0
        ? 0.0
        : (totalSaved / totalTarget).clamp(0.0, 1.0);
    final percent = totalTarget <= 0
        ? 0
        : ((totalSaved * 100) / totalTarget).round();

    return GradientHeroCard(
      child: Row(
        children: <Widget>[
          AnimatedProgressRing(
            progress: ratio,
            color: AppColors.heroIncomeIcon,
            trackColor: AppColors.heroOverlay,
            size: AppDimens.emptyBadgeSize,
            strokeWidth: AppDimens.s8,
            center: Text(
              '$percent%',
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
                Text(
                  'Total Saved Across Goals',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.onHeroMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AnimatedCounter(
                  amountMinor: totalSaved,
                  currencyCode: currency,
                  style: AppTextStyles.amountHero(context),
                  color: AppColors.onHero,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Target: ${CurrencyFormatter.formatCompact(totalTarget, currencyCode: currency)} · ${goals.length} goal${goals.length == 1 ? '' : 's'}',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.onHeroMuted,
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

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.item,
    required this.accounts,
    required this.currency,
  });

  final GoalWithProgress item;
  final List<Account> accounts;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final cubit = context.read<GoalsCubit>();
    final goal = item.goal;
    final accentColor = Color(goal.colorValue);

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
        return BlocProvider<GoalsCubit>.value(
          value: cubit,
          child: GoalDetailScreen(
            goalUid: goal.uid,
            onEditRequested:
                (BuildContext detailCtx, List<Account> accs, Goal existing) {
                  return openGoalFormSheet(
                    detailCtx,
                    accounts: accs,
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
                      AnimatedProgressRing(
                        progress: item.progress,
                        color: goal.isAchieved ? appColors.income : accentColor,
                        size: AppDimens.quickActionSize,
                        center: Text(
                          '${item.percent}%',
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.ms),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              goal.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium,
                            ),
                            Row(
                              children: <Widget>[
                                AmountText(
                                  amountMinor: item.savedMinor,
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
                                  amountMinor: goal.targetAmountMinor,
                                  currencyCode: currency,
                                  style: textTheme.bodySmall,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      StatusChip(
                        label: goal.isAchieved
                            ? 'Achieved'
                            : (goal.deadlineUtc == null
                                  ? 'Active'
                                  : AppDateUtils.formatShortDate(
                                      goal.deadlineUtc!,
                                    )),
                        color: goal.isAchieved ? appColors.income : accentColor,
                      ),
                    ],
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

class _GoalFormSheet extends StatefulWidget {
  const _GoalFormSheet({required this.accounts, this.existing});

  final List<Account> accounts;
  final Goal? existing;

  @override
  State<_GoalFormSheet> createState() => _GoalFormSheetState();
}

class _GoalFormStateData {
  const _GoalFormStateData({
    required this.iconName,
    required this.colorValue,
    this.deadlineUtc,
    this.defaultAccountUid,
    this.errorText,
    this.submitting = false,
  });

  final String iconName;
  final int colorValue;
  final DateTime? deadlineUtc;
  final String? defaultAccountUid;
  final String? errorText;
  final bool submitting;

  _GoalFormStateData copyWith({
    String? iconName,
    int? colorValue,
    DateTime? deadlineUtc,
    bool clearDeadline = false,
    String? defaultAccountUid,
    String? errorText,
    bool clearError = false,
    bool? submitting,
  }) {
    return _GoalFormStateData(
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      deadlineUtc: clearDeadline ? null : (deadlineUtc ?? this.deadlineUtc),
      defaultAccountUid: defaultAccountUid ?? this.defaultAccountUid,
      errorText: clearError ? null : (errorText ?? this.errorText),
      submitting: submitting ?? this.submitting,
    );
  }
}

class _GoalFormSheetState extends State<_GoalFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final ValueNotifier<_GoalFormStateData> _formNotifier;

  static const List<String> _icons = <String>[
    'savings',
    'flight',
    'home',
    'directions_car',
    'school',
    'laptop',
  ];

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _targetController = TextEditingController(
      text: existing == null
          ? ''
          : MoneyUtils.toDecimalString(existing.targetAmountMinor),
    );
    _formNotifier = ValueNotifier<_GoalFormStateData>(
      _GoalFormStateData(
        iconName: existing?.iconName ?? 'savings',
        colorValue:
            existing?.colorValue ?? AppChartPalette.light.first.toARGB32(),
        deadlineUtc: existing?.deadlineUtc,
        defaultAccountUid:
            existing?.defaultAccountUid ??
            (widget.accounts.isNotEmpty ? widget.accounts.first.uid : null),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _formNotifier.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formNotifier.value;
    _formNotifier.value = form.copyWith(clearError: true, submitting: true);

    final int targetMinor;
    try {
      targetMinor = MoneyUtils.parseToMinorUnits(_targetController.text);
    } catch (_) {
      _formNotifier.value = _formNotifier.value.copyWith(
        errorText: 'Enter a valid target amount.',
        submitting: false,
      );
      return;
    }

    final ok = await context.read<GoalsCubit>().saveGoal(
      existing: widget.existing,
      name: _nameController.text,
      iconName: form.iconName,
      targetAmountMinor: targetMinor,
      deadlineUtc: form.deadlineUtc,
      clearDeadline: form.deadlineUtc == null,
      defaultAccountUid: form.defaultAccountUid,
      colorValue: form.colorValue,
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
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ValueListenableBuilder<_GoalFormStateData>(
      valueListenable: _formNotifier,
      builder: (BuildContext context, _GoalFormStateData form, _) {
        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        widget.existing == null
                            ? 'Create Savings Goal'
                            : 'Edit Goal',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Goal Name (e.g. Emergency Fund)',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _targetController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: AppTextStyles.amountMedium(context),
                        decoration: InputDecoration(
                          labelText: 'Target Amount',
                          prefixText:
                              '${CurrencyFormatter.symbolFor(currency)} ',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: _icons.map((String icon) {
                          final selected = form.iconName == icon;
                          return ChoiceChip(
                            label: CategoryAvatar(
                              iconName: icon,
                              colorValue: form.colorValue,
                              size: AppDimens.avatarSm,
                            ),
                            selected: selected,
                            onSelected: (_) => _formNotifier.value = form
                                .copyWith(iconName: icon),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ColorPickerWidget(
                        selectedColorValue: form.colorValue,
                        onColorSelected: (int val) => _formNotifier.value = form
                            .copyWith(colorValue: val),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.calendar_today_rounded),
                        title: Text(
                          form.deadlineUtc == null
                              ? 'Target date (optional)'
                              : 'Target: ${AppDateUtils.formatShortDate(form.deadlineUtc!)}',
                        ),
                        trailing: form.deadlineUtc != null
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => _formNotifier.value = form
                                    .copyWith(clearDeadline: true),
                              )
                            : null,
                        onTap: () async {
                          final picked = await AppDatePickerSheet.showSingle(
                            context,
                            initialDate:
                                (form.deadlineUtc ??
                                        AppDateUtils.nowUtc().add(
                                          const Duration(days: 90),
                                        ))
                                    .toLocal(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                            title: 'Target Deadline',
                          );
                          if (picked != null) {
                            _formNotifier.value = form.copyWith(
                              deadlineUtc: picked.toUtc(),
                            );
                          }
                        },
                      ),
                      if (form.errorText != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          form.errorText!,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.error,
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
          ),
        );
      },
    );
  }
}
