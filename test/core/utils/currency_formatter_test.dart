import 'package:expens_manage/core/utils/currency_converter.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats INR with Indian grouping and symbol', () {
      expect(
        CurrencyFormatter.format(12345678, currencyCode: 'INR'),
        '₹1,23,456.78',
      );
      expect(CurrencyFormatter.format(-50000, currencyCode: 'INR'), '-₹500.00');
    });

    test('formats USD with standard grouping and 2 decimals', () {
      expect(
        CurrencyFormatter.format(1234567, currencyCode: 'USD'),
        r'$12,345.67',
      );
    });

    test('formats JPY with 0 decimal places', () {
      expect(CurrencyFormatter.decimalDigitsFor('JPY'), 0);
      expect(CurrencyFormatter.format(12345, currencyCode: 'JPY'), '¥12,345');
    });

    test('formats compact labels for INR (K/L/Cr) and USD (K/M)', () {
      expect(
        CurrencyFormatter.formatCompact(120000, currencyCode: 'INR'),
        '₹1.2K',
      );
      expect(
        CurrencyFormatter.formatCompact(35000000, currencyCode: 'INR'),
        '₹3.5L',
      );
      expect(
        CurrencyFormatter.formatCompact(150000, currencyCode: 'USD'),
        r'$1.5K',
      );
      expect(
        CurrencyFormatter.formatCompact(210000000, currencyCode: 'USD'),
        r'$2.1M',
      );
    });
  });

  group('CurrencyConverter', () {
    final now = DateTime.utc(2026, 3, 1);

    test('returns unconverted when rate is missing', () {
      final result = CurrencyConverter.convert(
        amountMinor: 5000,
        fromCurrency: 'EUR',
        toCurrency: 'INR',
        rates: const <String, ExchangeRateEntry>{},
      );

      expect(result.isConverted, isFalse);
      expect(result.minorUnits, 5000);
    });

    test('converts using direct rate and inverse rate', () {
      final rates = <String, ExchangeRateEntry>{
        'USD->INR': ExchangeRateEntry(
          fromCurrency: 'USD',
          toCurrency: 'INR',
          rate: 84.0,
          updatedAtUtc: now,
        ),
      };

      final direct = CurrencyConverter.convert(
        amountMinor: 1000, // $10.00
        fromCurrency: 'USD',
        toCurrency: 'INR',
        rates: rates,
      );
      expect(direct.isConverted, isTrue);
      expect(direct.minorUnits, 84000); // ₹840.00

      final inverse = CurrencyConverter.convert(
        amountMinor: 84000, // ₹840.00
        fromCurrency: 'INR',
        toCurrency: 'USD',
        rates: rates,
      );
      expect(inverse.isConverted, isTrue);
      expect(inverse.minorUnits, 1000); // $10.00
    });

    test('handles cross-decimal conversion between JPY (0) and USD (2)', () {
      final rates = <String, ExchangeRateEntry>{
        'USD->JPY': ExchangeRateEntry(
          fromCurrency: 'USD',
          toCurrency: 'JPY',
          rate: 150.0,
          updatedAtUtc: now,
        ),
      };

      final usdToJpy = CurrencyConverter.convert(
        amountMinor: 1000, // $10.00
        fromCurrency: 'USD',
        toCurrency: 'JPY',
        rates: rates,
      );
      expect(usdToJpy.isConverted, isTrue);
      expect(usdToJpy.minorUnits, 1500); // ¥1,500

      final jpyToUsd = CurrencyConverter.convert(
        amountMinor: 1500, // ¥1,500
        fromCurrency: 'JPY',
        toCurrency: 'USD',
        rates: rates,
      );
      expect(jpyToUsd.isConverted, isTrue);
      expect(jpyToUsd.minorUnits, 1000); // $10.00
    });
  });
}
