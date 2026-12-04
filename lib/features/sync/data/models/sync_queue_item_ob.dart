import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/sync/domain/entities/sync_queue_item.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox persistence model for [SyncQueueItem].
@Entity()
class SyncQueueItemOb {
  /// Creates a [SyncQueueItemOb].
  SyncQueueItemOb({
    this.id = 0,
    required this.uid,
    this.userId,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncStatus,
    required this.version,
    required this.deviceId,
    required this.entityType,
    required this.entityUid,
    required this.operation,
    required this.payloadJson,
    this.retryCount = 0,
    this.lastError,
  });

  /// Maps a domain [SyncQueueItem] into a [SyncQueueItemOb].
  factory SyncQueueItemOb.fromDomain(SyncQueueItem domain) {
    return SyncQueueItemOb(
      uid: domain.uid,
      userId: domain.userId,
      createdAtMs: domain.createdAt.toUtc().millisecondsSinceEpoch,
      updatedAtMs: domain.updatedAt.toUtc().millisecondsSinceEpoch,
      deletedAtMs: domain.deletedAt?.toUtc().millisecondsSinceEpoch,
      syncStatus: domain.syncStatus.name,
      version: domain.version,
      deviceId: domain.deviceId,
      entityType: domain.entityType,
      entityUid: domain.entityUid,
      operation: domain.operation.name,
      payloadJson: domain.payloadJson,
      retryCount: domain.retryCount,
      lastError: domain.lastError,
    );
  }

  /// ObjectBox internal row ID.
  @Id()
  int id;

  /// Globally unique UUID v4.
  @Unique()
  String uid;

  String? userId;
  int createdAtMs;
  int updatedAtMs;
  int? deletedAtMs;

  @Index()
  String syncStatus;

  int version;
  String deviceId;

  String entityType;

  @Index()
  String entityUid;

  String operation;
  String payloadJson;
  int retryCount;
  String? lastError;

  /// Converts this ObjectBox model to a domain [SyncQueueItem].
  SyncQueueItem toDomain() {
    return SyncQueueItem(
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
      entityType: entityType,
      entityUid: entityUid,
      operation: SyncOperation.fromString(operation),
      payloadJson: payloadJson,
      retryCount: retryCount,
      lastError: lastError,
    );
  }
}
