import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Hero summary card displaying total remaining principal, direction filter,
/// repaid/EMI metrics, and next due / overdue badge.
class LoansSummaryHero extends StatelessWidget {
  /// Creates a [LoansSummaryHero].
  const LoansSummaryHero({
    super.key,
    required this.loans,
    required this.filter,
    required this.onFilterChanged,
  });

  final List<LoanWithSummary> loans;
  final LoanDirectionFilter filter;
  final ValueChanged<LoanDirectionFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
                      l10n.remainingPrincipalLabel,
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
                      LoanDirectionFilter.borrowed => l10n.borrowedLabel,
                      LoanDirectionFilter.lent => l10n.lentLabel,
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
            l10n.withInterestAmount(
              CurrencyFormatter.format(
                totalRemainingPayable,
                currencyCode: currency,
              ),
            ),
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
                      l10n.originalPrincipalLabel,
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
                      l10n.totalRepaidLabel,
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
                      l10n.monthlyEmiLabel,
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
                        l10n.nextDueLabel(nextDueLabel),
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
                    l10n.overdueSummaryLabel(
                      totalOverdueCount,
                      CurrencyFormatter.formatCompact(
                        totalOverdueAmount,
                        currencyCode: currency,
                      ),
                    ),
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
