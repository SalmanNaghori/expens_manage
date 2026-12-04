import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';

/// Outbox queue entry recording a local mutation to be synced in v2.
class SyncQueueItem extends SyncEntity {
  /// Creates a [SyncQueueItem].
  const SyncQueueItem({
    required super.uid,
    super.userId,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    required super.syncStatus,
    required super.version,
    required super.deviceId,
    required this.entityType,
    required this.entityUid,
    required this.operation,
    required this.payloadJson,
    this.retryCount = 0,
    this.lastError,
  });

  /// Logical entity name (for example, `'account'` or `'transaction'`).
  final String entityType;

  /// UUID v4 of the mutated entity.
  final String entityUid;

  /// Mutation operation type (`create`, `update`, `delete`).
  final SyncOperation operation;

  /// Serialized JSON payload of the entity at the time of mutation.
  final String payloadJson;

  /// Number of sync attempts made for this item.
  final int retryCount;

  /// Last error message if a sync attempt failed.
  final String? lastError;

  @override
  List<Object?> get props => <Object?>[
    uid,
    userId,
    createdAt,
    updatedAt,
    deletedAt,
    syncStatus,
    version,
    deviceId,
    entityType,
    entityUid,
    operation,
    payloadJson,
    retryCount,
    lastError,
  ];
}
