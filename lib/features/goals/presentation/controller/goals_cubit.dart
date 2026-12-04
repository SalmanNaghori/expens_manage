import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/goals/domain/entities/goal.dart';
import 'package:expens_manage/features/goals/domain/repositories/goal_repository.dart';
import 'package:expens_manage/features/goals/domain/usecases/goal_usecases.dart';
import 'package:expens_manage/features/goals/presentation/controller/goals_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Manages savings goals, contributions, and progress calculations.
class GoalsCubit extends Cubit<GoalsState> {
  /// Creates a [GoalsCubit].
  GoalsCubit({
    required GetGoalsWithProgressUseCase getGoalsWithProgress,
    required SaveGoalUseCase saveGoal,
    required AddGoalContributionUseCase addContribution,
    required GoalRepository goalRepository,
    required AccountRepository accountRepository,
    required Talker talker,
  }) : _getGoalsWithProgress = getGoalsWithProgress,
       _saveGoal = saveGoal,
       _addContribution = addContribution,
       _goalRepository = goalRepository,
       _accountRepository = accountRepository,
       _talker = talker,
       super(const GoalsInitial());

  final GetGoalsWithProgressUseCase _getGoalsWithProgress;
  final SaveGoalUseCase _saveGoal;
  final AddGoalContributionUseCase _addContribution;
  final GoalRepository _goalRepository;
  final AccountRepository _accountRepository;
  final Talker _talker;

  /// Loads all goals and accounts.
  Future<void> load() async {
    emit(const GoalsLoading());
    try {
      final goals = await _getGoalsWithProgress();
      final accounts = await _accountRepository.getAll();
      if (isClosed) {
        return;
      }
      _talker.info('Loaded goals count=${goals.length}');
      emit(GoalsSuccess(goals: goals, accounts: accounts));
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'GoalsCubit.load');
      if (!isClosed) {
        emit(GoalsError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'GoalsCubit.load');
      if (!isClosed) {
        emit(const GoalsError('Unable to load savings goals.'));
      }
    }
  }

  /// Creates or updates a savings goal and reloads.
  Future<bool> saveGoal({
    Goal? existing,
    required String name,
    required String iconName,
    required int targetAmountMinor,
    DateTime? deadlineUtc,
    bool clearDeadline = false,
    String? defaultAccountUid,
    required int colorValue,
  }) async {
    try {
      final saved = await _saveGoal(
        existing: existing,
        name: name,
        iconName: iconName,
        targetAmountMinor: targetAmountMinor,
        deadlineUtc: deadlineUtc,
        clearDeadline: clearDeadline,
        defaultAccountUid: defaultAccountUid,
        colorValue: colorValue,
      );
      _talker.info('Saved goal uid=${saved.uid}');
      await load();
      return true;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'GoalsCubit.saveGoal');
      if (!isClosed) {
        emit(GoalsError(error.message));
      }
      return false;
    } catch (error, stack) {
      _talker.handle(error, stack, 'GoalsCubit.saveGoal');
      if (!isClosed) {
        emit(const GoalsError('Unable to save goal.'));
      }
      return false;
    }
  }

  /// Adds a contribution or withdrawal and reloads.
  Future<bool> addContribution({
    required Goal goal,
    required String accountUid,
    required int amountMinor,
    bool isWithdrawal = false,
    DateTime? dateUtc,
    String note = '',
  }) async {
    try {
      await _addContribution(
        goal: goal,
        accountUid: accountUid,
        amountMinor: amountMinor,
        isWithdrawal: isWithdrawal,
        dateUtc: dateUtc,
        note: note,
      );
      _talker.info('Added goal contribution goal=${goal.uid}');
      await load();
      return true;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'GoalsCubit.addContribution');
      if (!isClosed) {
        emit(GoalsError(error.message));
      }
      return false;
    } catch (error, stack) {
      _talker.handle(error, stack, 'GoalsCubit.addContribution');
      if (!isClosed) {
        emit(const GoalsError('Unable to update goal contribution.'));
      }
      return false;
    }
  }

  /// Soft-deletes a goal by [uid] and reloads.
  Future<void> deleteGoal(String uid) async {
    try {
      await _goalRepository.delete(uid);
      _talker.info('Deleted goal uid=$uid');
      await load();
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'GoalsCubit.deleteGoal');
      if (!isClosed) {
        emit(GoalsError(error.message));
      }
    }
  }
}
