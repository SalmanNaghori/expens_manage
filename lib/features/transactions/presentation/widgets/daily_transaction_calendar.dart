import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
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
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final monthTitle = DateFormat.yMMMM().format(_focusedMonth);
    final daysInMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + 1,
      0,
    ).day;
    final firstWeekday = DateTime(
      _focusedMonth.year,
      _focusedMonth.month,
      1,
    ).weekday; // 1 = Mon ... 7 = Sun

    final leadingEmptyCells = firstWeekday - 1;
    final totalCells = leadingEmptyCells + daysInMonth;
    final totalRows = (totalCells / 7).ceil();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Calculate month totals (Income, Expense, Net)
    var periodIncome = 0;
    var periodExpense = 0;
    for (final tx in widget.transactions) {
      if (tx.isDeleted || tx.deletedAt != null) {
        continue;
      }
      if (tx.type == TransactionType.transfer) {
        continue;
      }
      final localDate = tx.dateUtc.toLocal();
      final isSameMonth =
          localDate.year == _focusedMonth.year &&
          localDate.month == _focusedMonth.month;
      if (isSameMonth) {
        if (tx.type == TransactionType.income) {
          periodIncome += tx.amountMinor;
        } else if (tx.type == TransactionType.expense) {
          periodExpense += tx.amountMinor.abs();
        }
      }
    }
    final periodNet = periodIncome - periodExpense;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimens.categoryTileRadius),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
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
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const Spacer(),
              Container(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_left_rounded, size: 20),
                  tooltip: 'Previous month',
                  onPressed: _previousMonth,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_right_rounded, size: 20),
                  tooltip: 'Next month',
                  onPressed: _nextMonth,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Weekday header row (Mon Tue Wed Thu Fri Sat Sun)
          Row(
            children:
                const <String>[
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
                    final isSelected =
                        widget.selectedDate != null &&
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
                          margin: const EdgeInsets.all(1.5),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (scheme.brightness == Brightness.dark
                                      ? scheme.primary
                                      : AppColors.seed)
                                : (activityMinor > 0
                                      ? (scheme.brightness == Brightness.dark
                                            ? scheme.surfaceContainerHigh
                                            : AppColors.warmBgLight)
                                      : (isToday
                                            ? scheme.surfaceContainerHigh
                                            : null)),
                            borderRadius: BorderRadius.circular(
                              AppDimens.categoryTileRadius,
                            ),
                            border: isToday && !isSelected
                                ? Border.all(color: scheme.outline, width: 1)
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              // Date number
                              Text(
                                '$dayNumber',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: isSelected || isToday
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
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
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? Colors.white.withValues(
                                                alpha: 0.9,
                                              )
                                            : appColors.expense,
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
          const SizedBox(height: AppSpacing.md),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.35),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Summary Row (Income, Expense, Net)
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  children: <Widget>[
                    Text(
                      'Income',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(
                        periodIncome,
                        currencyCode: widget.currencyCode,
                      ),
                      style: textTheme.labelLarge?.copyWith(
                        color: appColors.income,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Text(
                      'Expense',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(
                        periodExpense,
                        currencyCode: widget.currencyCode,
                      ),
                      style: textTheme.labelLarge?.copyWith(
                        color: appColors.expense,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Text(
                      'Net',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(
                        periodNet,
                        currencyCode: widget.currencyCode,
                      ),
                      style: textTheme.labelLarge?.copyWith(
                        color: periodNet >= 0
                            ? appColors.income
                            : appColors.expense,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
