import 'package:objectbox/objectbox.dart';

/// ObjectBox entity for a receipt Attachment (Step 14).
@Entity()
class AttachmentOb {
  /// Creates an [AttachmentOb].
  AttachmentOb({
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
    required this.transactionUid,
    required this.filePath,
    this.mimeType = 'image/jpeg',
    this.sizeBytes = 0,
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
  String transactionUid;
  String filePath;
  String mimeType;
  int sizeBytes;
}
