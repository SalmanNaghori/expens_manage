import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/loans/data/models/loan_ob.dart';
import 'package:expens_manage/features/loans/data/models/loan_payment_ob.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/objectbox.g.dart' hide StorageException;

/// Local ObjectBox data source for [Loan] and [LoanPayment] records.
abstract interface class LoanLocalDataSource {
  /// Returns all non-deleted loans.
  Future<List<Loan>> getAllLoans();

  /// Returns a loan by [uid].
  Future<Loan?> getLoanByUid(String uid, {bool includeDeleted = false});

  /// Inserts or updates [loan].
  Future<Loan> putLoan(Loan loan);

  /// Returns all non-deleted payments for [loanUid].
  Future<List<LoanPayment>> getPaymentsByLoanUid(String loanUid);

  /// Returns a payment by [uid].
  Future<LoanPayment?> getPaymentByUid(
    String uid, {
    bool includeDeleted = false,
  });

  /// Inserts or updates [payment].
  Future<LoanPayment> putPayment(LoanPayment payment);
}

/// ObjectBox-backed [LoanLocalDataSource].
class ObjectBoxLoanLocalDataSource implements LoanLocalDataSource {
  /// Creates an [ObjectBoxLoanLocalDataSource].
  ObjectBoxLoanLocalDataSource({
    required Box<LoanOb> loanBox,
    required Box<LoanPaymentOb> paymentBox,
  }) : _loanBox = loanBox,
       _paymentBox = paymentBox;

  final Box<LoanOb> _loanBox;
  final Box<LoanPaymentOb> _paymentBox;

  @override
  Future<List<Loan>> getAllLoans() async {
    try {
      final query = _loanBox.query(LoanOb_.deletedAtMs.isNull()).build();
      try {
        return query.find().map((LoanOb ob) => ob.toDomain()).toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException('Failed to load loans.', cause: error);
    }
  }

  @override
  Future<Loan?> getLoanByUid(String uid, {bool includeDeleted = false}) async {
    try {
      final existing = _findLoanObByUid(uid);
      if (existing == null) {
        return null;
      }
      if (!includeDeleted && existing.deletedAtMs != null) {
        return null;
      }
      return existing.toDomain();
    } catch (error) {
      throw StorageException('Failed to read loan $uid.', cause: error);
    }
  }

  @override
  Future<Loan> putLoan(Loan loan) async {
    try {
      final existing = _findLoanObByUid(loan.uid);
      final ob = LoanOb.fromDomain(loan, existingId: existing?.id ?? 0);
      _loanBox.put(ob);
      return ob.toDomain();
    } catch (error) {
      throw StorageException('Failed to save loan.', cause: error);
    }
  }

  @override
  Future<List<LoanPayment>> getPaymentsByLoanUid(String loanUid) async {
    try {
      final query = _paymentBox
          .query(
            LoanPaymentOb_.loanUid
                .equals(loanUid)
                .and(LoanPaymentOb_.deletedAtMs.isNull()),
          )
          .order(LoanPaymentOb_.installmentNumber)
          .build();
      try {
        return query.find().map((LoanPaymentOb ob) => ob.toDomain()).toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException('Failed to load loan payments.', cause: error);
    }
  }

  @override
  Future<LoanPayment?> getPaymentByUid(
    String uid, {
    bool includeDeleted = false,
  }) async {
    try {
      final existing = _findPaymentObByUid(uid);
      if (existing == null) {
        return null;
      }
      if (!includeDeleted && existing.deletedAtMs != null) {
        return null;
      }
      return existing.toDomain();
    } catch (error) {
      throw StorageException('Failed to read loan payment $uid.', cause: error);
    }
  }

  @override
  Future<LoanPayment> putPayment(LoanPayment payment) async {
    try {
      final existing = _findPaymentObByUid(payment.uid);
      final ob = LoanPaymentOb.fromDomain(
        payment,
        existingId: existing?.id ?? 0,
      );
      _paymentBox.put(ob);
      return ob.toDomain();
    } catch (error) {
      throw StorageException('Failed to save loan payment.', cause: error);
    }
  }

  LoanOb? _findLoanObByUid(String uid) {
    final query = _loanBox.query(LoanOb_.uid.equals(uid)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }

  LoanPaymentOb? _findPaymentObByUid(String uid) {
    final query = _paymentBox.query(LoanPaymentOb_.uid.equals(uid)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }
}
