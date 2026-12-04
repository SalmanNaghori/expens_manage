import 'package:expens_manage/features/tags/domain/entities/tag.dart';

/// Repository contract for managing [Tag] entities.
abstract interface class TagRepository {
  /// Returns all non-deleted tags in the active profile.
  Future<List<Tag>> getAll();

  /// Returns a tag by [uid], or `null` if not found / deleted.
  Future<Tag?> getByUid(String uid);

  /// Creates or updates [tag].
  Future<Tag> save(Tag tag);

  /// Soft-deletes a tag by [uid] without mutating historical transactions.
  Future<void> delete(String uid);
}
