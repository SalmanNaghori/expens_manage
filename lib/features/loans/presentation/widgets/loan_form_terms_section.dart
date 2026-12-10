import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/usecases/amortization_calculator.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Principal, interest rate, tenure, optional custom EMI, first installment
/// date, and optional already-paid installments section.
class LoanFormTermsSection extends StatelessWidget {
  /// Creates a [LoanFormTermsSection].
  const LoanFormTermsSection({
    super.key,
    required this.principalController,
    required this.rateController,
    required this.tenureController,
    required this.customEmiController,
    required this.paidInstallmentsController,
    required this.summaryListenable,
    required this.currency,
    required this.direction,
    required this.interestMethod,
    required this.startDateUtc,
    required this.isAlreadyPaying,
    required this.isEditing,
    required this.onPickFirstInstallmentDate,
    required this.readPrincipalMinor,
    required this.readRateBps,
    required this.readTenureMonths,
    required this.readCustomEmiMinor,
    required this.readPaidInstallments,
  });

  final TextEditingController principalController;
  final TextEditingController rateController;
  final TextEditingController tenureController;
  final TextEditingController customEmiController;
  final TextEditingController paidInstallmentsController;
  final Listenable summaryListenable;
  final String currency;
  final LoanDirection direction;
  final LoanInterestMethod interestMethod;
  final DateTime startDateUtc;
  final bool isAlreadyPaying;
  final bool isEditing;
  final VoidCallback onPickFirstInstallmentDate;
  final ValueGetter<int> readPrincipalMinor;
  final ValueGetter<int> readRateBps;
  final ValueGetter<int> readTenureMonths;
  final ValueGetter<int?> readCustomEmiMinor;
  final int Function(int tenure) readPaidInstallments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.termsSectionLabel,
          style: textTheme.titleSmall?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: principalController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: direction == LoanDirection.borrowed
                ? l10n.amountBorrowedLabel
                : l10n.amountLentLabel,
            prefixIcon: const Icon(Icons.account_balance_outlined),
            prefixText: '${CurrencyFormatter.symbolFor(currency)} ',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: rateController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.ratePerYearLabel),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: TextField(
                controller: tenureController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.termMonthsLabel),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: customEmiController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.monthlyInstalmentOptionalLabel,
            hintText: l10n.autoCalculatedHint,
            prefixIcon: const Icon(Icons.calculate_outlined),
            prefixText: '${CurrencyFormatter.symbolFor(currency)} ',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.ms,
          ),
          onTap: onPickFirstInstallmentDate,
          child: Row(
            children: <Widget>[
              const Icon(Icons.calendar_today_rounded, size: AppDimens.iconSm),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.firstInstalmentLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppDateUtils.formatShortDate(startDateUtc),
                      style: textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
              Text(
                l10n.changeLabel,
                style: textTheme.labelLarge?.copyWith(color: scheme.primary),
              ),
            ],
          ),
        ),
        if (isAlreadyPaying && !isEditing) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          _LoanAlreadyPayingRow(
            paidInstallmentsController: paidInstallmentsController,
            summaryListenable: summaryListenable,
            currency: currency,
            interestMethod: interestMethod,
            readPrincipalMinor: readPrincipalMinor,
            readRateBps: readRateBps,
            readTenureMonths: readTenureMonths,
            readCustomEmiMinor: readCustomEmiMinor,
            readPaidInstallments: readPaidInstallments,
          ),
        ],
      ],
    );
  }
}

class _LoanAlreadyPayingRow extends StatelessWidget {
  const _LoanAlreadyPayingRow({
    required this.paidInstallmentsController,
    required this.summaryListenable,
    required this.currency,
    required this.interestMethod,
    required this.readPrincipalMinor,
    required this.readRateBps,
    required this.readTenureMonths,
    required this.readCustomEmiMinor,
    required this.readPaidInstallments,
  });

  final TextEditingController paidInstallmentsController;
  final Listenable summaryListenable;
  final String currency;
  final LoanInterestMethod interestMethod;
  final ValueGetter<int> readPrincipalMinor;
  final ValueGetter<int> readRateBps;
  final ValueGetter<int> readTenureMonths;
  final ValueGetter<int?> readCustomEmiMinor;
  final int Function(int tenure) readPaidInstallments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: summaryListenable,
      builder: (BuildContext context, _) {
        final principalMinor = readPrincipalMinor();
        final rateBps = readRateBps();
        final tenure = readTenureMonths();
        final customEmi = readCustomEmiMinor();
        final paidCount = readPaidInstallments(tenure);
        final remainingCount = (tenure - paidCount).clamp(0, tenure);
        final emi =
            customEmi ??
            (principalMinor > 0 && tenure > 0
                ? AmortizationCalculator.calculateEmiMinor(
                    principalMinor: principalMinor,
                    interestRateBps: rateBps,
                    tenureMonths: tenure,
                    method: interestMethod,
                  )
                : 0);
        final stillOwedMinor = remainingCount * emi;

        return Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: paidInstallmentsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.instalmentsPaidLabel,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.ms,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.stillOwedWithInterestLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      principalMinor > 0 && tenure > 0
                          ? CurrencyFormatter.format(
                              stillOwedMinor,
                              currencyCode: currency,
                            )
                          : '—',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
