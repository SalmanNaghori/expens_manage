import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Centralized PDF color tokens, typography, and formatting helpers matching
/// the warm-neutral financial statement palette.
abstract final class PdfTheme {
  static const PdfColor income = PdfColor.fromInt(0xFF23865B);
  static const PdfColor incomeSoft = PdfColor.fromInt(0xFFE9F5EF);

  static const PdfColor expense = PdfColor.fromInt(0xFFC66F5C);
  static const PdfColor expenseSoft = PdfColor.fromInt(0xFFFAEEEB);

  static const PdfColor balance = PdfColor.fromInt(0xFF456A91);
  static const PdfColor balanceSoft = PdfColor.fromInt(0xFFEDF2F7);

  static const PdfColor transfer = PdfColor.fromInt(0xFF718096);
  static const PdfColor transferSoft = PdfColor.fromInt(0xFFF1F5F9);

  static const PdfColor warning = PdfColor.fromInt(0xFFC18A35);
  static const PdfColor warningSoft = PdfColor.fromInt(0xFFFBF4E6);

  static const PdfColor charcoal = PdfColor.fromInt(0xFF30343B);
  static const PdfColor muted = PdfColor.fromInt(0xFF6B625D);
  static const PdfColor border = PdfColor.fromInt(0xFFDCD3CD);
  static const PdfColor cardBg = PdfColor.fromInt(0xFFF6F1ED);
  static const PdfColor rowAlt = PdfColor.fromInt(0xFFFAF7F4);
  static const PdfColor white = PdfColors.white;

  static const double pageMargin = 28;
  static const double radiusSm = 4;
  static const double radiusMd = 8;

  static pw.TextStyle get titleLarge => const pw.TextStyle(
    fontSize: 18,
    fontWeight: pw.FontWeight.bold,
    color: charcoal,
  );

  static pw.TextStyle get sectionTitle => const pw.TextStyle(
    fontSize: 12,
    fontWeight: pw.FontWeight.bold,
    color: charcoal,
  );

  static pw.TextStyle get body =>
      const pw.TextStyle(fontSize: 9.5, color: charcoal);

  static pw.TextStyle get caption =>
      const pw.TextStyle(fontSize: 8, color: muted);

  static pw.TextStyle get tableHeader => const pw.TextStyle(
    fontSize: 8.5,
    fontWeight: pw.FontWeight.bold,
    color: charcoal,
  );

  /// Formats [minorUnits] using [CurrencyFormatter] while replacing symbols
  /// absent from standard Type-1 PDF Helvetica (`₹` -> `INR `) so amounts
  /// render crisply in every PDF viewer without missing-glyph boxes.
  static String formatMoney(
    int minorUnits, {
    required String currencyCode,
    bool showPlus = false,
  }) {
    final prefix = showPlus && minorUnits > 0 ? '+' : '';
    final formatted = CurrencyFormatter.format(
      minorUnits,
      currencyCode: currencyCode,
    );
    return '$prefix$formatted'.replaceAll('₹', 'INR ');
  }
}
