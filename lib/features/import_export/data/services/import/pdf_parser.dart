import 'dart:typed_data';

import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/import_export/data/services/import/pdf_row_grouper.dart';
import 'package:pdfrx/pdfrx.dart';

export 'package:expens_manage/features/import_export/data/services/import/pdf_row_grouper.dart';

/// Extracts table rows from text-based PDF statements using `pdfrx`.
///
/// Scanned/image-only PDFs throw a clear [ParseException] stating they are
/// unsupported.
class StatementPdfParser {
  /// Creates a [StatementPdfParser].
  const StatementPdfParser();

  /// Parses [bytes] into a 2D table of rows and columns.
  Future<List<List<String>>> parse(Uint8List bytes) async {
    if (bytes.isEmpty) {
      throw const ParseException('PDF file is empty.');
    }

    final PdfDocument document;
    try {
      document = await PdfDocument.openData(bytes);
    } catch (error) {
      throw ParseException('Unable to open PDF file.', cause: error);
    }

    try {
      final allRows = <List<String>>[];
      for (final page in document.pages) {
        final pageText = await page.loadText();
        if (pageText == null) {
          continue;
        }
        final fullText = pageText.fullText;
        final charRects = pageText.charRects;
        if (fullText.trim().isEmpty || charRects.isEmpty) {
          continue;
        }

        final chars = <PdfPositionedChar>[];
        final count = fullText.length < charRects.length
            ? fullText.length
            : charRects.length;
        for (var i = 0; i < count; i++) {
          final ch = fullText[i];
          if (ch.trim().isEmpty) {
            continue;
          }
          final rect = charRects[i];
          chars.add(
            PdfPositionedChar(
              char: ch,
              left: rect.left,
              right: rect.right,
              bottom: rect.bottom,
              top: rect.top,
            ),
          );
        }

        allRows.addAll(
          PdfRowGrouper.groupCharsIntoRows(chars, xGapThreshold: 6.0),
        );
      }

      if (allRows.isEmpty) {
        throw const ParseException(
          'Scanned or image-only PDFs are unsupported. '
          'Please import a text-based PDF, CSV, or Excel statement.',
        );
      }

      return allRows;
    } finally {
      await document.dispose();
    }
  }
}
