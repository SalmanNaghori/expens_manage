import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/goals/domain/usecases/goal_usecases.dart';

/// Base state for [GoalsCubit].
sealed class GoalsState extends Equatable {
  const GoalsState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state before goals are loaded.
final class GoalsInitial extends GoalsState {
  const GoalsInitial();
}

/// Loading savings goals.
final class GoalsLoading extends GoalsState {
  const GoalsLoading();
}

/// Goals loaded successfully.
final class GoalsSuccess extends GoalsState {
  const GoalsSuccess({required this.goals, required this.accounts});

  /// Active goals paired with computed progress.
  final List<GoalWithProgress> goals;

  /// Accounts available for goal contributions/withdrawals.
  final List<Account> accounts;

  @override
  List<Object?> get props => <Object?>[goals, accounts];
}

/// Goal operation failed.
final class GoalsError extends GoalsState {
  const GoalsError(this.message);

  /// User-friendly error message.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
