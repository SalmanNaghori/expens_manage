import 'package:expens_manage/core/data/base_local_repository.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/budgets/data/data_sources/budget_local_data_source.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';

/// Offline-first [BudgetRepository] backed by ObjectBox and the sync outbox.
class BudgetRepositoryImpl extends BaseLocalRepository<Budget>
    implements BudgetRepository {
  /// Creates a [BudgetRepositoryImpl].
  const BudgetRepositoryImpl({
    required BudgetLocalDataSource localDataSource,
    ProfileScope? profileScope,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _localDataSource = localDataSource,
       _profileScope = profileScope;

  final BudgetLocalDataSource _localDataSource;
  final ProfileScope? _profileScope;

  @override
  String get entityType => 'budget';

  @override
  Future<List<Budget>> getAll() async {
    final list = await _localDataSource.getAll();
    final activeUid = _profileScope?.activeProfileUid;
    if (activeUid == null || activeUid.isEmpty) {
      return list;
    }
    return list
        .where((Budget b) => b.profileUid == activeUid || b.profileUid.isEmpty)
        .toList();
  }

  @override
  Future<Budget?> getByUid(String uid) => _localDataSource.getByUid(uid);

  @override
  Future<Budget> save(Budget budget) {
    final activeUid = _profileScope?.activeProfileUid ?? '';
    final scoped = budget.profileUid.isEmpty && activeUid.isNotEmpty
        ? budget.copyWith(profileUid: activeUid)
        : budget;
    return saveWithOutbox(scoped);
  }

  @override
  Future<void> delete(String uid) async {
    await softDeleteWithOutbox(uid);
  }

  @override
  Future<Budget?> findLocalByUid(String uid) =>
      _localDataSource.getByUid(uid, includeDeleted: true);

  @override
  Future<Budget> persistLocal(Budget entity) => _localDataSource.put(entity);

  @override
  Map<String, Object?> toJsonMap(Budget entity) => entity.toJson();

  @override
  Budget copyWithSyncMetadata(
    Budget entity, {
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
