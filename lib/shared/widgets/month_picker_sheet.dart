import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Theme-aware month selection modal sheet with year navigation and 12-month grid.
class MonthPickerSheet extends StatefulWidget {
  /// Creates a [MonthPickerSheet].
  const MonthPickerSheet({
    super.key,
    required this.selectedDate,
    required this.onMonthSelected,
  });

  /// Currently active selected date.
  final DateTime selectedDate;

  /// Callback when a month is chosen.
  final ValueChanged<DateTime> onMonthSelected;

  /// Displays the modal sheet.
  static void show(
    BuildContext context, {
    required DateTime selectedDate,
    required ValueChanged<DateTime> onMonthSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetCtx) {
        return MonthPickerSheet(
          selectedDate: selectedDate,
          onMonthSelected: onMonthSelected,
        );
      },
    );
  }

  @override
  State<MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<MonthPickerSheet> {
  late final ValueNotifier<int> _activeYearNotifier;
  late final ValueNotifier<int> _selectedMonthNotifier;
  late final int _nowYear;
  late final int _nowMonth;

  final List<String> _months = const <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _nowYear = now.year;
    _nowMonth = now.month;

    _activeYearNotifier = ValueNotifier<int>(widget.selectedDate.year);
    _selectedMonthNotifier = ValueNotifier<int>(widget.selectedDate.month);
  }

  @override
  void dispose() {
    _activeYearNotifier.dispose();
    _selectedMonthNotifier.dispose();
    super.dispose();
  }

  void _previousYear() {
    _activeYearNotifier.value--;
  }

  void _nextYear() {
    _activeYearNotifier.value++;
  }

  void _selectMonth(int month) {
    _selectedMonthNotifier.value = month;
    widget.onMonthSelected(DateTime.utc(_activeYearNotifier.value, month, 15));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return ValueListenableBuilder<int>(
      valueListenable: _activeYearNotifier,
      builder: (BuildContext context, int activeYear, _) {
        return ValueListenableBuilder<int>(
          valueListenable: _selectedMonthNotifier,
          builder: (BuildContext context, int selectedMonth, _) {
            return AppBottomSheet(
              title: 'Select Month',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Year Navigation Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        IconButton(
                          tooltip: 'Previous year',
                          icon: const Icon(Icons.chevron_left_rounded),
                          onPressed: _previousYear,
                        ),
                        Text(
                          '$activeYear',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next year',
                          icon: const Icon(Icons.chevron_right_rounded),
                          onPressed: _nextYear,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 12-Month Grid (3 columns, 4 rows)
                  Column(
                    children: List<Widget>.generate(4, (int rowIdx) {
                      final startIdx = rowIdx * 3;
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: rowIdx < 3 ? AppSpacing.sm : 0,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: _buildMonthTile(
                                context,
                                startIdx,
                                activeYear,
                                selectedMonth,
                                scheme,
                                textTheme,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _buildMonthTile(
                                context,
                                startIdx + 1,
                                activeYear,
                                selectedMonth,
                                scheme,
                                textTheme,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _buildMonthTile(
                                context,
                                startIdx + 2,
                                activeYear,
                                selectedMonth,
                                scheme,
                                textTheme,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMonthTile(
    BuildContext context,
    int idx,
    int activeYear,
    int selectedMonth,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    final monthNum = idx + 1;
    final isSelected =
        activeYear == widget.selectedDate.year && monthNum == selectedMonth;
    final isCurrentCalendarMonth =
        activeYear == _nowYear && monthNum == _nowMonth;

    final Color bgColor;
    final Color textColor;
    final Border? border;

    if (isSelected) {
      bgColor = scheme.primary;
      textColor = scheme.onPrimary;
      border = null;
    } else if (isCurrentCalendarMonth) {
      bgColor = scheme.primaryContainer.withValues(alpha: 0.35);
      textColor = scheme.primary;
      border = Border.all(color: scheme.primary, width: 1.5);
    } else {
      bgColor = scheme.surfaceContainerLow;
      textColor = scheme.onSurface;
      border = Border.all(color: scheme.outlineVariant);
    }

    return InkWell(
      onTap: () => _selectMonth(monthNum),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: border,
        ),
        alignment: Alignment.center,
        child: Text(
          _months[idx],
          style: textTheme.titleSmall?.copyWith(
            color: textColor,
            fontWeight: isSelected || isCurrentCalendarMonth
                ? FontWeight.w800
                : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
