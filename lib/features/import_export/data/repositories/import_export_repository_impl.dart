import 'package:expens_manage/core/data/base_local_repository.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/import_export/data/data_sources/import_export_local_data_source.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/import_export/domain/entities/import_batch.dart';
import 'package:expens_manage/features/import_export/domain/repositories/import_export_repository.dart';

/// Offline-first [ImportBatchRepository] backed by ObjectBox and the outbox.
class ImportBatchRepositoryImpl extends BaseLocalRepository<ImportBatch>
    implements ImportBatchRepository {
  /// Creates an [ImportBatchRepositoryImpl].
  const ImportBatchRepositoryImpl({
    required ImportExportLocalDataSource localDataSource,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _localDataSource = localDataSource;

  final ImportExportLocalDataSource _localDataSource;

  @override
  String get entityType => 'import_batch';

  @override
  Future<List<ImportBatch>> getAll() => _localDataSource.getAllBatches();

  @override
  Future<ImportBatch?> getByUid(String uid) =>
      _localDataSource.getBatchByUid(uid);

  @override
  Future<ImportBatch> save(ImportBatch batch) => saveWithOutbox(batch);

  @override
  Future<void> delete(String uid) async {
    await softDeleteWithOutbox(uid);
  }

  @override
  Future<ImportBatch?> findLocalByUid(String uid) =>
      _localDataSource.getBatchByUid(uid, includeDeleted: true);

  @override
  Future<ImportBatch> persistLocal(ImportBatch entity) =>
      _localDataSource.putBatch(entity);

  @override
  Map<String, Object?> toJsonMap(ImportBatch entity) => entity.toJson();

  @override
  ImportBatch copyWithSyncMetadata(
    ImportBatch entity, {
    required DateTime updatedAt,
    required DateTime? deletedAt,
    required SyncStatus syncStatus,
    required int version,
    required String deviceId,
  }) {
    return entity.copyWith(
      updatedAt: updatedAt,
      deletedAt: deletedAt,
      syncStatus: syncStatus,
      version: version,
      deviceId: deviceId,
    );
  }
}

/// Offline-first [BankProfileRepository] backed by ObjectBox and the outbox.
class BankProfileRepositoryImpl extends BaseLocalRepository<BankProfile>
    implements BankProfileRepository {
  /// Creates a [BankProfileRepositoryImpl].
  const BankProfileRepositoryImpl({
    required ImportExportLocalDataSource localDataSource,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _localDataSource = localDataSource;

  final ImportExportLocalDataSource _localDataSource;

  @override
  String get entityType => 'bank_profile';

  @override
  Future<List<BankProfile>> getAll() => _localDataSource.getAllProfiles();

  @override
  Future<BankProfile?> getByUid(String uid) =>
      _localDataSource.getProfileByUid(uid);

  @override
  Future<BankProfile> save(BankProfile profile) => saveWithOutbox(profile);

  @override
  Future<void> delete(String uid) async {
    await softDeleteWithOutbox(uid);
  }

  @override
  Future<BankProfile?> findLocalByUid(String uid) =>
      _localDataSource.getProfileByUid(uid, includeDeleted: true);

  @override
  Future<BankProfile> persistLocal(BankProfile entity) =>
      _localDataSource.putProfile(entity);

  @override
  Map<String, Object?> toJsonMap(BankProfile entity) => entity.toJson();

  @override
  BankProfile copyWithSyncMetadata(
    BankProfile entity, {
    required DateTime updatedAt,
    required DateTime? deletedAt,
    required SyncStatus syncStatus,
    required int version,
    required String deviceId,
  }) {
    return entity.copyWith(
      updatedAt: updatedAt,
      deletedAt: deletedAt,
      syncStatus: syncStatus,
      version: version,
      deviceId: deviceId,
    );
  }
}
