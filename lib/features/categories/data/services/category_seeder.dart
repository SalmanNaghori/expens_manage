import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Seeds default income and expense categories on first launch.
class CategorySeeder {
  /// Creates a [CategorySeeder].
  const CategorySeeder({
    required CategoryRepository categoryRepository,
    required SharedPreferences preferences,
    required DeviceIdProvider deviceIdProvider,
    required Talker talker,
  }) : _categoryRepository = categoryRepository,
       _preferences = preferences,
       _deviceIdProvider = deviceIdProvider,
       _talker = talker;

  static const String _seededKey = 'expens_manage_categories_seeded_v1';

  final CategoryRepository _categoryRepository;
  final SharedPreferences _preferences;
  final DeviceIdProvider _deviceIdProvider;
  final Talker _talker;

  /// Seeds default categories once if not already seeded.
  Future<void> seedIfNeeded() async {
    if (_preferences.getBool(_seededKey) ?? false) {
      return;
    }

    final existing = await _categoryRepository.getAll();
    if (existing.isNotEmpty) {
      await _preferences.setBool(_seededKey, true);
      return;
    }

    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();
    final defaults = _buildDefaults(now: now, deviceId: deviceId);

    for (final category in defaults) {
      await _categoryRepository.save(category);
    }

    await _preferences.setBool(_seededKey, true);
    _talker.info('Seeded ${defaults.length} default categories');
  }

  List<Category> _buildDefaults({
    required DateTime now,
    required String deviceId,
  }) {
    Category make({
      required String name,
      required CategoryType type,
      required String iconName,
      required int colorValue,
      List<String> keywords = const <String>[],
    }) {
      return Category(
        uid: UuidUtils.generateV4(),
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
        version: 1,
        deviceId: deviceId,
        name: name,
        type: type,
        iconName: iconName,
        colorValue: colorValue,
        isDefault: true,
        keywords: keywords,
      );
    }

    return <Category>[
      make(
        name: 'Food & Dining',
        type: CategoryType.expense,
        iconName: 'restaurant',
        colorValue: 0xFFE57373,
        keywords: <String>['swiggy', 'zomato', 'restaurant', 'cafe', 'coffee'],
      ),
      make(
        name: 'Groceries',
        type: CategoryType.expense,
        iconName: 'shopping_cart',
        colorValue: 0xFF81C784,
        keywords: <String>['grocery', 'supermarket', 'mart', 'blinkit'],
      ),
      make(
        name: 'Transport',
        type: CategoryType.expense,
        iconName: 'directions_car',
        colorValue: 0xFF64B5F6,
        keywords: <String>['uber', 'ola', 'fuel', 'petrol', 'metro'],
      ),
      make(
        name: 'Bills & Utilities',
        type: CategoryType.expense,
        iconName: 'receipt_long',
        colorValue: 0xFFFFB74D,
        keywords: <String>['electric', 'water', 'internet', 'mobile', 'bill'],
      ),
      make(
        name: 'Shopping',
        type: CategoryType.expense,
        iconName: 'shopping_bag',
        colorValue: 0xFFBA68C8,
        keywords: <String>['amazon', 'flipkart', 'store', 'mall'],
      ),
      make(
        name: 'Health',
        type: CategoryType.expense,
        iconName: 'medical_services',
        colorValue: 0xFF4DB6AC,
        keywords: <String>['pharmacy', 'hospital', 'clinic', 'doctor'],
      ),
      make(
        name: 'Loan EMI',
        type: CategoryType.expense,
        iconName: 'account_balance',
        colorValue: 0xFF7986CB,
        keywords: <String>['emi', 'loan'],
      ),
      make(
        name: 'Other Expense',
        type: CategoryType.expense,
        iconName: 'category',
        colorValue: 0xFF90A4AE,
      ),
      make(
        name: 'Salary',
        type: CategoryType.income,
        iconName: 'payments',
        colorValue: 0xFF4CAF50,
        keywords: <String>['salary', 'payroll'],
      ),
      make(
        name: 'Interest & Dividends',
        type: CategoryType.income,
        iconName: 'trending_up',
        colorValue: 0xFF26A69A,
        keywords: <String>['interest', 'dividend'],
      ),
      make(
        name: 'Other Income',
        type: CategoryType.income,
        iconName: 'attach_money',
        colorValue: 0xFF66BB6A,
      ),
    ];
  }
}
