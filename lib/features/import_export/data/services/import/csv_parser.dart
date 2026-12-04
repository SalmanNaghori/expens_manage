import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:expens_manage/core/error/app_exception.dart';
import 'package:flutter/foundation.dart';

/// Parses CSV statement bytes into a 2D table of trimmed cell strings inside
/// a background isolate.
class StatementCsvParser {
  /// Creates a [StatementCsvParser].
  const StatementCsvParser();

  /// Decodes [bytes] as UTF-8/Latin1 and parses rows using [delimiter].
  Future<List<List<String>>> parse(Uint8List bytes, {String delimiter = ','}) {
    return compute(
      _parseInIsolate,
      _CsvParseArgs(bytes: bytes, delimiter: delimiter),
    );
  }

  static List<List<String>> _parseInIsolate(_CsvParseArgs args) {
    final content = utf8.decode(args.bytes, allowMalformed: true).trim();
    if (content.isEmpty) {
      throw const ParseException('CSV file is empty.');
    }

    final codec = Csv(
      fieldDelimiter: args.delimiter,
      autoDetect: false,
      dynamicTyping: false,
    );
    final normalized = content.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final rawRows = codec.decode(normalized);

    final rows = rawRows
        .map(
          (List<dynamic> row) => row
              .map((dynamic cell) => (cell ?? '').toString().trim())
              .toList(),
        )
        .where((List<String> row) => row.any((String cell) => cell.isNotEmpty))
        .toList();

    if (rows.isEmpty) {
      throw const ParseException('No rows found in CSV file.');
    }
    return rows;
  }
}

class _CsvParseArgs {
  const _CsvParseArgs({required this.bytes, required this.delimiter});

  final Uint8List bytes;
  final String delimiter;
}
