import 'dart:math' as math;

import 'package:expens_manage/core/utils/currency_catalog.dart';
import 'package:intl/intl.dart';

/// Single currency formatting helper backed by `intl` `NumberFormat.currency`.
///
/// Respects per-currency decimal digits (e.g. `JPY = 0`, `INR/USD = 2`) and
/// Indian digit grouping (`en_IN`) for `INR`.
abstract final class CurrencyFormatter {
  /// Formats integer [minorUnits] using the symbol, decimal precision, and
  /// grouping rules of [currencyCode].
  static String format(int minorUnits, {required String currencyCode}) {
    final info = CurrencyCatalog.findByCode(currencyCode);
    final scale = math.pow(10, info.decimalDigits).toDouble();
    final majorValue = info.decimalDigits == 0
        ? minorUnits.toDouble()
        : minorUnits / scale;

    final formatter = NumberFormat.currency(
      locale: info.locale,
      name: info.code,
      symbol: info.symbol,
      decimalDigits: info.decimalDigits,
    );
    return formatter.format(majorValue);
  }

  /// Formats integer [minorUnits] as a compact currency label (e.g. `₹3.5L` or
  /// `$1.2K`).
  static String formatCompact(int minorUnits, {required String currencyCode}) {
    final info = CurrencyCatalog.findByCode(currencyCode);
    final scale = math.pow(10, info.decimalDigits).toDouble();
    final majorValue = info.decimalDigits == 0
        ? minorUnits.toDouble()
        : minorUnits / scale;
    final sign = majorValue < 0 ? '-' : '';
    final abs = majorValue.abs();

    if (info.code == 'INR') {
      if (abs >= 10000000) {
        return '$sign${info.symbol}${(abs / 10000000).toStringAsFixed(1)}Cr';
      }
      if (abs >= 100000) {
        return '$sign${info.symbol}${(abs / 100000).toStringAsFixed(1)}L';
      }
      if (abs >= 1000) {
        return '$sign${info.symbol}${(abs / 1000).toStringAsFixed(1)}K';
      }
      return '$sign${info.symbol}${abs.toStringAsFixed(0)}';
    }

    if (abs >= 1000000) {
      return '$sign${info.symbol}${(abs / 1000000).toStringAsFixed(1)}M';
    }
    if (abs >= 1000) {
      return '$sign${info.symbol}${(abs / 1000).toStringAsFixed(1)}K';
    }
    return '$sign${info.symbol}${abs.toStringAsFixed(0)}';
  }

  /// Returns the display symbol for [currencyCode].
  static String symbolFor(String currencyCode) =>
      CurrencyCatalog.findByCode(currencyCode).symbol;

  /// Returns the decimal digit count for [currencyCode].
  static int decimalDigitsFor(String currencyCode) =>
      CurrencyCatalog.findByCode(currencyCode).decimalDigits;
}
