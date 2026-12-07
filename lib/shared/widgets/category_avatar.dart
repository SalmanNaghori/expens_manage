import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:material_ui/material_ui.dart';

/// Smoothly animates a monetary minor-unit counter from `0` (or previous value)
/// to [amountMinor], respecting `MediaQuery.disableAnimations`.
class AnimatedCounter extends StatelessWidget {
  /// Creates an [AnimatedCounter].
  const AnimatedCounter({
    super.key,
    required this.amountMinor,
    required this.currencyCode,
    this.style,
    this.prefix = '',
    this.hide = false,
    this.duration = AppDurations.chart,
    this.color,
  });

  /// Target amount in minor units.
  final int amountMinor;

  /// ISO-4217 currency code.
  final String currencyCode;

  /// Optional text style.
  final TextStyle? style;

  /// Optional prefix such as `+` or `In: `.
  final String prefix;

  /// When `true`, displays a masked placeholder.
  final bool hide;

  /// Animation duration.
  final Duration duration;

  /// Optional color override.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (style ?? Theme.of(context).textTheme.titleLarge)
        ?.copyWith(
          color: color,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        );

    if (hide) {
      return Text('••••••', style: effectiveStyle);
    }

    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      return Text(
        '$prefix${CurrencyFormatter.format(amountMinor, currencyCode: currencyCode)}',
        style: effectiveStyle,
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: amountMinor.toDouble()),
      duration: duration,
      curve: AppCurves.emphasized,
      builder: (BuildContext context, double value, Widget? child) {
        return Text(
          '$prefix${CurrencyFormatter.format(value.round(), currencyCode: currencyCode)}',
          style: effectiveStyle,
        );
      },
    );
  }
}

/// Circular category icon badge tinted with the category's color.
class CategoryAvatar extends StatelessWidget {
  /// Creates a [CategoryAvatar].
  const CategoryAvatar({
    super.key,
    required this.iconName,
    this.colorValue,
    this.size = 42,
    this.fallbackIcon = Icons.category_outlined,
  });

  /// Material icon identifier stored on a `Category`.
  final String iconName;

  /// ARGB color value stored on a `Category`.
  final int? colorValue;

  /// Diameter of the circular avatar.
  final double size;

  /// Fallback icon if [iconName] is unrecognized.
  final IconData fallbackIcon;

  /// Resolves a stored category [iconName] to a Material [IconData].
  static IconData resolveIcon(String iconName, {IconData? fallback}) {
    return switch (iconName) {
      'restaurant' || 'food' => Icons.restaurant_rounded,
      'shopping_cart' || 'groceries' => Icons.shopping_cart_rounded,
      'directions_car' || 'transport' => Icons.directions_car_rounded,
      'receipt_long' || 'bills' => Icons.receipt_long_rounded,
      'shopping_bag' || 'shopping' => Icons.shopping_bag_rounded,
      'medical_services' || 'health' => Icons.medical_services_rounded,
      'movie' || 'entertainment' => Icons.movie_rounded,
      'flight' || 'travel' => Icons.flight_rounded,
      'school' || 'education' => Icons.school_rounded,
      'payments' || 'salary' => Icons.payments_rounded,
      'work' || 'freelance' => Icons.work_rounded,
      'trending_up' || 'investment' => Icons.trending_up_rounded,
      'card_giftcard' || 'gift' => Icons.card_giftcard_rounded,
      'swap_horiz' || 'transfer' => Icons.swap_horiz_rounded,
      _ => fallback ?? Icons.category_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final baseColor = AppColors.resolveColor(
      colorValue,
      fallback: iconName == 'transfer' ? appColors.transfer : scheme.primary,
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: baseColor.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(
        resolveIcon(iconName, fallback: fallbackIcon),
        size: size * 0.5,
        color: baseColor,
      ),
    );
  }
}
