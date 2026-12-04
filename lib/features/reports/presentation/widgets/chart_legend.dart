import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Data item for [ChartLegend].
class ChartLegendItem {
  /// Creates a [ChartLegendItem].
  const ChartLegendItem({
    required this.label,
    required this.color,
    this.value,
    this.isDashed = false,
  });

  /// Series label.
  final String label;

  /// Series color.
  final Color color;

  /// Optional formatted summary value.
  final String? value;

  /// Whether to render a dashed line swatch instead of a dot.
  final bool isDashed;
}

/// Horizontal wrapping legend displayed beneath charts.
class ChartLegend extends StatelessWidget {
  /// Creates a [ChartLegend].
  const ChartLegend({super.key, required this.items});

  /// Legend items to render.
  final List<ChartLegendItem> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: items.map((ChartLegendItem item) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (item.isDashed)
              Container(
                width: AppDimens.s16,
                height: AppDimens.s2,
                color: item.color,
              )
            else
              Container(
                width: AppDimens.dotMd,
                height: AppDimens.dotMd,
                decoration: BoxDecoration(
                  color: item.color,
                  shape: BoxShape.circle,
                ),
              ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              item.label,
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (item.value != null) ...<Widget>[
              const SizedBox(width: AppSpacing.xs),
              Text(
                item.value!,
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        );
      }).toList(),
    );
  }
}
