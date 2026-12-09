import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Metadata item for a Font Awesome icon definition.
class FontAwesomeIconItem {
  /// Creates a [FontAwesomeIconItem].
  const FontAwesomeIconItem({
    required this.id,
    required this.name,
    required this.iconData,
    required this.style,
    required this.group,
    this.keywords = const <String>[],
  });

  /// Stable identifier e.g. 'solid:utensils', 'regular:calendar', 'brands:google'.
  final String id;

  /// Display name e.g. 'Utensils'.
  final String name;

  /// Underlying Font Awesome [FaIconData].
  final FaIconData iconData;

  /// Icon style: 'solid', 'regular', or 'brands'.
  final String style;

  /// Logical group e.g. 'finance', 'shopping', 'food', 'travel', 'home', 'work', 'lifestyle'.
  final String group;

  /// Search keywords.
  final List<String> keywords;
}

/// Centralized resolver and catalog for Font Awesome icons.
abstract final class FontAwesomeIconResolver {
  /// Complete supported free Font Awesome catalog.
  static const List<FontAwesomeIconItem> catalog = <FontAwesomeIconItem>[
    // --- Finance & Money ---
    FontAwesomeIconItem(
      id: 'solid:wallet',
      name: 'Wallet',
      iconData: FontAwesomeIcons.wallet,
      style: 'solid',
      group: 'finance',
      keywords: <String>['account', 'cash', 'money', 'purse'],
    ),
    FontAwesomeIconItem(
      id: 'solid:piggy-bank',
      name: 'Piggy Bank',
      iconData: FontAwesomeIcons.piggyBank,
      style: 'solid',
      group: 'finance',
      keywords: <String>['savings', 'deposit', 'bank', 'invest'],
    ),
    FontAwesomeIconItem(
      id: 'solid:money-bill-wave',
      name: 'Cash Wave',
      iconData: FontAwesomeIcons.moneyBillWave,
      style: 'solid',
      group: 'finance',
      keywords: <String>['cash', 'bill', 'currency', 'income', 'salary'],
    ),
    FontAwesomeIconItem(
      id: 'solid:credit-card',
      name: 'Credit Card',
      iconData: FontAwesomeIcons.solidCreditCard,
      style: 'solid',
      group: 'finance',
      keywords: <String>['card', 'payment', 'bank', 'debit'],
    ),
    FontAwesomeIconItem(
      id: 'regular:credit-card',
      name: 'Credit Card (Outline)',
      iconData: FontAwesomeIcons.creditCard,
      style: 'regular',
      group: 'finance',
      keywords: <String>['card', 'payment', 'bank'],
    ),
    FontAwesomeIconItem(
      id: 'solid:landmark',
      name: 'Bank / Landmark',
      iconData: FontAwesomeIcons.landmark,
      style: 'solid',
      group: 'finance',
      keywords: <String>['bank', 'institution', 'government', 'loan'],
    ),
    FontAwesomeIconItem(
      id: 'solid:chart-line',
      name: 'Chart Line',
      iconData: FontAwesomeIcons.chartLine,
      style: 'solid',
      group: 'finance',
      keywords: <String>['investment', 'stocks', 'growth', 'trending'],
    ),
    FontAwesomeIconItem(
      id: 'solid:arrow-trend-up',
      name: 'Trend Up',
      iconData: FontAwesomeIcons.arrowTrendUp,
      style: 'solid',
      group: 'finance',
      keywords: <String>['income', 'gain', 'profit', 'rise'],
    ),
    FontAwesomeIconItem(
      id: 'solid:arrow-trend-down',
      name: 'Trend Down',
      iconData: FontAwesomeIcons.arrowTrendDown,
      style: 'solid',
      group: 'finance',
      keywords: <String>['expense', 'loss', 'spend', 'drop'],
    ),
    FontAwesomeIconItem(
      id: 'solid:receipt',
      name: 'Receipt',
      iconData: FontAwesomeIcons.receipt,
      style: 'solid',
      group: 'finance',
      keywords: <String>['bill', 'invoice', 'proof', 'transaction'],
    ),
    FontAwesomeIconItem(
      id: 'solid:coins',
      name: 'Coins',
      iconData: FontAwesomeIcons.coins,
      style: 'solid',
      group: 'finance',
      keywords: <String>['currency', 'gold', 'cash', 'change'],
    ),
    FontAwesomeIconItem(
      id: 'solid:vault',
      name: 'Vault',
      iconData: FontAwesomeIcons.vault,
      style: 'solid',
      group: 'finance',
      keywords: <String>['safe', 'lock', 'deposit', 'security'],
    ),

    // --- Food & Drink ---
    FontAwesomeIconItem(
      id: 'solid:utensils',
      name: 'Utensils',
      iconData: FontAwesomeIcons.utensils,
      style: 'solid',
      group: 'food',
      keywords: <String>['restaurant', 'dining', 'eating', 'food'],
    ),
    FontAwesomeIconItem(
      id: 'solid:burger',
      name: 'Burger',
      iconData: FontAwesomeIcons.burger,
      style: 'solid',
      group: 'food',
      keywords: <String>['fastfood', 'snack', 'lunch', 'dinner'],
    ),
    FontAwesomeIconItem(
      id: 'solid:pizza-slice',
      name: 'Pizza',
      iconData: FontAwesomeIcons.pizzaSlice,
      style: 'solid',
      group: 'food',
      keywords: <String>['italian', 'fastfood', 'snack'],
    ),
    FontAwesomeIconItem(
      id: 'solid:mug-hot',
      name: 'Hot Mug / Coffee',
      iconData: FontAwesomeIcons.mugHot,
      style: 'solid',
      group: 'food',
      keywords: <String>['coffee', 'tea', 'cafe', 'beverage'],
    ),
    FontAwesomeIconItem(
      id: 'solid:wine-glass',
      name: 'Wine Glass',
      iconData: FontAwesomeIcons.wineGlass,
      style: 'solid',
      group: 'food',
      keywords: <String>['drink', 'bar', 'alcohol', 'party'],
    ),
    FontAwesomeIconItem(
      id: 'solid:apple-whole',
      name: 'Apple / Groceries',
      iconData: FontAwesomeIcons.appleWhole,
      style: 'solid',
      group: 'food',
      keywords: <String>['fruit', 'health', 'groceries', 'fresh'],
    ),

    // --- Shopping & Goods ---
    FontAwesomeIconItem(
      id: 'solid:cart-shopping',
      name: 'Shopping Cart',
      iconData: FontAwesomeIcons.cartShopping,
      style: 'solid',
      group: 'shopping',
      keywords: <String>['store', 'supermarket', 'groceries', 'buy'],
    ),
    FontAwesomeIconItem(
      id: 'solid:bag-shopping',
      name: 'Shopping Bag',
      iconData: FontAwesomeIcons.bagShopping,
      style: 'solid',
      group: 'shopping',
      keywords: <String>['store', 'mall', 'clothing', 'retail'],
    ),
    FontAwesomeIconItem(
      id: 'solid:gift',
      name: 'Gift',
      iconData: FontAwesomeIcons.gift,
      style: 'solid',
      group: 'shopping',
      keywords: <String>['present', 'birthday', 'holiday', 'reward'],
    ),
    FontAwesomeIconItem(
      id: 'solid:tag',
      name: 'Price Tag',
      iconData: FontAwesomeIcons.tag,
      style: 'solid',
      group: 'shopping',
      keywords: <String>['label', 'discount', 'category', 'offer'],
    ),

    // --- Home & Bills ---
    FontAwesomeIconItem(
      id: 'solid:house',
      name: 'House',
      iconData: FontAwesomeIcons.house,
      style: 'solid',
      group: 'home',
      keywords: <String>['home', 'rent', 'mortgage', 'living'],
    ),
    FontAwesomeIconItem(
      id: 'solid:bolt',
      name: 'Electricity / Bolt',
      iconData: FontAwesomeIcons.bolt,
      style: 'solid',
      group: 'home',
      keywords: <String>['power', 'energy', 'utility', 'electric'],
    ),
    FontAwesomeIconItem(
      id: 'solid:faucet-drip',
      name: 'Water / Faucet',
      iconData: FontAwesomeIcons.faucetDrip,
      style: 'solid',
      group: 'home',
      keywords: <String>['water', 'utility', 'plumbing'],
    ),
    FontAwesomeIconItem(
      id: 'solid:mobile-screen-button',
      name: 'Mobile Phone',
      iconData: FontAwesomeIcons.mobileScreenButton,
      style: 'solid',
      group: 'home',
      keywords: <String>['phone', 'cellular', 'mobile', 'recharge'],
    ),
    FontAwesomeIconItem(
      id: 'solid:wifi',
      name: 'Wi-Fi / Internet',
      iconData: FontAwesomeIcons.wifi,
      style: 'solid',
      group: 'home',
      keywords: <String>['broadband', 'internet', 'network', 'cable'],
    ),
    FontAwesomeIconItem(
      id: 'solid:wrench',
      name: 'Wrench / Repairs',
      iconData: FontAwesomeIcons.wrench,
      style: 'solid',
      group: 'home',
      keywords: <String>['maintenance', 'fix', 'service', 'tools'],
    ),

    // --- Travel & Transport ---
    FontAwesomeIconItem(
      id: 'solid:car',
      name: 'Car',
      iconData: FontAwesomeIcons.car,
      style: 'solid',
      group: 'travel',
      keywords: <String>['auto', 'vehicle', 'drive', 'taxi'],
    ),
    FontAwesomeIconItem(
      id: 'solid:gas-pump',
      name: 'Gas Pump',
      iconData: FontAwesomeIcons.gasPump,
      style: 'solid',
      group: 'travel',
      keywords: <String>['fuel', 'petrol', 'diesel', 'station'],
    ),
    FontAwesomeIconItem(
      id: 'solid:plane',
      name: 'Airplane',
      iconData: FontAwesomeIcons.plane,
      style: 'solid',
      group: 'travel',
      keywords: <String>['flight', 'travel', 'vacation', 'holiday'],
    ),
    FontAwesomeIconItem(
      id: 'solid:bus',
      name: 'Bus',
      iconData: FontAwesomeIcons.bus,
      style: 'solid',
      group: 'travel',
      keywords: <String>['transit', 'transport', 'commute'],
    ),
    FontAwesomeIconItem(
      id: 'solid:train',
      name: 'Train',
      iconData: FontAwesomeIcons.train,
      style: 'solid',
      group: 'travel',
      keywords: <String>['metro', 'railway', 'subway', 'commute'],
    ),

    // --- Health & Lifestyle ---
    FontAwesomeIconItem(
      id: 'solid:heart-pulse',
      name: 'Health / Heartbeat',
      iconData: FontAwesomeIcons.heartPulse,
      style: 'solid',
      group: 'lifestyle',
      keywords: <String>['medical', 'doctor', 'hospital', 'health'],
    ),
    FontAwesomeIconItem(
      id: 'solid:dumbbell',
      name: 'Dumbbell / Fitness',
      iconData: FontAwesomeIcons.dumbbell,
      style: 'solid',
      group: 'lifestyle',
      keywords: <String>['gym', 'exercise', 'workout', 'sports'],
    ),
    FontAwesomeIconItem(
      id: 'solid:graduation-cap',
      name: 'Education / Graduation',
      iconData: FontAwesomeIcons.graduationCap,
      style: 'solid',
      group: 'lifestyle',
      keywords: <String>['school', 'university', 'college', 'tuition'],
    ),
    FontAwesomeIconItem(
      id: 'solid:film',
      name: 'Film / Movies',
      iconData: FontAwesomeIcons.film,
      style: 'solid',
      group: 'lifestyle',
      keywords: <String>['cinema', 'entertainment', 'netflix', 'show'],
    ),
    FontAwesomeIconItem(
      id: 'solid:gamepad',
      name: 'Gaming',
      iconData: FontAwesomeIcons.gamepad,
      style: 'solid',
      group: 'lifestyle',
      keywords: <String>['games', 'playstation', 'xbox', 'fun'],
    ),
    FontAwesomeIconItem(
      id: 'solid:paw',
      name: 'Pet / Paw',
      iconData: FontAwesomeIcons.paw,
      style: 'solid',
      group: 'lifestyle',
      keywords: <String>['dog', 'cat', 'animal', 'vet'],
    ),

    // --- Work & Services ---
    FontAwesomeIconItem(
      id: 'solid:briefcase',
      name: 'Briefcase',
      iconData: FontAwesomeIcons.briefcase,
      style: 'solid',
      group: 'work',
      keywords: <String>['job', 'office', 'business', 'freelance'],
    ),
    FontAwesomeIconItem(
      id: 'solid:laptop',
      name: 'Laptop / Tech',
      iconData: FontAwesomeIcons.laptop,
      style: 'solid',
      group: 'work',
      keywords: <String>['computer', 'technology', 'software', 'gadgets'],
    ),
    FontAwesomeIconItem(
      id: 'solid:user-gear',
      name: 'User Services',
      iconData: FontAwesomeIcons.userGear,
      style: 'solid',
      group: 'work',
      keywords: <String>['personnel', 'service', 'admin'],
    ),

    // --- Popular Brands ---
    FontAwesomeIconItem(
      id: 'brands:paypal',
      name: 'PayPal',
      iconData: FontAwesomeIcons.paypal,
      style: 'brands',
      group: 'brands',
      keywords: <String>['online', 'payment', 'transfer'],
    ),
    FontAwesomeIconItem(
      id: 'brands:amazon',
      name: 'Amazon',
      iconData: FontAwesomeIcons.amazon,
      style: 'brands',
      group: 'brands',
      keywords: <String>['shopping', 'prime', 'delivery'],
    ),
    FontAwesomeIconItem(
      id: 'brands:apple',
      name: 'Apple',
      iconData: FontAwesomeIcons.apple,
      style: 'brands',
      group: 'brands',
      keywords: <String>['iphone', 'mac', 'store', 'subscription'],
    ),
    FontAwesomeIconItem(
      id: 'brands:google',
      name: 'Google',
      iconData: FontAwesomeIcons.google,
      style: 'brands',
      group: 'brands',
      keywords: <String>['android', 'play', 'cloud', 'service'],
    ),
    FontAwesomeIconItem(
      id: 'brands:spotify',
      name: 'Spotify',
      iconData: FontAwesomeIcons.spotify,
      style: 'brands',
      group: 'brands',
      keywords: <String>['music', 'audio', 'subscription'],
    ),
  ];

  /// Resolves an [iconId] string (e.g. 'solid:utensils', 'regular:calendar',
  /// 'brands:google', or legacy names like 'restaurant', 'food', 'tag') into a [FaIconData].
  static FaIconData resolveIcon(String? iconId, {FaIconData? fallback}) {
    if (iconId == null || iconId.trim().isEmpty) {
      return fallback ?? FontAwesomeIcons.tag;
    }

    final normalized = iconId.trim().toLowerCase();

    // 1. Direct match in catalog by ID
    for (final item in catalog) {
      if (item.id.toLowerCase() == normalized) {
        return item.iconData;
      }
    }

    // 2. Legacy / alias mapping fallback
    return switch (normalized) {
      'restaurant' || 'food' || 'dining' => FontAwesomeIcons.utensils,
      'local_cafe' || 'coffee' || 'cafe' => FontAwesomeIcons.mugHot,
      'fastfood' || 'burger' => FontAwesomeIcons.burger,
      'pizza' => FontAwesomeIcons.pizzaSlice,
      'shopping_cart' || 'groceries' => FontAwesomeIcons.cartShopping,
      'directions_car' || 'transport' || 'car' => FontAwesomeIcons.car,
      'directions_bus' || 'bus' || 'transit' => FontAwesomeIcons.bus,
      'local_gas_station' || 'fuel' || 'gas' => FontAwesomeIcons.gasPump,
      'home' || 'rent' || 'housing' => FontAwesomeIcons.house,
      'receipt_long' || 'bills' || 'utilities' => FontAwesomeIcons.receipt,
      'bolt' || 'electricity' => FontAwesomeIcons.bolt,
      'phone_android' ||
      'phone' ||
      'mobile' => FontAwesomeIcons.mobileScreenButton,
      'shopping_bag' || 'shopping' => FontAwesomeIcons.bagShopping,
      'medical_services' || 'health' => FontAwesomeIcons.heartPulse,
      'fitness_center' || 'fitness' || 'gym' => FontAwesomeIcons.dumbbell,
      'movie' || 'entertainment' => FontAwesomeIcons.film,
      'flight' || 'travel' => FontAwesomeIcons.plane,
      'school' || 'education' => FontAwesomeIcons.graduationCap,
      'pets' || 'pet' => FontAwesomeIcons.paw,
      'payments' || 'salary' => FontAwesomeIcons.moneyBillWave,
      'work' || 'freelance' => FontAwesomeIcons.briefcase,
      'trending_up' || 'investment' => FontAwesomeIcons.chartLine,
      'savings' || 'piggy' => FontAwesomeIcons.piggyBank,
      'account_balance_wallet' || 'wallet' => FontAwesomeIcons.wallet,
      'card_giftcard' || 'gift' => FontAwesomeIcons.gift,
      'swap_horiz' || 'transfer' => FontAwesomeIcons.arrowRightArrowLeft,
      _ => fallback ?? FontAwesomeIcons.tag,
    };
  }

  /// Returns a rendered [FaIcon] widget for [iconId].
  static Widget buildFaIcon(
    String? iconId, {
    double? size,
    Color? color,
    FaIconData? fallback,
  }) {
    return FaIcon(
      resolveIcon(iconId, fallback: fallback),
      size: size,
      color: color,
    );
  }
}
