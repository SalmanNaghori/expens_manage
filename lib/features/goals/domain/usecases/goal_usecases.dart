import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/goals/domain/entities/goal.dart';
import 'package:expens_manage/features/goals/domain/entities/goal_contribution.dart';
import 'package:expens_manage/features/goals/domain/repositories/goal_repository.dart';

/// Savings goal paired with its computed progress metrics and contributions.
class GoalWithProgress extends Equatable {
  /// Creates a [GoalWithProgress].
  const GoalWithProgress({
    required this.goal,
    required this.contributions,
    required this.savedMinor,
    required this.remainingMinor,
    required this.progress,
    required this.percent,
    this.suggestedMonthlyMinor,
  });

  final Goal goal;
  final List<GoalContribution> contributions;
  final int savedMinor;
  final int remainingMinor;
  final double progress;
  final int percent;
  final int? suggestedMonthlyMinor;

  @override
  List<Object?> get props => <Object?>[
    goal,
    contributions,
    savedMinor,
    remainingMinor,
    progress,
    percent,
    suggestedMonthlyMinor,
  ];
}

/// Pure savings progress calculator.
abstract final class GoalCalculator {
  /// Computes [GoalWithProgress] for [goal] and its [contributions].
  static GoalWithProgress summarize({
    required Goal goal,
    required List<GoalContribution> contributions,
    DateTime? referenceDateUtc,
  }) {
    var saved = 0;
    for (final c in contributions) {
      if (c.isWithdrawal) {
        saved -= c.amountMinor;
      } else {
        saved += c.amountMinor;
      }
    }
    if (saved < 0) {
      saved = 0;
    }

    final target = goal.targetAmountMinor;
    final remaining = math.max(0, target - saved);
    final ratio = target <= 0 ? 0.0 : (saved / target).clamp(0.0, 1.0);
    final percent = target <= 0 ? 0 : ((saved * 100) / target).round();

    int? suggestedMonthly;
    final deadline = goal.deadlineUtc;
    if (deadline != null && remaining > 0) {
      final now = referenceDateUtc ?? AppDateUtils.nowUtc();
      final daysLeft = math.max(1, deadline.difference(now).inDays);
      final monthsLeft = math.max(1, (daysLeft / 30.0).ceil());
      suggestedMonthly = (remaining / monthsLeft).ceil();
    }

    final sorted = List<GoalContribution>.from(contributions)
      ..sort((GoalContribution a, GoalContribution b) {
        return b.dateUtc.compareTo(a.dateUtc);
      });

    return GoalWithProgress(
      goal: goal,
      contributions: sorted,
      savedMinor: saved,
      remainingMinor: remaining,
      progress: ratio,
      percent: percent,
      suggestedMonthlyMinor: suggestedMonthly,
    );
  }
}

/// Loads all goals with computed progress.
class GetGoalsWithProgressUseCase {
  /// Creates a [GetGoalsWithProgressUseCase].
  const GetGoalsWithProgressUseCase({
    required GoalRepository goalRepository,
    required GoalContributionRepository contributionRepository,
  }) : _goalRepository = goalRepository,
       _contributionRepository = contributionRepository;

  final GoalRepository _goalRepository;
  final GoalContributionRepository _contributionRepository;

  /// Returns all active goals with computed progress.
  Future<List<GoalWithProgress>> call() async {
    final goals = await _goalRepository.getAll();
    final results = <GoalWithProgress>[];
    for (final goal in goals) {
      final contributions = await _contributionRepository.getByGoalUid(
        goal.uid,
      );
      results.add(
        GoalCalculator.summarize(goal: goal, contributions: contributions),
      );
    }
    return results;
  }
}

/// Validates and saves a [Goal].
class SaveGoalUseCase {
  /// Creates a [SaveGoalUseCase].
  const SaveGoalUseCase({
    required GoalRepository goalRepository,
    required DeviceIdProvider deviceIdProvider,
  }) : _goalRepository = goalRepository,
       _deviceIdProvider = deviceIdProvider;

  final GoalRepository _goalRepository;
  final DeviceIdProvider _deviceIdProvider;

  /// Creates or updates a [Goal].
  Future<Goal> call({
    Goal? existing,
    required String name,
    required String iconName,
    required int targetAmountMinor,
    DateTime? deadlineUtc,
    bool clearDeadline = false,
    String? defaultAccountUid,
    required int colorValue,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException('Goal name is required.');
    }
    if (targetAmountMinor <= 0) {
      throw const ValidationException(
        'Target amount must be greater than zero.',
      );
    }

    final now = AppDateUtils.nowUtc();
    if (existing != null) {
      return _goalRepository.save(
        existing.copyWith(
          name: trimmed,
          iconName: iconName,
          targetAmountMinor: targetAmountMinor,
          deadlineUtc: deadlineUtc,
          clearDeadline: clearDeadline,
          defaultAccountUid: defaultAccountUid,
          colorValue: colorValue,
          updatedAt: now,
        ),
      );
    }

    final deviceId = await _deviceIdProvider.getDeviceId();
    return _goalRepository.save(
      Goal(
        uid: UuidUtils.generateV4(),
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
        version: 1,
        deviceId: deviceId,
        name: trimmed,
        iconName: iconName,
        targetAmountMinor: targetAmountMinor,
        deadlineUtc: deadlineUtc,
        defaultAccountUid: defaultAccountUid,
        colorValue: colorValue,
      ),
    );
  }
}

/// Adds a contribution or withdrawal to a [Goal] and updates `isAchieved`.
class AddGoalContributionUseCase {
  /// Creates an [AddGoalContributionUseCase].
  const AddGoalContributionUseCase({
    required GoalRepository goalRepository,
    required GoalContributionRepository contributionRepository,
    required DeviceIdProvider deviceIdProvider,
  }) : _goalRepository = goalRepository,
       _contributionRepository = contributionRepository,
       _deviceIdProvider = deviceIdProvider;

  final GoalRepository _goalRepository;
  final GoalContributionRepository _contributionRepository;
  final DeviceIdProvider _deviceIdProvider;

  /// Records a contribution or withdrawal on [goal].
  Future<GoalContribution> call({
    required Goal goal,
    required String accountUid,
    required int amountMinor,
    bool isWithdrawal = false,
    DateTime? dateUtc,
    String note = '',
  }) async {
    if (amountMinor <= 0) {
      throw const ValidationException('Amount must be greater than zero.');
    }
    if (accountUid.isEmpty) {
      throw const ValidationException('Please select an account.');
    }

    final existing = await _contributionRepository.getByGoalUid(goal.uid);
    final currentSummary = GoalCalculator.summarize(
      goal: goal,
      contributions: existing,
    );
    if (isWithdrawal && amountMinor > currentSummary.savedMinor) {
      throw const ValidationException(
        'Withdrawal cannot exceed the currently saved amount.',
      );
    }

    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();
    final contribution = await _contributionRepository.save(
      GoalContribution(
        uid: UuidUtils.generateV4(),
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
        version: 1,
        deviceId: deviceId,
        profileUid: goal.profileUid,
        goalUid: goal.uid,
        accountUid: accountUid,
        amountMinor: amountMinor,
        isWithdrawal: isWithdrawal,
        dateUtc: dateUtc ?? now,
        note: note.trim(),
      ),
    );

    final nextSaved = isWithdrawal
        ? currentSummary.savedMinor - amountMinor
        : currentSummary.savedMinor + amountMinor;
    final achieved = nextSaved >= goal.targetAmountMinor;
    if (achieved != goal.isAchieved) {
      await _goalRepository.save(goal.copyWith(isAchieved: achieved));
    }

    return contribution;
  }
}
