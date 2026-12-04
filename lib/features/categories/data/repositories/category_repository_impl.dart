import 'package:expens_manage/core/data/base_local_repository.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/categories/data/data_sources/category_local_data_source.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';

/// Offline-first [CategoryRepository] backed by ObjectBox and the sync outbox.
class CategoryRepositoryImpl extends BaseLocalRepository<Category>
    implements CategoryRepository {
  /// Creates a [CategoryRepositoryImpl].
  const CategoryRepositoryImpl({
    required CategoryLocalDataSource localDataSource,
    ProfileScope? profileScope,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _localDataSource = localDataSource,
       _profileScope = profileScope;

  final CategoryLocalDataSource _localDataSource;
  final ProfileScope? _profileScope;

  @override
  String get entityType => 'category';

  @override
  Future<List<Category>> getAll() async {
    final list = await _localDataSource.getAll();
    final activeUid = _profileScope?.activeProfileUid;
    if (activeUid == null || activeUid.isEmpty) {
      return list;
    }
    return list
        .where(
          (Category c) => c.profileUid == activeUid || c.profileUid.isEmpty,
        )
        .toList();
  }

  @override
  Future<Category?> getByUid(String uid) => _localDataSource.getByUid(uid);

  @override
  Future<Category> save(Category category) {
    final activeUid = _profileScope?.activeProfileUid ?? '';
    final scoped = category.profileUid.isEmpty && activeUid.isNotEmpty
        ? category.copyWith(profileUid: activeUid)
        : category;
    return saveWithOutbox(scoped);
  }

  @override
  Future<void> delete(String uid) async {
    await softDeleteWithOutbox(uid);
  }

  @override
  Future<Category?> findLocalByUid(String uid) =>
      _localDataSource.getByUid(uid, includeDeleted: true);

  @override
  Future<Category> persistLocal(Category entity) =>
      _localDataSource.put(entity);

  @override
  Map<String, Object?> toJsonMap(Category entity) => entity.toJson();

  @override
  Category copyWithSyncMetadata(
    Category entity, {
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
