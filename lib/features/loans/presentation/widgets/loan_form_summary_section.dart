import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/usecases/amortization_calculator.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Live 2x2 summary grid showing EMI, total interest, total repayable, and end date.
class LoanFormSummarySection extends StatelessWidget {
  /// Creates a [LoanFormSummarySection].
  const LoanFormSummarySection({
    super.key,
    required this.summaryListenable,
    required this.currency,
    required this.interestMethod,
    required this.startDateUtc,
    required this.readPrincipalMinor,
    required this.readRateBps,
    required this.readTenureMonths,
    required this.readCustomEmiMinor,
    required this.calculateEndDateUtc,
  });

  /// Notifier triggering live recalculations when inputs change.
  final Listenable summaryListenable;

  /// Active ISO currency code.
  final String currency;

  /// Selected interest calculation method.
  final LoanInterestMethod interestMethod;

  /// First installment date in UTC.
  final DateTime startDateUtc;

  /// Reads current principal in minor units.
  final ValueGetter<int> readPrincipalMinor;

  /// Reads current annual interest rate in basis points.
  final ValueGetter<int> readRateBps;

  /// Reads current tenure in months.
  final ValueGetter<int> readTenureMonths;

  /// Reads optional custom EMI in minor units.
  final ValueGetter<int?> readCustomEmiMinor;

  /// Computes loan end date from start date and tenure.
  final DateTime Function(DateTime startDateUtc, int tenureMonths)
  calculateEndDateUtc;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.summaryLabel,
          style: textTheme.titleSmall?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ListenableBuilder(
          listenable: summaryListenable,
          builder: (BuildContext context, _) {
            final principalMinor = readPrincipalMinor();
            final rateBps = readRateBps();
            final tenure = readTenureMonths();
            final customEmi = readCustomEmiMinor();
            final hasInputs = principalMinor > 0 && tenure > 0;

            final computedEmi = hasInputs
                ? AmortizationCalculator.calculateEmiMinor(
                    principalMinor: principalMinor,
                    interestRateBps: rateBps,
                    tenureMonths: tenure,
                    method: interestMethod,
                  )
                : 0;
            final monthlyEmi = customEmi ?? computedEmi;
            final totalRepay = hasInputs ? monthlyEmi * tenure : 0;
            final totalInterest = hasInputs
                ? (totalRepay - principalMinor).clamp(0, totalRepay)
                : 0;
            final endDate = hasInputs
                ? calculateEndDateUtc(startDateUtc, tenure)
                : null;

            return AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _LoanSummaryCell(
                          label: l10n.monthlyInstalmentLabel,
                          value: hasInputs
                              ? CurrencyFormatter.format(
                                  monthlyEmi,
                                  currencyCode: currency,
                                )
                              : '—',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _LoanSummaryCell(
                          label: l10n.totalInterestLabel,
                          value: hasInputs
                              ? CurrencyFormatter.format(
                                  totalInterest,
                                  currencyCode: currency,
                                )
                              : '—',
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: AppSpacing.lg),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _LoanSummaryCell(
                          label: l10n.totalToRepayLabel,
                          value: hasInputs
                              ? CurrencyFormatter.format(
                                  totalRepay,
                                  currencyCode: currency,
                                )
                              : '—',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _LoanSummaryCell(
                          label: l10n.endsLabel,
                          value: endDate != null
                              ? AppDateUtils.formatMonthYear(endDate)
                              : '—',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _LoanSummaryCell extends StatelessWidget {
  const _LoanSummaryCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
