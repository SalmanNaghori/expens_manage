import 'dart:math' as math;

import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_theme.dart';
import 'package:expens_manage/features/reports/domain/entities/pdf_report_config.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds financial KPI summary cards, account tables, budget progress bars,
/// and loan/EMI schedules for PDF reports.
abstract final class PdfSummaryBuilder {
  /// Four-card executive KPI row (Total Income, Total Expenses, Net Savings,
  /// Closing Balance) plus secondary strip (Opening Balance, Transfers, Savings %).
  static pw.Widget buildOverviewKpis(PdfReportData data) {
    final cur = data.displayCurrency;
    final netColor = data.netSavingsMinor >= 0
        ? PdfTheme.balance
        : PdfTheme.expense;
    final netBg = data.netSavingsMinor >= 0
        ? PdfTheme.balanceSoft
        : PdfTheme.expenseSoft;
    final closeColor = data.closingBalanceMinor >= 0
        ? PdfTheme.balance
        : PdfTheme.expense;

    final savingsRateLabel = data.savingsRatePercent == null
        ? 'N/A'
        : '${data.savingsRatePercent!.toStringAsFixed(1)}%';

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: <pw.Widget>[
        pw.Row(
          children: <pw.Widget>[
            pw.Expanded(
              child: _kpiCard(
                label: 'TOTAL INCOME',
                value: PdfTheme.formatMoney(
                  data.totalIncomeMinor,
                  currencyCode: cur,
                  showPlus: true,
                ),
                accent: PdfTheme.income,
                bg: PdfTheme.incomeSoft,
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Expanded(
              child: _kpiCard(
                label: 'TOTAL EXPENSES',
                value: PdfTheme.formatMoney(
                  data.totalExpenseMinor,
                  currencyCode: cur,
                ),
                accent: PdfTheme.expense,
                bg: PdfTheme.expenseSoft,
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Expanded(
              child: _kpiCard(
                label: 'NET SAVINGS',
                value: PdfTheme.formatMoney(
                  data.netSavingsMinor,
                  currencyCode: cur,
                  showPlus: true,
                ),
                accent: netColor,
                bg: netBg,
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Expanded(
              child: _kpiCard(
                label: 'CLOSING BALANCE',
                value: PdfTheme.formatMoney(
                  data.closingBalanceMinor,
                  currencyCode: cur,
                ),
                accent: closeColor,
                bg: PdfTheme.cardBg,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: pw.BoxDecoration(
            color: PdfTheme.cardBg,
            borderRadius: pw.BorderRadius.circular(PdfTheme.radiusSm),
            border: pw.Border.all(color: PdfTheme.border),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: <pw.Widget>[
              _metricPair(
                'Opening Balance',
                PdfTheme.formatMoney(
                  data.openingBalanceMinor,
                  currencyCode: cur,
                ),
              ),
              _metricPair(
                'Transfers In / Out',
                '${PdfTheme.formatMoney(data.transfersInMinor, currencyCode: cur)} / '
                    '${PdfTheme.formatMoney(data.transfersOutMinor, currencyCode: cur)}',
              ),
              _metricPair('Savings Rate', savingsRateLabel),
              _metricPair('Transactions', '${data.transactions.length}'),
            ],
          ),
        ),
      ],
    );
  }

  /// Account-wise balance summary table.
  static pw.Widget buildAccountsSection(PdfReportData data) {
    if (data.accounts.isEmpty) {
      return pw.Text(
        'No active accounts in the selected scope.',
        style: PdfTheme.caption,
      );
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text('Account Summary', style: PdfTheme.sectionTitle),
        pw.SizedBox(height: 6),
        pw.TableHelper.fromTextArray(
          border: pw.TableBorder.all(color: PdfTheme.border, width: 0.6),
          headerDecoration: const pw.BoxDecoration(color: PdfTheme.cardBg),
          headerStyle: PdfTheme.tableHeader,
          cellStyle: PdfTheme.body,
          cellAlignments: <int, pw.Alignment>{
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.centerLeft,
            2: pw.Alignment.centerLeft,
            3: pw.Alignment.centerRight,
            4: pw.Alignment.centerRight,
          },
          headers: const <String>[
            'Account',
            'Type',
            'Currency',
            'Opening',
            'Current Balance',
          ],
          data: data.accounts.map((AccountWithBalance a) {
            return <String>[
              a.account.name,
              a.account.type.name.toUpperCase(),
              a.account.currency,
              PdfTheme.formatMoney(
                a.account.openingBalanceMinor,
                currencyCode: a.account.currency,
              ),
              PdfTheme.formatMoney(
                a.balanceMinor,
                currencyCode: a.account.currency,
              ),
            ];
          }).toList(),
        ),
      ],
    );
  }

  /// Budget utilization progress cards with over-budget warnings.
  static pw.Widget buildBudgetsSection(PdfReportData data) {
    if (data.budgets.isEmpty) {
      return pw.Text(
        'No active budgets configured for this period.',
        style: PdfTheme.caption,
      );
    }

    final cur = data.displayCurrency;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text('Budget Utilization', style: PdfTheme.sectionTitle),
        pw.SizedBox(height: 6),
        ...data.budgets.map((BudgetProgress b) {
          final pct = b.usedPercent.toDouble();
          final barColor = switch (b.health) {
            BudgetHealthStatus.red => PdfTheme.expense,
            BudgetHealthStatus.amber => PdfTheme.warning,
            BudgetHealthStatus.green => PdfTheme.income,
          };
          final statusText = switch (b.health) {
            BudgetHealthStatus.red => 'OVER BUDGET',
            BudgetHealthStatus.amber => 'WARNING',
            BudgetHealthStatus.green => 'ON TRACK',
          };

          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 6),
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              color: PdfTheme.white,
              borderRadius: pw.BorderRadius.circular(PdfTheme.radiusSm),
              border: pw.Border.all(color: PdfTheme.border),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: <pw.Widget>[
                    pw.Text(
                      b.budget.name,
                      style: const pw.TextStyle(
                        fontSize: 9.5,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfTheme.charcoal,
                      ),
                    ),
                    pw.Text(
                      '$statusText  |  ${pct.toStringAsFixed(0)}%',
                      style: pw.TextStyle(
                        fontSize: 8,
                        fontWeight: pw.FontWeight.bold,
                        color: barColor,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 4),
                pw.LayoutBuilder(
                  builder: (pw.Context ctx, pw.BoxConstraints? constraints) {
                    final full = constraints?.maxWidth ?? 250;
                    final ratio = b.effectiveLimitMinor > 0
                        ? (b.spentMinor / b.effectiveLimitMinor).clamp(0.0, 1.0)
                        : 0.0;
                    final fill = full * ratio;
                    return pw.Stack(
                      children: <pw.Widget>[
                        pw.Container(
                          width: full,
                          height: 7,
                          decoration: pw.BoxDecoration(
                            color: PdfTheme.cardBg,
                            borderRadius: pw.BorderRadius.circular(3),
                          ),
                        ),
                        pw.Container(
                          width: math.max(fill, b.spentMinor > 0 ? 3 : 0),
                          height: 7,
                          decoration: pw.BoxDecoration(
                            color: barColor,
                            borderRadius: pw.BorderRadius.circular(3),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                pw.SizedBox(height: 4),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: <pw.Widget>[
                    pw.Text(
                      'Spent: ${PdfTheme.formatMoney(b.spentMinor, currencyCode: cur)}',
                      style: PdfTheme.caption,
                    ),
                    pw.Text(
                      'Remaining: ${PdfTheme.formatMoney(b.remainingMinor, currencyCode: cur)} / '
                      '${PdfTheme.formatMoney(b.budget.limitMinor, currencyCode: cur)}',
                      style: PdfTheme.caption,
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  /// Loan & EMI summary + installment schedule section.
  static pw.Widget buildLoansSection(PdfReportData data) {
    if (data.loans.isEmpty) {
      return pw.Text(
        'No loans or EMIs found in this scope.',
        style: PdfTheme.caption,
      );
    }

    final cur = data.displayCurrency;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: data.loans.map((LoanWithSummary item) {
        final nextDue = item.nextDueDateUtc == null
            ? 'All paid'
            : AppDateUtils.formatShortDate(item.nextDueDateUtc!);
        return pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 10),
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfTheme.white,
            borderRadius: pw.BorderRadius.circular(PdfTheme.radiusMd),
            border: pw.Border.all(color: PdfTheme.border),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: <pw.Widget>[
                  pw.Text(item.loan.name, style: PdfTheme.sectionTitle),
                  pw.Text(
                    '${item.paidInstallments}/${item.totalInstallments} EMIs paid  |  Next: $nextDue',
                    style: PdfTheme.caption,
                  ),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: <pw.Widget>[
                  _metricPair(
                    'Principal',
                    PdfTheme.formatMoney(
                      item.loan.principalMinor,
                      currencyCode: cur,
                    ),
                  ),
                  _metricPair(
                    'Outstanding',
                    PdfTheme.formatMoney(
                      item.outstandingPrincipalMinor,
                      currencyCode: cur,
                    ),
                  ),
                  _metricPair(
                    'EMI',
                    PdfTheme.formatMoney(item.loan.emiMinor, currencyCode: cur),
                  ),
                  _metricPair(
                    'Interest Paid',
                    PdfTheme.formatMoney(
                      item.totalInterestPaidMinor,
                      currencyCode: cur,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  static pw.Widget _kpiCard({
    required String label,
    required String value,
    required PdfColor accent,
    required PdfColor bg,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: bg,
        borderRadius: pw.BorderRadius.circular(PdfTheme.radiusMd),
        border: pw.Border.all(color: PdfTheme.border),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Text(
            label,
            style: const pw.TextStyle(
              fontSize: 7.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfTheme.muted,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _metricPair(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text(label, style: PdfTheme.caption),
        pw.Text(
          value,
          style: const pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: PdfTheme.charcoal,
          ),
        ),
      ],
    );
  }
}
