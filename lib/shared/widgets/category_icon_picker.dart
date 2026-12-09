import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/shared/widgets/font_awesome_icon_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable searchable and grouped Font Awesome category icon picker.
class CategoryIconPicker extends StatelessWidget {
  /// Creates a [CategoryIconPicker].
  const CategoryIconPicker({
    super.key,
    required this.selectedIconName,
    required this.selectedColorValue,
    required this.onIconSelected,
  });

  /// Currently selected icon identifier.
  final String selectedIconName;

  /// Currently selected category color ARGB integer value.
  final int selectedColorValue;

  /// Callback invoked when the user selects an icon identifier.
  final ValueChanged<String> onIconSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final accentColor = AppColors.adaptiveAccent(
      AppColors.resolveColor(selectedColorValue, fallback: scheme.primary),
      brightness,
    );

    return SizedBox(
      height: 380,
      child: FontAwesomeIconPicker(
        selectedIconId: selectedIconName,
        onIconSelected: onIconSelected,
        primaryColor: accentColor,
      ),
    );
  }
}
