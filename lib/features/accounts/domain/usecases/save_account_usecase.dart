import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';

/// Creates or updates an [Account] after validating required fields.
class SaveAccountUseCase {
  /// Creates a [SaveAccountUseCase].
  const SaveAccountUseCase({
    required AccountRepository accountRepository,
    required DeviceIdProvider deviceIdProvider,
  }) : _accountRepository = accountRepository,
       _deviceIdProvider = deviceIdProvider;

  final AccountRepository _accountRepository;
  final DeviceIdProvider _deviceIdProvider;

  /// Saves a new or edited account.
  Future<Account> call({
    Account? existing,
    required String name,
    required String bankName,
    required AccountType type,
    required String currency,
    required int openingBalanceMinor,
    required int colorValue,
    int accentColorValue = 0,
    String accountNumberLast4 = '',
    int creditLimitMinor = 0,
    int statementDay = 0,
    int dueDay = 0,
    String notes = '',
    bool isArchived = false,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationException('Account name is required.');
    }
    final trimmedCurrency = currency.trim().toUpperCase();
    if (trimmedCurrency.isEmpty) {
      throw const ValidationException('Currency code is required.');
    }

    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();

    final account = existing == null
        ? Account(
            uid: UuidUtils.generateV4(),
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: deviceId,
            name: trimmedName,
            bankName: bankName.trim(),
            type: type,
            currency: trimmedCurrency,
            openingBalanceMinor: openingBalanceMinor,
            colorValue: colorValue,
            accentColorValue: accentColorValue,
            accountNumberLast4: accountNumberLast4.trim(),
            creditLimitMinor: creditLimitMinor,
            statementDay: statementDay,
            dueDay: dueDay,
            notes: notes.trim(),
            isArchived: isArchived,
          )
        : existing.copyWith(
            name: trimmedName,
            bankName: bankName.trim(),
            type: type,
            currency: trimmedCurrency,
            openingBalanceMinor: openingBalanceMinor,
            colorValue: colorValue,
            accentColorValue: accentColorValue,
            accountNumberLast4: accountNumberLast4.trim(),
            creditLimitMinor: creditLimitMinor,
            statementDay: statementDay,
            dueDay: dueDay,
            notes: notes.trim(),
            isArchived: isArchived,
          );

    return _accountRepository.save(account);
  }
}

/// Archives or unarchives an [Account].
class ArchiveAccountUseCase {
  /// Creates an [ArchiveAccountUseCase].
  const ArchiveAccountUseCase(this._accountRepository);

  final AccountRepository _accountRepository;

  /// Sets [isArchived] on [account] and saves it.
  Future<Account> call(Account account, {required bool isArchived}) {
    return _accountRepository.save(account.copyWith(isArchived: isArchived));
  }
}
