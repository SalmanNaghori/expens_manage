import 'dart:convert';

import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/data_refresh_notifier.dart';
import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/sync/domain/entities/sync_queue_item.dart';
import 'package:expens_manage/features/sync/domain/repositories/outbox_repository.dart';

/// Base helper for offline-first local repositories.
///
/// Every local mutation persists to ObjectBox, marks the entity as
/// [SyncStatus.pending] with an incremented [SyncEntity.version], and enqueues
/// a corresponding [SyncQueueItem] in the outbox.
abstract class BaseLocalRepository<T extends SyncEntity> {
  /// Creates a [BaseLocalRepository].
  const BaseLocalRepository({
    required OutboxRepository outboxRepository,
    required DeviceIdProvider deviceIdProvider,
    DataRefreshNotifier? refreshNotifier,
  }) : _outboxRepository = outboxRepository,
       _deviceIdProvider = deviceIdProvider,
       _refreshNotifier = refreshNotifier;

  final OutboxRepository _outboxRepository;
  final DeviceIdProvider _deviceIdProvider;
  final DataRefreshNotifier? _refreshNotifier;

  /// Logical entity type name recorded on outbox items (e.g. `'account'`).
  String get entityType;

  /// Serializes [entity] to a JSON-compatible map for the outbox payload.
  Map<String, Object?> toJsonMap(T entity);

  /// Persists [entity] to local storage and returns the saved entity.
  Future<T> persistLocal(T entity);

  /// Fetches an active or soft-deleted entity by [uid], or `null` if absent.
  Future<T?> findLocalByUid(String uid);

  /// Returns a copy of [entity] with updated sync metadata.
  T copyWithSyncMetadata(
    T entity, {
    required DateTime updatedAt,
    required DateTime? deletedAt,
    required SyncStatus syncStatus,
    required int version,
    required String deviceId,
  });

  /// Saves [entity] locally (creating or updating) and enqueues an outbox item.
  Future<T> saveWithOutbox(T entity, {bool isNew = false}) async {
    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();
    final existing = isNew ? null : await findLocalByUid(entity.uid);
    final nextVersion = existing == null ? 1 : existing.version + 1;
    final operation = existing == null
        ? SyncOperation.create
        : SyncOperation.update;

    final prepared = copyWithSyncMetadata(
      entity,
      updatedAt: now,
      deletedAt: entity.deletedAt,
      syncStatus: SyncStatus.pending,
      version: nextVersion,
      deviceId: deviceId,
    );

    final saved = await persistLocal(prepared);
    await _enqueueOutbox(
      entity: saved,
      operation: operation,
      now: now,
      deviceId: deviceId,
    );
    (_refreshNotifier ?? DataRefreshNotifier.global)?.notify();
    return saved;
  }

  /// Soft-deletes the entity identified by [uid] and enqueues a `delete` outbox
  /// item. Throws [NotFoundException] if no entity exists for [uid].
  Future<T> softDeleteWithOutbox(String uid) async {
    final existing = await findLocalByUid(uid);
    if (existing == null || existing.isDeleted) {
      throw NotFoundException('$entityType "$uid" not found.');
    }

    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();
    final softDeleted = copyWithSyncMetadata(
      existing,
      updatedAt: now,
      deletedAt: now,
      syncStatus: SyncStatus.pending,
      version: existing.version + 1,
      deviceId: deviceId,
    );

    final saved = await persistLocal(softDeleted);
    await _enqueueOutbox(
      entity: saved,
      operation: SyncOperation.delete,
      now: now,
      deviceId: deviceId,
    );
    (_refreshNotifier ?? DataRefreshNotifier.global)?.notify();
    return saved;
  }

  Future<void> _enqueueOutbox({
    required T entity,
    required SyncOperation operation,
    required DateTime now,
    required String deviceId,
  }) async {
    final item = SyncQueueItem(
      uid: UuidUtils.generateV4(),
      userId: entity.userId,
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: entity.version,
      deviceId: deviceId,
      entityType: entityType,
      entityUid: entity.uid,
      operation: operation,
      payloadJson: jsonEncode(toJsonMap(entity)),
    );
    await _outboxRepository.enqueue(item);
  }
}
