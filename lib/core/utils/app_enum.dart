// Centralized common enums shared across presentation screens and widgets.

/// Filter options for the Loans tab.
enum LoanDirectionFilter { all, borrowed, lent }

/// Selection mode for [AppDatePickerSheet].
enum DatePickerMode {
  /// Single calendar date selection.
  single,

  /// Start and end date range selection.
  range,
}

/// Date range presets available in the Reports filter sheet.
enum ReportDateRangePreset {
  thisMonth,
  lastMonth,
  last3Months,
  last6Months,
  thisYear,
  lastYear,
  allTime,
  custom,
}

/// Supported period presets on the Reports screen.
enum ReportPeriodPreset {
  m1('1M'),
  m3('3M'),
  m6('6M'),
  y1('1Y'),
  custom('Custom');

  const ReportPeriodPreset(this.label);

  /// Short chip label.
  final String label;
}

/// Secondary save action returned by [TxSaveOptionsSheet].
enum TxSaveOptionAction { saveAndAddAnother, saveAsTemplate }
