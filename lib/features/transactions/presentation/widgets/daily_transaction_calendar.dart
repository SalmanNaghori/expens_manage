import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Calculates the simple daily activity total (sum of absolute amounts of
/// non-transfer, non-deleted income and expense transactions) for a given [localDay].
int calculateDailyActivityMinor(
  List<TransactionEntry> transactions,
  DateTime localDay,
) {
  int total = 0;
  for (final tx in transactions) {
    if (tx.isDeleted || tx.deletedAt != null) {
      continue;
    }
    if (tx.type == TransactionType.transfer) {
      continue;
    }

    final localTxDate = tx.dateUtc.toLocal();
    if (localTxDate.year == localDay.year &&
        localTxDate.month == localDay.month &&
        localTxDate.day == localDay.day) {
      total += tx.amountMinor.abs();
    }
  }
  return total;
}

/// Production-ready monthly calendar widget that renders daily transaction activity
/// totals under each date number in strict accordance with Section 4 specs.
class DailyTransactionCalendar extends StatefulWidget {
  /// Creates a [DailyTransactionCalendar].
  const DailyTransactionCalendar({
    super.key,
    required this.transactions,
    required this.currencyCode,
    this.selectedDate,
    this.onDateSelected,
    this.initialFocusedMonth,
  });

  /// Flat list of transactions to aggregate.
  final List<TransactionEntry> transactions;

  /// Currency code (e.g. `'INR'`, `'USD'`).
  final String currencyCode;

  /// Currently selected calendar date.
  final DateTime? selectedDate;

  /// Callback when a date cell is tapped.
  final ValueChanged<DateTime>? onDateSelected;

  /// Initial month displayed in the calendar header.
  final DateTime? initialFocusedMonth;

  @override
  State<DailyTransactionCalendar> createState() =>
      _DailyTransactionCalendarState();
}

class _DailyTransactionCalendarState extends State<DailyTransactionCalendar> {
  late DateTime _focusedMonth;

  @override
  void initState() {
    super.initState();
    final init =
        widget.selectedDate ?? widget.initialFocusedMonth ?? DateTime.now();
    _focusedMonth = DateTime(init.year, init.month);
  }

  @override
  void didUpdateWidget(DailyTransactionCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDate != null) {
      final sel = widget.selectedDate!;
      if (sel.year != _focusedMonth.year || sel.month != _focusedMonth.month) {
        _focusedMonth = DateTime(sel.year, sel.month);
      }
    }
  }

  void _previousMonth() {
    HapticFeedback.selectionClick();
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
    });
  }

  void _nextMonth() {
    HapticFeedback.selectionClick();
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final monthTitle = DateFormat.yMMMM().format(_focusedMonth);
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final firstWeekday =
        DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday; // 1 = Mon ... 7 = Sun

    final leadingEmptyCells = firstWeekday - 1;
    final totalCells = leadingEmptyCells + daysInMonth;
    final totalRows = (totalCells / 7).ceil();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Month navigation header
          Row(
            children: <Widget>[
              Text(
                monthTitle,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: 'Previous month',
                onPressed: _previousMonth,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: 'Next month',
                onPressed: _nextMonth,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Weekday header row (Mon Tue Wed Thu Fri Sat Sun)
          Row(
            children: const <String>[
              'Mon',
              'Tue',
              'Wed',
              'Thu',
              'Fri',
              'Sat',
              'Sun',
            ].map((String dayName) {
              return Expanded(
                child: Center(
                  child: Text(
                    dayName,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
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
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: List<Widget>.generate(7, (int colIndex) {
                    final cellIndex = rowIndex * 7 + colIndex;
                    final dayNumber = cellIndex - leadingEmptyCells + 1;

                    if (cellIndex < leadingEmptyCells ||
                        dayNumber > daysInMonth) {
                      return const Expanded(child: SizedBox(height: 52));
                    }

                    final cellDate = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month,
                      dayNumber,
                    );
                    final isToday = cellDate == today;
                    final isSelected = widget.selectedDate != null &&
                        widget.selectedDate!.year == cellDate.year &&
                        widget.selectedDate!.month == cellDate.month &&
                        widget.selectedDate!.day == cellDate.day;

                    final activityMinor = calculateDailyActivityMinor(
                      widget.transactions,
                      cellDate,
                    );

                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          widget.onDateSelected?.call(cellDate);
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          height: 52,
                          margin: const EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? scheme.primaryContainer
                                : (isToday
                                      ? scheme.surfaceContainerHigh
                                      : null),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusSm,
                            ),
                            border: Border.all(
                              color: isSelected
                                  ? scheme.primary
                                  : (isToday
                                        ? scheme.outline
                                        : Colors.transparent),
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              // Date number
                              Text(
                                '$dayNumber',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: isSelected || isToday
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? scheme.onPrimaryContainer
                                      : scheme.onSurface,
                                ),
                              ),
                              // Summarized monetary total immediately below date number (if activity > 0)
                              if (activityMinor > 0) ...<Widget>[
                                const SizedBox(height: 1),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    child: Text(
                                      CurrencyFormatter.formatCompact(
                                        activityMinor,
                                        currencyCode: widget.currencyCode,
                                      ),
                                      maxLines: 1,
                                      textAlign: TextAlign.center,
                                      style: textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? scheme.onPrimaryContainer
                                            : scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
