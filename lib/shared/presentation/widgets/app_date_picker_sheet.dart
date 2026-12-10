import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/shared/presentation/widgets/date_picker/calendar_days_grid.dart';
import 'package:expens_manage/shared/presentation/widgets/date_picker/calendar_months_grid.dart';
import 'package:expens_manage/shared/presentation/widgets/date_picker/calendar_years_grid.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide DatePickerMode;

enum _CalendarViewMode { days, months, years }

/// Custom, theme-aware 7-column calendar modal bottom sheet for single date and
/// date-range selection, with quick Month and Year pickers.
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
    String? title,
  }) {
    final resolvedTitle = title ?? context.l10n.selectDateLabel;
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
          title: resolvedTitle,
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
    String? title,
  }) {
    final resolvedTitle = title ?? context.l10n.selectDateLabel;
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
          title: resolvedTitle,
        );
      },
    );
  }

  @override
  State<AppDatePickerSheet> createState() => _AppDatePickerSheetState();
}

class _AppDatePickerSheetState extends State<AppDatePickerSheet> {
  late final ValueNotifier<_DatePickerViewState> _stateNotifier;

  int get _minYear => widget.firstDate?.year ?? 1970;
  int get _maxYear => widget.lastDate?.year ?? 2100;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    if (widget.mode == DatePickerMode.single) {
      final initial = widget.initialDate ?? now;
      _stateNotifier = ValueNotifier<_DatePickerViewState>(
        _DatePickerViewState(
          focusedMonth: DateTime(initial.year, initial.month),
          selectedSingleDate: DateTime(
            initial.year,
            initial.month,
            initial.day,
          ),
        ),
      );
    } else {
      final initialRange = widget.initialRange;
      if (initialRange != null) {
        final start = DateTime(
          initialRange.start.year,
          initialRange.start.month,
          initialRange.start.day,
        );
        final end = DateTime(
          initialRange.end.year,
          initialRange.end.month,
          initialRange.end.day,
        );
        _stateNotifier = ValueNotifier<_DatePickerViewState>(
          _DatePickerViewState(
            focusedMonth: DateTime(start.year, start.month),
            rangeStart: start,
            rangeEnd: end,
          ),
        );
      } else {
        _stateNotifier = ValueNotifier<_DatePickerViewState>(
          _DatePickerViewState(focusedMonth: DateTime(now.year, now.month)),
        );
      }
    }
  }

  @override
  void dispose() {
    _stateNotifier.dispose();
    super.dispose();
  }

  bool _canGoPrev(_DatePickerViewState state) {
    if (state.viewMode == _CalendarViewMode.years) {
      return false;
    }
    if (state.viewMode == _CalendarViewMode.months) {
      return state.focusedMonth.year > _minYear;
    }
    final prev = DateTime(
      state.focusedMonth.year,
      state.focusedMonth.month - 1,
    );
    if (widget.firstDate == null) {
      return true;
    }
    return !prev.isBefore(
      DateTime(widget.firstDate!.year, widget.firstDate!.month),
    );
  }

  bool _canGoNext(_DatePickerViewState state) {
    if (state.viewMode == _CalendarViewMode.years) {
      return false;
    }
    if (state.viewMode == _CalendarViewMode.months) {
      return state.focusedMonth.year < _maxYear;
    }
    final next = DateTime(
      state.focusedMonth.year,
      state.focusedMonth.month + 1,
    );
    if (widget.lastDate == null) {
      return true;
    }
    return !next.isAfter(
      DateTime(widget.lastDate!.year, widget.lastDate!.month),
    );
  }

  void _onPrevPressed() {
    final state = _stateNotifier.value;
    if (!_canGoPrev(state)) {
      return;
    }
    HapticFeedback.selectionClick();
    final nextMonth = state.viewMode == _CalendarViewMode.months
        ? DateTime(state.focusedMonth.year - 1, state.focusedMonth.month)
        : DateTime(state.focusedMonth.year, state.focusedMonth.month - 1);
    _stateNotifier.value = state.copyWith(focusedMonth: nextMonth);
  }

  void _onNextPressed() {
    final state = _stateNotifier.value;
    if (!_canGoNext(state)) {
      return;
    }
    HapticFeedback.selectionClick();
    final nextMonth = state.viewMode == _CalendarViewMode.months
        ? DateTime(state.focusedMonth.year + 1, state.focusedMonth.month)
        : DateTime(state.focusedMonth.year, state.focusedMonth.month + 1);
    _stateNotifier.value = state.copyWith(focusedMonth: nextMonth);
  }

  void _onHeaderTapped() {
    HapticFeedback.selectionClick();
    final state = _stateNotifier.value;
    final nextMode = switch (state.viewMode) {
      _CalendarViewMode.days => _CalendarViewMode.months,
      _CalendarViewMode.months => _CalendarViewMode.years,
      _CalendarViewMode.years => _CalendarViewMode.days,
    };
    _stateNotifier.value = state.copyWith(viewMode: nextMode);
  }

  void _onMonthSelected(int month) {
    HapticFeedback.selectionClick();
    final state = _stateNotifier.value;
    _stateNotifier.value = state.copyWith(
      focusedMonth: DateTime(state.focusedMonth.year, month),
      viewMode: _CalendarViewMode.days,
    );
  }

  void _onYearSelected(int year) {
    HapticFeedback.selectionClick();
    final state = _stateNotifier.value;
    var month = state.focusedMonth.month;
    if (widget.firstDate != null &&
        year == widget.firstDate!.year &&
        month < widget.firstDate!.month) {
      month = widget.firstDate!.month;
    }
    if (widget.lastDate != null &&
        year == widget.lastDate!.year &&
        month > widget.lastDate!.month) {
      month = widget.lastDate!.month;
    }
    _stateNotifier.value = state.copyWith(
      focusedMonth: DateTime(year, month),
      viewMode: _CalendarViewMode.months,
    );
  }

  void _onDayTapped(DateTime day) {
    HapticFeedback.selectionClick();
    final state = _stateNotifier.value;
    if (widget.mode == DatePickerMode.single) {
      _stateNotifier.value = state.copyWith(selectedSingleDate: day);
      return;
    }
    if (state.rangeStart == null ||
        (state.rangeStart != null && state.rangeEnd != null)) {
      _stateNotifier.value = state.copyWith(
        rangeStart: day,
        clearRangeEnd: true,
      );
    } else if (day.isBefore(state.rangeStart!)) {
      _stateNotifier.value = state.copyWith(
        rangeStart: day,
        clearRangeEnd: true,
      );
    } else {
      _stateNotifier.value = state.copyWith(rangeEnd: day);
    }
  }

  void _onApply() {
    final state = _stateNotifier.value;
    if (widget.mode == DatePickerMode.single) {
      Navigator.of(context).pop(state.selectedSingleDate);
    } else if (state.rangeStart != null && state.rangeEnd != null) {
      Navigator.of(
        context,
      ).pop(DateTimeRange(start: state.rangeStart!, end: state.rangeEnd!));
    } else if (state.rangeStart != null) {
      Navigator.of(
        context,
      ).pop(DateTimeRange(start: state.rangeStart!, end: state.rangeStart!));
    }
  }

  void _onClear() {
    HapticFeedback.selectionClick();
    _stateNotifier.value = _stateNotifier.value.copyWith(
      clearSelectedSingleDate: true,
      clearRangeStart: true,
      clearRangeEnd: true,
    );
  }

  String? _buildRangeSummary(_DatePickerViewState state, String locale) {
    if (widget.mode != DatePickerMode.range) {
      return null;
    }
    if (state.rangeStart != null && state.rangeEnd != null) {
      return '${AppDateUtils.formatShortDate(state.rangeStart!, locale: locale)} - '
          '${AppDateUtils.formatShortDate(state.rangeEnd!, locale: locale)}';
    }
    if (state.rangeStart != null) {
      return AppDateUtils.formatShortDate(state.rangeStart!, locale: locale);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;

    return ValueListenableBuilder<_DatePickerViewState>(
      valueListenable: _stateNotifier,
      builder: (BuildContext context, _DatePickerViewState state, _) {
        final headerTitle = switch (state.viewMode) {
          _CalendarViewMode.days => AppDateUtils.formatMonthYear(
            state.focusedMonth,
            locale: locale,
          ),
          _CalendarViewMode.months => '${state.focusedMonth.year}',
          _CalendarViewMode.years => '$_minYear – $_maxYear',
        };
        final canApply =
            (widget.mode == DatePickerMode.single &&
                state.selectedSingleDate != null) ||
            (widget.mode == DatePickerMode.range && state.rangeStart != null);

        return AppBottomSheet(
          title: widget.title,
          subtitle: _buildRangeSummary(state, locale),
          bottomActions: Row(
            children: <Widget>[
              if (widget.mode == DatePickerMode.range)
                Expanded(
                  child: OutlinedButton(
                    onPressed: _onClear,
                    child: Text(l10n.clearLabel),
                  ),
                ),
              if (widget.mode == DatePickerMode.range)
                const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: canApply ? _onApply : null,
                  child: Text(l10n.applyLabel),
                ),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: _canGoPrev(state) ? _onPrevPressed : null,
                  ),
                  Expanded(
                    child: Center(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                          AppDimens.categoryTileRadius,
                        ),
                        onTap: _onHeaderTapped,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                headerTitle,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                state.viewMode == _CalendarViewMode.years
                                    ? Icons.arrow_drop_up_rounded
                                    : Icons.arrow_drop_down_rounded,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: _canGoNext(state) ? _onNextPressed : null,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              switch (state.viewMode) {
                _CalendarViewMode.days => CalendarDaysGrid(
                  focusedMonth: state.focusedMonth,
                  mode: widget.mode,
                  selectedSingleDate: state.selectedSingleDate,
                  rangeStart: state.rangeStart,
                  rangeEnd: state.rangeEnd,
                  firstDate: widget.firstDate,
                  lastDate: widget.lastDate,
                  onDayTapped: _onDayTapped,
                ),
                _CalendarViewMode.months => CalendarMonthsGrid(
                  focusedYear: state.focusedMonth.year,
                  selectedMonth: state.focusedMonth.month,
                  firstDate: widget.firstDate,
                  lastDate: widget.lastDate,
                  locale: locale,
                  onMonthSelected: _onMonthSelected,
                ),
                _CalendarViewMode.years => CalendarYearsGrid(
                  minYear: _minYear,
                  maxYear: _maxYear,
                  selectedYear: state.focusedMonth.year,
                  onYearSelected: _onYearSelected,
                ),
              },
            ],
          ),
        );
      },
    );
  }
}

class _DatePickerViewState {
  const _DatePickerViewState({
    required this.focusedMonth,
    this.selectedSingleDate,
    this.rangeStart,
    this.rangeEnd,
    this.viewMode = _CalendarViewMode.days,
  });

  final DateTime focusedMonth;
  final DateTime? selectedSingleDate;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final _CalendarViewMode viewMode;

  _DatePickerViewState copyWith({
    DateTime? focusedMonth,
    DateTime? selectedSingleDate,
    bool clearSelectedSingleDate = false,
    DateTime? rangeStart,
    bool clearRangeStart = false,
    DateTime? rangeEnd,
    bool clearRangeEnd = false,
    _CalendarViewMode? viewMode,
  }) {
    return _DatePickerViewState(
      focusedMonth: focusedMonth ?? this.focusedMonth,
      selectedSingleDate: clearSelectedSingleDate
          ? null
          : (selectedSingleDate ?? this.selectedSingleDate),
      rangeStart: clearRangeStart ? null : (rangeStart ?? this.rangeStart),
      rangeEnd: clearRangeEnd ? null : (rangeEnd ?? this.rangeEnd),
      viewMode: viewMode ?? this.viewMode,
    );
  }
}
