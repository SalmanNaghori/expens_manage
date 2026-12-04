import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';

/// Contract for managing [TransactionEntry] persistence.
abstract interface class TransactionRepository {
  /// Returns all non-deleted transactions ordered newest-first.
  Future<List<TransactionEntry>> getAll();

  /// Returns the transaction matching [uid], or `null` if not found.
  Future<TransactionEntry?> getByUid(String uid);

  /// Creates or updates [transaction] and enqueues an outbox item.
  Future<TransactionEntry> save(TransactionEntry transaction);

  /// Soft-deletes the transaction matching [uid] and enqueues a delete item.
  Future<void> delete(String uid);
}
