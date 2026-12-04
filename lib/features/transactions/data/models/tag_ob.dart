import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox entity for a transaction Tag.
@Entity()
class TagOb {
  /// Creates a [TagOb].
  TagOb({
    this.id = 0,
    required this.uid,
    this.userId,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncStatus,
    required this.version,
    required this.deviceId,
    this.profileUid = '',
    required this.name,
    required this.colorValue,
  });

  /// Maps a domain [Tag] to an ObjectBox [TagOb].
  factory TagOb.fromDomain(Tag tag, {int existingId = 0}) {
    return TagOb(
      id: existingId,
      uid: tag.uid,
      userId: tag.userId,
      createdAtMs: tag.createdAt.millisecondsSinceEpoch,
      updatedAtMs: tag.updatedAt.millisecondsSinceEpoch,
      deletedAtMs: tag.deletedAt?.millisecondsSinceEpoch,
      syncStatus: tag.syncStatus.name,
      version: tag.version,
      deviceId: tag.deviceId,
      profileUid: tag.profileUid,
      name: tag.name,
      colorValue: tag.colorValue,
    );
  }

  /// Converts this ObjectBox row to a domain [Tag].
  Tag toDomain() {
    return Tag(
      uid: uid,
      userId: userId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMs, isUtc: true),
      deletedAt: deletedAtMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(deletedAtMs!, isUtc: true),
      syncStatus: SyncStatus.fromString(syncStatus),
      version: version,
      deviceId: deviceId,
      profileUid: profileUid,
      name: name,
      colorValue: colorValue,
    );
  }

  @Id()
  int id;

  @Unique()
  String uid;

  String? userId;
  int createdAtMs;
  int updatedAtMs;
  int? deletedAtMs;
  String syncStatus;
  int version;
  String deviceId;

  String profileUid;
  String name;
  int colorValue;
}
