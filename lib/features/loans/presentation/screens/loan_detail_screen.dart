import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_state.dart';
import 'package:expens_manage/features/loans/presentation/screens/add_loan_screen.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Detail screen displaying loan hero header, principal vs interest donut,
/// Schedule / Payments / Details tabs, and sticky Mark EMI paid / Prepay bar.
class LoanDetailScreen extends StatelessWidget {
  /// Creates a [LoanDetailScreen].
  const LoanDetailScreen({super.key, required this.loanUid});

  /// UID of the loan to display.
  final String loanUid;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;

    return BlocBuilder<LoansCubit, LoansState>(
      builder: (BuildContext context, LoansState state) {
        if (state is! LoansSuccess) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.loansTitle)),
            body: const ShimmerLoader(itemCount: 3),
          );
        }

        LoanWithSummary? summary;
        for (final item in state.loans) {
          if (item.loan.uid == loanUid) {
            summary = item;
            break;
          }
        }

        if (summary == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.loansTitle)),
            body: EmptyState(
              icon: Icons.handshake_outlined,
              title: l10n.loanNotFoundTitle,
              subtitle: l10n.loanNotFoundSubtitle,
            ),
          );
        }

        final item = summary;
        final loan = item.loan;
        final nextUnpaid = item.payments
            .where((LoanPayment p) => !p.isPaid)
            .toList();
        final nextInstallment = nextUnpaid.isEmpty ? null : nextUnpaid.first;

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text(loan.name),
              actions: <Widget>[
                IconButton(
                  tooltip: l10n.editLoanTooltip,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      _openEditLoanPage(context, loan, state.accounts),
                ),
                PopupMenuButton<String>(
                  onSelected: (String val) async {
                    if (val == 'delete') {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (BuildContext ctx) => AlertDialog(
                          title: Text(l10n.deleteLoanTitle),
                          content: Text(l10n.deleteLoanMessage(loan.name)),
                          actions: <Widget>[
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: Text(l10n.cancelLabel),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: Text(l10n.deleteLabel),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true && context.mounted) {
                        final cubit = context.read<LoansCubit>();
                        Navigator.of(context).pop();
                        await cubit.deleteLoan(loan.uid);
                      }
                    }
                  },
                  itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Text(l10n.deleteLoanMenu),
                    ),
                  ],
                ),
              ],
            ),
            bottomNavigationBar: nextInstallment == null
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
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  _openPrepaySheet(context, item, nextUnpaid),
                              child: Text(l10n.prepayLabel),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            flex: 2,
                            child: FilledButton(
                              onPressed: () => _markEmiWithUndo(
                                context,
                                loan: loan,
                                payment: nextInstallment,
                              ),
                              child: Text(
                                l10n.markEmiPaidLabel(
                                  nextInstallment.installmentNumber,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            body: NestedScrollView(
              headerSliverBuilder:
                  (BuildContext ctx, bool innerBoxIsScrolled) => <Widget>[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.sm,
                          AppSpacing.md,
                          AppSpacing.md,
                        ),
                        child: Column(
                          children: <Widget>[
                            _LoanHeroHeader(summary: item, currency: currency),
                            const SizedBox(height: AppSpacing.md),
                            _PrincipalInterestDonutCard(
                              summary: item,
                              currency: currency,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _StickyTabHeaderDelegate(
                        child: Container(
                          color: Theme.of(ctx).colorScheme.surface,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          child: const TabBar(
                            tabs: <Tab>[
                              Tab(text: 'Schedule'),
                              Tab(text: 'Payments'),
                              Tab(text: 'Details'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
              body: TabBarView(
                children: <Widget>[
                  _ScheduleTab(
                    summary: item,
                    nextInstallmentUid: nextInstallment?.uid,
                    currency: currency,
                  ),
                  _PaymentsTab(summary: item, currency: currency),
                  _DetailsTab(
                    summary: item,
                    accounts: state.accounts,
                    currency: currency,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openEditLoanPage(
    BuildContext context,
    Loan loan,
    List<Account> accounts,
  ) async {
    final cubit = context.read<LoansCubit>();
    await context.push<bool>(
      AppRoutes.loanForm,
      extra: AddLoanArgs(accounts: accounts, existingLoan: loan, cubit: cubit),
    );
  }

  Future<void> _openPrepaySheet(
    BuildContext context,
    LoanWithSummary summary,
    List<LoanPayment> unpaid,
  ) async {
    final cubit = context.read<LoansCubit>();
    final currency = context.read<CurrencyCubit>().state.defaultCurrency;
    var count = 1;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (BuildContext sheetCtx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            final selected = unpaid.take(count).toList();
            final totalMinor = selected.fold<int>(
              0,
              (int sum, LoanPayment p) => sum + p.totalMinor,
            );
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    ctx.l10n.prepayInstallmentsTitle,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    ctx.l10n.prepayInstallmentsSubtitle,
                    style: Theme.of(ctx).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        '$count installment${count == 1 ? '' : 's'}',
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                      AmountText(
                        amountMinor: totalMinor,
                        currencyCode: currency,
                        style: AppTextStyles.amountMedium(ctx),
                      ),
                    ],
                  ),
                  if (unpaid.length > 1)
                    Slider(
                      value: count.toDouble(),
                      min: 1,
                      max: unpaid.length.toDouble(),
                      divisions: unpaid.length - 1,
                      label: '$count',
                      onChanged: (double v) =>
                          setSheetState(() => count = v.round()),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () async {
                      for (final p in selected) {
                        await cubit.markEmiPaid(loan: summary.loan, payment: p);
                      }
                      await HapticFeedback.lightImpact();
                      if (ctx.mounted) {
                        Navigator.of(ctx).pop();
                      }
                    },
                    child: Text(ctx.l10n.confirmPrepaymentLabel),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _LoanHeroHeader extends StatelessWidget {
  const _LoanHeroHeader({required this.summary, required this.currency});

  final LoanWithSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final loan = summary.loan;
    final textTheme = Theme.of(context).textTheme;

    return GradientHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  context.l10n.remainingPayableWithInterestLabel,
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
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                ),
                child: Text(
                  loan.direction.name.toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.onHero,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            CurrencyFormatter.format(
              summary.remainingPayableMinor,
              currencyCode: currency,
            ),
            style: AppTextStyles.amountHero(
              context,
            ).copyWith(color: AppColors.onHero),
          ),
          const SizedBox(height: 2),
          Text(
            context.l10n.principalAndInterestLine(
              CurrencyFormatter.format(
                summary.outstandingPrincipalMinor,
                currencyCode: currency,
              ),
              CurrencyFormatter.format(
                summary.remainingInterestMinor,
                currencyCode: currency,
              ),
            ),
            style: textTheme.bodySmall?.copyWith(color: AppColors.onHeroMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _HeroStat(
                label: 'Rate',
                value: '${(loan.interestRateBps / 100).toStringAsFixed(2)}%',
              ),
              _HeroStat(label: 'Tenure', value: '${loan.tenureMonths} mo'),
              _HeroStat(
                label: 'EMI',
                value: CurrencyFormatter.formatCompact(
                  loan.emiMinor,
                  currencyCode: currency,
                ),
              ),
              _HeroStat(
                label: 'Paid',
                value:
                    '${summary.paidInstallments}/${summary.totalInstallments}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(color: AppColors.onHeroMuted),
        ),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(
            color: AppColors.onHero,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PrincipalInterestDonutCard extends StatelessWidget {
  const _PrincipalInterestDonutCard({
    required this.summary,
    required this.currency,
  });

  final LoanWithSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final totalPrincipal = summary.loan.principalMinor;
    final totalInterest = summary.payments.fold<int>(
      0,
      (int sum, LoanPayment p) => sum + p.interestMinor,
    );

    return AppCard(
      child: Row(
        children: <Widget>[
          SizedBox(
            width: AppDimens.budgetCardWidth,
            height: AppDimens.budgetCardWidth,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: AppDimens.s32,
                sectionsSpace: AppDimens.s2,
                sections: <PieChartSectionData>[
                  PieChartSectionData(
                    value: totalPrincipal <= 0 ? 1 : totalPrincipal.toDouble(),
                    color: scheme.primary,
                    radius: AppDimens.s20,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    value: totalInterest <= 0 ? 0.1 : totalInterest.toDouble(),
                    color: appColors.warning,
                    radius: AppDimens.s20,
                    showTitle: false,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.l10n.principalVsInterestTitle,
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                _LegendRow(
                  color: scheme.primary,
                  label: context.l10n.principalLabel,
                  amountMinor: totalPrincipal,
                  currency: currency,
                ),
                const SizedBox(height: AppSpacing.xs),
                _LegendRow(
                  color: appColors.warning,
                  label: context.l10n.totalInterestLabel,
                  amountMinor: totalInterest,
                  currency: currency,
                ),
                const Divider(height: AppSpacing.md),
                _LegendRow(
                  color: scheme.onSurface,
                  label: context.l10n.totalPayableLabel,
                  amountMinor: summary.totalPayableMinor,
                  currency: currency,
                  bold: true,
                ),
                const SizedBox(height: AppSpacing.xs),
                _LegendRow(
                  color: appColors.income,
                  label: 'Paid So Far',
                  amountMinor: summary.totalAmountRepaidMinor,
                  currency: currency,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.amountMinor,
    required this.currency,
    this.bold = false,
  });

  final Color color;
  final String label;
  final int amountMinor;
  final String currency;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        Container(
          width: AppDimens.dotMd,
          height: AppDimens.dotMd,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: bold
                ? textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)
                : textTheme.bodySmall,
          ),
        ),
        AmountText(
          amountMinor: amountMinor,
          currencyCode: currency,
          style: bold
              ? textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)
              : null,
        ),
      ],
    );
  }
}

class _ScheduleTab extends StatelessWidget {
  const _ScheduleTab({
    required this.summary,
    required this.nextInstallmentUid,
    required this.currency,
  });

  final LoanWithSummary summary;
  final String? nextInstallmentUid;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final now = AppDateUtils.startOfDayUtc(AppDateUtils.nowUtc());

    var runningBalance = summary.loan.principalMinor;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      itemCount: summary.payments.length,
      separatorBuilder: (BuildContext ctx, int idx) =>
          const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext ctx, int idx) {
        final p = summary.payments[idx];
        runningBalance = (runningBalance - p.principalMinor).clamp(
          0,
          summary.loan.principalMinor,
        );
        final isNext = p.uid == nextInstallmentUid;
        final pDueDay = AppDateUtils.startOfDayUtc(p.dueDateUtc);
        final isOverdue = !p.isPaid && pDueDay.isBefore(now);
        final muted = p.isPaid;

        return AppCard(
          borderColor: isOverdue
              ? appColors.expense
              : (isNext ? scheme.primary : null),
          color: isOverdue
              ? appColors.expense.withValues(alpha: 0.08)
              : (isNext
                    ? scheme.primaryContainer.withValues(alpha: 0.25)
                    : null),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.ms,
          ),
          onTap: p.isPaid
              ? () => _confirmUndoPaid(context, loan: summary.loan, payment: p)
              : () => _markEmiWithUndo(context, loan: summary.loan, payment: p),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: AppDimens.r16,
                backgroundColor: p.isPaid
                    ? appColors.income.withValues(alpha: 0.16)
                    : isOverdue
                    ? appColors.expense.withValues(alpha: 0.16)
                    : isNext
                    ? scheme.primaryContainer
                    : scheme.surfaceContainerHighest,
                child: p.isPaid
                    ? Icon(
                        Icons.check_rounded,
                        size: AppDimens.iconSm,
                        color: appColors.income,
                      )
                    : Text(
                        '${p.installmentNumber}',
                        style: textTheme.labelMedium?.copyWith(
                          color: isOverdue
                              ? appColors.expense
                              : (isNext
                                    ? scheme.onPrimaryContainer
                                    : scheme.onSurfaceVariant),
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
                      AppDateUtils.formatShortDate(p.dueDateUtc),
                      style: textTheme.titleSmall?.copyWith(
                        color: muted ? scheme.onSurfaceVariant : null,
                        fontWeight: isOverdue ? FontWeight.w700 : null,
                      ),
                    ),
                    Text(
                      'P: ${CurrencyFormatter.formatCompact(p.principalMinor, currencyCode: currency)} · '
                      'I: ${CurrencyFormatter.formatCompact(p.interestMinor, currencyCode: currency)} · '
                      'Bal: ${CurrencyFormatter.formatCompact(runningBalance, currencyCode: currency)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  AmountText(
                    amountMinor: p.totalMinor,
                    currencyCode: currency,
                    color: muted ? scheme.onSurfaceVariant : null,
                  ),
                  if (p.isPaid)
                    StatusChip(label: 'Paid', color: appColors.income)
                  else if (isOverdue)
                    StatusChip(label: 'Overdue', color: appColors.expense)
                  else if (isNext)
                    StatusChip(label: 'Next due', color: scheme.primary),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PaymentsTab extends StatelessWidget {
  const _PaymentsTab({required this.summary, required this.currency});

  final LoanWithSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final paid = summary.payments.where((LoanPayment p) => p.isPaid).toList();
    if (paid.isEmpty) {
      return EmptyState(
        icon: Icons.payments_outlined,
        title: context.l10n.noPaymentsRecordedTitle,
        subtitle: context.l10n.noPaymentsRecordedSubtitle,
      );
    }

    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      itemCount: paid.length,
      separatorBuilder: (BuildContext ctx, int idx) =>
          const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext ctx, int idx) {
        final p = paid[idx];
        return AppCard(
          onTap: () => _confirmUndoPaid(ctx, loan: summary.loan, payment: p),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.ms,
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.check_circle_rounded, color: appColors.income),
              const SizedBox(width: AppSpacing.ms),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.l10n.emiNumberLabel(p.installmentNumber),
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      p.paidDateUtc != null
                          ? context.l10n.dueAndPaidDateLabel(
                              AppDateUtils.formatShortDate(p.dueDateUtc),
                              AppDateUtils.formatShortDate(p.paidDateUtc!),
                            )
                          : context.l10n.dueDateLabel(
                              AppDateUtils.formatShortDate(p.dueDateUtc),
                            ),
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      context.l10n.principalAndInterestLine(
                        CurrencyFormatter.formatCompact(
                          p.principalMinor,
                          currencyCode: currency,
                        ),
                        CurrencyFormatter.formatCompact(
                          p.interestMinor,
                          currencyCode: currency,
                        ),
                      ),
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              AmountText(amountMinor: p.totalMinor, currencyCode: currency),
            ],
          ),
        );
      },
    );
  }
}

class _DetailsTab extends StatelessWidget {
  const _DetailsTab({
    required this.summary,
    required this.accounts,
    required this.currency,
  });

  final LoanWithSummary summary;
  final List<Account> accounts;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final loan = summary.loan;
    String accountName = 'Default account';
    for (final a in accounts) {
      if (a.uid == loan.linkedAccountUid) {
        accountName = a.name;
        break;
      }
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: <Widget>[
        AppCard(
          child: Column(
            children: <Widget>[
              _DetailRow(
                label: 'Type',
                value: loan.direction == LoanDirection.borrowed
                    ? 'Borrowed'
                    : 'Lent',
              ),
              if (loan.lenderName.isNotEmpty)
                _DetailRow(
                  label: loan.direction == LoanDirection.borrowed
                      ? 'Bank / Lender'
                      : 'Borrower',
                  value: loan.lenderName,
                ),
              if (loan.description.isNotEmpty)
                _DetailRow(label: 'Description', value: loan.description),
              _DetailRow(
                label: 'Principal',
                value: CurrencyFormatter.format(
                  loan.principalMinor,
                  currencyCode: currency,
                ),
              ),
              _DetailRow(
                label: 'Total Interest',
                value: CurrencyFormatter.format(
                  summary.totalInterestMinor,
                  currencyCode: currency,
                ),
              ),
              _DetailRow(
                label: 'Total Payable (w/ Interest)',
                value: CurrencyFormatter.format(
                  summary.totalPayableMinor,
                  currencyCode: currency,
                ),
              ),
              _DetailRow(
                label: 'Paid So Far',
                value: CurrencyFormatter.format(
                  summary.totalAmountRepaidMinor,
                  currencyCode: currency,
                ),
              ),
              _DetailRow(
                label: 'Remaining (w/ Interest)',
                value: CurrencyFormatter.format(
                  summary.remainingPayableMinor,
                  currencyCode: currency,
                ),
              ),
              _DetailRow(
                label: 'Interest rate',
                value:
                    '${(loan.interestRateBps / 100).toStringAsFixed(2)}% p.a.',
              ),
              _DetailRow(
                label: 'Interest method',
                value: loan.interestMethod == LoanInterestMethod.reducing
                    ? 'Reducing Balance'
                    : 'Flat Rate',
              ),
              _DetailRow(
                label: 'Monthly EMI',
                value: CurrencyFormatter.format(
                  loan.emiMinor,
                  currencyCode: currency,
                ),
              ),
              _DetailRow(label: 'Tenure', value: '${loan.tenureMonths} months'),
              _DetailRow(
                label: 'Start date',
                value: AppDateUtils.formatShortDate(loan.startDateUtc),
              ),
              _DetailRow(label: 'Linked account', value: accountName),
              _DetailRow(label: 'Status', value: loan.status.name),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _StickyTabHeaderDelegate extends SliverPersistentHeaderDelegate {
  _StickyTabHeaderDelegate({required this.child});

  final Widget child;

  @override
  double get minExtent => AppDimens.stickyHeaderHeight + AppDimens.s8;

  @override
  double get maxExtent => AppDimens.stickyHeaderHeight + AppDimens.s8;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _StickyTabHeaderDelegate oldDelegate) =>
      child != oldDelegate.child;
}

Future<void> _markEmiWithUndo(
  BuildContext context, {
  required Loan loan,
  required LoanPayment payment,
}) async {
  final l10n = context.l10n;
  final cubit = context.read<LoansCubit>();
  final messenger = ScaffoldMessenger.maybeOf(context);
  final ok = await cubit.markEmiPaid(loan: loan, payment: payment);
  if (!ok) {
    return;
  }
  await HapticFeedback.lightImpact();
  messenger?.hideCurrentSnackBar();
  messenger?.showSnackBar(
    SnackBar(
      content: Text(l10n.emiMarkedPaidMessage(payment.installmentNumber)),
      action: SnackBarAction(
        label: l10n.undoLabel,
        onPressed: () {
          Loan latestLoan = loan;
          LoanPayment latestPayment = payment.copyWith(isPaid: true);
          final currentState = cubit.state;
          if (currentState is LoansSuccess) {
            for (final item in currentState.loans) {
              if (item.loan.uid == loan.uid) {
                latestLoan = item.loan;
                for (final p in item.payments) {
                  if (p.uid == payment.uid) {
                    latestPayment = p;
                    break;
                  }
                }
                break;
              }
            }
          }
          cubit.unmarkEmiPaid(loan: latestLoan, payment: latestPayment);
        },
      ),
    ),
  );
}

Future<void> _confirmUndoPaid(
  BuildContext context, {
  required Loan loan,
  required LoanPayment payment,
}) async {
  final l10n = context.l10n;
  final cubit = context.read<LoansCubit>();
  final messenger = ScaffoldMessenger.maybeOf(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogCtx) {
      return AlertDialog(
        title: Text(l10n.undoEmiTitle(payment.installmentNumber)),
        content: Text(l10n.undoEmiMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(l10n.undoPaymentLabel),
          ),
        ],
      );
    },
  );
  if (confirmed == true) {
    final ok = await cubit.unmarkEmiPaid(loan: loan, payment: payment);
    if (ok) {
      await HapticFeedback.lightImpact();
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(
        SnackBar(
          content: Text(l10n.emiRevertedMessage(payment.installmentNumber)),
        ),
      );
    }
  }
}
