import 'package:expens_manage/core/data/base_local_repository.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/tags/data/data_sources/tag_local_data_source.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:expens_manage/features/tags/domain/repositories/tag_repository.dart';

/// Offline-first [TagRepository] backed by ObjectBox and the sync outbox.
class TagRepositoryImpl extends BaseLocalRepository<Tag>
    implements TagRepository {
  /// Creates a [TagRepositoryImpl].
  const TagRepositoryImpl({
    required TagLocalDataSource localDataSource,
    ProfileScope? profileScope,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _localDataSource = localDataSource,
       _profileScope = profileScope;

  final TagLocalDataSource _localDataSource;
  final ProfileScope? _profileScope;

  @override
  String get entityType => 'tag';

  @override
  Future<List<Tag>> getAll() async {
    final list = await _localDataSource.getAll();
    final activeUid = _profileScope?.activeProfileUid;
    if (activeUid == null || activeUid.isEmpty) {
      return list;
    }
    return list
        .where((Tag t) => t.profileUid == activeUid || t.profileUid.isEmpty)
        .toList();
  }

  @override
  Future<Tag?> getByUid(String uid) => _localDataSource.getByUid(uid);

  @override
  Future<Tag> save(Tag tag) {
    final activeUid = _profileScope?.activeProfileUid ?? '';
    final scoped = tag.profileUid.isEmpty && activeUid.isNotEmpty
        ? tag.copyWith(profileUid: activeUid)
        : tag;
    return saveWithOutbox(scoped);
  }

  @override
  Future<void> delete(String uid) => softDeleteWithOutbox(uid);

  @override
  Future<Tag?> findLocalByUid(String uid) =>
      _localDataSource.getByUid(uid, includeDeleted: true);

  @override
  Future<Tag> persistLocal(Tag entity) => _localDataSource.put(entity);

  @override
  Map<String, Object?> toJsonMap(Tag entity) => entity.toJson();

  @override
  Tag copyWithSyncMetadata(
    Tag entity, {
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
