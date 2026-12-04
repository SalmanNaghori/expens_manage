import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';

/// Contract for managing [Loan] persistence.
abstract interface class LoanRepository {
  /// Returns all non-deleted loans.
  Future<List<Loan>> getAll();

  /// Returns the loan matching [uid], or `null` if not found.
  Future<Loan?> getByUid(String uid);

  /// Creates or updates [loan] and enqueues an outbox item.
  Future<Loan> save(Loan loan);

  /// Soft-deletes the loan matching [uid] and enqueues a delete item.
  Future<void> delete(String uid);
}

/// Contract for managing [LoanPayment] amortization rows.
abstract interface class LoanPaymentRepository {
  /// Returns all non-deleted payments for [loanUid] ordered by installment.
  Future<List<LoanPayment>> getByLoanUid(String loanUid);

  /// Returns the payment matching [uid], or `null` if not found.
  Future<LoanPayment?> getByUid(String uid);

  /// Creates or updates [payment] and enqueues an outbox item.
  Future<LoanPayment> save(LoanPayment payment);

  /// Soft-deletes the payment matching [uid] and enqueues a delete item.
  Future<void> delete(String uid);
}
