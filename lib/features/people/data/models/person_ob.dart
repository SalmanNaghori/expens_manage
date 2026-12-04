import 'package:objectbox/objectbox.dart';

/// ObjectBox entity for a Person in the Udhar/split ledger (Step 10).
@Entity()
class PersonOb {
  /// Creates a [PersonOb].
  PersonOb({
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
    this.phone = '',
    this.note = '',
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
  String phone;
  String note;
  int colorValue;
}
