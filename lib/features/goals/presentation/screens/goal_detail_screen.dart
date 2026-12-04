import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/goals/domain/entities/goal.dart';
import 'package:expens_manage/features/goals/domain/entities/goal_contribution.dart';
import 'package:expens_manage/features/goals/domain/usecases/goal_usecases.dart';
import 'package:expens_manage/features/goals/presentation/controller/goals_cubit.dart';
import 'package:expens_manage/features/goals/presentation/controller/goals_state.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:expens_manage/shared/widgets/status_chip.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Detail screen for a savings goal with progress ring, contribute/withdraw
/// actions, suggested monthly pace, and contribution history timeline.
class GoalDetailScreen extends StatelessWidget {
  /// Creates a [GoalDetailScreen].
  const GoalDetailScreen({
    super.key,
    required this.goalUid,
    required this.onEditRequested,
  });

  /// UID of the goal to display.
  final String goalUid;

  /// Callback invoked when the user taps Edit.
  final Future<void> Function(
    BuildContext context,
    List<Account> accounts,
    Goal existing,
  )
  onEditRequested;

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<GoalsCubit, GoalsState>(
      builder: (BuildContext context, GoalsState state) {
        if (state is! GoalsSuccess) {
          return Scaffold(
            appBar: AppBar(title: const Text('Savings Goal')),
            body: const ShimmerLoader(itemCount: 3),
          );
        }

        GoalWithProgress? item;
        for (final g in state.goals) {
          if (g.goal.uid == goalUid) {
            item = g;
            break;
          }
        }

        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Savings Goal')),
            body: const EmptyState(
              icon: Icons.savings_outlined,
              title: 'Goal not found',
              subtitle: 'This goal may have been deleted.',
            ),
          );
        }

        final goalItem = item;
        final goal = goalItem.goal;

        return Scaffold(
          appBar: AppBar(
            title: Text(goal.name),
            actions: <Widget>[
              IconButton(
                tooltip: 'Edit goal',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => onEditRequested(context, state.accounts, goal),
              ),
              IconButton(
                tooltip: AppStrings.deleteLabel,
                icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
                onPressed: () => _confirmDelete(context, goal),
              ),
            ],
          ),
          bottomNavigationBar: state.accounts.isEmpty
              ? null
              : SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    child: Row(
                      children: <Widget>[
                        if (goalItem.savedMinor > 0) ...<Widget>[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _openContributionSheet(
                                context,
                                goalItem,
                                state.accounts,
                                isWithdrawal: true,
                              ),
                              child: const Text('Withdraw'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: () => _openContributionSheet(
                              context,
                              goalItem,
                              state.accounts,
                              isWithdrawal: false,
                            ),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Add Contribution'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            children: <Widget>[
              GradientHeroCard(
                child: Row(
                  children: <Widget>[
                    AnimatedProgressRing(
                      progress: goalItem.progress,
                      color: goal.isAchieved
                          ? AppColors.heroIncomeIcon
                          : AppColors.onHero,
                      trackColor: AppColors.heroOverlay,
                      size: AppDimens.emptyBadgeSize,
                      strokeWidth: AppDimens.s8,
                      center: Text(
                        '${goalItem.percent}%',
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
                            goal.isAchieved ? 'Goal Achieved!' : 'Saved so far',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.onHeroMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          AnimatedCounter(
                            amountMinor: goalItem.savedMinor,
                            currencyCode: currency,
                            style: AppTextStyles.amountHero(context),
                            color: AppColors.onHero,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Target: ${CurrencyFormatter.format(goal.targetAmountMinor, currencyCode: currency)}',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.onHeroMuted,
                            ),
                          ),
                          if (goalItem.suggestedMonthlyMinor != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xs,
                              ),
                              child: Text(
                                'Suggested: ${CurrencyFormatter.formatCompact(goalItem.suggestedMonthlyMinor!, currencyCode: currency)}/mo',
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.onHero,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Contributions (${goalItem.contributions.length})',
                    style: textTheme.titleMedium,
                  ),
                  if (goal.deadlineUtc != null)
                    StatusChip(
                      label:
                          'Due ${AppDateUtils.formatShortDate(goal.deadlineUtc!)}',
                      color: goal.isAchieved
                          ? appColors.income
                          : scheme.primary,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (goalItem.contributions.isEmpty)
                const AppCard(
                  child: EmptyState(
                    icon: Icons.savings_outlined,
                    title: 'No contributions yet',
                    subtitle: 'Add your first contribution to start saving.',
                  ),
                )
              else
                ...goalItem.contributions.map((GoalContribution c) {
                  String accountName = 'Account';
                  for (final a in state.accounts) {
                    if (a.uid == c.accountUid) {
                      accountName = a.name;
                      break;
                    }
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.ms,
                      ),
                      child: Row(
                        children: <Widget>[
                          CircleAvatar(
                            radius: AppDimens.r16,
                            backgroundColor:
                                (c.isWithdrawal
                                        ? appColors.expense
                                        : appColors.income)
                                    .withValues(alpha: 0.14),
                            child: Icon(
                              c.isWithdrawal
                                  ? Icons.arrow_upward_rounded
                                  : Icons.arrow_downward_rounded,
                              size: AppDimens.iconSm,
                              color: c.isWithdrawal
                                  ? appColors.expense
                                  : appColors.income,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.ms),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  c.note.isNotEmpty
                                      ? c.note
                                      : (c.isWithdrawal
                                            ? 'Withdrawal ($accountName)'
                                            : 'Contribution ($accountName)'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleSmall,
                                ),
                                Text(
                                  AppDateUtils.formatShortDate(c.dateUtc),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AmountText(
                            amountMinor: c.amountMinor,
                            currencyCode: currency,
                            color: c.isWithdrawal
                                ? appColors.expense
                                : appColors.income,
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

  Future<void> _openContributionSheet(
    BuildContext context,
    GoalWithProgress item,
    List<Account> accounts, {
    required bool isWithdrawal,
  }) async {
    final cubit = context.read<GoalsCubit>();
    final currency = context.read<CurrencyCubit>().state.defaultCurrency;
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    var accountUid = item.goal.defaultAccountUid ?? accounts.first.uid;
    String? errorText;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetCtx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md + bottomInset,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    isWithdrawal ? 'Withdraw from Goal' : 'Add Contribution',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: amountController,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: AppTextStyles.amountMedium(ctx),
                    decoration: InputDecoration(
                      labelText: 'Amount',
                      prefixText: '${CurrencyFormatter.symbolFor(currency)} ',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: accounts.map((Account a) {
                      return ChoiceChip(
                        label: Text(a.name),
                        selected: accountUid == a.uid,
                        onSelected: (_) =>
                            setSheetState(() => accountUid = a.uid),
                      );
                    }).toList(),
                  ),
                  if (errorText != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      errorText!,
                      style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: Theme.of(ctx).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () async {
                      int minor;
                      try {
                        minor = MoneyUtils.parseToMinorUnits(
                          amountController.text,
                        );
                      } catch (_) {
                        setSheetState(
                          () => errorText = 'Enter a valid amount.',
                        );
                        return;
                      }
                      final ok = await cubit.addContribution(
                        goal: item.goal,
                        accountUid: accountUid,
                        amountMinor: minor,
                        isWithdrawal: isWithdrawal,
                        note: noteController.text,
                      );
                      if (ok && ctx.mounted) {
                        await HapticFeedback.lightImpact();
                        if (ctx.mounted) {
                          Navigator.of(ctx).pop();
                        }
                      } else {
                        setSheetState(
                          () => errorText = 'Unable to record entry.',
                        );
                      }
                    },
                    child: Text(isWithdrawal ? 'Withdraw' : 'Save'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Goal goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete goal?'),
          content: Text('Move "${goal.name}" to the recycle bin?'),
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
      await context.read<GoalsCubit>().deleteGoal(goal.uid);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}
