import 'package:equatable/equatable.dart';

/// Metadata for an ISO-4217 currency.
class CurrencyInfo extends Equatable {
  /// Creates a [CurrencyInfo].
  const CurrencyInfo({
    required this.code,
    required this.name,
    required this.symbol,
    required this.flag,
    this.decimalDigits = 2,
    this.locale,
  });

  /// Three-letter ISO-4217 code (e.g. `'INR'`, `'USD'`, `'JPY'`).
  final String code;

  /// Human-readable currency name.
  final String name;

  /// Currency symbol (e.g. `'₹'`, `'$'`, `'¥'`).
  final String symbol;

  /// Flag emoji for display.
  final String flag;

  /// Number of minor-unit decimal digits (`0` for JPY, `2` for most).
  final int decimalDigits;

  /// Optional preferred `intl` locale (e.g. `'en_IN'` for Indian grouping).
  final String? locale;

  @override
  List<Object?> get props => <Object?>[
    code,
    name,
    symbol,
    flag,
    decimalDigits,
    locale,
  ];
}

/// Catalog of supported currencies with common ones pinned on top.
abstract final class CurrencyCatalog {
  /// Common currencies pinned at the top of the picker.
  static const List<CurrencyInfo> pinned = <CurrencyInfo>[
    CurrencyInfo(
      code: 'INR',
      name: 'Indian Rupee',
      symbol: '₹',
      flag: '🇮🇳',
      locale: 'en_IN',
    ),
    CurrencyInfo(
      code: 'USD',
      name: 'US Dollar',
      symbol: r'$',
      flag: '🇺🇸',
      locale: 'en_US',
    ),
    CurrencyInfo(
      code: 'EUR',
      name: 'Euro',
      symbol: '€',
      flag: '🇪🇺',
      locale: 'en_IE',
    ),
    CurrencyInfo(
      code: 'GBP',
      name: 'British Pound',
      symbol: '£',
      flag: '🇬🇧',
      locale: 'en_GB',
    ),
    CurrencyInfo(code: 'AED', name: 'UAE Dirham', symbol: 'AED', flag: '🇦🇪'),
    CurrencyInfo(code: 'SAR', name: 'Saudi Riyal', symbol: 'SAR', flag: '🇸🇦'),
    CurrencyInfo(
      code: 'AUD',
      name: 'Australian Dollar',
      symbol: r'A$',
      flag: '🇦🇺',
      locale: 'en_AU',
    ),
    CurrencyInfo(
      code: 'CAD',
      name: 'Canadian Dollar',
      symbol: r'C$',
      flag: '🇨🇦',
      locale: 'en_CA',
    ),
    CurrencyInfo(
      code: 'SGD',
      name: 'Singapore Dollar',
      symbol: r'S$',
      flag: '🇸🇬',
      locale: 'en_SG',
    ),
    CurrencyInfo(
      code: 'JPY',
      name: 'Japanese Yen',
      symbol: '¥',
      flag: '🇯🇵',
      decimalDigits: 0,
      locale: 'ja_JP',
    ),
  ];

  /// Additional currencies shown below the pinned list.
  static const List<CurrencyInfo> others = <CurrencyInfo>[
    CurrencyInfo(code: 'CHF', name: 'Swiss Franc', symbol: 'CHF', flag: '🇨🇭'),
    CurrencyInfo(code: 'CNY', name: 'Chinese Yuan', symbol: '¥', flag: '🇨🇳'),
    CurrencyInfo(
      code: 'HKD',
      name: 'Hong Kong Dollar',
      symbol: r'HK$',
      flag: '🇭🇰',
    ),
    CurrencyInfo(
      code: 'NZD',
      name: 'New Zealand Dollar',
      symbol: r'NZ$',
      flag: '🇳🇿',
    ),
    CurrencyInfo(
      code: 'MYR',
      name: 'Malaysian Ringgit',
      symbol: 'RM',
      flag: '🇲🇾',
    ),
    CurrencyInfo(code: 'THB', name: 'Thai Baht', symbol: '฿', flag: '🇹🇭'),
    CurrencyInfo(
      code: 'KRW',
      name: 'South Korean Won',
      symbol: '₩',
      flag: '🇰🇷',
      decimalDigits: 0,
    ),
    CurrencyInfo(
      code: 'ZAR',
      name: 'South African Rand',
      symbol: 'R',
      flag: '🇿🇦',
    ),
    CurrencyInfo(
      code: 'BRL',
      name: 'Brazilian Real',
      symbol: r'R$',
      flag: '🇧🇷',
    ),
    CurrencyInfo(
      code: 'MXN',
      name: 'Mexican Peso',
      symbol: r'MX$',
      flag: '🇲🇽',
    ),
  ];

  /// All currencies in display order (pinned first, then others).
  static const List<CurrencyInfo> all = <CurrencyInfo>[...pinned, ...others];

  /// Looks up [code] (case-insensitive), falling back to a generic
  /// [CurrencyInfo] if unknown.
  static CurrencyInfo findByCode(String code) {
    final upper = code.trim().toUpperCase();
    for (final item in all) {
      if (item.code == upper) {
        return item;
      }
    }
    return CurrencyInfo(
      code: upper.isEmpty ? 'INR' : upper,
      name: upper.isEmpty ? 'Indian Rupee' : upper,
      symbol: upper.isEmpty ? '₹' : upper,
      flag: '💱',
      locale: upper.isEmpty ? 'en_IN' : 'en_US',
    );
  }
}
