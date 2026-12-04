import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Single row inside a [ChartTooltip].
class ChartTooltipEntry {
  /// Creates a [ChartTooltipEntry].
  const ChartTooltipEntry({
    required this.label,
    required this.value,
    required this.color,
  });

  /// Series name.
  final String label;

  /// Formatted value string.
  final String value;

  /// Series dot color.
  final Color color;
}

/// Custom rounded tooltip card styled with surface colors and subtle shadow.
class ChartTooltip extends StatelessWidget {
  /// Creates a [ChartTooltip].
  const ChartTooltip({super.key, required this.title, required this.entries});

  /// Header label (for example month or day).
  final String title;

  /// Value rows to display.
  final List<ChartTooltipEntry> entries;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.ms,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppDimens.shadowBlur,
            offset: Offset(0, AppDimens.s4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xs),
          ...entries.map((ChartTooltipEntry entry) {
            return Padding(
              padding: const EdgeInsets.only(top: AppDimens.s2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: AppDimens.dotSm,
                    height: AppDimens.dotSm,
                    decoration: BoxDecoration(
                      color: entry.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${entry.label}: ',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    entry.value,
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
