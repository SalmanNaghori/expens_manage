import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MoneyUtils', () {
    test('parseToMinorUnits parses integers, decimals, commas, and signs', () {
      expect(MoneyUtils.parseToMinorUnits('100'), 10000);
      expect(MoneyUtils.parseToMinorUnits('1,234.56'), 123456);
      expect(MoneyUtils.parseToMinorUnits('-50.5'), -5050);
      expect(MoneyUtils.parseToMinorUnits('0.05'), 5);
      expect(MoneyUtils.parseToMinorUnits('100', decimalDigits: 0), 100);
    });

    test('parseToMinorUnits throws ParseException on invalid input', () {
      expect(
        () => MoneyUtils.parseToMinorUnits(''),
        throwsA(isA<ParseException>()),
      );
      expect(
        () => MoneyUtils.parseToMinorUnits('12.34.56'),
        throwsA(isA<ParseException>()),
      );
      expect(
        () => MoneyUtils.parseToMinorUnits('abc'),
        throwsA(isA<ParseException>()),
      );
    });

    test('toDecimalString converts minor units back to decimal string', () {
      expect(MoneyUtils.toDecimalString(123456), '1234.56');
      expect(MoneyUtils.toDecimalString(-5050), '-50.50');
      expect(MoneyUtils.toDecimalString(5), '0.05');
      expect(MoneyUtils.toDecimalString(-5), '-0.05');
      expect(MoneyUtils.toDecimalString(100, decimalDigits: 0), '100');
    });

    test('formatMinorUnits formats localized currency string', () {
      final formatted = MoneyUtils.formatMinorUnits(
        123456,
        currencyCode: 'USD',
        symbol: r'$',
        locale: 'en_US',
      );
      expect(formatted, r'$1,234.56');
    });
  });
}
