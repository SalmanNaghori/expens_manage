import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/budgets/data/models/budget_ob.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/objectbox.g.dart' hide StorageException;

/// Local ObjectBox data source for [Budget] records.
abstract interface class BudgetLocalDataSource {
  /// Returns all non-deleted budgets.
  Future<List<Budget>> getAll();

  /// Returns a budget by [uid], optionally including soft-deleted ones.
  Future<Budget?> getByUid(String uid, {bool includeDeleted = false});

  /// Inserts or updates [budget].
  Future<Budget> put(Budget budget);
}

/// ObjectBox-backed [BudgetLocalDataSource].
class ObjectBoxBudgetLocalDataSource implements BudgetLocalDataSource {
  /// Creates an [ObjectBoxBudgetLocalDataSource].
  ObjectBoxBudgetLocalDataSource(this._box);

  final Box<BudgetOb> _box;

  @override
  Future<List<Budget>> getAll() async {
    try {
      final query = _box.query(BudgetOb_.deletedAtMs.isNull()).build();
      try {
        return query.find().map((BudgetOb ob) => ob.toDomain()).toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException('Failed to load budgets.', cause: error);
    }
  }

  @override
  Future<Budget?> getByUid(String uid, {bool includeDeleted = false}) async {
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
      throw StorageException('Failed to read budget $uid.', cause: error);
    }
  }

  @override
  Future<Budget> put(Budget budget) async {
    try {
      final existing = _findObByUid(budget.uid);
      final ob = BudgetOb.fromDomain(budget, existingId: existing?.id ?? 0);
      _box.put(ob);
      return ob.toDomain();
    } catch (error) {
      throw StorageException('Failed to save budget.', cause: error);
    }
  }

  BudgetOb? _findObByUid(String uid) {
    final query = _box.query(BudgetOb_.uid.equals(uid)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }
}
