import 'dart:ui';

import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:flutter/material.dart';

/// Displays a formatted monetary amount with tabular figures, smooth counting animation,
/// cross-fade balance hiding, and optional transaction-type coloring.
class AmountText extends StatefulWidget {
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
    this.duration = const Duration(milliseconds: 350),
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

  /// Animation duration for number transition.
  final Duration duration;

  @override
  State<AmountText> createState() => _AmountTextState();
}

class _AmountTextState extends State<AmountText> {
  int _prevAmountMinor = 0;

  @override
  void initState() {
    super.initState();
    _prevAmountMinor = widget.amountMinor;
  }

  @override
  void didUpdateWidget(AmountText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.amountMinor != widget.amountMinor) {
      _prevAmountMinor = oldWidget.amountMinor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final Color resolvedColor =
        widget.color ??
        switch (widget.type) {
          TransactionType.income => appColors.income,
          TransactionType.expense => appColors.expense,
          TransactionType.transfer => appColors.transfer,
          null => scheme.onSurface,
        };

    final effectiveStyle =
        (widget.style ?? AppTextStyles.amountSmall(context)).copyWith(
          color: resolvedColor,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        );

    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    if (disableAnimations) {
      final String formatted = widget.hide
          ? '••••••'
          : CurrencyFormatter.format(
              widget.amountMinor,
              currencyCode: widget.currencyCode,
            );
      return Text(
        formatted,
        textAlign: widget.textAlign,
        style: effectiveStyle,
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: widget.hide
          ? Text(
              '••••••',
              key: const ValueKey<String>('hidden_amount'),
              textAlign: widget.textAlign,
              style: effectiveStyle,
            )
          : TweenAnimationBuilder<double>(
              key: ValueKey<int>(widget.amountMinor),
              tween: Tween<double>(
                begin: _prevAmountMinor.toDouble(),
                end: widget.amountMinor.toDouble(),
              ),
              duration: widget.duration,
              curve: Curves.easeOutCubic,
              builder: (BuildContext ctx, double value, Widget? child) {
                final currentMinor = value.round();
                final base = CurrencyFormatter.format(
                  currentMinor,
                  currencyCode: widget.currencyCode,
                );
                final String formatted;
                if (!widget.showSign) {
                  formatted = base;
                } else {
                  formatted = switch (widget.type) {
                    TransactionType.income => '+$base',
                    TransactionType.expense => '-$base',
                    TransactionType.transfer || null => base,
                  };
                }
                return Text(
                  formatted,
                  textAlign: widget.textAlign,
                  style: effectiveStyle,
                );
              },
            ),
    );
  }
}

/// Alias for [AmountText] supporting animated counting.
typedef AnimatedCounter = AmountText;
