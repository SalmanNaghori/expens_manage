import 'package:expens_manage/features/profiles/domain/entities/profile.dart';

/// Contract for persisting and querying financial [Profile]s.
abstract interface class ProfileRepository {
  /// Returns all active (non-deleted) profiles.
  Future<List<Profile>> getAll({bool includeDeleted = false});

  /// Returns a profile by [uid], or `null` if not found.
  Future<Profile?> getByUid(String uid);

  /// Creates or updates [profile] locally and enqueues a sync outbox item.
  Future<Profile> save(Profile profile);

  /// Soft-deletes the profile identified by [uid].
  Future<void> delete(String uid);
}
