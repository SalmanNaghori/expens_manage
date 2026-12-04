import 'package:expens_manage/features/sync/domain/entities/sync_queue_item.dart';

/// Contract for persisting and reading outbox [SyncQueueItem] entries.
abstract interface class OutboxRepository {
  /// Enqueues a new [item] in the local outbox.
  Future<void> enqueue(SyncQueueItem item);

  /// Returns all pending outbox items ordered oldest-first.
  Future<List<SyncQueueItem>> getPending();

  /// Marks the outbox item with [uid] as synced.
  Future<void> markSynced(String uid);
}
