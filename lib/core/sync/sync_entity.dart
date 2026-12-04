import 'package:equatable/equatable.dart';
import 'package:expens_manage/core/sync/sync_status.dart';

/// Base contract for all cloud-ready, offline-first domain entities.
///
/// Every entity carries a UUID v4 [uid], optional [userId], UTC [createdAt] /
/// [updatedAt] / [deletedAt] timestamps, [syncStatus], monotonically
/// increasing [version], and [deviceId].
abstract class SyncEntity extends Equatable {
  /// Creates a [SyncEntity].
  const SyncEntity({
    required this.uid,
    this.userId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.syncStatus,
    required this.version,
    required this.deviceId,
  });

  /// Globally unique UUID v4 identifier used for all relations.
  final String uid;

  /// Nullable cloud user identifier (populated in v2 when signed in).
  final String? userId;

  /// Creation timestamp in UTC.
  final DateTime createdAt;

  /// Last modification timestamp in UTC.
  final DateTime updatedAt;

  /// Soft-delete timestamp in UTC; `null` while active.
  final DateTime? deletedAt;

  /// Current synchronization status.
  final SyncStatus syncStatus;

  /// Monotonic edit counter incremented on every local mutation.
  final int version;

  /// Device identifier that performed the latest mutation.
  final String deviceId;

  /// Whether this entity has been soft-deleted.
  bool get isDeleted => deletedAt != null;
}
