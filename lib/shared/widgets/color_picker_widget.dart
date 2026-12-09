import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shared theme-aware color swatch picker widget.
class ColorPickerWidget extends StatelessWidget {
  /// Creates a [ColorPickerWidget].
  const ColorPickerWidget({
    super.key,
    required this.selectedColorValue,
    required this.onColorSelected,
    this.swatches,
    this.circleSize = 36.0,
  });

  /// Currently selected color ARGB integer value.
  final int selectedColorValue;

  /// Callback when a swatch is selected.
  final ValueChanged<int> onColorSelected;

  /// Optional custom swatches list. Defaults to [AppChartPalette.of(context)].
  final List<Color>? swatches;

  /// Size of each color circle.
  final double circleSize;

  @override
  Widget build(BuildContext context) {
    final palette = swatches ?? AppChartPalette.of(context);
    final scheme = Theme.of(context).colorScheme;
    final resolvedSelected = AppColors.resolveColor(
      selectedColorValue,
    ).toARGB32();
    final hasSelected = palette.any(
      (Color c) =>
          AppColors.resolveColor(c.toARGB32()).toARGB32() == resolvedSelected,
    );
    final displaySwatches = hasSelected
        ? palette
        : <Color>[AppColors.resolveColor(selectedColorValue), ...palette];

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: displaySwatches.map((Color swatch) {
        final value = AppColors.resolveColor(swatch.toARGB32()).toARGB32();
        final isSelected = value == resolvedSelected;
        final fgColor = AppColors.onColor(swatch);

        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onColorSelected(value);
          },
          child: Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              color: swatch,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: scheme.onSurface, width: 2.5)
                  : Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.3),
                      width: 1,
                    ),
            ),
            child: isSelected
                ? Icon(
                    Icons.check_rounded,
                    size: circleSize * 0.5,
                    color: fgColor,
                  )
                : null,
          ),
        );
      }).toList(),
    );
  }
}
