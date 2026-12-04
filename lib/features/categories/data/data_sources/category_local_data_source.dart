import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/categories/data/models/category_ob.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/objectbox.g.dart' hide StorageException;

/// Local ObjectBox data source for [Category] records.
abstract interface class CategoryLocalDataSource {
  /// Returns all non-deleted categories.
  Future<List<Category>> getAll();

  /// Returns a category by [uid], optionally including soft-deleted ones.
  Future<Category?> getByUid(String uid, {bool includeDeleted = false});

  /// Inserts or updates [category] in ObjectBox.
  Future<Category> put(Category category);
}

/// ObjectBox-backed [CategoryLocalDataSource].
class ObjectBoxCategoryLocalDataSource implements CategoryLocalDataSource {
  /// Creates an [ObjectBoxCategoryLocalDataSource].
  ObjectBoxCategoryLocalDataSource(this._box);

  final Box<CategoryOb> _box;

  @override
  Future<List<Category>> getAll() async {
    try {
      final query = _box
          .query(CategoryOb_.deletedAtMs.isNull())
          .order(CategoryOb_.name)
          .build();
      try {
        return query.find().map((CategoryOb ob) => ob.toDomain()).toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException('Failed to load categories.', cause: error);
    }
  }

  @override
  Future<Category?> getByUid(String uid, {bool includeDeleted = false}) async {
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
      throw StorageException('Failed to read category $uid.', cause: error);
    }
  }

  @override
  Future<Category> put(Category category) async {
    try {
      final existing = _findObByUid(category.uid);
      final ob = CategoryOb.fromDomain(category, existingId: existing?.id ?? 0);
      _box.put(ob);
      return ob.toDomain();
    } catch (error) {
      throw StorageException('Failed to save category.', cause: error);
    }
  }

  CategoryOb? _findObByUid(String uid) {
    final query = _box.query(CategoryOb_.uid.equals(uid)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }
}
