import 'package:expens_manage/core/basic_import.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide DatePickerMode;

/// 3x4 localized month grid used inside [AppDatePickerSheet].
class CalendarMonthsGrid extends StatelessWidget {
  /// Creates a [CalendarMonthsGrid].
  const CalendarMonthsGrid({
    super.key,
    required this.focusedYear,
    required this.selectedMonth,
    required this.firstDate,
    required this.lastDate,
    required this.locale,
    required this.onMonthSelected,
  });

  final int focusedYear;
  final int selectedMonth;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String locale;
  final ValueChanged<int> onMonthSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final monthFmt = DateFormat.MMM(locale);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 12,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSpacing.xs,
        crossAxisSpacing: AppSpacing.xs,
        childAspectRatio: 2.3,
      ),
      itemBuilder: (BuildContext context, int index) {
        final month = index + 1;
        final isSelected = month == selectedMonth;
        final isBeforeFirst =
            firstDate != null &&
            (focusedYear < firstDate!.year ||
                (focusedYear == firstDate!.year && month < firstDate!.month));
        final isAfterLast =
            lastDate != null &&
            (focusedYear > lastDate!.year ||
                (focusedYear == lastDate!.year && month > lastDate!.month));
        final isDisabled = isBeforeFirst || isAfterLast;

        return InkWell(
          borderRadius: BorderRadius.circular(AppDimens.categoryTileRadius),
          onTap: isDisabled ? null : () => onMonthSelected(month),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? scheme.primary : scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppDimens.categoryTileRadius),
            ),
            child: Text(
              monthFmt.format(DateTime(focusedYear, month)),
              style: textTheme.labelLarge?.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isDisabled
                    ? scheme.onSurface.withValues(alpha: 0.38)
                    : (isSelected ? scheme.onPrimary : scheme.onSurface),
              ),
            ),
          ),
        );
      },
    );
  }
}
