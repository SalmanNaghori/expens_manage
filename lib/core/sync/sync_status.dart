/// Synchronization state of a locally persisted entity.
enum SyncStatus {
  pending,
  synced,
  conflict;

  /// Converts a persisted string value back to [SyncStatus].
  static SyncStatus fromString(String value) {
    return switch (value) {
      'synced' => SyncStatus.synced,
      'conflict' => SyncStatus.conflict,
      _ => SyncStatus.pending,
    };
  }
}

/// Outbox mutation operation recorded in `SyncQueueItem`.
enum SyncOperation {
  create,
  update,
  delete;

  /// Converts a persisted string value back to [SyncOperation].
  static SyncOperation fromString(String value) {
    return switch (value) {
      'update' => SyncOperation.update,
      'delete' => SyncOperation.delete,
      _ => SyncOperation.create,
    };
  }
}
