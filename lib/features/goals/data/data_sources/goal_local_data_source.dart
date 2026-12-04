import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/goals/data/models/goal_contribution_ob.dart';
import 'package:expens_manage/features/goals/data/models/goal_ob.dart';
import 'package:expens_manage/features/goals/domain/entities/goal.dart';
import 'package:expens_manage/features/goals/domain/entities/goal_contribution.dart';
import 'package:expens_manage/objectbox.g.dart' hide StorageException;

/// Local ObjectBox data source for [Goal] records.
abstract interface class GoalLocalDataSource {
  /// Returns all non-deleted goals.
  Future<List<Goal>> getAll();

  /// Returns a goal by [uid], optionally including soft-deleted ones.
  Future<Goal?> getByUid(String uid, {bool includeDeleted = false});

  /// Inserts or updates [goal].
  Future<Goal> put(Goal goal);
}

/// ObjectBox-backed [GoalLocalDataSource].
class ObjectBoxGoalLocalDataSource implements GoalLocalDataSource {
  /// Creates an [ObjectBoxGoalLocalDataSource].
  ObjectBoxGoalLocalDataSource(this._box);

  final Box<GoalOb> _box;

  @override
  Future<List<Goal>> getAll() async {
    try {
      final query = _box.query(GoalOb_.deletedAtMs.isNull()).build();
      try {
        return query.find().map((GoalOb ob) => ob.toDomain()).toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException('Failed to load goals.', cause: error);
    }
  }

  @override
  Future<Goal?> getByUid(String uid, {bool includeDeleted = false}) async {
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
      throw StorageException('Failed to read goal $uid.', cause: error);
    }
  }

  @override
  Future<Goal> put(Goal goal) async {
    try {
      final existing = _findObByUid(goal.uid);
      final ob = GoalOb.fromDomain(goal, existingId: existing?.id ?? 0);
      _box.put(ob);
      return ob.toDomain();
    } catch (error) {
      throw StorageException('Failed to save goal ${goal.uid}.', cause: error);
    }
  }

  GoalOb? _findObByUid(String uid) {
    final query = _box.query(GoalOb_.uid.equals(uid)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }
}

/// Local ObjectBox data source for [GoalContribution] records.
abstract interface class GoalContributionLocalDataSource {
  /// Returns all non-deleted contributions for [goalUid].
  Future<List<GoalContribution>> getByGoalUid(String goalUid);

  /// Returns a contribution by [uid], optionally including soft-deleted ones.
  Future<GoalContribution?> getByUid(String uid, {bool includeDeleted = false});

  /// Inserts or updates [contribution].
  Future<GoalContribution> put(GoalContribution contribution);
}

/// ObjectBox-backed [GoalContributionLocalDataSource].
class ObjectBoxGoalContributionLocalDataSource
    implements GoalContributionLocalDataSource {
  /// Creates an [ObjectBoxGoalContributionLocalDataSource].
  ObjectBoxGoalContributionLocalDataSource(this._box);

  final Box<GoalContributionOb> _box;

  @override
  Future<List<GoalContribution>> getByGoalUid(String goalUid) async {
    try {
      final query = _box
          .query(
            GoalContributionOb_.goalUid.equals(goalUid) &
                GoalContributionOb_.deletedAtMs.isNull(),
          )
          .order(GoalContributionOb_.dateUtcMs, flags: Order.descending)
          .build();
      try {
        return query
            .find()
            .map((GoalContributionOb ob) => ob.toDomain())
            .toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException(
        'Failed to load contributions for goal $goalUid.',
        cause: error,
      );
    }
  }

  @override
  Future<GoalContribution?> getByUid(
    String uid, {
    bool includeDeleted = false,
  }) async {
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
      throw StorageException(
        'Failed to read goal contribution $uid.',
        cause: error,
      );
    }
  }

  @override
  Future<GoalContribution> put(GoalContribution contribution) async {
    try {
      final existing = _findObByUid(contribution.uid);
      final ob = GoalContributionOb.fromDomain(
        contribution,
        existingId: existing?.id ?? 0,
      );
      _box.put(ob);
      return ob.toDomain();
    } catch (error) {
      throw StorageException(
        'Failed to save goal contribution ${contribution.uid}.',
        cause: error,
      );
    }
  }

  GoalContributionOb? _findObByUid(String uid) {
    final query = _box.query(GoalContributionOb_.uid.equals(uid)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }
}
