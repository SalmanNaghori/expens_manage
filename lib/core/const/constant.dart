/// Application-wide static constants, default values, and immutable
/// configuration lists.
abstract final class AppConstants {
  /// Default currency code used on first launch and fallback formatting.
  static const String defaultCurrency = 'INR';

  /// Default primary account name suggested during onboarding.
  static const String defaultAccountName = 'Cash';

  /// Number of days soft-deleted records remain in the Recycle Bin.
  static const int trashRetentionDays = 30;

  /// Grouped category icon identifiers displayed in the category icon picker.
  static const Map<String, List<String>> categoryIconGroups =
      <String, List<String>>{
        'Everyday & Shopping': <String>[
          'category',
          'shopping_cart',
          'shopping_bag',
          'card_giftcard',
          'pets',
        ],
        'Food & Dining': <String>['restaurant', 'local_cafe', 'fastfood'],
        'Transport & Travel': <String>[
          'directions_car',
          'flight',
          'directions_bus',
          'local_gas_station',
        ],
        'Home & Bills': <String>[
          'home',
          'receipt_long',
          'bolt',
          'phone_android',
          'subscriptions',
        ],
        'Health & Lifestyle': <String>[
          'medical_services',
          'fitness_center',
          'movie',
          'school',
        ],
        'Work & Finance': <String>[
          'payments',
          'work',
          'trending_up',
          'savings',
          'account_balance_wallet',
        ],
      };

  /// Flat list of all supported predefined category icon identifiers.
  static const List<String> categoryIconOptions = <String>[
    'category',
    'shopping_cart',
    'shopping_bag',
    'card_giftcard',
    'pets',
    'restaurant',
    'local_cafe',
    'fastfood',
    'directions_car',
    'flight',
    'directions_bus',
    'local_gas_station',
    'home',
    'receipt_long',
    'bolt',
    'phone_android',
    'subscriptions',
    'medical_services',
    'fitness_center',
    'movie',
    'school',
    'payments',
    'work',
    'trending_up',
    'savings',
    'account_balance_wallet',
  ];
}
