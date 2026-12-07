import 'package:objectbox/objectbox.dart';

/// Legacy ObjectBox entity retained for backward schema compatibility with
/// existing local databases. Tags are no longer exposed in the UI or domain.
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
