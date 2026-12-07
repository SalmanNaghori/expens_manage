import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/reports/domain/usecases/reports_calculator.dart';

/// Base state for [ReportsCubit].
sealed class ReportsState extends Equatable {
  const ReportsState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state before reports are loaded.
final class ReportsInitial extends ReportsState {
  const ReportsInitial();
}

/// Loading report aggregations.
final class ReportsLoading extends ReportsState {
  const ReportsLoading();
}

/// Report data loaded successfully.
final class ReportsSuccess extends ReportsState {
  const ReportsSuccess({
    required this.snapshot,
    required this.allAccounts,
    required this.categories,
    required this.startDateUtc,
    required this.endDateUtc,
    this.selectedAccountUid,
    this.selectedCategoryUids = const <String>{},
    this.previousSnapshot,
  });

  final ReportSnapshot snapshot;
  final List<Account> allAccounts;
  final List<Category> categories;
  final DateTime startDateUtc;
  final DateTime endDateUtc;
  final String? selectedAccountUid;
  final Set<String> selectedCategoryUids;
  final ReportSnapshot? previousSnapshot;

  @override
  List<Object?> get props => <Object?>[
    snapshot,
    allAccounts,
    categories,
    startDateUtc,
    endDateUtc,
    selectedAccountUid,
    selectedCategoryUids,
    previousSnapshot,
  ];
}

/// Report loading or export failed.
final class ReportsError extends ReportsState {
  const ReportsError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
