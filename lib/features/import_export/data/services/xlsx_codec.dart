import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:expens_manage/core/error/app_exception.dart';
import 'package:xml/xml.dart';

/// Pure-Dart OOXML (`.xlsx`) reader and writer built on `archive` and `xml`.
abstract final class XlsxCodec {
  /// Encodes [sheets] (sheetName -> list of rows of strings) into `.xlsx`
  /// bytes.
  static Uint8List encodeSheets(Map<String, List<List<String>>> sheets) {
    final archive = Archive();
    final sheetEntries = sheets.entries.toList();

    // [Content_Types].xml
    final contentTypes = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..writeln(
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">',
      )
      ..writeln(
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>',
      )
      ..writeln('<Default Extension="xml" ContentType="application/xml"/>')
      ..writeln(
        '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>',
      );
    for (var i = 0; i < sheetEntries.length; i++) {
      contentTypes.writeln(
        '<Override PartName="/xl/worksheets/sheet${i + 1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>',
      );
    }
    contentTypes.writeln('</Types>');
    _addUtf8File(archive, '[Content_Types].xml', contentTypes.toString());

    // _rels/.rels
    const rootRels =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
        '</Relationships>';
    _addUtf8File(archive, '_rels/.rels', rootRels);

    // xl/workbook.xml + xl/_rels/workbook.xml.rels
    final workbook = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..writeln(
        '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">',
      )
      ..writeln('<sheets>');
    final workbookRels = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..writeln(
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">',
      );

    for (var i = 0; i < sheetEntries.length; i++) {
      final index = i + 1;
      final escapedName = _escapeXml(sheetEntries[i].key);
      workbook.writeln(
        '<sheet name="$escapedName" sheetId="$index" r:id="rId$index"/>',
      );
      workbookRels.writeln(
        '<Relationship Id="rId$index" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet$index.xml"/>',
      );

      final sheetXml = _buildSheetXml(sheetEntries[i].value);
      _addUtf8File(archive, 'xl/worksheets/sheet$index.xml', sheetXml);
    }

    workbook
      ..writeln('</sheets>')
      ..writeln('</workbook>');
    workbookRels.writeln('</Relationships>');

    _addUtf8File(archive, 'xl/workbook.xml', workbook.toString());
    _addUtf8File(
      archive,
      'xl/_rels/workbook.xml.rels',
      workbookRels.toString(),
    );

    final encoded = ZipEncoder().encode(archive);
    return Uint8List.fromList(encoded);
  }

  /// Decodes the best transaction-like worksheet in [bytes], falling back to
  /// the first non-empty worksheet.
  static List<List<String>> decodeFirstSheet(Uint8List bytes) {
    final archive = _decodeZip(bytes);
    final sharedStrings = _readSharedStrings(archive);

    final sheetFiles =
        archive.files
            .where(
              (ArchiveFile f) =>
                  f.name.startsWith('xl/worksheets/sheet') &&
                  f.name.endsWith('.xml'),
            )
            .toList()
          ..sort((ArchiveFile a, ArchiveFile b) => a.name.compareTo(b.name));

    List<List<String>>? firstNonEmpty;
    List<List<String>>? bestSheet;
    var bestScore = 0;

    for (final file in sheetFiles) {
      final rows = _parseWorksheet(file, sharedStrings);
      if (rows.isEmpty) {
        continue;
      }
      firstNonEmpty ??= rows;
      final score = _scoreTransactionSheet(rows);
      if (score > bestScore) {
        bestScore = score;
        bestSheet = rows;
      }
    }

    if (bestSheet != null) {
      return bestSheet;
    }
    if (firstNonEmpty != null) {
      return firstNonEmpty;
    }
    throw const ParseException('No rows found in Excel workbook.');
  }

  static int _scoreTransactionSheet(List<List<String>> rows) {
    var best = 0;
    final scanLimit = rows.length < 15 ? rows.length : 15;
    for (var i = 0; i < scanLimit; i++) {
      final cells = rows[i].map((String c) => c.trim().toLowerCase()).toList();
      final hasDate = cells.any(
        (String c) =>
            c == 'date' ||
            c == 'txn date' ||
            c == 'transaction date' ||
            c == 'value date',
      );
      final hasDesc = cells.any(
        (String c) =>
            c == 'description' ||
            c == 'narration' ||
            c == 'particulars' ||
            c == 'details' ||
            c == 'remarks',
      );
      final hasAmt = cells.any(
        (String c) =>
            c.startsWith('amount') ||
            c == 'debit' ||
            c == 'credit' ||
            c == 'withdrawal' ||
            c == 'deposit',
      );
      var score = 0;
      if (hasDate) score += 3;
      if (hasDesc) score += 3;
      if (hasAmt) score += 3;
      if (score > best) {
        best = score;
      }
    }
    return best;
  }

  /// Decodes a named worksheet [sheetName] from [bytes].
  static List<List<String>> decodeSheet(Uint8List bytes, String sheetName) {
    final archive = _decodeZip(bytes);
    final sharedStrings = _readSharedStrings(archive);
    final sheetPath = _resolveSheetPath(archive, sheetName);
    if (sheetPath == null) {
      throw ParseException('Sheet "$sheetName" not found in workbook.');
    }
    final file = archive.findFile(sheetPath);
    if (file == null) {
      throw ParseException('Sheet file "$sheetPath" missing in workbook.');
    }
    return _parseWorksheet(file, sharedStrings);
  }

  static Archive _decodeZip(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const ParseException('Excel file is empty.');
    }
    try {
      return ZipDecoder().decodeBytes(bytes);
    } catch (error) {
      throw ParseException('Unable to read Excel file.', cause: error);
    }
  }

  static List<String> _readSharedStrings(Archive archive) {
    final file = archive.findFile('xl/sharedStrings.xml');
    if (file == null) {
      return const <String>[];
    }
    final xmlStr = utf8.decode(file.content as List<int>, allowMalformed: true);
    final doc = XmlDocument.parse(xmlStr);
    return doc.findAllElements('si').map((XmlElement si) {
      return si.findAllElements('t').map((XmlElement t) => t.innerText).join();
    }).toList();
  }

  static String? _resolveSheetPath(Archive archive, String targetName) {
    final wbFile = archive.findFile('xl/workbook.xml');
    final relsFile = archive.findFile('xl/_rels/workbook.xml.rels');
    if (wbFile == null || relsFile == null) {
      return null;
    }

    final wbDoc = XmlDocument.parse(
      utf8.decode(wbFile.content as List<int>, allowMalformed: true),
    );
    String? rId;
    for (final sheetEl in wbDoc.findAllElements('sheet')) {
      if (sheetEl.getAttribute('name') == targetName) {
        rId =
            sheetEl.getAttribute('r:id') ??
            sheetEl.getAttribute(
              'id',
              namespaceUri:
                  'http://schemas.openxmlformats.org/officeDocument/2006/relationships',
            );
        break;
      }
    }
    if (rId == null) {
      return null;
    }

    final relsDoc = XmlDocument.parse(
      utf8.decode(relsFile.content as List<int>, allowMalformed: true),
    );
    for (final relEl in relsDoc.findAllElements('Relationship')) {
      if (relEl.getAttribute('Id') == rId) {
        final target = relEl.getAttribute('Target');
        if (target == null) {
          return null;
        }
        return target.startsWith('xl/') ? target : 'xl/$target';
      }
    }
    return null;
  }

  static List<List<String>> _parseWorksheet(
    ArchiveFile file,
    List<String> sharedStrings,
  ) {
    final xmlStr = utf8.decode(file.content as List<int>, allowMalformed: true);
    final doc = XmlDocument.parse(xmlStr);
    final rows = <List<String>>[];

    for (final rowEl in doc.findAllElements('row')) {
      final cellMap = <int, String>{};
      var maxCol = -1;
      var fallbackCol = 0;

      for (final cellEl in rowEl.findElements('c')) {
        final ref = cellEl.getAttribute('r');
        final colIndex = ref != null ? _columnIndexFromRef(ref) : fallbackCol;
        fallbackCol = colIndex + 1;
        if (colIndex > maxCol) {
          maxCol = colIndex;
        }

        final type = cellEl.getAttribute('t');
        String value = '';
        if (type == 'inlineStr') {
          value = cellEl
              .findAllElements('t')
              .map((XmlElement t) => t.innerText)
              .join();
        } else if (type == 's') {
          final rawIdx = cellEl.getElement('v')?.innerText ?? '';
          final idx = int.tryParse(rawIdx);
          if (idx != null && idx >= 0 && idx < sharedStrings.length) {
            value = sharedStrings[idx];
          }
        } else {
          value = cellEl.getElement('v')?.innerText ?? '';
        }
        cellMap[colIndex] = value.trim();
      }

      if (maxCol < 0) {
        continue;
      }
      final row = List<String>.generate(
        maxCol + 1,
        (int idx) => cellMap[idx] ?? '',
      );
      if (row.any((String c) => c.isNotEmpty)) {
        rows.add(row);
      }
    }
    return rows;
  }

  static int _columnIndexFromRef(String ref) {
    var result = 0;
    for (var i = 0; i < ref.length; i++) {
      final code = ref.codeUnitAt(i);
      if (code >= 65 && code <= 90) {
        result = result * 26 + (code - 64);
      } else {
        break;
      }
    }
    return result > 0 ? result - 1 : 0;
  }

  static String _columnName(int index) {
    var n = index + 1;
    final chars = <String>[];
    while (n > 0) {
      final rem = (n - 1) % 26;
      chars.add(String.fromCharCode(65 + rem));
      n = (n - 1) ~/ 26;
    }
    return chars.reversed.join();
  }

  static String _buildSheetXml(List<List<String>> rows) {
    final buf = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..writeln(
        '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">',
      )
      ..writeln('<sheetData>');

    for (var r = 0; r < rows.length; r++) {
      final rowNum = r + 1;
      buf.write('<row r="$rowNum">');
      final row = rows[r];
      for (var c = 0; c < row.length; c++) {
        final colRef = '${_columnName(c)}$rowNum';
        final escaped = _escapeXml(row[c]);
        buf.write('<c r="$colRef" t="inlineStr"><is><t>$escaped</t></is></c>');
      }
      buf.writeln('</row>');
    }

    buf
      ..writeln('</sheetData>')
      ..writeln('</worksheet>');
    return buf.toString();
  }

  static void _addUtf8File(Archive archive, String path, String content) {
    final bytes = utf8.encode(content);
    archive.addFile(ArchiveFile(path, bytes.length, bytes));
  }

  static String _escapeXml(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }
}
