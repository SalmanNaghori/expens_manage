import 'dart:convert';

import 'package:expens_manage/core/sync/data_refresh_notifier.dart';
import 'package:expens_manage/core/utils/currency_converter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Persists and broadcasts the default display currency and manual exchange
/// rates via [SharedPreferences].
class CurrencyCubit extends Cubit<CurrencyState> {
  /// Creates a [CurrencyCubit].
  CurrencyCubit({
    required SharedPreferences preferences,
    required Talker talker,
  }) : _preferences = preferences,
       _talker = talker,
       super(
         CurrencyState(
           defaultCurrency: preferences.getString(defaultCurrencyKey) ?? 'INR',
           exchangeRates: _readRates(preferences),
         ),
       );

  /// SharedPreferences key for default currency.
  static const String defaultCurrencyKey = 'expens_manage_default_currency';

  /// SharedPreferences key for manual exchange rates JSON.
  static const String exchangeRatesKey = 'expens_manage_exchange_rates_v1';

  final SharedPreferences _preferences;
  final Talker _talker;

  static Map<String, ExchangeRateEntry> _readRates(SharedPreferences prefs) {
    final raw = prefs.getString(exchangeRatesKey);
    if (raw == null || raw.isEmpty) {
      return const <String, ExchangeRateEntry>{};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const <String, ExchangeRateEntry>{};
      }
      final result = <String, ExchangeRateEntry>{};
      for (final entry in decoded.entries) {
        if (entry.value is Map<String, dynamic>) {
          final parsed = ExchangeRateEntry.fromJson(
            entry.value as Map<String, dynamic>,
          );
          result[entry.key] = parsed;
        }
      }
      return result;
    } catch (_) {
      return const <String, ExchangeRateEntry>{};
    }
  }

  /// Updates the default display currency without mutating stored account
  /// currencies or transaction amounts.
  Future<void> setDefaultCurrency(String currencyCode) async {
    final normalized = currencyCode.trim().toUpperCase();
    if (normalized.isEmpty || normalized == state.defaultCurrency) {
      return;
    }
    await _preferences.setString(defaultCurrencyKey, normalized);
    _talker.info('Updated defaultCurrency=$normalized');
    if (!isClosed) {
      emit(state.copyWith(defaultCurrency: normalized));
    }
    DataRefreshNotifier.global?.notify();
  }

  /// Saves or updates a manual exchange rate for [fromCurrency] -> [toCurrency].
  Future<void> setExchangeRate({
    required String fromCurrency,
    required String toCurrency,
    required double rate,
  }) async {
    if (rate <= 0) {
      return;
    }
    final from = fromCurrency.trim().toUpperCase();
    final to = toCurrency.trim().toUpperCase();
    final key = ExchangeRateEntry.pairKey(from, to);

    final nextRates = Map<String, ExchangeRateEntry>.from(state.exchangeRates);
    nextRates[key] = ExchangeRateEntry(
      fromCurrency: from,
      toCurrency: to,
      rate: rate,
      updatedAtUtc: AppDateUtils.nowUtc(),
    );

    await _persistRates(nextRates);
    _talker.info('Saved exchange rate $key');
    if (!isClosed) {
      emit(state.copyWith(exchangeRates: Map.unmodifiable(nextRates)));
    }
    DataRefreshNotifier.global?.notify();
  }

  /// Removes a manual exchange rate for [fromCurrency] -> [toCurrency].
  Future<void> removeExchangeRate({
    required String fromCurrency,
    required String toCurrency,
  }) async {
    final key = ExchangeRateEntry.pairKey(fromCurrency, toCurrency);
    final nextRates = Map<String, ExchangeRateEntry>.from(state.exchangeRates)
      ..remove(key);
    await _persistRates(nextRates);
    _talker.info('Removed exchange rate $key');
    if (!isClosed) {
      emit(state.copyWith(exchangeRates: Map.unmodifiable(nextRates)));
    }
    DataRefreshNotifier.global?.notify();
  }

  Future<void> _persistRates(Map<String, ExchangeRateEntry> rates) async {
    final encoded = jsonEncode(<String, Object?>{
      for (final e in rates.entries) e.key: e.value.toJson(),
    });
    await _preferences.setString(exchangeRatesKey, encoded);
  }
}
