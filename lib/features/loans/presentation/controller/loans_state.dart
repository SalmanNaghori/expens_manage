import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';

/// Base state for [LoansCubit].
sealed class LoansState extends Equatable {
  const LoansState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state before loans are loaded.
final class LoansInitial extends LoansState {
  const LoansInitial();
}

/// Loading loans and amortization schedules.
final class LoansLoading extends LoansState {
  const LoansLoading();
}

/// Loans loaded successfully.
final class LoansSuccess extends LoansState {
  const LoansSuccess({required this.loans, required this.accounts});

  /// Loans with computed summaries.
  final List<LoanWithSummary> loans;

  /// Active accounts available for linking/EMI payment.
  final List<Account> accounts;

  @override
  List<Object?> get props => <Object?>[loans, accounts];
}

/// Loan operation failed.
final class LoansError extends LoansState {
  const LoansError(this.message);

  /// User-friendly error message.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
