import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/import_export/domain/entities/import_batch.dart';

/// Contract for managing [ImportBatch] records.
abstract interface class ImportBatchRepository {
  /// Returns all non-deleted import batches ordered newest-first.
  Future<List<ImportBatch>> getAll();

  /// Returns the import batch matching [uid], or `null` if not found.
  Future<ImportBatch?> getByUid(String uid);

  /// Creates or updates [batch] and enqueues an outbox item.
  Future<ImportBatch> save(ImportBatch batch);

  /// Soft-deletes the import batch matching [uid] and enqueues a delete item.
  Future<void> delete(String uid);
}

/// Contract for managing reusable [BankProfile] statement mappings.
abstract interface class BankProfileRepository {
  /// Returns all non-deleted bank profiles.
  Future<List<BankProfile>> getAll();

  /// Returns the bank profile matching [uid], or `null` if not found.
  Future<BankProfile?> getByUid(String uid);

  /// Creates or updates [profile] and enqueues an outbox item.
  Future<BankProfile> save(BankProfile profile);

  /// Soft-deletes the bank profile matching [uid] and enqueues a delete item.
  Future<void> delete(String uid);
}
