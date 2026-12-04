import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_theme.dart';
import 'package:expens_manage/features/reports/domain/entities/pdf_report_config.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds multi-page transaction tables with repeating headers, alternating row
/// shading, semantic type/amount styling, and custom tag labels.
abstract final class PdfTransactionTableBuilder {
  /// Builds a paginated 7-column transaction table for [transactions].
  ///
  /// Returns a list of widgets so [pw.Table] sits directly inside
  /// [pw.MultiPage.build] and can split cleanly across pages.
  static List<pw.Widget> buildWidgets({
    required List<TransactionEntry> transactions,
    required PdfReportData data,
    String? title,
  }) {
    if (transactions.isEmpty) {
      return <pw.Widget>[
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: PdfTheme.cardBg,
            borderRadius: pw.BorderRadius.circular(PdfTheme.radiusSm),
            border: pw.Border.all(color: PdfTheme.border),
          ),
          child: pw.Text(
            'No transactions recorded for this selection.',
            style: PdfTheme.caption,
          ),
        ),
      ];
    }

    final rows = <pw.TableRow>[
      pw.TableRow(
        repeat: true,
        decoration: const pw.BoxDecoration(color: PdfTheme.cardBg),
        children: const <String>[
          'Date',
          'Description',
          'Category',
          'Account',
          'Tags',
          'Type',
          'Amount',
        ].map(_headerCell).toList(),
      ),
      ...transactions.asMap().entries.map((
        MapEntry<int, TransactionEntry> entry,
      ) {
        final idx = entry.key;
        final tx = entry.value;
        final account = data.accountsByUid[tx.accountUid];
        final currency = account?.currency ?? data.displayCurrency;
        final categoryName = tx.type == TransactionType.transfer
            ? 'Transfer'
            : (data.categoriesByUid[tx.categoryUid]?.name ?? 'Uncategorized');
        final description = tx.payee.isNotEmpty
            ? (tx.note.isNotEmpty ? '${tx.payee} (${tx.note})' : tx.payee)
            : (tx.note.isNotEmpty ? tx.note : categoryName);
        final tagNames = tx.tagUids
            .map((String uid) => data.tagsByUid[uid]?.name)
            .whereType<String>()
            .join(', ');

        final (typeLabel, amountColor, signedAmount) = switch (tx.type) {
          TransactionType.income => (
            'Income',
            PdfTheme.income,
            PdfTheme.formatMoney(
              tx.amountMinor,
              currencyCode: currency,
              showPlus: true,
            ),
          ),
          TransactionType.expense => (
            'Expense',
            PdfTheme.expense,
            '-${PdfTheme.formatMoney(tx.amountMinor, currencyCode: currency)}',
          ),
          TransactionType.transfer => (
            'Transfer',
            PdfTheme.transfer,
            PdfTheme.formatMoney(tx.amountMinor, currencyCode: currency),
          ),
        };

        return pw.TableRow(
          decoration: pw.BoxDecoration(
            color: idx.isOdd ? PdfTheme.rowAlt : PdfTheme.white,
          ),
          children: <pw.Widget>[
            _cell(AppDateUtils.formatShortDate(tx.dateUtc)),
            _cell(description),
            _cell(categoryName),
            _cell(account?.name ?? '-'),
            _cell(tagNames.isEmpty ? '-' : tagNames),
            _cell(typeLabel, color: amountColor, bold: true),
            _cell(
              signedAmount,
              color: amountColor,
              bold: true,
              align: pw.TextAlign.right,
            ),
          ],
        );
      }),
    ];

    return <pw.Widget>[
      if (title != null) ...<pw.Widget>[
        pw.Text(title, style: PdfTheme.sectionTitle),
        pw.SizedBox(height: 6),
      ],
      pw.Table(
        border: pw.TableBorder.all(color: PdfTheme.border, width: 0.5),
        columnWidths: const <int, pw.TableColumnWidth>{
          0: pw.FixedColumnWidth(58),
          1: pw.FlexColumnWidth(2.2),
          2: pw.FlexColumnWidth(1.2),
          3: pw.FlexColumnWidth(1.1),
          4: pw.FlexColumnWidth(1.0),
          5: pw.FixedColumnWidth(48),
          6: pw.FixedColumnWidth(72),
        },
        children: rows,
      ),
    ];
  }

  static pw.Widget _headerCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      child: pw.Text(
        text,
        style: PdfTheme.tableHeader,
        textAlign: text == 'Amount' ? pw.TextAlign.right : pw.TextAlign.left,
      ),
    );
  }

  static pw.Widget _cell(
    String text, {
    PdfColor color = PdfTheme.charcoal,
    bool bold = false,
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 8,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color,
        ),
      ),
    );
  }
}
