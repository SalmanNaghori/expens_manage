import 'package:expens_manage/core/basic_import.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide DatePickerMode;

/// 7-column localized month day grid used inside [AppDatePickerSheet].
class CalendarDaysGrid extends StatelessWidget {
  /// Creates a [CalendarDaysGrid].
  const CalendarDaysGrid({
    super.key,
    required this.focusedMonth,
    required this.mode,
    required this.selectedSingleDate,
    required this.rangeStart,
    required this.rangeEnd,
    required this.firstDate,
    required this.lastDate,
    required this.onDayTapped,
  });

  final DateTime focusedMonth;
  final DatePickerMode mode;
  final DateTime? selectedSingleDate;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime> onDayTapped;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final daysInMonth = DateTime(
      focusedMonth.year,
      focusedMonth.month + 1,
      0,
    ).day;
    final firstWeekday = DateTime(
      focusedMonth.year,
      focusedMonth.month,
      1,
    ).weekday;
    final leadingEmptyCells = firstWeekday - 1;
    final totalCells = leadingEmptyCells + daysInMonth;
    final totalRows = (totalCells / 7).ceil();

    final locale = Localizations.localeOf(context).languageCode;
    final weekdayFmt = DateFormat.E(locale);
    final weekdayLabels = List<String>.generate(7, (int idx) {
      final mondayBased = DateTime(2024, 1, 1 + idx);
      final label = weekdayFmt.format(mondayBased);
      return label.isNotEmpty ? label[0].toUpperCase() : '';
    });

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: weekdayLabels.map((String dayName) {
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
        Column(
          children: List<Widget>.generate(totalRows, (int rowIndex) {
            return Row(
              children: List<Widget>.generate(7, (int colIndex) {
                final cellIndex = rowIndex * 7 + colIndex;
                final dayNumber = cellIndex - leadingEmptyCells + 1;

                if (cellIndex < leadingEmptyCells || dayNumber > daysInMonth) {
                  return const Expanded(child: SizedBox(height: 40));
                }

                final cellDate = DateTime(
                  focusedMonth.year,
                  focusedMonth.month,
                  dayNumber,
                );
                final isToday = cellDate == today;
                final isSelected = _isCellSelected(cellDate);
                final inRange = _isCellInRange(cellDate);
                final isDisabled = _isCellDisabled(cellDate);

                return Expanded(
                  child: _CalendarDayCell(
                    dayNumber: dayNumber,
                    isToday: isToday,
                    isSelected: isSelected,
                    inRange: inRange,
                    isDisabled: isDisabled,
                    onTap: isDisabled ? null : () => onDayTapped(cellDate),
                  ),
                );
              }),
            );
          }),
        ),
      ],
    );
  }

  bool _isCellSelected(DateTime cellDate) {
    if (mode == DatePickerMode.single) {
      return selectedSingleDate != null &&
          selectedSingleDate!.year == cellDate.year &&
          selectedSingleDate!.month == cellDate.month &&
          selectedSingleDate!.day == cellDate.day;
    }
    final startMatch =
        rangeStart != null &&
        rangeStart!.year == cellDate.year &&
        rangeStart!.month == cellDate.month &&
        rangeStart!.day == cellDate.day;
    final endMatch =
        rangeEnd != null &&
        rangeEnd!.year == cellDate.year &&
        rangeEnd!.month == cellDate.month &&
        rangeEnd!.day == cellDate.day;
    return startMatch || endMatch;
  }

  bool _isCellInRange(DateTime cellDate) {
    if (mode != DatePickerMode.range ||
        rangeStart == null ||
        rangeEnd == null) {
      return false;
    }
    return cellDate.isAfter(rangeStart!) && cellDate.isBefore(rangeEnd!);
  }

  bool _isCellDisabled(DateTime cellDate) {
    final isBeforeFirst = firstDate != null && cellDate.isBefore(firstDate!);
    final isAfterLast = lastDate != null && cellDate.isAfter(lastDate!);
    return isBeforeFirst || isAfterLast;
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.dayNumber,
    required this.isToday,
    required this.isSelected,
    required this.inRange,
    required this.isDisabled,
    required this.onTap,
  });

  final int dayNumber;
  final bool isToday;
  final bool isSelected;
  final bool inRange;
  final bool isDisabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 40,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isSelected
              ? scheme.primary
              : (inRange
                    ? scheme.primaryContainer
                    : (isToday ? scheme.surfaceContainerHigh : null)),
          borderRadius: BorderRadius.circular(AppDimens.categoryTileRadius),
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
    );
  }
}
