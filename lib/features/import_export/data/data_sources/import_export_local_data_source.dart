import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/import_export/data/models/bank_profile_ob.dart';
import 'package:expens_manage/features/import_export/data/models/import_batch_ob.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/import_export/domain/entities/import_batch.dart';
import 'package:expens_manage/objectbox.g.dart' hide StorageException;

/// Local ObjectBox data source for [ImportBatch] and [BankProfile] records.
abstract interface class ImportExportLocalDataSource {
  /// Returns all non-deleted import batches ordered newest-first.
  Future<List<ImportBatch>> getAllBatches();

  /// Returns an import batch by [uid].
  Future<ImportBatch?> getBatchByUid(String uid, {bool includeDeleted = false});

  /// Inserts or updates [batch].
  Future<ImportBatch> putBatch(ImportBatch batch);

  /// Returns all non-deleted bank profiles.
  Future<List<BankProfile>> getAllProfiles();

  /// Returns a bank profile by [uid].
  Future<BankProfile?> getProfileByUid(
    String uid, {
    bool includeDeleted = false,
  });

  /// Inserts or updates [profile].
  Future<BankProfile> putProfile(BankProfile profile);
}

/// ObjectBox-backed [ImportExportLocalDataSource].
class ObjectBoxImportExportLocalDataSource
    implements ImportExportLocalDataSource {
  /// Creates an [ObjectBoxImportExportLocalDataSource].
  ObjectBoxImportExportLocalDataSource({
    required Box<ImportBatchOb> batchBox,
    required Box<BankProfileOb> profileBox,
  }) : _batchBox = batchBox,
       _profileBox = profileBox;

  final Box<ImportBatchOb> _batchBox;
  final Box<BankProfileOb> _profileBox;

  @override
  Future<List<ImportBatch>> getAllBatches() async {
    try {
      final query = _batchBox
          .query(ImportBatchOb_.deletedAtMs.isNull())
          .order(ImportBatchOb_.importedAtMs, flags: Order.descending)
          .build();
      try {
        return query.find().map((ImportBatchOb ob) => ob.toDomain()).toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException('Failed to load import batches.', cause: error);
    }
  }

  @override
  Future<ImportBatch?> getBatchByUid(
    String uid, {
    bool includeDeleted = false,
  }) async {
    try {
      final existing = _findBatchObByUid(uid);
      if (existing == null) {
        return null;
      }
      if (!includeDeleted && existing.deletedAtMs != null) {
        return null;
      }
      return existing.toDomain();
    } catch (error) {
      throw StorageException('Failed to read import batch $uid.', cause: error);
    }
  }

  @override
  Future<ImportBatch> putBatch(ImportBatch batch) async {
    try {
      final existing = _findBatchObByUid(batch.uid);
      final ob = ImportBatchOb.fromDomain(batch, existingId: existing?.id ?? 0);
      _batchBox.put(ob);
      return ob.toDomain();
    } catch (error) {
      throw StorageException('Failed to save import batch.', cause: error);
    }
  }

  @override
  Future<List<BankProfile>> getAllProfiles() async {
    try {
      final query = _profileBox
          .query(BankProfileOb_.deletedAtMs.isNull())
          .order(BankProfileOb_.name)
          .build();
      try {
        return query.find().map((BankProfileOb ob) => ob.toDomain()).toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException('Failed to load bank profiles.', cause: error);
    }
  }

  @override
  Future<BankProfile?> getProfileByUid(
    String uid, {
    bool includeDeleted = false,
  }) async {
    try {
      final existing = _findProfileObByUid(uid);
      if (existing == null) {
        return null;
      }
      if (!includeDeleted && existing.deletedAtMs != null) {
        return null;
      }
      return existing.toDomain();
    } catch (error) {
      throw StorageException('Failed to read bank profile $uid.', cause: error);
    }
  }

  @override
  Future<BankProfile> putProfile(BankProfile profile) async {
    try {
      final existing = _findProfileObByUid(profile.uid);
      final ob = BankProfileOb.fromDomain(
        profile,
        existingId: existing?.id ?? 0,
      );
      _profileBox.put(ob);
      return ob.toDomain();
    } catch (error) {
      throw StorageException('Failed to save bank profile.', cause: error);
    }
  }

  ImportBatchOb? _findBatchObByUid(String uid) {
    final query = _batchBox.query(ImportBatchOb_.uid.equals(uid)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }

  BankProfileOb? _findProfileObByUid(String uid) {
    final query = _profileBox.query(BankProfileOb_.uid.equals(uid)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }
}
