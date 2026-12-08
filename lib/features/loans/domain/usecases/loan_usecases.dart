import 'package:equatable/equatable.dart';
import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/notifications/notification_service.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/loans/domain/usecases/amortization_calculator.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';

/// Loan paired with its amortization summary metrics.
class LoanWithSummary extends Equatable {
  /// Creates a [LoanWithSummary].
  const LoanWithSummary({
    required this.loan,
    required this.payments,
    required this.outstandingPrincipalMinor,
    required this.totalInterestPaidMinor,
    this.totalAmountRepaidMinor = 0,
    required this.paidInstallments,
    required this.totalInstallments,
    this.nextDueDateUtc,
    this.nextDueAmountMinor = 0,
    this.overdueCount = 0,
    this.overdueAmountMinor = 0,
  });

  /// Underlying loan.
  final Loan loan;

  /// Full amortization schedule.
  final List<LoanPayment> payments;

  /// Remaining unpaid principal in minor units.
  final int outstandingPrincipalMinor;

  /// Total interest paid so far in minor units.
  final int totalInterestPaidMinor;

  /// Total amount (principal + interest) paid so far in minor units.
  final int totalAmountRepaidMinor;

  /// Count of paid installments.
  final int paidInstallments;

  /// Total installment count.
  final int totalInstallments;

  /// Next unpaid due date, or `null` when fully paid.
  final DateTime? nextDueDateUtc;

  /// Next unpaid installment amount in minor units.
  final int nextDueAmountMinor;

  /// Number of overdue installments (due in the past, but not paid).
  final int overdueCount;

  /// Total overdue amount in minor units.
  final int overdueAmountMinor;

  /// Completion progress in `0.0..1.0`.
  double get progress =>
      totalInstallments == 0 ? 0.0 : paidInstallments / totalInstallments;

  @override
  List<Object?> get props => <Object?>[
    loan,
    payments,
    outstandingPrincipalMinor,
    totalInterestPaidMinor,
    totalAmountRepaidMinor,
    paidInstallments,
    totalInstallments,
    nextDueDateUtc,
    nextDueAmountMinor,
    overdueCount,
    overdueAmountMinor,
  ];
}

/// Loads all loans with computed amortization summaries.
class GetLoansWithSummaryUseCase {
  /// Creates a [GetLoansWithSummaryUseCase].
  const GetLoansWithSummaryUseCase({
    required LoanRepository loanRepository,
    required LoanPaymentRepository loanPaymentRepository,
  }) : _loanRepository = loanRepository,
       _loanPaymentRepository = loanPaymentRepository;

  final LoanRepository _loanRepository;
  final LoanPaymentRepository _loanPaymentRepository;

  /// Returns all non-deleted loans with summary metrics.
  Future<List<LoanWithSummary>> call() async {
    final loans = await _loanRepository.getAll();
    final summaries = <LoanWithSummary>[];

    for (final loan in loans) {
      final payments = await _loanPaymentRepository.getByLoanUid(loan.uid);
      summaries.add(summarize(loan: loan, payments: payments));
    }
    return summaries;
  }

  /// Computes a [LoanWithSummary] from [loan] and its [payments].
  static LoanWithSummary summarize({
    required Loan loan,
    required List<LoanPayment> payments,
  }) {
    final now = AppDateUtils.startOfDayUtc(AppDateUtils.nowUtc());
    var outstanding = 0;
    var interestPaid = 0;
    var amountRepaid = 0;
    var paidCount = 0;
    var overdueCount = 0;
    var overdueAmount = 0;
    DateTime? nextDue;
    var nextDueAmount = 0;

    for (final p in payments) {
      if (p.isPaid) {
        paidCount++;
        interestPaid += p.interestMinor;
        amountRepaid += p.totalMinor;
      } else {
        outstanding += p.principalMinor;
        final pDueDay = AppDateUtils.startOfDayUtc(p.dueDateUtc);
        if (pDueDay.isBefore(now)) {
          overdueCount++;
          overdueAmount += p.totalMinor;
        }
        if (nextDue == null || p.dueDateUtc.isBefore(nextDue)) {
          nextDue = p.dueDateUtc;
          nextDueAmount = p.totalMinor;
        }
      }
    }

    return LoanWithSummary(
      loan: loan,
      payments: payments,
      outstandingPrincipalMinor: outstanding,
      totalInterestPaidMinor: interestPaid,
      totalAmountRepaidMinor: amountRepaid,
      paidInstallments: paidCount,
      totalInstallments: payments.length,
      nextDueDateUtc: nextDue,
      nextDueAmountMinor: nextDueAmount,
      overdueCount: overdueCount,
      overdueAmountMinor: overdueAmount,
    );
  }
}

/// Creates a [Loan], generates its amortization schedule, and schedules the
/// next EMI reminder.
class CreateLoanUseCase {
  /// Creates a [CreateLoanUseCase].
  const CreateLoanUseCase({
    required LoanRepository loanRepository,
    required LoanPaymentRepository loanPaymentRepository,
    required DeviceIdProvider deviceIdProvider,
    required NotificationService notificationService,
  }) : _loanRepository = loanRepository,
       _loanPaymentRepository = loanPaymentRepository,
       _deviceIdProvider = deviceIdProvider,
       _notificationService = notificationService;

  final LoanRepository _loanRepository;
  final LoanPaymentRepository _loanPaymentRepository;
  final DeviceIdProvider _deviceIdProvider;
  final NotificationService _notificationService;

  /// Creates the loan and persists its [LoanPayment] schedule.
  Future<Loan> call({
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
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationException('Loan name is required.');
    }
    if (principalMinor <= 0) {
      throw const ValidationException('Principal must be greater than zero.');
    }
    if (tenureMonths <= 0) {
      throw const ValidationException('Tenure must be at least 1 month.');
    }
    if (linkedAccountUid.isEmpty) {
      throw const ValidationException('Please select a linked account.');
    }

    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();
    final computedEmi = customEmiMinor != null && customEmiMinor > 0
        ? customEmiMinor
        : AmortizationCalculator.calculateEmiMinor(
            principalMinor: principalMinor,
            interestRateBps: interestRateBps,
            tenureMonths: tenureMonths,
            method: interestMethod,
          );

    final loan = Loan(
      uid: UuidUtils.generateV4(),
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: deviceId,
      name: trimmedName,
      direction: direction,
      principalMinor: principalMinor,
      interestRateBps: interestRateBps,
      interestMethod: interestMethod,
      tenureMonths: tenureMonths,
      emiMinor: computedEmi,
      startDateUtc: AppDateUtils.startOfDayUtc(startDateUtc),
      linkedAccountUid: linkedAccountUid,
      status: LoanStatus.active,
    );

    final savedLoan = await _loanRepository.save(loan);
    final schedule = AmortizationCalculator.generateSchedule(
      loan: savedLoan,
      deviceId: deviceId,
    );

    for (final payment in schedule) {
      await _loanPaymentRepository.save(payment);
    }

    if (schedule.isNotEmpty) {
      await _notificationService.scheduleEmiReminder(
        loanUid: savedLoan.uid,
        loanName: savedLoan.name,
        dueDateUtc: schedule.first.dueDateUtc,
      );
    }

    return savedLoan;
  }
}

/// Updates an existing [Loan], recalculates unpaid installments while preserving
/// paid installment history, and updates EMI reminders.
class UpdateLoanUseCase {
  /// Creates an [UpdateLoanUseCase].
  const UpdateLoanUseCase({
    required LoanRepository loanRepository,
    required LoanPaymentRepository loanPaymentRepository,
    required DeviceIdProvider deviceIdProvider,
    required NotificationService notificationService,
  }) : _loanRepository = loanRepository,
       _loanPaymentRepository = loanPaymentRepository,
       _deviceIdProvider = deviceIdProvider,
       _notificationService = notificationService;

  final LoanRepository _loanRepository;
  final LoanPaymentRepository _loanPaymentRepository;
  final DeviceIdProvider _deviceIdProvider;
  final NotificationService _notificationService;

  /// Updates [existingLoan] with new parameters and recalculates schedule.
  Future<Loan> call({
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
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationException('Loan name is required.');
    }
    if (principalMinor <= 0) {
      throw const ValidationException('Principal must be greater than zero.');
    }
    if (tenureMonths <= 0) {
      throw const ValidationException('Tenure must be at least 1 month.');
    }
    if (linkedAccountUid.isEmpty) {
      throw const ValidationException('Please select a linked account.');
    }

    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();
    final computedEmi = customEmiMinor != null && customEmiMinor > 0
        ? customEmiMinor
        : AmortizationCalculator.calculateEmiMinor(
            principalMinor: principalMinor,
            interestRateBps: interestRateBps,
            tenureMonths: tenureMonths,
            method: interestMethod,
          );

    final updatedLoan = existingLoan.copyWith(
      name: trimmedName,
      direction: direction,
      principalMinor: principalMinor,
      interestRateBps: interestRateBps,
      interestMethod: interestMethod,
      tenureMonths: tenureMonths,
      emiMinor: computedEmi,
      startDateUtc: AppDateUtils.startOfDayUtc(startDateUtc),
      linkedAccountUid: linkedAccountUid,
      updatedAt: now,
      version: existingLoan.version + 1,
      syncStatus: SyncStatus.pending,
    );

    final savedLoan = await _loanRepository.save(updatedLoan);

    // Load existing schedule
    final existingPayments =
        await _loanPaymentRepository.getByLoanUid(savedLoan.uid);
    final paidPayments =
        existingPayments.where((LoanPayment p) => p.isPaid).toList();
    final unpaidPayments =
        existingPayments.where((LoanPayment p) => !p.isPaid).toList();

    // Delete existing unpaid payments
    for (final p in unpaidPayments) {
      await _loanPaymentRepository.delete(p.uid);
    }

    // Recalculate schedule for remaining installments
    final newSchedule = AmortizationCalculator.recalculateScheduleForEditedLoan(
      loan: savedLoan,
      paidPayments: paidPayments,
      deviceId: deviceId,
    );

    for (final payment in newSchedule) {
      await _loanPaymentRepository.save(payment);
    }

    // Update EMI reminders
    final allPayments =
        await _loanPaymentRepository.getByLoanUid(savedLoan.uid);
    final nextUnpaid =
        allPayments.where((LoanPayment p) => !p.isPaid).toList()
          ..sort(
            (LoanPayment a, LoanPayment b) =>
                a.dueDateUtc.compareTo(b.dueDateUtc),
          );

    if (nextUnpaid.isEmpty) {
      await _notificationService.cancelReminder(savedLoan.uid);
    } else {
      await _notificationService.scheduleEmiReminder(
        loanUid: savedLoan.uid,
        loanName: savedLoan.name,
        dueDateUtc: nextUnpaid.first.dueDateUtc,
      );
    }

    return savedLoan;
  }
}

/// Marks a [LoanPayment] installment as paid and creates a linked transaction
/// on the chosen [Account].
class MarkEmiPaidUseCase {
  /// Creates a [MarkEmiPaidUseCase].
  const MarkEmiPaidUseCase({
    required LoanRepository loanRepository,
    required LoanPaymentRepository loanPaymentRepository,
    required TransactionRepository transactionRepository,
    required CategoryRepository categoryRepository,
    required DeviceIdProvider deviceIdProvider,
    required NotificationService notificationService,
  }) : _loanRepository = loanRepository,
       _loanPaymentRepository = loanPaymentRepository,
       _transactionRepository = transactionRepository,
       _categoryRepository = categoryRepository,
       _deviceIdProvider = deviceIdProvider,
       _notificationService = notificationService;

  final LoanRepository _loanRepository;
  final LoanPaymentRepository _loanPaymentRepository;
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;
  final DeviceIdProvider _deviceIdProvider;
  final NotificationService _notificationService;

  /// Marks [payment] paid, creates the linked transaction on [accountUid], and
  /// closes the [loan] if all installments are now paid.
  Future<LoanPayment> call({
    required Loan loan,
    required LoanPayment payment,
    String? accountUid,
  }) async {
    if (payment.isPaid) {
      throw const ValidationException('Installment is already paid.');
    }

    final targetAccountUid = accountUid ?? loan.linkedAccountUid;
    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();

    final txType = loan.direction == LoanDirection.borrowed
        ? TransactionType.expense
        : TransactionType.income;
    final categoryUid = await _resolveCategoryUid(txType);

    final linkedTx = TransactionEntry(
      uid: UuidUtils.generateV4(),
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: deviceId,
      accountUid: targetAccountUid,
      categoryUid: categoryUid,
      type: txType,
      amountMinor: payment.totalMinor,
      payee: loan.name,
      note: 'EMI #${payment.installmentNumber}',
      dateUtc: now,
    );
    final savedTx = await _transactionRepository.save(linkedTx);

    final updatedPayment = await _loanPaymentRepository.save(
      payment.copyWith(
        isPaid: true,
        paidDateUtc: now,
        linkedTransactionUid: savedTx.uid,
      ),
    );

    final allPayments = await _loanPaymentRepository.getByLoanUid(loan.uid);
    final nextUnpaid = allPayments.where((LoanPayment p) => !p.isPaid).toList();
    if (nextUnpaid.isEmpty) {
      await _loanRepository.save(loan.copyWith(status: LoanStatus.closed));
      await _notificationService.cancelReminder(loan.uid);
    } else {
      await _notificationService.scheduleEmiReminder(
        loanUid: loan.uid,
        loanName: loan.name,
        dueDateUtc: nextUnpaid.first.dueDateUtc,
      );
    }

    return updatedPayment;
  }

  Future<String> _resolveCategoryUid(TransactionType type) async {
    final categories = await _categoryRepository.getAll();
    final desiredType = type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;

    for (final cat in categories) {
      if (cat.type == desiredType && cat.name.toLowerCase().contains('loan')) {
        return cat.uid;
      }
    }
    for (final cat in categories) {
      if (cat.type == desiredType) {
        return cat.uid;
      }
    }
    return categories.isNotEmpty ? categories.first.uid : '';
  }
}
