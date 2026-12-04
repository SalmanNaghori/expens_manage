import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/import_export/domain/entities/import_batch.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox persistence model for [ImportBatch].
@Entity()
class ImportBatchOb {
  /// Creates an [ImportBatchOb].
  ImportBatchOb({
    this.id = 0,
    required this.uid,
    this.userId,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncStatus,
    required this.version,
    required this.deviceId,
    required this.accountUid,
    this.bankProfileUid,
    required this.fileName,
    required this.fileType,
    required this.importedCount,
    required this.skippedDuplicateCount,
    required this.errorCount,
    required this.importedAtMs,
  });

  /// Maps a domain [ImportBatch] into an [ImportBatchOb].
  factory ImportBatchOb.fromDomain(ImportBatch domain, {int existingId = 0}) {
    return ImportBatchOb(
      id: existingId,
      uid: domain.uid,
      userId: domain.userId,
      createdAtMs: domain.createdAt.toUtc().millisecondsSinceEpoch,
      updatedAtMs: domain.updatedAt.toUtc().millisecondsSinceEpoch,
      deletedAtMs: domain.deletedAt?.toUtc().millisecondsSinceEpoch,
      syncStatus: domain.syncStatus.name,
      version: domain.version,
      deviceId: domain.deviceId,
      accountUid: domain.accountUid,
      bankProfileUid: domain.bankProfileUid,
      fileName: domain.fileName,
      fileType: domain.fileType.name,
      importedCount: domain.importedCount,
      skippedDuplicateCount: domain.skippedDuplicateCount,
      errorCount: domain.errorCount,
      importedAtMs: domain.importedAtUtc.toUtc().millisecondsSinceEpoch,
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

  @Index()
  String accountUid;

  String? bankProfileUid;
  String fileName;
  String fileType;
  int importedCount;
  int skippedDuplicateCount;
  int errorCount;
  int importedAtMs;

  /// Converts this ObjectBox record into a domain [ImportBatch].
  ImportBatch toDomain() {
    return ImportBatch(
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
      accountUid: accountUid,
      bankProfileUid: bankProfileUid,
      fileName: fileName,
      fileType: ImportFileType.fromString(fileType),
      importedCount: importedCount,
      skippedDuplicateCount: skippedDuplicateCount,
      errorCount: errorCount,
      importedAtUtc: DateTime.fromMillisecondsSinceEpoch(
        importedAtMs,
        isUtc: true,
      ),
    );
  }
}
