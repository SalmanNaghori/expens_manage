import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';

/// Base state for [BudgetsCubit].
sealed class BudgetsState extends Equatable {
  const BudgetsState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state before budgets are loaded.
final class BudgetsInitial extends BudgetsState {
  const BudgetsInitial();
}

/// Loading budgets and spending progress.
final class BudgetsLoading extends BudgetsState {
  const BudgetsLoading();
}

/// Budgets loaded successfully.
final class BudgetsSuccess extends BudgetsState {
  const BudgetsSuccess({
    required this.budgets,
    required this.categories,
    this.selectedMonthUtc,
  });

  /// Budgets paired with computed progress.
  final List<BudgetProgress> budgets;

  /// Expense categories available for per-category budgets.
  final List<Category> categories;

  /// Active month reference in UTC (`null` defaults to current UTC month).
  final DateTime? selectedMonthUtc;

  @override
  List<Object?> get props => <Object?>[budgets, categories, selectedMonthUtc];
}

/// Budget operation failed.
final class BudgetsError extends BudgetsState {
  const BudgetsError(this.message);

  /// User-friendly error message.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
