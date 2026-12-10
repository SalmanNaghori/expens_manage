import 'package:expens_manage/core/basic_import.dart';
import 'package:material_ui/material_ui.dart' hide DatePickerMode;

/// Scrollable 3-column year grid used inside [AppDatePickerSheet].
class CalendarYearsGrid extends StatefulWidget {
  /// Creates a [CalendarYearsGrid].
  const CalendarYearsGrid({
    super.key,
    required this.minYear,
    required this.maxYear,
    required this.selectedYear,
    required this.onYearSelected,
  });

  final int minYear;
  final int maxYear;
  final int selectedYear;
  final ValueChanged<int> onYearSelected;

  @override
  State<CalendarYearsGrid> createState() => _CalendarYearsGridState();
}

class _CalendarYearsGridState extends State<CalendarYearsGrid> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    final totalYears = (widget.maxYear - widget.minYear + 1).clamp(1, 200);
    final selectedIndex = (widget.selectedYear - widget.minYear).clamp(
      0,
      totalYears - 1,
    );
    final initialRow = selectedIndex ~/ 3;
    _controller = ScrollController(
      initialScrollOffset: (initialRow * 48.0).clamp(0.0, double.infinity),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final totalYears = (widget.maxYear - widget.minYear + 1).clamp(1, 200);

    return SizedBox(
      height: 240,
      child: GridView.builder(
        controller: _controller,
        itemCount: totalYears,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: AppSpacing.xs,
          crossAxisSpacing: AppSpacing.xs,
          childAspectRatio: 2.3,
        ),
        itemBuilder: (BuildContext context, int index) {
          final year = widget.minYear + index;
          final isSelected = year == widget.selectedYear;
          return InkWell(
            borderRadius: BorderRadius.circular(AppDimens.categoryTileRadius),
            onTap: () => widget.onYearSelected(year),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? scheme.primary : scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(
                  AppDimens.categoryTileRadius,
                ),
              ),
              child: Text(
                '$year',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
