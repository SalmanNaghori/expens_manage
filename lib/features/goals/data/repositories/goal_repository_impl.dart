import 'package:expens_manage/core/data/base_local_repository.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/goals/data/data_sources/goal_local_data_source.dart';
import 'package:expens_manage/features/goals/domain/entities/goal.dart';
import 'package:expens_manage/features/goals/domain/entities/goal_contribution.dart';
import 'package:expens_manage/features/goals/domain/repositories/goal_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';

/// Offline-first [GoalRepository] backed by ObjectBox and the sync outbox.
class GoalRepositoryImpl extends BaseLocalRepository<Goal>
    implements GoalRepository {
  /// Creates a [GoalRepositoryImpl].
  const GoalRepositoryImpl({
    required GoalLocalDataSource localDataSource,
    ProfileScope? profileScope,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _localDataSource = localDataSource,
       _profileScope = profileScope;

  final GoalLocalDataSource _localDataSource;
  final ProfileScope? _profileScope;

  @override
  String get entityType => 'goal';

  @override
  Future<List<Goal>> getAll() async {
    final list = await _localDataSource.getAll();
    final activeUid = _profileScope?.activeProfileUid;
    if (activeUid == null || activeUid.isEmpty) {
      return list;
    }
    return list
        .where((Goal g) => g.profileUid == activeUid || g.profileUid.isEmpty)
        .toList();
  }

  @override
  Future<Goal?> getByUid(String uid) => _localDataSource.getByUid(uid);

  @override
  Future<Goal> save(Goal goal) {
    final activeUid = _profileScope?.activeProfileUid ?? '';
    final scoped = goal.profileUid.isEmpty && activeUid.isNotEmpty
        ? goal.copyWith(profileUid: activeUid)
        : goal;
    return saveWithOutbox(scoped);
  }

  @override
  Future<void> delete(String uid) => softDeleteWithOutbox(uid);

  @override
  Future<Goal?> findLocalByUid(String uid) =>
      _localDataSource.getByUid(uid, includeDeleted: true);

  @override
  Future<Goal> persistLocal(Goal entity) => _localDataSource.put(entity);

  @override
  Map<String, Object?> toJsonMap(Goal entity) => entity.toJson();

  @override
  Goal copyWithSyncMetadata(
    Goal entity, {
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

/// Offline-first [GoalContributionRepository] backed by ObjectBox and outbox.
class GoalContributionRepositoryImpl
    extends BaseLocalRepository<GoalContribution>
    implements GoalContributionRepository {
  /// Creates a [GoalContributionRepositoryImpl].
  const GoalContributionRepositoryImpl({
    required GoalContributionLocalDataSource localDataSource,
    ProfileScope? profileScope,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _localDataSource = localDataSource,
       _profileScope = profileScope;

  final GoalContributionLocalDataSource _localDataSource;
  final ProfileScope? _profileScope;

  @override
  String get entityType => 'goal_contribution';

  @override
  Future<List<GoalContribution>> getByGoalUid(String goalUid) async {
    final list = await _localDataSource.getByGoalUid(goalUid);
    final activeUid = _profileScope?.activeProfileUid;
    if (activeUid == null || activeUid.isEmpty) {
      return list;
    }
    return list
        .where(
          (GoalContribution c) =>
              c.profileUid == activeUid || c.profileUid.isEmpty,
        )
        .toList();
  }

  @override
  Future<GoalContribution> save(GoalContribution contribution) {
    final activeUid = _profileScope?.activeProfileUid ?? '';
    final scoped = contribution.profileUid.isEmpty && activeUid.isNotEmpty
        ? contribution.copyWith(profileUid: activeUid)
        : contribution;
    return saveWithOutbox(scoped);
  }

  @override
  Future<void> delete(String uid) => softDeleteWithOutbox(uid);

  @override
  Future<GoalContribution?> findLocalByUid(String uid) =>
      _localDataSource.getByUid(uid, includeDeleted: true);

  @override
  Future<GoalContribution> persistLocal(GoalContribution entity) =>
      _localDataSource.put(entity);

  @override
  Map<String, Object?> toJsonMap(GoalContribution entity) => entity.toJson();

  @override
  GoalContribution copyWithSyncMetadata(
    GoalContribution entity, {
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
