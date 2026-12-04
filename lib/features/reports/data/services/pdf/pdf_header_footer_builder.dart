import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_theme.dart';
import 'package:expens_manage/features/reports/domain/entities/pdf_report_config.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds consistent branded headers and page-numbered footers for every PDF page.
abstract final class PdfHeaderFooterBuilder {
  /// Builds the top report header bar.
  static pw.Widget buildHeader({
    required PdfReportData data,
    required String pageSubtitle,
  }) {
    final config = data.config;
    final period =
        '${AppDateUtils.formatShortDate(config.startDateUtc)} - '
        '${AppDateUtils.formatShortDate(config.endDateUtc)}';
    final accountLabel = config.accountUid == null
        ? 'All Accounts'
        : (data.accountsByUid[config.accountUid]?.name ?? 'Selected Account');

    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 10),
      margin: const pw.EdgeInsets.only(bottom: 12),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: PdfTheme.border, width: 1),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: <pw.Widget>[
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Text(
                'EXPENSE MANAGER',
                style: const pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfTheme.balance,
                  letterSpacing: 1.2,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(config.reportType.label, style: PdfTheme.titleLarge),
              pw.SizedBox(height: 2),
              pw.Text(
                '$pageSubtitle  |  Profile: ${config.profileName}  |  $accountLabel',
                style: PdfTheme.caption,
              ),
            ],
          ),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: pw.BoxDecoration(
              color: PdfTheme.cardBg,
              borderRadius: pw.BorderRadius.circular(PdfTheme.radiusSm),
              border: pw.Border.all(color: PdfTheme.border),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: <pw.Widget>[
                pw.Text('REPORTING PERIOD', style: PdfTheme.caption),
                pw.SizedBox(height: 2),
                pw.Text(
                  period,
                  style: const pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfTheme.charcoal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the bottom page footer with generation date and `Page X of Y`.
  static pw.Widget buildFooter(pw.Context context, String generatedAt) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      margin: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfTheme.border, width: 0.75),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: <pw.Widget>[
          pw.Text(
            'Generated on $generatedAt  |  Transfers excluded from income & expense totals',
            style: PdfTheme.caption,
          ),
          pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: PdfTheme.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}
