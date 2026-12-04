import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Seeds a default Cash account on first launch so quick-add works out of the
/// box.
class AccountSeeder {
  /// Creates an [AccountSeeder].
  const AccountSeeder({
    required AccountRepository accountRepository,
    required SharedPreferences preferences,
    required DeviceIdProvider deviceIdProvider,
    required Talker talker,
  }) : _accountRepository = accountRepository,
       _preferences = preferences,
       _deviceIdProvider = deviceIdProvider,
       _talker = talker;

  static const String _seededKey = 'expens_manage_default_account_seeded_v1';

  final AccountRepository _accountRepository;
  final SharedPreferences _preferences;
  final DeviceIdProvider _deviceIdProvider;
  final Talker _talker;

  /// Seeds a default Cash account once if no accounts exist yet.
  Future<void> seedIfNeeded() async {
    if (_preferences.getBool(_seededKey) ?? false) {
      return;
    }

    final existing = await _accountRepository.getAll(includeArchived: true);
    if (existing.isNotEmpty) {
      await _preferences.setBool(_seededKey, true);
      return;
    }

    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();
    final defaultCurrency =
        _preferences.getString('expens_manage_default_currency') ?? 'INR';

    final cash = Account(
      uid: UuidUtils.generateV4(),
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: deviceId,
      name: 'Cash',
      bankName: 'Wallet',
      type: AccountType.cash,
      currency: defaultCurrency,
      openingBalanceMinor: 0,
      colorValue: AppColors.seed.toARGB32(),
    );

    await _accountRepository.save(cash);
    await _preferences.setBool(_seededKey, true);
    _talker.info('Seeded default Cash account uid=${cash.uid}');
  }
}
