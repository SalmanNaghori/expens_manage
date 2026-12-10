import 'package:animations/animations.dart';
import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/loans/presentation/screens/loan_detail_screen.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:expens_manage/shared/widgets/status_chip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Card representing a single loan with progress ring, EMI info, and due badge.
class LoanSummaryCard extends StatelessWidget {
  /// Creates a [LoanSummaryCard].
  const LoanSummaryCard({
    super.key,
    required this.summary,
    required this.accounts,
  });

  final LoanWithSummary summary;
  final List<Account> accounts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final cubit = context.read<LoansCubit>();
    final loan = summary.loan;

    String accountLabel = loan.direction == LoanDirection.borrowed
        ? l10n.borrowedLabel
        : l10n.lentLabel;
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
                                  l10n.emiPrefixLabel,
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
                                  l10n.installmentsPaidFraction(
                                    summary.paidInstallments,
                                    summary.totalInstallments,
                                  ),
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
                            flex: (principalShare * 100).round().clamp(1, 100),
                            child: Container(color: scheme.primary),
                          ),
                          if (interestPaid > 0)
                            Expanded(
                              flex: ((1 - principalShare) * 100).round().clamp(
                                1,
                                100,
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
                        l10n.totalWithInterestLabel(
                          CurrencyFormatter.formatCompact(
                            summary.totalPayableMinor,
                            currencyCode: currency,
                          ),
                        ),
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        l10n.remainingAmountLabel(
                          CurrencyFormatter.formatCompact(
                            summary.remainingPayableMinor,
                            currencyCode: currency,
                          ),
                        ),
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
