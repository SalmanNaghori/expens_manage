import 'package:expens_manage/core/data/base_local_repository.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/accounts/data/data_sources/account_local_data_source.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';

/// Offline-first [AccountRepository] backed by ObjectBox and the sync outbox.
class AccountRepositoryImpl extends BaseLocalRepository<Account>
    implements AccountRepository {
  /// Creates an [AccountRepositoryImpl].
  const AccountRepositoryImpl({
    required AccountLocalDataSource localDataSource,
    ProfileScope? profileScope,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _localDataSource = localDataSource,
       _profileScope = profileScope;

  final AccountLocalDataSource _localDataSource;
  final ProfileScope? _profileScope;

  @override
  String get entityType => 'account';

  @override
  Future<List<Account>> getAll({bool includeArchived = false}) async {
    final list = await _localDataSource.getAll(
      includeArchived: includeArchived,
    );
    final activeUid = _profileScope?.activeProfileUid;
    if (activeUid == null || activeUid.isEmpty) {
      return list;
    }
    return list
        .where((Account a) => a.profileUid == activeUid || a.profileUid.isEmpty)
        .toList();
  }

  @override
  Future<Account?> getByUid(String uid) => _localDataSource.getByUid(uid);

  @override
  Future<Account> save(Account account) {
    final activeUid = _profileScope?.activeProfileUid ?? '';
    final scoped = account.profileUid.isEmpty && activeUid.isNotEmpty
        ? account.copyWith(profileUid: activeUid)
        : account;
    return saveWithOutbox(scoped);
  }

  @override
  Future<void> delete(String uid) async {
    await softDeleteWithOutbox(uid);
  }

  @override
  Future<Account?> findLocalByUid(String uid) =>
      _localDataSource.getByUid(uid, includeDeleted: true);

  @override
  Future<Account> persistLocal(Account entity) => _localDataSource.put(entity);

  @override
  Map<String, Object?> toJsonMap(Account entity) => entity.toJson();

  @override
  Account copyWithSyncMetadata(
    Account entity, {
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
