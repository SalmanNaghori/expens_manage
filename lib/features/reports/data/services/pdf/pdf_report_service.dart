import 'dart:typed_data';

import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_chart_builder.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_header_footer_builder.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_summary_builder.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_theme.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_transaction_table_builder.dart';
import 'package:expens_manage/features/reports/domain/entities/pdf_report_config.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Coordinates multi-page PDF generation for every [PdfReportType] using
/// modular theme, header/footer, summary, chart, and table builders.
class PdfReportService {
  /// Creates a [PdfReportService].
  const PdfReportService();

  /// Generates PDF bytes for [data]. Only pages relevant to the selected
  /// [PdfReportType] and non-empty sections are emitted.
  Future<Uint8List> generate(PdfReportData data) async {
    final doc = pw.Document(
      title: data.config.reportType.label,
      author: data.config.profileName,
      creator: 'Expense Manager',
    );
    final generatedAt = AppDateUtils.formatShortDate(AppDateUtils.nowUtc());
    final type = data.config.reportType;

    // 1. Executive Overview Page (Monthly, Custom, Income, Expense, Account)
    if (type != PdfReportType.budget && type != PdfReportType.loanEmi) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(PdfTheme.pageMargin),
          header: (_) => PdfHeaderFooterBuilder.buildHeader(
            data: data,
            pageSubtitle: 'Financial Overview',
          ),
          footer: (pw.Context ctx) =>
              PdfHeaderFooterBuilder.buildFooter(ctx, generatedAt),
          build: (pw.Context ctx) => <pw.Widget>[
            PdfSummaryBuilder.buildOverviewKpis(data),
            if (data.config.includeCharts) ...<pw.Widget>[
              pw.SizedBox(height: 12),
              PdfChartBuilder.buildIncomeVsExpenseCard(data),
              if (data.monthlyTrend.length > 1) ...<pw.Widget>[
                pw.SizedBox(height: 12),
                PdfChartBuilder.buildMonthlyTrendCard(data),
              ],
            ],
            if (data.config.includeAccountSummaries &&
                data.accounts.isNotEmpty) ...<pw.Widget>[
              pw.SizedBox(height: 12),
              PdfSummaryBuilder.buildAccountsSection(data),
            ],
          ],
        ),
      );
    }

    // 2. Income Analysis Page
    final incomeTxs = data.transactions
        .where((TransactionEntry t) => t.type == TransactionType.income)
        .toList();
    if ((type == PdfReportType.monthlyFinancial ||
            type == PdfReportType.customDateRange ||
            type == PdfReportType.income) &&
        (incomeTxs.isNotEmpty || type == PdfReportType.income)) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          maxPages: 100,
          margin: const pw.EdgeInsets.all(PdfTheme.pageMargin),
          header: (_) => PdfHeaderFooterBuilder.buildHeader(
            data: data,
            pageSubtitle: 'Income Analysis',
          ),
          footer: (pw.Context ctx) =>
              PdfHeaderFooterBuilder.buildFooter(ctx, generatedAt),
          build: (pw.Context ctx) => <pw.Widget>[
            if (data.config.includeCharts) ...<pw.Widget>[
              PdfChartBuilder.buildCategoryBreakdownCard(
                title: 'Income by Category',
                slices: data.incomeCategories,
                currencyCode: data.displayCurrency,
                accent: PdfTheme.income,
              ),
              pw.SizedBox(height: 12),
            ],
            if (data.config.includeTransactions)
              ...PdfTransactionTableBuilder.buildWidgets(
                transactions: incomeTxs,
                data: data,
                title: 'Income Transactions (${incomeTxs.length})',
              ),
          ],
        ),
      );
    }

    // 3. Expense Analysis Page
    final expenseTxs = data.transactions
        .where((TransactionEntry t) => t.type == TransactionType.expense)
        .toList();
    if ((type == PdfReportType.monthlyFinancial ||
            type == PdfReportType.customDateRange ||
            type == PdfReportType.expense) &&
        (expenseTxs.isNotEmpty || type == PdfReportType.expense)) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          maxPages: 100,
          margin: const pw.EdgeInsets.all(PdfTheme.pageMargin),
          header: (_) => PdfHeaderFooterBuilder.buildHeader(
            data: data,
            pageSubtitle: 'Expense Analysis',
          ),
          footer: (pw.Context ctx) =>
              PdfHeaderFooterBuilder.buildFooter(ctx, generatedAt),
          build: (pw.Context ctx) => <pw.Widget>[
            if (data.config.includeCharts) ...<pw.Widget>[
              PdfChartBuilder.buildCategoryBreakdownCard(
                title: 'Expense by Category',
                slices: data.expenseCategories,
                currencyCode: data.displayCurrency,
                accent: PdfTheme.expense,
              ),
              pw.SizedBox(height: 12),
            ],
            if (data.config.includeTransactions)
              ...PdfTransactionTableBuilder.buildWidgets(
                transactions: expenseTxs,
                data: data,
                title: 'Expense Transactions (${expenseTxs.length})',
              ),
          ],
        ),
      );
    }

    // 4. Budget Summary Page
    if (type == PdfReportType.budget ||
        ((type == PdfReportType.monthlyFinancial ||
                type == PdfReportType.customDateRange) &&
            data.budgets.isNotEmpty)) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(PdfTheme.pageMargin),
          header: (_) => PdfHeaderFooterBuilder.buildHeader(
            data: data,
            pageSubtitle: 'Budget Utilization',
          ),
          footer: (pw.Context ctx) =>
              PdfHeaderFooterBuilder.buildFooter(ctx, generatedAt),
          build: (pw.Context ctx) => <pw.Widget>[
            PdfSummaryBuilder.buildBudgetsSection(data),
          ],
        ),
      );
    }

    // 5. Loan & EMI Page
    if (type == PdfReportType.loanEmi) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(PdfTheme.pageMargin),
          header: (_) => PdfHeaderFooterBuilder.buildHeader(
            data: data,
            pageSubtitle: 'Loan & EMI Schedule',
          ),
          footer: (pw.Context ctx) =>
              PdfHeaderFooterBuilder.buildFooter(ctx, generatedAt),
          build: (pw.Context ctx) => <pw.Widget>[
            PdfSummaryBuilder.buildLoansSection(data),
          ],
        ),
      );
    }

    // 6. Detailed All-Transactions Ledger Page (Monthly, Custom, Account Statement)
    if (data.config.includeTransactions &&
        data.transactions.isNotEmpty &&
        (type == PdfReportType.monthlyFinancial ||
            type == PdfReportType.customDateRange ||
            type == PdfReportType.accountStatement)) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          maxPages: 100,
          margin: const pw.EdgeInsets.all(PdfTheme.pageMargin),
          header: (_) => PdfHeaderFooterBuilder.buildHeader(
            data: data,
            pageSubtitle: 'Detailed Transaction Ledger',
          ),
          footer: (pw.Context ctx) =>
              PdfHeaderFooterBuilder.buildFooter(ctx, generatedAt),
          build: (pw.Context ctx) => PdfTransactionTableBuilder.buildWidgets(
            transactions: data.transactions,
            data: data,
            title: 'All Transactions (${data.transactions.length})',
          ),
        ),
      );
    }

    return doc.save();
  }
}
