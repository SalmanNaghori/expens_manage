import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:expens_manage/core/utils/currency_catalog.dart';

/// Manual exchange rate between [fromCurrency] and [toCurrency].
class ExchangeRateEntry extends Equatable {
  /// Creates an [ExchangeRateEntry].
  const ExchangeRateEntry({
    required this.fromCurrency,
    required this.toCurrency,
    required this.rate,
    required this.updatedAtUtc,
  });

  /// Parses an [ExchangeRateEntry] from JSON.
  factory ExchangeRateEntry.fromJson(Map<String, dynamic> json) {
    return ExchangeRateEntry(
      fromCurrency: (json['fromCurrency'] as String).toUpperCase(),
      toCurrency: (json['toCurrency'] as String).toUpperCase(),
      rate: (json['rate'] as num).toDouble(),
      updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
    );
  }

  /// Source ISO-4217 currency code.
  final String fromCurrency;

  /// Target ISO-4217 currency code.
  final String toCurrency;

  /// Major-unit multiplier: `1 fromCurrency = rate toCurrency`.
  final double rate;

  /// Timestamp when this rate was last edited (UTC).
  final DateTime updatedAtUtc;

  /// Canonical storage key for a currency pair.
  static String pairKey(String fromCurrency, String toCurrency) =>
      '${fromCurrency.trim().toUpperCase()}->${toCurrency.trim().toUpperCase()}';

  /// Serializes this entry to JSON.
  Map<String, Object?> toJson() => <String, Object?>{
    'fromCurrency': fromCurrency,
    'toCurrency': toCurrency,
    'rate': rate,
    'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
  };

  @override
  List<Object?> get props => <Object?>[
    fromCurrency,
    toCurrency,
    rate,
    updatedAtUtc,
  ];
}

/// Result of converting a minor-unit amount to a target currency.
class ConvertedAmount extends Equatable {
  /// Creates a [ConvertedAmount].
  const ConvertedAmount({required this.minorUnits, required this.isConverted});

  /// Converted amount in target currency minor units (or original minor units
  /// if [isConverted] is `false`).
  final int minorUnits;

  /// `true` if same currency or a valid manual rate was found.
  final bool isConverted;

  @override
  List<Object?> get props => <Object?>[minorUnits, isConverted];
}

/// Pure offline minor-unit currency conversion using manual exchange rates.
abstract final class CurrencyConverter {
  /// Converts [amountMinor] from [fromCurrency] to [toCurrency] using [rates].
  ///
  /// Checks direct `from->to` rate first, then inverse `to->from` (`1 / rate`).
  /// If neither exists, returns [amountMinor] unchanged with `isConverted: false`.
  static ConvertedAmount convert({
    required int amountMinor,
    required String fromCurrency,
    required String toCurrency,
    required Map<String, ExchangeRateEntry> rates,
  }) {
    final from = fromCurrency.trim().toUpperCase();
    final to = toCurrency.trim().toUpperCase();
    if (from == to) {
      return ConvertedAmount(minorUnits: amountMinor, isConverted: true);
    }

    final direct = rates[ExchangeRateEntry.pairKey(from, to)];
    final double? effectiveRate;
    if (direct != null && direct.rate > 0) {
      effectiveRate = direct.rate;
    } else {
      final inverse = rates[ExchangeRateEntry.pairKey(to, from)];
      effectiveRate = (inverse != null && inverse.rate > 0)
          ? (1.0 / inverse.rate)
          : null;
    }

    if (effectiveRate == null) {
      return ConvertedAmount(minorUnits: amountMinor, isConverted: false);
    }

    final fromDigits = CurrencyCatalog.findByCode(from).decimalDigits;
    final toDigits = CurrencyCatalog.findByCode(to).decimalDigits;
    final fromScale = math.pow(10, fromDigits).toDouble();
    final toScale = math.pow(10, toDigits).toDouble();

    final majorFrom = fromDigits == 0
        ? amountMinor.toDouble()
        : amountMinor / fromScale;
    final majorTo = majorFrom * effectiveRate;
    final convertedMinor = (majorTo * toScale).round();

    return ConvertedAmount(minorUnits: convertedMinor, isConverted: true);
  }
}
