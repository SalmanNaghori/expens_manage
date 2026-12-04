import 'package:expens_manage/features/import_export/data/services/xlsx_codec.dart';
import 'package:flutter/foundation.dart';

/// Parses `.xlsx` / `.xls` spreadsheet bytes into a 2D table of trimmed strings
/// inside a background isolate.
class StatementXlsxParser {
  /// Creates a [StatementXlsxParser].
  const StatementXlsxParser();

  /// Decodes [bytes] and extracts the first non-empty sheet's rows.
  Future<List<List<String>>> parse(Uint8List bytes) {
    return compute(XlsxCodec.decodeFirstSheet, bytes);
  }
}
