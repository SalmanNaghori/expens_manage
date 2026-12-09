import 'dart:io';
import 'dart:typed_data';

import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/reports/domain/entities/pdf_report_config.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

/// Handles saving, sharing, and printing generated PDF reports with unique
/// report-type and date-range filenames.
class PdfFileService {
  /// Creates a [PdfFileService].
  const PdfFileService();

  /// Builds a unique filename for [config].
  String buildFilename(PdfReportConfig config) {
    final start = AppDateUtils.formatCompactFileDate(config.startDateUtc);
    final end = AppDateUtils.formatCompactFileDate(config.endDateUtc);
    final ts = DateTime.now().millisecondsSinceEpoch;
    return '${config.reportType.fileSlug}_${start}_to_${end}_$ts.pdf';
  }

  /// Writes [bytes] to a temporary file and returns its path.
  Future<File> saveTempFile(Uint8List bytes, PdfReportConfig config) async {
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}${Platform.pathSeparator}${buildFilename(config)}',
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// Shares [bytes] via the system share sheet.
  Future<void> sharePdf(Uint8List bytes, PdfReportConfig config) async {
    final file = await saveTempFile(bytes, config);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path, mimeType: 'application/pdf')],
        subject: config.reportType.label,
      ),
    );
  }

  /// Opens the native print / save-as-PDF dialog.
  Future<void> printPdf(Uint8List bytes, PdfReportConfig config) async {
    await Printing.layoutPdf(
      name: buildFilename(config),
      onLayout: (_) async => bytes,
    );
  }
}
