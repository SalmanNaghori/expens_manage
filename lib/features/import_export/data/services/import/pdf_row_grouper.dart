/// Positioned character extracted from a text-based PDF page.
class PdfPositionedChar {
  /// Creates a [PdfPositionedChar].
  const PdfPositionedChar({
    required this.char,
    required this.left,
    required this.right,
    required this.bottom,
    required this.top,
  });

  /// Single character string.
  final String char;

  /// Left X coordinate.
  final double left;

  /// Right X coordinate.
  final double right;

  /// Bottom Y coordinate.
  final double bottom;

  /// Top Y coordinate.
  final double top;

  /// Vertical midpoint used for row clustering.
  double get centerY => (bottom + top) / 2.0;
}

/// Groups positioned PDF characters into rows by Y-coordinate and splits
/// columns by X-gaps.
abstract final class PdfRowGrouper {
  /// Groups [chars] into rows by Y-coordinate within [yTolerance] and splits
  /// columns wherever the horizontal gap exceeds [xGapThreshold].
  static List<List<String>> groupCharsIntoRows(
    List<PdfPositionedChar> chars, {
    double yTolerance = 3.0,
    double xGapThreshold = 8.0,
  }) {
    if (chars.isEmpty) {
      return const <List<String>>[];
    }

    // PDF coordinate origin is bottom-left, so higher Y is higher on the page.
    final sortedByY = List<PdfPositionedChar>.from(chars)
      ..sort(
        (PdfPositionedChar a, PdfPositionedChar b) =>
            b.centerY.compareTo(a.centerY),
      );

    final rowBuckets = <List<PdfPositionedChar>>[];
    var currentBucket = <PdfPositionedChar>[sortedByY.first];
    var currentY = sortedByY.first.centerY;

    for (var i = 1; i < sortedByY.length; i++) {
      final item = sortedByY[i];
      if ((item.centerY - currentY).abs() <= yTolerance) {
        currentBucket.add(item);
      } else {
        rowBuckets.add(currentBucket);
        currentBucket = <PdfPositionedChar>[item];
        currentY = item.centerY;
      }
    }
    rowBuckets.add(currentBucket);

    // Sort each row left-to-right and tokenize words (gap >= 1.5).
    final rowTokens = <List<_PdfToken>>[];
    for (final bucket in rowBuckets) {
      bucket.sort(
        (PdfPositionedChar a, PdfPositionedChar b) => a.left.compareTo(b.left),
      );
      rowTokens.add(_tokenizeRow(bucket));
    }

    // Detect recurring left-aligned column boundaries across multi-row tables
    // (handles tight Excel-to-PDF exports where adjacent columns like
    // right-aligned Date + left-aligned Bank have < xGapThreshold gap).
    final recurringColumnXs = _detectRecurringColumnStarts(rowTokens);

    final result = <List<String>>[];
    for (final tokens in rowTokens) {
      final columns = _splitTokenColumns(
        tokens,
        xGapThreshold: xGapThreshold,
        recurringColumnXs: recurringColumnXs,
      );
      if (columns.any((String c) => c.isNotEmpty)) {
        result.add(columns);
      }
    }
    return result;
  }

  static List<_PdfToken> _tokenizeRow(List<PdfPositionedChar> sortedRow) {
    final tokens = <_PdfToken>[];
    final buffer = StringBuffer();
    double? tokenLeft;
    double? prevRight;

    for (final item in sortedRow) {
      if (item.char == '\n' || item.char == '\r') {
        continue;
      }
      if (prevRight != null && (item.left - prevRight) >= 1.5) {
        final text = buffer.toString().trim();
        if (text.isNotEmpty && tokenLeft != null) {
          tokens.add(_PdfToken(text: text, left: tokenLeft, right: prevRight));
        }
        buffer.clear();
        tokenLeft = null;
      }
      tokenLeft ??= item.left;
      buffer.write(item.char);
      prevRight = item.right;
    }

    final trailing = buffer.toString().trim();
    if (trailing.isNotEmpty && tokenLeft != null && prevRight != null) {
      tokens.add(_PdfToken(text: trailing, left: tokenLeft, right: prevRight));
    }
    return tokens;
  }

  static Set<int> _detectRecurringColumnStarts(List<List<_PdfToken>> rows) {
    if (rows.length < 5) {
      return const <int>{};
    }
    final counts = <int, int>{};
    for (final row in rows) {
      final seenInRow = <int>{};
      for (final token in row) {
        // Bucket X coordinates to 2pt grid to absorb minor font kerning jitter.
        final bucket = (token.left / 2.0).round() * 2;
        if (seenInRow.add(bucket)) {
          counts[bucket] = (counts[bucket] ?? 0) + 1;
        }
      }
    }
    final minRows = (rows.length * 0.35).ceil();
    final anchors = <int>{};
    for (final entry in counts.entries) {
      if (entry.value >= minRows) {
        anchors.add(entry.key);
      }
    }
    return anchors;
  }

  static List<String> _splitTokenColumns(
    List<_PdfToken> tokens, {
    required double xGapThreshold,
    required Set<int> recurringColumnXs,
  }) {
    if (tokens.isEmpty) {
      return const <String>[];
    }
    final columns = <String>[];
    final buffer = StringBuffer(tokens.first.text);
    var prevRight = tokens.first.right;

    for (var i = 1; i < tokens.length; i++) {
      final token = tokens[i];
      final gap = token.left - prevRight;
      final bucket = (token.left / 2.0).round() * 2;
      final isColumnAnchor =
          recurringColumnXs.contains(bucket) ||
          recurringColumnXs.contains(bucket - 2) ||
          recurringColumnXs.contains(bucket + 2);

      if (gap >= xGapThreshold || (gap >= 1.5 && isColumnAnchor)) {
        columns.add(buffer.toString().trim());
        buffer
          ..clear()
          ..write(token.text);
      } else {
        buffer.write(' ${token.text}');
      }
      prevRight = token.right;
    }

    final trailing = buffer.toString().trim();
    if (trailing.isNotEmpty) {
      columns.add(trailing);
    }
    return columns;
  }
}

class _PdfToken {
  const _PdfToken({
    required this.text,
    required this.left,
    required this.right,
  });

  final String text;
  final double left;
  final double right;
}
