import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Selection mode for [AppDatePickerSheet].
enum DatePickerMode {
  /// Single calendar date selection.
  single,

  /// Start and end date range selection.
  range,
}

/// Custom, theme-aware 7-column calendar modal bottom sheet for single date and date-range selection.
class AppDatePickerSheet extends StatefulWidget {
  /// Creates an [AppDatePickerSheet].
  const AppDatePickerSheet({
    super.key,
    required this.mode,
    this.initialDate,
    this.initialRange,
    this.firstDate,
    this.lastDate,
    required this.title,
  });

  final DatePickerMode mode;
  final DateTime? initialDate;
  final DateTimeRange? initialRange;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String title;

  /// Shows an [AppDatePickerSheet] in single-date selection mode.
  static Future<DateTime?> showSingle(
    BuildContext context, {
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    String title = 'Select Date',
  }) {
    return showModalBottomSheet<DateTime?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return AppDatePickerSheet(
          mode: DatePickerMode.single,
          initialDate: initialDate,
          firstDate: firstDate,
          lastDate: lastDate,
          title: title,
        );
      },
    );
  }

  /// Shows an [AppDatePickerSheet] in date-range selection mode.
  static Future<DateTimeRange?> showRange(
    BuildContext context, {
    DateTimeRange? initialRange,
    DateTime? firstDate,
    DateTime? lastDate,
    String title = 'Select Date Range',
  }) {
    return showModalBottomSheet<DateTimeRange?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return AppDatePickerSheet(
          mode: DatePickerMode.range,
          initialRange: initialRange,
          firstDate: firstDate,
          lastDate: lastDate,
          title: title,
        );
      },
    );
  }

  @override
  State<AppDatePickerSheet> createState() => _AppDatePickerSheetState();
}

class _AppDatePickerSheetState extends State<AppDatePickerSheet> {
  late DateTime _focusedMonth;
  late DateTime? _selectedSingleDate;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    if (widget.mode == DatePickerMode.single) {
      final initial = widget.initialDate ?? now;
      _selectedSingleDate = DateTime(initial.year, initial.month, initial.day);
      _focusedMonth = DateTime(initial.year, initial.month);
    } else {
      final initialRange = widget.initialRange;
      if (initialRange != null) {
        _rangeStart = DateTime(
          initialRange.start.year,
          initialRange.start.month,
          initialRange.start.day,
        );
        _rangeEnd = DateTime(
          initialRange.end.year,
          initialRange.end.month,
          initialRange.end.day,
        );
        _focusedMonth = DateTime(_rangeStart!.year, _rangeStart!.month);
      } else {
        _focusedMonth = DateTime(now.year, now.month);
      }
    }
  }

  void _onPrevMonth() {
    HapticFeedback.selectionClick();
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
    });
  }

  void _onNextMonth() {
    HapticFeedback.selectionClick();
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
    });
  }

  void _onDayTapped(DateTime day) {
    HapticFeedback.selectionClick();
    if (widget.mode == DatePickerMode.single) {
      setState(() {
        _selectedSingleDate = day;
      });
    } else {
      setState(() {
        if (_rangeStart == null || (_rangeStart != null && _rangeEnd != null)) {
          _rangeStart = day;
          _rangeEnd = null;
        } else if (_rangeStart != null && _rangeEnd == null) {
          if (day.isBefore(_rangeStart!)) {
            _rangeStart = day;
            _rangeEnd = null;
          } else {
            _rangeEnd = day;
          }
        }
      });
    }
  }

  void _onApply() {
    if (widget.mode == DatePickerMode.single) {
      Navigator.of(context).pop(_selectedSingleDate);
    } else {
      if (_rangeStart != null && _rangeEnd != null) {
        Navigator.of(
          context,
        ).pop(DateTimeRange(start: _rangeStart!, end: _rangeEnd!));
      } else if (_rangeStart != null) {
        Navigator.of(
          context,
        ).pop(DateTimeRange(start: _rangeStart!, end: _rangeStart!));
      }
    }
  }

  void _onClear() {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedSingleDate = null;
      _rangeStart = null;
      _rangeEnd = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysInMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + 1,
      0,
    ).day;
    final firstWeekday = DateTime(
      _focusedMonth.year,
      _focusedMonth.month,
      1,
    ).weekday;
    final leadingEmptyCells = firstWeekday - 1;
    final totalCells = leadingEmptyCells + daysInMonth;
    final totalRows = (totalCells / 7).ceil();

    final monthTitle = DateFormat('MMMM yyyy').format(_focusedMonth);

    String? rangeSummaryText;
    if (widget.mode == DatePickerMode.range) {
      if (_rangeStart != null && _rangeEnd != null) {
        rangeSummaryText =
            '${AppDateUtils.formatShortDate(_rangeStart!)} - ${AppDateUtils.formatShortDate(_rangeEnd!)}';
      } else if (_rangeStart != null) {
        rangeSummaryText =
            'Start: ${AppDateUtils.formatShortDate(_rangeStart!)}';
      }
    }

    return AppBottomSheet(
      title: widget.title,
      subtitle: rangeSummaryText,
      bottomActions: Row(
        children: <Widget>[
          if (widget.mode == DatePickerMode.range)
            Expanded(
              child: OutlinedButton(
                onPressed: _onClear,
                child: const Text('Clear'),
              ),
            ),
          if (widget.mode == DatePickerMode.range)
            const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed:
                  (widget.mode == DatePickerMode.single &&
                          _selectedSingleDate != null) ||
                      (widget.mode == DatePickerMode.range &&
                          _rangeStart != null)
                  ? _onApply
                  : null,
              child: const Text('Apply'),
            ),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Month navigation header
          Row(
            children: <Widget>[
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: _onPrevMonth,
              ),
              Expanded(
                child: Center(
                  child: Text(
                    monthTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: _onNextMonth,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),

          // Weekday column headers
          Row(
            children: <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((
              String dayName,
            ) {
              return Expanded(
                child: Center(
                  child: Text(
                    dayName,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xs),

          // Grid of day cells
          Column(
            children: List<Widget>.generate(totalRows, (int rowIndex) {
              return Row(
                children: List<Widget>.generate(7, (int colIndex) {
                  final cellIndex = rowIndex * 7 + colIndex;
                  final dayNumber = cellIndex - leadingEmptyCells + 1;

                  if (cellIndex < leadingEmptyCells ||
                      dayNumber > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 40));
                  }

                  final cellDate = DateTime(
                    _focusedMonth.year,
                    _focusedMonth.month,
                    dayNumber,
                  );
                  final isToday = cellDate == today;

                  bool isSelected = false;
                  bool inRange = false;

                  if (widget.mode == DatePickerMode.single) {
                    isSelected =
                        _selectedSingleDate != null &&
                        _selectedSingleDate!.year == cellDate.year &&
                        _selectedSingleDate!.month == cellDate.month &&
                        _selectedSingleDate!.day == cellDate.day;
                  } else {
                    final startMatch =
                        _rangeStart != null &&
                        _rangeStart!.year == cellDate.year &&
                        _rangeStart!.month == cellDate.month &&
                        _rangeStart!.day == cellDate.day;
                    final endMatch =
                        _rangeEnd != null &&
                        _rangeEnd!.year == cellDate.year &&
                        _rangeEnd!.month == cellDate.month &&
                        _rangeEnd!.day == cellDate.day;
                    isSelected = startMatch || endMatch;

                    if (_rangeStart != null && _rangeEnd != null) {
                      inRange =
                          cellDate.isAfter(_rangeStart!) &&
                          cellDate.isBefore(_rangeEnd!);
                    }
                  }

                  final isBeforeFirst =
                      widget.firstDate != null &&
                      cellDate.isBefore(widget.firstDate!);
                  final isAfterLast =
                      widget.lastDate != null &&
                      cellDate.isAfter(widget.lastDate!);
                  final isDisabled = isBeforeFirst || isAfterLast;

                  return Expanded(
                    child: GestureDetector(
                      onTap: isDisabled ? null : () => _onDayTapped(cellDate),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 40,
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? scheme.primary
                              : (inRange
                                    ? scheme.primaryContainer
                                    : (isToday
                                          ? scheme.surfaceContainerHigh
                                          : null)),
                          borderRadius: BorderRadius.circular(
                            AppDimens.categoryTileRadius,
                          ),
                          border: isToday && !isSelected
                              ? Border.all(color: scheme.primary, width: 1.5)
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$dayNumber',
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: isSelected || isToday
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isDisabled
                                ? scheme.onSurface.withValues(alpha: 0.38)
                                : (isSelected
                                      ? scheme.onPrimary
                                      : (inRange
                                            ? scheme.onPrimaryContainer
                                            : scheme.onSurface)),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
          ),
        ],
      ),
    );
  }
}
