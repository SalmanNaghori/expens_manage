import 'dart:math' as math;

import 'package:expens_manage/features/reports/data/services/pdf/pdf_theme.dart';
import 'package:expens_manage/features/reports/domain/entities/pdf_report_config.dart';
import 'package:expens_manage/features/reports/domain/usecases/reports_calculator.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds vector charts and category distribution visuals natively in PDF.
abstract final class PdfChartBuilder {
  /// Side-by-side Income vs Expense bar comparison + legend.
  static pw.Widget buildIncomeVsExpenseCard(PdfReportData data) {
    final maxVal = math.max(
      math.max(data.totalIncomeMinor, data.totalExpenseMinor),
      1,
    );
    final incRatio = (data.totalIncomeMinor / maxVal).clamp(0.0, 1.0);
    final expRatio = (data.totalExpenseMinor / maxVal).clamp(0.0, 1.0);

    return _chartBox(
      title: 'Income vs Expense',
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          _barRow(
            label: 'Income',
            amount: PdfTheme.formatMoney(
              data.totalIncomeMinor,
              currencyCode: data.displayCurrency,
            ),
            ratio: incRatio,
            color: PdfTheme.income,
          ),
          pw.SizedBox(height: 10),
          _barRow(
            label: 'Expense',
            amount: PdfTheme.formatMoney(
              data.totalExpenseMinor,
              currencyCode: data.displayCurrency,
            ),
            ratio: expRatio,
            color: PdfTheme.expense,
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            children: <pw.Widget>[
              _legendDot(PdfTheme.income, 'Income'),
              pw.SizedBox(width: 12),
              _legendDot(PdfTheme.expense, 'Expense'),
              pw.SizedBox(width: 12),
              _legendDot(PdfTheme.balance, 'Net Savings'),
            ],
          ),
        ],
      ),
    );
  }

  /// Monthly cash-flow grouped bar trend chart.
  static pw.Widget buildMonthlyTrendCard(PdfReportData data) {
    final points = data.monthlyTrend;
    if (points.isEmpty) {
      return _chartBox(
        title: 'Monthly Cash-Flow Trend',
        child: pw.Text(
          'No monthly trend data for this period.',
          style: PdfTheme.caption,
        ),
      );
    }

    var maxMinor = 1;
    for (final p in points) {
      maxMinor = math.max(maxMinor, math.max(p.incomeMinor, p.expenseMinor));
    }

    return _chartBox(
      title: 'Monthly Cash-Flow Trend',
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: points.take(6).map((MonthlyTrendPoint p) {
          final incH = (p.incomeMinor / maxMinor) * 70.0;
          final expH = (p.expenseMinor / maxMinor) * 70.0;
          return pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: <pw.Widget>[
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: <pw.Widget>[
                  pw.Container(
                    width: 10,
                    height: math.max(incH, p.incomeMinor > 0 ? 3 : 1),
                    color: PdfTheme.income,
                  ),
                  pw.SizedBox(width: 3),
                  pw.Container(
                    width: 10,
                    height: math.max(expH, p.expenseMinor > 0 ? 3 : 1),
                    color: PdfTheme.expense,
                  ),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Text(p.label, style: PdfTheme.caption),
            ],
          );
        }).toList(),
      ),
    );
  }

  /// Category distribution breakdown with proportional horizontal bars.
  static pw.Widget buildCategoryBreakdownCard({
    required String title,
    required List<CategorySpendSlice> slices,
    required String currencyCode,
    required PdfColor accent,
  }) {
    if (slices.isEmpty) {
      return _chartBox(
        title: title,
        child: pw.Text(
          'No category activity recorded for this period.',
          style: PdfTheme.caption,
        ),
      );
    }

    final top = slices.take(8).toList();
    final maxAmt = top.first.amountMinor > 0 ? top.first.amountMinor : 1;

    return _chartBox(
      title: title,
      child: pw.Column(
        children: top.map((CategorySpendSlice s) {
          final ratio = (s.amountMinor / maxAmt).clamp(0.0, 1.0);
          return pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 6),
            child: pw.Row(
              children: <pw.Widget>[
                pw.SizedBox(
                  width: 110,
                  child: pw.Text(
                    s.categoryName,
                    style: PdfTheme.body,
                    maxLines: 1,
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.Stack(
                    children: <pw.Widget>[
                      pw.Container(
                        height: 8,
                        decoration: pw.BoxDecoration(
                          color: PdfTheme.cardBg,
                          borderRadius: pw.BorderRadius.circular(3),
                        ),
                      ),
                      pw.LayoutBuilder(
                        builder:
                            (pw.Context ctx, pw.BoxConstraints? constraints) {
                              final width =
                                  (constraints?.maxWidth ?? 120) * ratio;
                              return pw.Container(
                                width: math.max(width, 2),
                                height: 8,
                                decoration: pw.BoxDecoration(
                                  color: accent,
                                  borderRadius: pw.BorderRadius.circular(3),
                                ),
                              );
                            },
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.SizedBox(
                  width: 90,
                  child: pw.Text(
                    '${PdfTheme.formatMoney(s.amountMinor, currencyCode: currencyCode)} (${s.percent.toStringAsFixed(0)}%)',
                    textAlign: pw.TextAlign.right,
                    style: PdfTheme.caption,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  static pw.Widget _chartBox({
    required String title,
    required pw.Widget child,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfTheme.white,
        borderRadius: pw.BorderRadius.circular(PdfTheme.radiusMd),
        border: pw.Border.all(color: PdfTheme.border),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Text(title, style: PdfTheme.sectionTitle),
          pw.SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  static pw.Widget _barRow({
    required String label,
    required String amount,
    required double ratio,
    required PdfColor color,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: <pw.Widget>[
            pw.Text(label, style: PdfTheme.body),
            pw.Text(
              amount,
              style: pw.TextStyle(
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 4),
        pw.LayoutBuilder(
          builder: (pw.Context ctx, pw.BoxConstraints? constraints) {
            final full = constraints?.maxWidth ?? 200;
            return pw.Stack(
              children: <pw.Widget>[
                pw.Container(
                  width: full,
                  height: 10,
                  decoration: pw.BoxDecoration(
                    color: PdfTheme.cardBg,
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                ),
                pw.Container(
                  width: math.max(full * ratio, ratio > 0 ? 4 : 0),
                  height: 10,
                  decoration: pw.BoxDecoration(
                    color: color,
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  static pw.Widget _legendDot(PdfColor color, String label) {
    return pw.Row(
      mainAxisSize: pw.MainAxisSize.min,
      children: <pw.Widget>[
        pw.Container(
          width: 7,
          height: 7,
          decoration: pw.BoxDecoration(color: color, shape: pw.BoxShape.circle),
        ),
        pw.SizedBox(width: 4),
        pw.Text(label, style: PdfTheme.caption),
      ],
    );
  }
}
