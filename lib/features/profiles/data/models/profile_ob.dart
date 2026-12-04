import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/profiles/domain/entities/profile.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox entity for [Profile].
@Entity()
class ProfileOb {
  /// Creates a [ProfileOb].
  ProfileOb({
    this.id = 0,
    required this.uid,
    this.userId,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncStatus,
    required this.version,
    required this.deviceId,
    required this.name,
    required this.type,
    required this.mainCurrency,
    required this.colorValue,
  });

  /// Maps a domain [Profile] into a [ProfileOb].
  factory ProfileOb.fromDomain(Profile domain, {int existingId = 0}) {
    return ProfileOb(
      id: existingId,
      uid: domain.uid,
      userId: domain.userId,
      createdAtMs: domain.createdAt.toUtc().millisecondsSinceEpoch,
      updatedAtMs: domain.updatedAt.toUtc().millisecondsSinceEpoch,
      deletedAtMs: domain.deletedAt?.toUtc().millisecondsSinceEpoch,
      syncStatus: domain.syncStatus.name,
      version: domain.version,
      deviceId: domain.deviceId,
      name: domain.name,
      type: domain.type.name,
      mainCurrency: domain.mainCurrency,
      colorValue: domain.colorValue,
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

  String name;
  String type;
  String mainCurrency;
  int colorValue;

  /// Converts this ObjectBox record into a domain [Profile].
  Profile toDomain() {
    return Profile(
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
      name: name,
      type: ProfileType.fromString(type),
      mainCurrency: mainCurrency,
      colorValue: colorValue,
    );
  }
}
