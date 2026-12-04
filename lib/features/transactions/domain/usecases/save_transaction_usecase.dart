import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';

/// Saves an income, expense, or paired transfer [TransactionEntry].
///
/// For transfers, creates two paired entries linked via `transferPairUid`:
/// - Outgoing leg on `accountUid` (`toAccountUid = destinationAccountUid`)
/// - Incoming leg on `destinationAccountUid` (`toAccountUid = null`)
class SaveTransactionUseCase {
  /// Creates a [SaveTransactionUseCase].
  const SaveTransactionUseCase({
    required TransactionRepository transactionRepository,
    required DeviceIdProvider deviceIdProvider,
  }) : _transactionRepository = transactionRepository,
       _deviceIdProvider = deviceIdProvider;

  final TransactionRepository _transactionRepository;
  final DeviceIdProvider _deviceIdProvider;

  /// Validates and persists the transaction (or paired transfer legs).
  Future<TransactionEntry> call({
    TransactionEntry? existing,
    required String accountUid,
    String? toAccountUid,
    required String categoryUid,
    required TransactionType type,
    required int amountMinor,
    String payee = '',
    String note = '',
    required DateTime dateUtc,
    List<String> tagUids = const <String>[],
  }) async {
    if (amountMinor <= 0) {
      throw const ValidationException('Amount must be greater than zero.');
    }
    if (accountUid.isEmpty) {
      throw const ValidationException('Please select an account.');
    }
    if (type == TransactionType.transfer) {
      if (toAccountUid == null || toAccountUid.isEmpty) {
        throw const ValidationException(
          'Please select a destination account for transfer.',
        );
      }
      if (toAccountUid == accountUid) {
        throw const ValidationException(
          'Source and destination accounts must be different.',
        );
      }
    }

    final now = AppDateUtils.nowUtc();
    final normalizedDate = AppDateUtils.toUtc(dateUtc);
    final deviceId = await _deviceIdProvider.getDeviceId();

    if (type == TransactionType.transfer) {
      return _savePairedTransfer(
        existing: existing,
        fromAccountUid: accountUid,
        toAccountUid: toAccountUid!,
        categoryUid: categoryUid,
        amountMinor: amountMinor,
        payee: payee.trim(),
        note: note.trim(),
        dateUtc: normalizedDate,
        now: now,
        deviceId: deviceId,
        tagUids: tagUids,
      );
    }

    final entry = existing == null
        ? TransactionEntry(
            uid: UuidUtils.generateV4(),
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: deviceId,
            accountUid: accountUid,
            categoryUid: categoryUid,
            type: type,
            amountMinor: amountMinor,
            payee: payee.trim(),
            note: note.trim(),
            dateUtc: normalizedDate,
            tagUids: tagUids,
          )
        : existing.copyWith(
            accountUid: accountUid,
            categoryUid: categoryUid,
            type: type,
            amountMinor: amountMinor,
            payee: payee.trim(),
            note: note.trim(),
            dateUtc: normalizedDate,
            tagUids: tagUids,
          );

    return _transactionRepository.save(entry);
  }

  Future<TransactionEntry> _savePairedTransfer({
    TransactionEntry? existing,
    required String fromAccountUid,
    required String toAccountUid,
    required String categoryUid,
    required int amountMinor,
    required String payee,
    required String note,
    required DateTime dateUtc,
    required DateTime now,
    required String deviceId,
    List<String> tagUids = const <String>[],
  }) async {
    if (existing != null && existing.transferPairUid != null) {
      final partner = await _transactionRepository.getByUid(
        existing.transferPairUid!,
      );
      final updatedPrimary = existing.copyWith(
        accountUid: fromAccountUid,
        toAccountUid: existing.toAccountUid != null ? toAccountUid : null,
        categoryUid: categoryUid,
        amountMinor: amountMinor,
        payee: payee,
        note: note,
        dateUtc: dateUtc,
        tagUids: tagUids,
      );
      final savedPrimary = await _transactionRepository.save(updatedPrimary);

      if (partner != null) {
        final updatedPartner = partner.copyWith(
          accountUid: existing.toAccountUid != null
              ? toAccountUid
              : fromAccountUid,
          toAccountUid: partner.toAccountUid != null ? toAccountUid : null,
          categoryUid: categoryUid,
          amountMinor: amountMinor,
          payee: payee,
          note: note,
          dateUtc: dateUtc,
        );
        await _transactionRepository.save(updatedPartner);
      }
      return savedPrimary;
    }

    final outgoingUid = UuidUtils.generateV4();
    final incomingUid = UuidUtils.generateV4();

    final outgoing = TransactionEntry(
      uid: outgoingUid,
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: deviceId,
      accountUid: fromAccountUid,
      toAccountUid: toAccountUid,
      categoryUid: categoryUid,
      type: TransactionType.transfer,
      amountMinor: amountMinor,
      payee: payee,
      note: note,
      dateUtc: dateUtc,
      transferPairUid: incomingUid,
    );

    final incoming = TransactionEntry(
      uid: incomingUid,
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: deviceId,
      accountUid: toAccountUid,
      categoryUid: categoryUid,
      type: TransactionType.transfer,
      amountMinor: amountMinor,
      payee: payee,
      note: note,
      dateUtc: dateUtc,
      transferPairUid: outgoingUid,
    );

    final savedOutgoing = await _transactionRepository.save(outgoing);
    await _transactionRepository.save(incoming);
    return savedOutgoing;
  }
}
