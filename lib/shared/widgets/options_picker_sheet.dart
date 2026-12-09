import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Representation of a single selectable option in [OptionsPickerSheet].
class PickerOption<T> {
  /// Creates a [PickerOption].
  const PickerOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.iconColor,
  });

  /// The underlying option value.
  final T value;

  /// Display title label.
  final String label;

  /// Optional subtitle.
  final String? subtitle;

  /// Optional lead icon.
  final IconData? icon;

  /// Optional lead icon color tint.
  final Color? iconColor;
}

/// Generic option selector bottom sheet for list options with icons and checkmark indicators.
class OptionsPickerSheet<T> extends StatelessWidget {
  /// Creates an [OptionsPickerSheet].
  const OptionsPickerSheet({
    super.key,
    required this.title,
    this.subtitle,
    required this.options,
    this.selectedValue,
  });

  final String title;
  final String? subtitle;
  final List<PickerOption<T>> options;
  final T? selectedValue;

  /// Displays an [OptionsPickerSheet] and returns the selected value.
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? subtitle,
    required List<PickerOption<T>> options,
    T? selectedValue,
  }) {
    return showModalBottomSheet<T?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return OptionsPickerSheet<T>(
          title: title,
          subtitle: subtitle,
          options: options,
          selectedValue: selectedValue,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppBottomSheet(
      title: title,
      subtitle: subtitle,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: options.length,
        separatorBuilder: (BuildContext ctx, int idx) =>
            const Divider(height: 1, indent: 56),
        itemBuilder: (BuildContext context, int index) {
          final option = options[index];
          final isSelected =
              selectedValue != null && option.value == selectedValue;

          return Material(
            type: MaterialType.transparency,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  AppDimens.categoryTileRadius,
                ),
              ),
              tileColor: isSelected ? scheme.primaryContainer : null,
              leading: option.icon != null
                  ? Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? scheme.primary
                            : (option.iconColor?.withValues(alpha: 0.14) ??
                                  scheme.surfaceContainerHigh),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        option.icon,
                        size: 20,
                        color: isSelected
                            ? scheme.onPrimary
                            : (option.iconColor ?? scheme.onSurface),
                      ),
                    )
                  : null,
              title: Text(
                option.label,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurface,
                ),
              ),
              subtitle: option.subtitle != null
                  ? Text(
                      option.subtitle!,
                      style: textTheme.bodySmall?.copyWith(
                        color: isSelected
                            ? scheme.onPrimaryContainer.withValues(alpha: 0.8)
                            : scheme.onSurfaceVariant,
                      ),
                    )
                  : null,
              trailing: isSelected
                  ? Icon(Icons.check_circle_rounded, color: scheme.primary)
                  : null,
              onTap: () {
                HapticFeedback.selectionClick();
                Navigator.of(context).pop(option.value);
              },
            ),
          );
        },
      ),
    );
  }
}
