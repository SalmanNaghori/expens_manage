import 'package:animations/animations.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_state.dart';
import 'package:expens_manage/features/loans/presentation/screens/add_loan_screen.dart';
import 'package:expens_manage/features/loans/presentation/screens/loan_detail_screen.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:expens_manage/shared/widgets/staggered_entrance.dart';
import 'package:expens_manage/shared/widgets/status_chip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Filter options for the Loans tab.
enum LoanDirectionFilter { all, borrowed, lent }

/// Opens the [AddLoanScreen] stepper page on the root navigator so the
/// floating bottom bar stays hidden.
Future<void> openAddLoanPage(
  BuildContext context,
  List<Account> accounts,
) async {
  if (accounts.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.createAccountFirst)),
    );
    return;
  }
  final cubit = context.read<LoansCubit>();
  await context.push<bool>(
    AppRoutes.loanForm,
    extra: AddLoanArgs(accounts: accounts, cubit: cubit),
  );
}

/// Standalone Loans route wrapper.
class LoansScreen extends StatelessWidget {
  /// Creates a [LoansScreen].
  const LoansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoansCubit, LoansState>(
      builder: (BuildContext context, LoansState state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.loansTitle),
            actions: <Widget>[
              if (state is LoansSuccess && state.loans.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: IconButton.filledTonal(
                    tooltip: AppStrings.addLoanLabel,
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () => openAddLoanPage(context, state.accounts),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: LoansBody(
              bottomPadding: AppSpacing.shellBottomClearance(context),
            ),
          ),
        );
      },
    );
  }
}

/// Embedded Loans view used inside the Plan tab and [LoansScreen].
class LoansBody extends StatefulWidget {
  /// Creates a [LoansBody].
  const LoansBody({
    super.key,
    this.bottomPadding = AppSpacing.bottomBarClearance,
  });

  /// Bottom scroll clearance (defaults to floating bottom bar clearance).
  final double bottomPadding;

  @override
  State<LoansBody> createState() => _LoansBodyState();
}

class _LoansBodyState extends State<LoansBody> {
  final ValueNotifier<LoanDirectionFilter> _filterNotifier =
      ValueNotifier<LoanDirectionFilter>(LoanDirectionFilter.all);

  @override
  void dispose() {
    _filterNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoansCubit, LoansState>(
      builder: (BuildContext context, LoansState state) {
        return switch (state) {
          LoansInitial() || LoansLoading() => const ShimmerLoader(itemCount: 4),
          LoansError(:final message) => EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load loans',
            subtitle: message,
            actionLabel: AppStrings.retryLabel,
            onAction: () => context.read<LoansCubit>().load(),
          ),
          LoansSuccess(:final loans, :final accounts) when loans.isEmpty =>
            EmptyState(
              icon: Icons.handshake_outlined,
              title: AppStrings.noLoansTitle,
              subtitle:
                  'Track borrowed EMIs and money lent with full amortization.',
              actionLabel: 'Add your first loan',
              onAction: () => openAddLoanPage(context, accounts),
            ),
          LoansSuccess(:final loans, :final accounts) => _buildSuccessBody(
            context,
            loans: loans,
            accounts: accounts,
          ),
        };
      },
    );
  }

  Widget _buildSuccessBody(
    BuildContext context, {
    required List<LoanWithSummary> loans,
    required List<Account> accounts,
  }) {
    return ValueListenableBuilder<LoanDirectionFilter>(
      valueListenable: _filterNotifier,
      builder: (BuildContext context, LoanDirectionFilter filter, _) {
        final filtered = loans.where((LoanWithSummary item) {
          return switch (filter) {
            LoanDirectionFilter.all => true,
            LoanDirectionFilter.borrowed =>
              item.loan.direction == LoanDirection.borrowed,
            LoanDirectionFilter.lent =>
              item.loan.direction == LoanDirection.lent,
          };
        }).toList();

        return RefreshIndicator(
          onRefresh: () => context.read<LoansCubit>().load(),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              widget.bottomPadding,
            ),
            children: <Widget>[
              StaggeredEntrance(
                index: 0,
                child: _LoansSummaryHero(
                  loans: filtered,
                  filter: filter,
                  onFilterChanged: (LoanDirectionFilter next) {
                    _filterNotifier.value = next;
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (filtered.isEmpty)
                EmptyState(
                  icon: Icons.filter_list_off_rounded,
                  title: 'No ${filter.name} loans',
                  subtitle: 'Switch filter or add a new loan.',
                  actionLabel: AppStrings.addLoanLabel,
                  onAction: () => openAddLoanPage(context, accounts),
                )
              else
                ...List<Widget>.generate(filtered.length, (int index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: StaggeredEntrance(
                      index: index + 1,
                      child: _LoanSummaryCard(
                        summary: filtered[index],
                        accounts: accounts,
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
}

class _LoansSummaryHero extends StatelessWidget {
  const _LoansSummaryHero({
    required this.loans,
    required this.filter,
    required this.onFilterChanged,
  });

  final List<LoanWithSummary> loans;
  final LoanDirectionFilter filter;
  final ValueChanged<LoanDirectionFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;
    final appColors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final totalBorrowed = loans.fold<int>(
      0,
      (int sum, LoanWithSummary l) => sum + l.loan.principalMinor,
    );
    final totalRepaid = loans.fold<int>(
      0,
      (int sum, LoanWithSummary l) => sum + l.totalAmountRepaidMinor,
    );
    final totalOutstanding = loans.fold<int>(
      0,
      (int sum, LoanWithSummary l) => sum + l.outstandingPrincipalMinor,
    );
    final totalRemainingPayable = loans.fold<int>(
      0,
      (int sum, LoanWithSummary l) => sum + l.remainingPayableMinor,
    );
    final activeLoans = loans.where(
      (LoanWithSummary l) => l.loan.status == LoanStatus.active,
    );
    final activeCount = activeLoans.length;
    final closedCount = loans
        .where((LoanWithSummary l) => l.loan.status == LoanStatus.closed)
        .length;

    final monthlyEmiTotal = activeLoans.fold<int>(
      0,
      (int sum, LoanWithSummary l) => sum + l.loan.emiMinor,
    );
    final totalOverdueCount = loans.fold<int>(
      0,
      (int sum, LoanWithSummary l) => sum + l.overdueCount,
    );
    final totalOverdueAmount = loans.fold<int>(
      0,
      (int sum, LoanWithSummary l) => sum + l.overdueAmountMinor,
    );

    DateTime? earliestDue;
    int nextDueAmount = 0;
    for (final item in activeLoans) {
      final due = item.nextDueDateUtc;
      if (due != null && (earliestDue == null || due.isBefore(earliestDue))) {
        earliestDue = due;
        nextDueAmount = item.nextDueAmountMinor;
      }
    }

    final nextDueLabel = earliestDue == null
        ? 'All settled'
        : '${AppDateUtils.formatShortDate(earliestDue)} · ${CurrencyFormatter.formatCompact(nextDueAmount, currencyCode: currency)}';

    return GradientHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Remaining Principal',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.onHeroMuted,
                      ),
                    ),
                    Text(
                      '$activeCount active · $closedCount settled',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.onHeroMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(AppDimens.s3),
                decoration: BoxDecoration(
                  color: AppColors.heroOverlay,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: LoanDirectionFilter.values.map((
                    LoanDirectionFilter option,
                  ) {
                    final selected = option == filter;
                    final label = switch (option) {
                      LoanDirectionFilter.all => 'All',
                      LoanDirectionFilter.borrowed => 'Borrowed',
                      LoanDirectionFilter.lent => 'Lent',
                    };
                    return GestureDetector(
                      onTap: () => onFilterChanged(option),
                      child: AnimatedContainer(
                        duration: disableAnimations
                            ? AppDurations.zero
                            : AppDurations.fast,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.onHero
                              : AppColors.heroOverlay.withValues(alpha: 0),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusXl,
                          ),
                        ),
                        child: Text(
                          label,
                          style: textTheme.labelSmall?.copyWith(
                            color: selected ? AppColors.seed : AppColors.onHero,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AnimatedCounter(
            amountMinor: totalOutstanding,
            currencyCode: currency,
            style: AppTextStyles.amountHero(context),
            color: AppColors.onHero,
          ),
          const SizedBox(height: 2),
          Text(
            'With interest: ${CurrencyFormatter.format(totalRemainingPayable, currencyCode: currency)}',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.onHeroMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Original Principal',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.onHeroMuted,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatCompact(
                        totalBorrowed,
                        currencyCode: currency,
                      ),
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.onHero,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      'Total Repaid',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.onHeroMuted,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatCompact(
                        totalRepaid,
                        currencyCode: currency,
                      ),
                      style: textTheme.titleSmall?.copyWith(
                        color: appColors.income,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      'Monthly EMI',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.onHeroMuted,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatCompact(
                        monthlyEmiTotal,
                        currencyCode: currency,
                      ),
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.onHero,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(color: AppColors.heroOverlay, height: 1),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              Expanded(
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.event_outlined,
                      size: AppDimens.iconSm,
                      color: AppColors.onHeroMuted,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Next: $nextDueLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.onHero,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (totalOverdueCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: appColors.expense,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Text(
                    '$totalOverdueCount Overdue (${CurrencyFormatter.formatCompact(totalOverdueAmount, currencyCode: currency)})',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.onHero,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoanSummaryCard extends StatelessWidget {
  const _LoanSummaryCard({required this.summary, required this.accounts});

  final LoanWithSummary summary;
  final List<Account> accounts;

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final cubit = context.read<LoansCubit>();
    final loan = summary.loan;

    String accountLabel = loan.direction == LoanDirection.borrowed
        ? 'Borrowed'
        : 'Lent';
    for (final a in accounts) {
      if (a.uid == loan.linkedAccountUid) {
        accountLabel = '$accountLabel · ${a.name}';
        break;
      }
    }

    final percent = (summary.progress * 100).round();
    final (String dueLabel, Color dueColor) = _dueBadge(context);

    final principalRepaid =
        (loan.principalMinor - summary.outstandingPrincipalMinor).clamp(
          0,
          loan.principalMinor,
        );
    final interestPaid = summary.totalInterestPaidMinor;
    final totalPaidMix = principalRepaid + interestPaid;
    final principalShare = totalPaidMix <= 0
        ? 1.0
        : (principalRepaid / totalPaidMix).clamp(0.0, 1.0);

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
        return BlocProvider<LoansCubit>.value(
          value: cubit,
          child: LoanDetailScreen(loanUid: loan.uid),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AnimatedProgressRing(
                        progress: summary.progress,
                        color: loan.direction == LoanDirection.borrowed
                            ? scheme.primary
                            : appColors.income,
                        size: AppDimens.quickActionSize,
                        center: Text(
                          '$percent%',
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
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    loan.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                StatusChip(label: dueLabel, color: dueColor),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$accountLabel · ${AppDateUtils.formatShortDate(loan.startDateUtc)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: <Widget>[
                                Text(
                                  'EMI ',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                AmountText(
                                  amountMinor: loan.emiMinor,
                                  currencyCode: currency,
                                  style: textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  ' · ${summary.paidInstallments}/${summary.totalInstallments} paid',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.ms),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppDimens.r6),
                    child: SizedBox(
                      height: AppDimens.progressBarHeight,
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            flex: mathMaxInt((principalShare * 100).round(), 1),
                            child: Container(color: scheme.primary),
                          ),
                          if (interestPaid > 0)
                            Expanded(
                              flex: mathMaxInt(
                                ((1 - principalShare) * 100).round(),
                                1,
                              ),
                              child: Container(color: appColors.warning),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Total (w/ int): ${CurrencyFormatter.formatCompact(summary.totalPayableMinor, currencyCode: currency)}',
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'Remaining: ${CurrencyFormatter.formatCompact(summary.remainingPayableMinor, currencyCode: currency)}',
                        style: textTheme.labelSmall?.copyWith(
                          color: summary.remainingPayableMinor > 0
                              ? scheme.onSurface
                              : appColors.income,
                          fontWeight: FontWeight.w700,
                        ),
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

  (String, Color) _dueBadge(BuildContext context) {
    final appColors = context.appColors;
    if (summary.loan.status == LoanStatus.closed ||
        summary.nextDueDateUtc == null) {
      return ('Settled', appColors.income);
    }
    if (summary.overdueCount > 0) {
      return ('${summary.overdueCount} Overdue', appColors.expense);
    }
    final now = AppDateUtils.startOfDayUtc(AppDateUtils.nowUtc());
    final dueUtc = summary.nextDueDateUtc!;
    final dueDay = AppDateUtils.startOfDayUtc(dueUtc);
    final diff = dueDay.difference(now).inDays;
    if (diff < 0) {
      return ('Overdue', appColors.expense);
    }
    if (diff <= 7) {
      return (diff == 0 ? 'Due today' : 'Due in ${diff}d', appColors.warning);
    }
    return (AppDateUtils.formatShortDate(dueUtc), appColors.income);
  }
}

int mathMaxInt(int a, int b) => a > b ? a : b;
