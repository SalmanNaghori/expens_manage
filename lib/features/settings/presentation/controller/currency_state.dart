import 'package:equatable/equatable.dart';
import 'package:expens_manage/core/utils/currency_converter.dart';

/// State for [CurrencyCubit] holding the active default display currency and
/// manual exchange rates.
class CurrencyState extends Equatable {
  /// Creates a [CurrencyState].
  const CurrencyState({
    required this.defaultCurrency,
    this.exchangeRates = const <String, ExchangeRateEntry>{},
  });

  /// Default ISO-4217 currency code for app-wide totals and new accounts.
  final String defaultCurrency;

  /// Manual exchange rates keyed by `FROM->TO`.
  final Map<String, ExchangeRateEntry> exchangeRates;

  /// Returns a copy with updated fields.
  CurrencyState copyWith({
    String? defaultCurrency,
    Map<String, ExchangeRateEntry>? exchangeRates,
  }) {
    return CurrencyState(
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      exchangeRates: exchangeRates ?? this.exchangeRates,
    );
  }

  @override
  List<Object?> get props => <Object?>[defaultCurrency, exchangeRates];
}
