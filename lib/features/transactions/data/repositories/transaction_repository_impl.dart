import 'package:expens_manage/core/data/base_local_repository.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/transactions/data/data_sources/transaction_local_data_source.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';

/// Offline-first [TransactionRepository] backed by ObjectBox and the outbox.
class TransactionRepositoryImpl extends BaseLocalRepository<TransactionEntry>
    implements TransactionRepository {
  /// Creates a [TransactionRepositoryImpl].
  const TransactionRepositoryImpl({
    required TransactionLocalDataSource localDataSource,
    ProfileScope? profileScope,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _localDataSource = localDataSource,
       _profileScope = profileScope;

  final TransactionLocalDataSource _localDataSource;
  final ProfileScope? _profileScope;

  @override
  String get entityType => 'transaction';

  @override
  Future<List<TransactionEntry>> getAll() async {
    final list = await _localDataSource.getAll();
    final activeUid = _profileScope?.activeProfileUid;
    if (activeUid == null || activeUid.isEmpty) {
      return list;
    }
    return list
        .where(
          (TransactionEntry t) =>
              t.profileUid == activeUid || t.profileUid.isEmpty,
        )
        .toList();
  }

  @override
  Future<TransactionEntry?> getByUid(String uid) =>
      _localDataSource.getByUid(uid);

  @override
  Future<TransactionEntry> save(TransactionEntry transaction) {
    final activeUid = _profileScope?.activeProfileUid ?? '';
    final scoped = transaction.profileUid.isEmpty && activeUid.isNotEmpty
        ? transaction.copyWith(profileUid: activeUid)
        : transaction;
    return saveWithOutbox(scoped);
  }

  @override
  Future<void> delete(String uid) async {
    await softDeleteWithOutbox(uid);
  }

  @override
  Future<TransactionEntry?> findLocalByUid(String uid) =>
      _localDataSource.getByUid(uid, includeDeleted: true);

  @override
  Future<TransactionEntry> persistLocal(TransactionEntry entity) =>
      _localDataSource.put(entity);

  @override
  Map<String, Object?> toJsonMap(TransactionEntry entity) => entity.toJson();

  @override
  TransactionEntry copyWithSyncMetadata(
    TransactionEntry entity, {
    required DateTime updatedAt,
    required DateTime? deletedAt,
    required SyncStatus syncStatus,
    required int version,
    required String deviceId,
  }) {
    return entity.copyWith(
      updatedAt: updatedAt,
      deletedAt: deletedAt,
      clearDeletedAt: deletedAt == null,
      syncStatus: syncStatus,
      version: version,
      deviceId: deviceId,
    );
  }
}
