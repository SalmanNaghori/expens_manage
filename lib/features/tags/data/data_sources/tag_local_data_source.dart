import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:expens_manage/features/transactions/data/models/tag_ob.dart';
import 'package:expens_manage/objectbox.g.dart' hide StorageException;

/// Local ObjectBox data source for [Tag] records.
abstract interface class TagLocalDataSource {
  /// Returns all non-deleted tags.
  Future<List<Tag>> getAll();

  /// Returns a tag by [uid], optionally including soft-deleted ones.
  Future<Tag?> getByUid(String uid, {bool includeDeleted = false});

  /// Inserts or updates [tag].
  Future<Tag> put(Tag tag);
}

/// ObjectBox-backed [TagLocalDataSource].
class ObjectBoxTagLocalDataSource implements TagLocalDataSource {
  /// Creates an [ObjectBoxTagLocalDataSource].
  ObjectBoxTagLocalDataSource(this._box);

  final Box<TagOb> _box;

  @override
  Future<List<Tag>> getAll() async {
    try {
      final query = _box.query(TagOb_.deletedAtMs.isNull()).build();
      try {
        return query.find().map((TagOb ob) => ob.toDomain()).toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException('Failed to load tags.', cause: error);
    }
  }

  @override
  Future<Tag?> getByUid(String uid, {bool includeDeleted = false}) async {
    try {
      final existing = _findObByUid(uid);
      if (existing == null) {
        return null;
      }
      if (!includeDeleted && existing.deletedAtMs != null) {
        return null;
      }
      return existing.toDomain();
    } catch (error) {
      throw StorageException('Failed to read tag $uid.', cause: error);
    }
  }

  @override
  Future<Tag> put(Tag tag) async {
    try {
      final existing = _findObByUid(tag.uid);
      final ob = TagOb.fromDomain(tag, existingId: existing?.id ?? 0);
      _box.put(ob);
      return ob.toDomain();
    } catch (error) {
      throw StorageException('Failed to save tag ${tag.uid}.', cause: error);
    }
  }

  TagOb? _findObByUid(String uid) {
    final query = _box.query(TagOb_.uid.equals(uid)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }
}
