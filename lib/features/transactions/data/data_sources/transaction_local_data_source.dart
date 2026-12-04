import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/transactions/data/models/transaction_ob.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/objectbox.g.dart' hide StorageException;

/// Local ObjectBox data source for [TransactionEntry] records.
abstract interface class TransactionLocalDataSource {
  /// Returns all non-deleted transactions ordered newest-first.
  Future<List<TransactionEntry>> getAll();

  /// Returns a transaction by [uid], optionally including soft-deleted ones.
  Future<TransactionEntry?> getByUid(String uid, {bool includeDeleted = false});

  /// Inserts or updates [transaction] in ObjectBox.
  Future<TransactionEntry> put(TransactionEntry transaction);
}

/// ObjectBox-backed [TransactionLocalDataSource].
class ObjectBoxTransactionLocalDataSource
    implements TransactionLocalDataSource {
  /// Creates an [ObjectBoxTransactionLocalDataSource].
  ObjectBoxTransactionLocalDataSource(this._box);

  final Box<TransactionOb> _box;

  @override
  Future<List<TransactionEntry>> getAll() async {
    try {
      final query = _box
          .query(TransactionOb_.deletedAtMs.isNull())
          .order(TransactionOb_.dateMs, flags: Order.descending)
          .build();
      try {
        return query.find().map((TransactionOb ob) => ob.toDomain()).toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException('Failed to load transactions.', cause: error);
    }
  }

  @override
  Future<TransactionEntry?> getByUid(
    String uid, {
    bool includeDeleted = false,
  }) async {
    try {
      final existing = _findObByUid(uid);
      if (existing == null) {
        return null;
      }
      if (!includeDeleted && existing.deletedAtMs != null) {
        return null;
      }
      return existing.toDomain();
    } catch (error) {
      throw StorageException('Failed to read transaction $uid.', cause: error);
    }
  }

  @override
  Future<TransactionEntry> put(TransactionEntry transaction) async {
    try {
      final existing = _findObByUid(transaction.uid);
      final ob = TransactionOb.fromDomain(
        transaction,
        existingId: existing?.id ?? 0,
      );
      _box.put(ob);
      return ob.toDomain();
    } catch (error) {
      throw StorageException('Failed to save transaction.', cause: error);
    }
  }

  TransactionOb? _findObByUid(String uid) {
    final query = _box.query(TransactionOb_.uid.equals(uid)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }
}
