import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/features/goals/domain/entities/goal.dart';
import 'package:expens_manage/features/goals/domain/entities/goal_contribution.dart';
import 'package:expens_manage/features/goals/domain/repositories/goal_repository.dart';
import 'package:expens_manage/features/goals/domain/usecases/goal_usecases.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryGoalRepository implements GoalRepository {
  final Map<String, Goal> _store = <String, Goal>{};

  @override
  Future<void> delete(String uid) async => _store.remove(uid);

  @override
  Future<List<Goal>> getAll() async => _store.values.toList();

  @override
  Future<Goal?> getByUid(String uid) async => _store[uid];

  @override
  Future<Goal> save(Goal goal) async {
    _store[goal.uid] = goal;
    return goal;
  }
}

class _InMemoryContributionRepository implements GoalContributionRepository {
  final Map<String, GoalContribution> _store = <String, GoalContribution>{};

  @override
  Future<void> delete(String uid) async => _store.remove(uid);

  @override
  Future<List<GoalContribution>> getByGoalUid(String goalUid) async {
    return _store.values
        .where((GoalContribution c) => c.goalUid == goalUid)
        .toList();
  }

  @override
  Future<GoalContribution> save(GoalContribution contribution) async {
    _store[contribution.uid] = contribution;
    return contribution;
  }
}

class _FakeDeviceIdProvider implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => 'test-device';
}

void main() {
  group('GoalCalculator', () {
    final now = DateTime.utc(2026, 1, 1);

    test('computes saved, remaining, progress, and suggested monthly pace', () {
      final goal = Goal(
        uid: 'g1',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
        version: 1,
        deviceId: 'test',
        name: 'Emergency Fund',
        iconName: 'savings',
        targetAmountMinor: 100000,
        deadlineUtc: DateTime.utc(2026, 4, 1),
        colorValue: 0xFF0F766E,
      );

      final contributions = <GoalContribution>[
        GoalContribution(
          uid: 'c1',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: 'test',
          goalUid: 'g1',
          accountUid: 'a1',
          amountMinor: 50000,
          dateUtc: now,
        ),
        GoalContribution(
          uid: 'c2',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: 'test',
          goalUid: 'g1',
          accountUid: 'a1',
          amountMinor: 10000,
          isWithdrawal: true,
          dateUtc: now.add(const Duration(days: 1)),
        ),
      ];

      final summary = GoalCalculator.summarize(
        goal: goal,
        contributions: contributions,
        referenceDateUtc: now,
      );

      expect(summary.savedMinor, 40000);
      expect(summary.remainingMinor, 60000);
      expect(summary.percent, 40);
      expect(summary.progress, closeTo(0.4, 0.001));
      expect(summary.suggestedMonthlyMinor, 20000);
    });
  });

  group('AddGoalContributionUseCase', () {
    late _InMemoryGoalRepository goalRepo;
    late _InMemoryContributionRepository contribRepo;
    late AddGoalContributionUseCase addContribution;
    final now = DateTime.utc(2026, 1, 1);

    setUp(() {
      goalRepo = _InMemoryGoalRepository();
      contribRepo = _InMemoryContributionRepository();
      addContribution = AddGoalContributionUseCase(
        goalRepository: goalRepo,
        contributionRepository: contribRepo,
        deviceIdProvider: _FakeDeviceIdProvider(),
      );
    });

    test(
      'marks goal achieved when target is met and rejects over-withdrawal',
      () async {
        final goal = await goalRepo.save(
          Goal(
            uid: 'g1',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: 'test',
            name: 'Laptop',
            iconName: 'laptop',
            targetAmountMinor: 50000,
            colorValue: 0xFF0F766E,
          ),
        );

        await addContribution(goal: goal, accountUid: 'a1', amountMinor: 50000);

        final updated = await goalRepo.getByUid('g1');
        expect(updated?.isAchieved, isTrue);

        await expectLater(
          addContribution(
            goal: updated!,
            accountUid: 'a1',
            amountMinor: 60000,
            isWithdrawal: true,
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );
  });
}
