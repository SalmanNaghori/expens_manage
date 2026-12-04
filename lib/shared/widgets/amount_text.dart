import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:material_ui/material_ui.dart';

/// Displays a formatted monetary amount with tabular figures and optional
/// transaction-type coloring and +/- prefix.
class AmountText extends StatelessWidget {
  /// Creates an [AmountText].
  const AmountText({
    super.key,
    required this.amountMinor,
    required this.currencyCode,
    this.type,
    this.showSign = false,
    this.hide = false,
    this.style,
    this.color,
    this.textAlign,
  });

  /// Amount in minor units.
  final int amountMinor;

  /// ISO-4217 currency code.
  final String currencyCode;

  /// Optional transaction type for semantic coloring and +/- prefix.
  final TransactionType? type;

  /// Whether to prepend `+` or `-` based on [type].
  final bool showSign;

  /// When `true`, masks the amount for privacy.
  final bool hide;

  /// Optional text style override (defaults to [AppTextStyles.amountSmall]).
  final TextStyle? style;

  /// Optional color override.
  final Color? color;

  /// Optional text alignment.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final Color resolvedColor =
        color ??
        switch (type) {
          TransactionType.income => appColors.income,
          TransactionType.expense => appColors.expense,
          TransactionType.transfer => appColors.transfer,
          null => scheme.onSurface,
        };

    final String formatted;
    if (hide) {
      formatted = '••••••';
    } else {
      final base = CurrencyFormatter.format(
        amountMinor,
        currencyCode: currencyCode,
      );
      if (!showSign) {
        formatted = base;
      } else {
        formatted = switch (type) {
          TransactionType.income => '+$base',
          TransactionType.expense => '-$base',
          TransactionType.transfer || null => base,
        };
      }
    }

    return Text(
      formatted,
      textAlign: textAlign,
      style: (style ?? AppTextStyles.amountSmall(context)).copyWith(
        color: resolvedColor,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
  }
}
