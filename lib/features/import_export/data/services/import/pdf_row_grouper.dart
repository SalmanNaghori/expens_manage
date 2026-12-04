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

    final result = <List<String>>[];
    for (final bucket in rowBuckets) {
      bucket.sort(
        (PdfPositionedChar a, PdfPositionedChar b) => a.left.compareTo(b.left),
      );
      final columns = _splitColumns(bucket, xGapThreshold: xGapThreshold);
      if (columns.any((String c) => c.isNotEmpty)) {
        result.add(columns);
      }
    }
    return result;
  }

  static List<String> _splitColumns(
    List<PdfPositionedChar> sortedRow, {
    required double xGapThreshold,
  }) {
    final columns = <String>[];
    final buffer = StringBuffer();
    double? prevRight;

    for (final item in sortedRow) {
      if (item.char == '\n' || item.char == '\r') {
        continue;
      }
      if (prevRight != null) {
        final gap = item.left - prevRight;
        if (gap >= xGapThreshold) {
          columns.add(buffer.toString().trim());
          buffer.clear();
        } else if (gap >= 1.5 && !buffer.toString().endsWith(' ')) {
          buffer.write(' ');
        }
      }
      buffer.write(item.char);
      prevRight = item.right;
    }

    final trailing = buffer.toString().trim();
    if (trailing.isNotEmpty) {
      columns.add(trailing);
    }
    return columns;
  }
}
