/// Centralized date and time format pattern constants for UI display,
/// exports, and generated filenames.
abstract final class DateFormatConstants {
  /// Standard transaction & loan card date (e.g. `08 Dec 2026`).
  static const String transactionDate = 'dd MMM yyyy';

  /// Compact numeric short date (e.g. `08/12/26`).
  static const String shortDate = 'dd/MM/yy';

  /// Long date without weekday (e.g. `08 December 2026`).
  static const String longDate = 'dd MMMM yyyy';

  /// Full date with weekday for detail headers (e.g. `Tuesday, 08 December 2026`).
  static const String fullDate = 'EEEE, dd MMMM yyyy';

  /// Date and time for payment & audit timestamps (e.g. `08 Dec 2026, 02:30 PM`).
  static const String dateWithTime = 'dd MMM yyyy, hh:mm a';

  /// Time-only display (e.g. `02:30 PM`).
  static const String timeOnly = 'hh:mm a';

  /// Full month and year heading (e.g. `December 2026`).
  static const String monthYear = 'MMMM yyyy';

  /// Compact month and year switcher label (e.g. `Dec 2026`).
  static const String shortMonthYear = 'MMM yyyy';

  /// Day and short month for compact timeline labels (e.g. `08 Dec`).
  static const String dayMonth = 'dd MMM';

  /// Two-digit day only (`08`).
  static const String dayOnly = 'dd';

  /// Full month name only (`December`).
  static const String monthOnly = 'MMMM';

  /// Four-digit year only (`2026`).
  static const String yearOnly = 'yyyy';

  /// Machine-readable ISO calendar date (`2026-12-08`) for CSV/XLSX exports.
  static const String isoDate = 'yyyy-MM-dd';

  /// Compact filename-safe date (`20261208`) for PDF & backup filenames.
  static const String compactFileDate = 'yyyyMMdd';
}
