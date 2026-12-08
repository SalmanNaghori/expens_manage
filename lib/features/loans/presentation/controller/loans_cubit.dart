import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Manages borrowed/lent loans, amortization schedules, and EMI payments.
class LoansCubit extends Cubit<LoansState> {
  /// Creates a [LoansCubit].
  LoansCubit({
    required GetLoansWithSummaryUseCase getLoansWithSummary,
    required CreateLoanUseCase createLoan,
    required UpdateLoanUseCase updateLoan,
    required MarkEmiPaidUseCase markEmiPaid,
    required LoanRepository loanRepository,
    required AccountRepository accountRepository,
    required Talker talker,
  }) : _getLoansWithSummary = getLoansWithSummary,
       _createLoan = createLoan,
       _updateLoan = updateLoan,
       _markEmiPaid = markEmiPaid,
       _loanRepository = loanRepository,
       _accountRepository = accountRepository,
       _talker = talker,
       super(const LoansInitial());

  final GetLoansWithSummaryUseCase _getLoansWithSummary;
  final CreateLoanUseCase _createLoan;
  final UpdateLoanUseCase _updateLoan;
  final MarkEmiPaidUseCase _markEmiPaid;
  final LoanRepository _loanRepository;
  final AccountRepository _accountRepository;
  final Talker _talker;

  /// Loads all loans with their amortization summaries.
  Future<void> load() async {
    emit(const LoansLoading());
    try {
      final loans = await _getLoansWithSummary();
      final accounts = await _accountRepository.getAll();
      if (isClosed) {
        return;
      }
      _talker.info('Loaded loans count=${loans.length}');
      emit(LoansSuccess(loans: loans, accounts: accounts));
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'LoansCubit.load');
      if (!isClosed) {
        emit(LoansError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'LoansCubit.load');
      if (!isClosed) {
        emit(const LoansError('Unable to load loans.'));
      }
    }
  }

  /// Creates a new loan + amortization schedule and reloads.
  Future<bool> createLoan({
    required String name,
    required LoanDirection direction,
    required int principalMinor,
    required int interestRateBps,
    LoanInterestMethod interestMethod = LoanInterestMethod.reducing,
    required int tenureMonths,
    int? customEmiMinor,
    required DateTime startDateUtc,
    required String linkedAccountUid,
  }) async {
    try {
      final created = await _createLoan(
        name: name,
        direction: direction,
        principalMinor: principalMinor,
        interestRateBps: interestRateBps,
        interestMethod: interestMethod,
        tenureMonths: tenureMonths,
        customEmiMinor: customEmiMinor,
        startDateUtc: startDateUtc,
        linkedAccountUid: linkedAccountUid,
      );
      _talker.info('Created loan uid=${created.uid}');
      await load();
      return true;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'LoansCubit.createLoan');
      if (!isClosed) {
        emit(LoansError(error.message));
      }
      return false;
    } catch (error, stack) {
      _talker.handle(error, stack, 'LoansCubit.createLoan');
      if (!isClosed) {
        emit(const LoansError('Unable to create loan.'));
      }
      return false;
    }
  }

  /// Updates an existing loan and recalculates remaining schedule.
  Future<bool> updateLoan({
    required Loan existingLoan,
    required String name,
    required LoanDirection direction,
    required int principalMinor,
    required int interestRateBps,
    LoanInterestMethod interestMethod = LoanInterestMethod.reducing,
    required int tenureMonths,
    int? customEmiMinor,
    required DateTime startDateUtc,
    required String linkedAccountUid,
  }) async {
    try {
      final updated = await _updateLoan(
        existingLoan: existingLoan,
        name: name,
        direction: direction,
        principalMinor: principalMinor,
        interestRateBps: interestRateBps,
        interestMethod: interestMethod,
        tenureMonths: tenureMonths,
        customEmiMinor: customEmiMinor,
        startDateUtc: startDateUtc,
        linkedAccountUid: linkedAccountUid,
      );
      _talker.info('Updated loan uid=${updated.uid}');
      await load();
      return true;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'LoansCubit.updateLoan');
      if (!isClosed) {
        emit(LoansError(error.message));
      }
      return false;
    } catch (error, stack) {
      _talker.handle(error, stack, 'LoansCubit.updateLoan');
      if (!isClosed) {
        emit(const LoansError('Unable to update loan.'));
      }
      return false;
    }
  }

  /// Marks an EMI installment paid and creates a linked transaction.
  Future<bool> markEmiPaid({
    required Loan loan,
    required LoanPayment payment,
    String? accountUid,
  }) async {
    try {
      await _markEmiPaid(loan: loan, payment: payment, accountUid: accountUid);
      _talker.info(
        'Marked EMI paid loan=${loan.uid} installment=${payment.installmentNumber}',
      );
      await load();
      return true;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'LoansCubit.markEmiPaid');
      if (!isClosed) {
        emit(LoansError(error.message));
      }
      return false;
    } catch (error, stack) {
      _talker.handle(error, stack, 'LoansCubit.markEmiPaid');
      if (!isClosed) {
        emit(const LoansError('Unable to mark EMI paid.'));
      }
      return false;
    }
  }

  /// Soft-deletes a loan by [uid].
  Future<void> deleteLoan(String uid) async {
    try {
      await _loanRepository.delete(uid);
      _talker.info('Deleted loan uid=$uid');
      await load();
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'LoansCubit.deleteLoan');
      if (!isClosed) {
        emit(LoansError(error.message));
      }
    }
  }
}
