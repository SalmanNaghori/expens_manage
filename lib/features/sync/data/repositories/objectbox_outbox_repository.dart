import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/sync/data/models/sync_queue_item_ob.dart';
import 'package:expens_manage/features/sync/domain/entities/sync_queue_item.dart';
import 'package:expens_manage/features/sync/domain/repositories/outbox_repository.dart';
import 'package:expens_manage/objectbox.g.dart' hide StorageException;

/// ObjectBox implementation of [OutboxRepository].
class ObjectBoxOutboxRepository implements OutboxRepository {
  /// Creates an [ObjectBoxOutboxRepository].
  ObjectBoxOutboxRepository(this._box);

  final Box<SyncQueueItemOb> _box;

  @override
  Future<void> enqueue(SyncQueueItem item) async {
    try {
      // Prevent duplicate pending outbox rows for the same entity or UID
      // during repeated offline edits or sync retries.
      final byUidQuery = _box
          .query(SyncQueueItemOb_.uid.equals(item.uid))
          .build();
      SyncQueueItemOb? existingByUid;
      try {
        existingByUid = byUidQuery.findFirst();
      } finally {
        byUidQuery.close();
      }

      if (existingByUid != null) {
        final ob = SyncQueueItemOb.fromDomain(item)..id = existingByUid.id;
        _box.put(ob);
        return;
      }

      final pendingEntityQuery = _box
          .query(
            SyncQueueItemOb_.entityType.equals(item.entityType) &
                SyncQueueItemOb_.entityUid.equals(item.entityUid) &
                SyncQueueItemOb_.syncStatus.equals(SyncStatus.pending.name),
          )
          .build();
      SyncQueueItemOb? existingPending;
      try {
        existingPending = pendingEntityQuery.findFirst();
      } finally {
        pendingEntityQuery.close();
      }

      if (existingPending != null) {
        // Coalesce repeated offline mutations while preserving delete semantics
        // if an un-synced create/update is deleted before sync.
        final mergedOperation =
            existingPending.operation == SyncOperation.create.name &&
                item.operation == SyncOperation.update
            ? SyncOperation.create.name
            : item.operation.name;
        existingPending
          ..operation = mergedOperation
          ..payloadJson = item.payloadJson
          ..version = item.version
          ..deviceId = item.deviceId
          ..updatedAtMs = item.updatedAt.toUtc().millisecondsSinceEpoch
          ..deletedAtMs = item.deletedAt?.toUtc().millisecondsSinceEpoch;
        _box.put(existingPending);
        return;
      }

      _box.put(SyncQueueItemOb.fromDomain(item));
    } catch (error) {
      throw StorageException('Failed to enqueue outbox item.', cause: error);
    }
  }

  @override
  Future<List<SyncQueueItem>> getPending() async {
    try {
      final query = _box
          .query(SyncQueueItemOb_.syncStatus.equals(SyncStatus.pending.name))
          .order(SyncQueueItemOb_.createdAtMs)
          .build();
      try {
        return query.find().map((SyncQueueItemOb ob) => ob.toDomain()).toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException(
        'Failed to read pending outbox items.',
        cause: error,
      );
    }
  }

  @override
  Future<void> markSynced(String uid) async {
    try {
      final query = _box.query(SyncQueueItemOb_.uid.equals(uid)).build();
      try {
        final existing = query.findFirst();
        if (existing == null) {
          throw NotFoundException('Outbox item $uid not found.');
        }
        existing
          ..syncStatus = SyncStatus.synced.name
          ..updatedAtMs = AppDateUtils.nowUtc().millisecondsSinceEpoch;
        _box.put(existing);
      } finally {
        query.close();
      }
    } on AppException {
      rethrow;
    } catch (error) {
      throw StorageException(
        'Failed to mark outbox item synced.',
        cause: error,
      );
    }
  }
}
