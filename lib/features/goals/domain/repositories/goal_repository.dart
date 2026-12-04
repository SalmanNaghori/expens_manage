import 'package:expens_manage/features/goals/domain/entities/goal.dart';
import 'package:expens_manage/features/goals/domain/entities/goal_contribution.dart';

/// Repository contract for managing [Goal] entities.
abstract interface class GoalRepository {
  /// Returns all non-deleted goals in the active profile.
  Future<List<Goal>> getAll();

  /// Returns a goal by [uid], or `null` if not found / deleted.
  Future<Goal?> getByUid(String uid);

  /// Creates or updates [goal].
  Future<Goal> save(Goal goal);

  /// Soft-deletes a goal by [uid].
  Future<void> delete(String uid);
}

/// Repository contract for managing [GoalContribution] records.
abstract interface class GoalContributionRepository {
  /// Returns all non-deleted contributions for [goalUid] sorted newest-first.
  Future<List<GoalContribution>> getByGoalUid(String goalUid);

  /// Creates or updates [contribution].
  Future<GoalContribution> save(GoalContribution contribution);

  /// Soft-deletes a contribution by [uid].
  Future<void> delete(String uid);
}
