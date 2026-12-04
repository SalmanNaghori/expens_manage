import 'dart:math' as math;

import 'package:expens_manage/core/error/app_exception.dart';
import 'package:intl/intl.dart';

/// Utilities for converting, formatting, and validating monetary amounts stored
/// as integer minor units (for example, cents or paise) to avoid floating-point
/// rounding errors.
abstract final class MoneyUtils {
  static const int _defaultDecimalDigits = 2;

  /// Converts a decimal string (e.g. `'1,234.56'` or `'-50.5'`) into integer
  /// minor units for the given [decimalDigits].
  ///
  /// Throws [ParseException] if [raw] is empty or not a valid number.
  static int parseToMinorUnits(
    String raw, {
    int decimalDigits = _defaultDecimalDigits,
  }) {
    final cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) {
      throw const ParseException('Amount string cannot be empty.');
    }

    final match = RegExp(r'^([+-])?(\d+)(?:\.(\d+))?$').firstMatch(cleaned);
    if (match == null) {
      throw ParseException('Invalid amount format: "$raw".');
    }

    final sign = match.group(1) == '-' ? -1 : 1;
    final wholePart = int.parse(match.group(2)!);
    final rawFraction = match.group(3) ?? '';

    final scale = math.pow(10, decimalDigits).toInt();
    if (decimalDigits == 0) {
      return sign * wholePart;
    }

    final paddedFraction = rawFraction.padRight(decimalDigits, '0');
    final truncatedFraction = paddedFraction.substring(0, decimalDigits);
    final minorPart = int.parse(truncatedFraction);

    return sign * (wholePart * scale + minorPart);
  }

  /// Formats integer [minorUnits] as a localized currency string via `intl`.
  static String formatMinorUnits(
    int minorUnits, {
    String currencyCode = 'INR',
    String? symbol,
    int decimalDigits = _defaultDecimalDigits,
    String? locale,
  }) {
    final scale = math.pow(10, decimalDigits).toDouble();
    final majorValue = minorUnits / scale;
    final format = NumberFormat.currency(
      locale: locale,
      name: currencyCode,
      symbol: symbol,
      decimalDigits: decimalDigits,
    );
    return format.format(majorValue);
  }

  /// Formats integer [minorUnits] as a plain decimal string without currency
  /// symbol (e.g. `'123.45'`), suitable for editing fields and CSV/JSON export.
  static String toDecimalString(
    int minorUnits, {
    int decimalDigits = _defaultDecimalDigits,
  }) {
    if (decimalDigits == 0) {
      return minorUnits.toString();
    }
    final isNegative = minorUnits < 0;
    final absMinor = minorUnits.abs();
    final scale = math.pow(10, decimalDigits).toInt();
    final whole = absMinor ~/ scale;
    final fraction = (absMinor % scale).toString().padLeft(decimalDigits, '0');
    return '${isNegative ? '-' : ''}$whole.$fraction';
  }
}
