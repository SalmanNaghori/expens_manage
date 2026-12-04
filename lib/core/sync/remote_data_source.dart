/// Abstract remote sync data source interface for v2 cloud synchronization.
///
/// No concrete implementation exists in v1 (offline-first). Registered behind
/// interfaces in `GetIt` so v2 cloud sync is a DI swap only.
abstract interface class RemoteDataSource {
  /// Pushes a batch of outbox items to the remote backend.
  Future<void> pushOutboxBatch(List<Map<String, Object?>> items);

  /// Pulls remote changes updated after [sinceUtc].
  Future<List<Map<String, Object?>>> pullChangesSince(DateTime? sinceUtc);
}
