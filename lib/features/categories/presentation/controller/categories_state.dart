import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';

/// Base state for [CategoriesCubit].
sealed class CategoriesState extends Equatable {
  const CategoriesState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state before categories are loaded.
final class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

/// Loading categories.
final class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

/// Categories loaded successfully.
final class CategoriesSuccess extends CategoriesState {
  const CategoriesSuccess(this.categories);

  /// Active categories.
  final List<Category> categories;

  @override
  List<Object?> get props => <Object?>[categories];
}

/// Category operation failed.
final class CategoriesError extends CategoriesState {
  const CategoriesError(this.message);

  /// User-friendly error message.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
