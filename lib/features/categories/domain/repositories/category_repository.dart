import 'package:expens_manage/features/categories/domain/entities/category.dart';

/// Contract for managing [Category] persistence.
abstract interface class CategoryRepository {
  /// Returns all non-deleted categories.
  Future<List<Category>> getAll();

  /// Returns the category matching [uid], or `null` if not found.
  Future<Category?> getByUid(String uid);

  /// Creates or updates [category] and enqueues an outbox item.
  Future<Category> save(Category category);

  /// Soft-deletes the category matching [uid] and enqueues a delete item.
  Future<void> delete(String uid);
}
