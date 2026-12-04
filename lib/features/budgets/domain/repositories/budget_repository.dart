import 'package:expens_manage/features/budgets/domain/entities/budget.dart';

/// Contract for managing [Budget] persistence.
abstract interface class BudgetRepository {
  /// Returns all non-deleted budgets.
  Future<List<Budget>> getAll();

  /// Returns the budget matching [uid], or `null` if not found.
  Future<Budget?> getByUid(String uid);

  /// Creates or updates [budget] and enqueues an outbox item.
  Future<Budget> save(Budget budget);

  /// Soft-deletes the budget matching [uid] and enqueues a delete item.
  Future<void> delete(String uid);
}
