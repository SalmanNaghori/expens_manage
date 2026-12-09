import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/font_awesome_icon_resolver.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Circular category icon badge tinted with the category's background color,
/// displaying a high-contrast dark/black icon foreground.
class CategoryAvatar extends StatelessWidget {
  /// Creates a [CategoryAvatar].
  const CategoryAvatar({
    super.key,
    required this.iconName,
    this.colorValue,
    this.size = 42,
    this.fallbackIcon = FontAwesomeIcons.tag,
    this.iconColor,
  });

  /// Material or Font Awesome icon identifier stored on a `Category`.
  final String iconName;

  /// ARGB color value stored on a `Category`.
  final int? colorValue;

  /// Diameter of the circular avatar.
  final double size;

  /// Fallback icon if [iconName] is unrecognized.
  final FaIconData fallbackIcon;

  /// Optional foreground icon color override (defaults to black/dark charcoal).
  final Color? iconColor;

  /// Resolves a stored icon identifier or legacy name to a [FaIconData].
  static FaIconData resolveIcon(
    String name, {
    FaIconData fallback = FontAwesomeIcons.tag,
  }) {
    return FontAwesomeIconResolver.resolveIcon(name, fallback: fallback);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final appColors = context.appColors;
    final baseColor = AppColors.resolveColor(
      colorValue,
      fallback: iconName == 'transfer' ? appColors.transfer : scheme.primary,
    );
    final accentColor = AppColors.adaptiveAccent(baseColor, brightness);

    final effectiveIconColor =
        iconColor ??
        (brightness == Brightness.dark
            ? AppColors.warmSurfaceLight
            : AppColors.onColor(Colors.white));

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppDimens.categoryIconRadius),
      ),
      alignment: Alignment.center,
      child: FontAwesomeIconResolver.buildFaIcon(
        iconName,
        size: size * 0.48,
        color: effectiveIconColor,
        fallback: fallbackIcon,
      ),
    );
  }
}
