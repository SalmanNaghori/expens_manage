import 'package:expens_manage/core/data/base_local_repository.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/profiles/data/models/profile_ob.dart';
import 'package:expens_manage/features/profiles/domain/entities/profile.dart';
import 'package:expens_manage/features/profiles/domain/repositories/profile_repository.dart';
import 'package:expens_manage/objectbox.g.dart';

/// ObjectBox-backed [ProfileRepository] with outbox sync support.
class ProfileLocalRepository extends BaseLocalRepository<Profile>
    implements ProfileRepository {
  /// Creates a [ProfileLocalRepository].
  ProfileLocalRepository({
    required Box<ProfileOb> box,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _box = box;

  final Box<ProfileOb> _box;

  @override
  String get entityType => 'profile';

  @override
  Map<String, Object?> toJsonMap(Profile entity) => entity.toJson();

  @override
  Future<Profile?> findLocalByUid(String uid) async {
    final query = _box.query(ProfileOb_.uid.equals(uid)).build();
    try {
      return query.findFirst()?.toDomain();
    } finally {
      query.close();
    }
  }

  @override
  Future<Profile> persistLocal(Profile entity) async {
    final query = _box.query(ProfileOb_.uid.equals(entity.uid)).build();
    int existingId = 0;
    try {
      existingId = query.findFirst()?.id ?? 0;
    } finally {
      query.close();
    }
    _box.put(ProfileOb.fromDomain(entity, existingId: existingId));
    return entity;
  }

  @override
  Profile copyWithSyncMetadata(
    Profile entity, {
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

  @override
  Future<List<Profile>> getAll({bool includeDeleted = false}) async {
    final all = _box.getAll().map((ProfileOb ob) => ob.toDomain());
    final filtered = includeDeleted
        ? all.toList()
        : all.where((Profile p) => !p.isDeleted).toList();
    filtered.sort((Profile a, Profile b) => a.createdAt.compareTo(b.createdAt));
    return filtered;
  }

  @override
  Future<Profile?> getByUid(String uid) async {
    final found = await findLocalByUid(uid);
    if (found == null || found.isDeleted) {
      return null;
    }
    return found;
  }

  @override
  Future<Profile> save(Profile profile) => saveWithOutbox(profile);

  @override
  Future<void> delete(String uid) => softDeleteWithOutbox(uid);
}
