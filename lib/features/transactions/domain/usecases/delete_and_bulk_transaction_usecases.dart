import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';

/// Soft-deletes a transaction (and its paired transfer leg if applicable).
class DeleteTransactionUseCase {
  /// Creates a [DeleteTransactionUseCase].
  const DeleteTransactionUseCase(this._transactionRepository);

  final TransactionRepository _transactionRepository;

  /// Soft-deletes [transaction] and its paired leg when present.
  Future<void> call(TransactionEntry transaction) async {
    await _transactionRepository.delete(transaction.uid);
    final pairUid = transaction.transferPairUid;
    if (pairUid != null && pairUid.isNotEmpty) {
      final partner = await _transactionRepository.getByUid(pairUid);
      if (partner != null) {
        await _transactionRepository.delete(pairUid);
      }
    }
  }
}

/// Restores a soft-deleted transaction (used for swipe-delete undo).
class RestoreTransactionUseCase {
  /// Creates a [RestoreTransactionUseCase].
  const RestoreTransactionUseCase(this._transactionRepository);

  final TransactionRepository _transactionRepository;

  /// Re-saves [transaction] with `deletedAt = null` (plus its paired leg).
  Future<void> call(
    TransactionEntry transaction, {
    TransactionEntry? pairedPartner,
  }) async {
    final restored = TransactionEntry(
      uid: transaction.uid,
      userId: transaction.userId,
      createdAt: transaction.createdAt,
      updatedAt: transaction.updatedAt,
      syncStatus: transaction.syncStatus,
      version: transaction.version,
      deviceId: transaction.deviceId,
      accountUid: transaction.accountUid,
      toAccountUid: transaction.toAccountUid,
      categoryUid: transaction.categoryUid,
      type: transaction.type,
      amountMinor: transaction.amountMinor,
      payee: transaction.payee,
      note: transaction.note,
      dateUtc: transaction.dateUtc,
      dedupeHash: transaction.dedupeHash,
      importBatchUid: transaction.importBatchUid,
      transferPairUid: transaction.transferPairUid,
    );
    await _transactionRepository.save(restored);

    if (pairedPartner != null) {
      await call(pairedPartner);
    }
  }
}

/// Bulk-deletes or bulk-updates a set of selected transactions.
class BulkTransactionsUseCase {
  /// Creates a [BulkTransactionsUseCase].
  const BulkTransactionsUseCase(this._transactionRepository);

  final TransactionRepository _transactionRepository;

  /// Soft-deletes all [transactions] (and any paired transfer legs).
  Future<void> deleteAll(List<TransactionEntry> transactions) async {
    final deleteUseCase = DeleteTransactionUseCase(_transactionRepository);
    for (final tx in transactions) {
      await deleteUseCase(tx);
    }
  }

  /// Updates the [categoryUid] for all [transactions].
  Future<void> updateCategory({
    required List<TransactionEntry> transactions,
    required String categoryUid,
  }) async {
    for (final tx in transactions) {
      await _transactionRepository.save(tx.copyWith(categoryUid: categoryUid));
    }
  }
}
