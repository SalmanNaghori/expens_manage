import 'package:expens_manage/core/notifications/notification_service.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/loans/domain/usecases/amortization_calculator.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemLoanRepo implements LoanRepository {
  final Map<String, Loan> items = <String, Loan>{};
  @override
  Future<void> delete(String uid) async => items.remove(uid);
  @override
  Future<List<Loan>> getAll() async => items.values.toList();
  @override
  Future<Loan?> getByUid(String uid) async => items[uid];
  @override
  Future<Loan> save(Loan loan) async => items[loan.uid] = loan;
}

class _MemLoanPaymentRepo implements LoanPaymentRepository {
  final Map<String, LoanPayment> items = <String, LoanPayment>{};
  @override
  Future<void> delete(String uid) async => items.remove(uid);
  @override
  Future<List<LoanPayment>> getByLoanUid(String loanUid) async =>
      items.values.where((p) => p.loanUid == loanUid).toList()
        ..sort((a, b) => a.installmentNumber.compareTo(b.installmentNumber));
  @override
  Future<LoanPayment?> getByUid(String uid) async => items[uid];
  @override
  Future<LoanPayment> save(LoanPayment p) async => items[p.uid] = p;
}

class _MemTxRepo implements TransactionRepository {
  final Map<String, TransactionEntry> items = <String, TransactionEntry>{};
  @override
  Future<void> delete(String uid) async => items.remove(uid);
  @override
  Future<List<TransactionEntry>> getAll() async => items.values.toList();
  @override
  Future<TransactionEntry?> getByUid(String uid) async => items[uid];
  @override
  Future<TransactionEntry> save(TransactionEntry tx) async =>
      items[tx.uid] = tx;
}

class _MemCategoryRepo implements CategoryRepository {
  final Map<String, Category> items = <String, Category>{};
  @override
  Future<void> delete(String uid) async => items.remove(uid);
  @override
  Future<List<Category>> getAll() async => items.values.toList();
  @override
  Future<Category?> getByUid(String uid) async => items[uid];
  @override
  Future<Category> save(Category c) async => items[c.uid] = c;
}

class _FakeDeviceIdProvider implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => 'dev-1';
}

class _NoopNotificationService implements NotificationService {
  @override
  Future<void> cancelAllReminders() async {}
  @override
  Future<void> cancelReminder(String entityUid) async {}
  @override
  Future<void> initialize() async {}
  @override
  Future<void> scheduleEmiReminder({
    required String loanUid,
    required String loanName,
    required DateTime dueDateUtc,
  }) async {}
  @override
  Future<void> scheduleRecurringReminder({
    required String ruleUid,
    required String title,
    required DateTime nextRunUtc,
  }) async {}
  @override
  Future<void> showBudgetAlert({
    required String budgetUid,
    required String budgetName,
    required int usedPercent,
  }) async {}
}

void main() {
  final now = DateTime.utc(2026, 1, 1);

  Loan buildLoan({
    int principalMinor = 1200000, // 12,000.00
    int interestRateBps = 1200, // 12.00% p.a.
    int tenureMonths = 12,
  }) {
    final emi = AmortizationCalculator.calculateEmiMinor(
      principalMinor: principalMinor,
      interestRateBps: interestRateBps,
      tenureMonths: tenureMonths,
    );
    return Loan(
      uid: 'loan-1',
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: 'dev-1',
      name: 'Car Loan',
      direction: LoanDirection.borrowed,
      principalMinor: principalMinor,
      interestRateBps: interestRateBps,
      tenureMonths: tenureMonths,
      emiMinor: emi,
      startDateUtc: now,
      linkedAccountUid: 'acc-1',
      status: LoanStatus.active,
    );
  }

  group('AmortizationCalculator', () {
    test(
      'reducing balance schedule sums principal exactly and reduces interest',
      () {
        final loan = buildLoan();
        final schedule = AmortizationCalculator.generateSchedule(
          loan: loan,
          deviceId: 'dev-1',
        );

        expect(schedule.length, 12);
        final totalPrincipal = schedule.fold<int>(
          0,
          (int sum, LoanPayment p) => sum + p.principalMinor,
        );
        expect(totalPrincipal, loan.principalMinor);

        // Reducing balance: first installment has higher interest than last.
        expect(
          schedule.first.interestMinor,
          greaterThan(schedule.last.interestMinor),
        );
        expect(
          schedule.first.principalMinor,
          lessThan(schedule.last.principalMinor),
        );
      },
    );

    test('zero interest schedule splits principal with 0 interest', () {
      final loan = buildLoan(
        principalMinor: 10000,
        interestRateBps: 0,
        tenureMonths: 3,
      );
      final schedule = AmortizationCalculator.generateSchedule(
        loan: loan,
        deviceId: 'dev-1',
      );

      expect(schedule.length, 3);
      for (final p in schedule) {
        expect(p.interestMinor, 0);
      }
      final totalPrincipal = schedule.fold<int>(
        0,
        (int sum, LoanPayment p) => sum + p.principalMinor,
      );
      expect(totalPrincipal, 10000);
    });

    test('prepayment reduces remaining principal and total interest', () {
      final loan = buildLoan();
      final original = AmortizationCalculator.generateSchedule(
        loan: loan,
        deviceId: 'dev-1',
      );
      final afterPrepayment = AmortizationCalculator.applyPrepayment(
        loan: loan,
        existingSchedule: original,
        prepaymentMinor: 400000,
        deviceId: 'dev-1',
      );

      final remainingPrincipal = afterPrepayment.fold<int>(
        0,
        (int sum, LoanPayment p) => sum + p.principalMinor,
      );
      final originalInterest = original.fold<int>(
        0,
        (int sum, LoanPayment p) => sum + p.interestMinor,
      );
      final newInterest = afterPrepayment.fold<int>(
        0,
        (int sum, LoanPayment p) => sum + p.interestMinor,
      );

      expect(remainingPrincipal, 1200000 - 400000);
      expect(newInterest, lessThan(originalInterest));
    });
  });

  group('MarkEmiPaidUseCase', () {
    test(
      'creates linked expense transaction and closes loan on final EMI',
      () async {
        final loanRepo = _MemLoanRepo();
        final paymentRepo = _MemLoanPaymentRepo();
        final txRepo = _MemTxRepo();
        final catRepo = _MemCategoryRepo();

        await catRepo.save(
          Category(
            uid: 'cat-loan',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.synced,
            version: 1,
            deviceId: 'dev-1',
            name: 'Loan EMI',
            type: CategoryType.expense,
            iconName: 'account_balance',
            colorValue: 0xFF7986CB,
          ),
        );

        final createLoan = CreateLoanUseCase(
          loanRepository: loanRepo,
          loanPaymentRepository: paymentRepo,
          deviceIdProvider: _FakeDeviceIdProvider(),
          notificationService: _NoopNotificationService(),
        );
        final markPaid = MarkEmiPaidUseCase(
          loanRepository: loanRepo,
          loanPaymentRepository: paymentRepo,
          transactionRepository: txRepo,
          categoryRepository: catRepo,
          deviceIdProvider: _FakeDeviceIdProvider(),
          notificationService: _NoopNotificationService(),
        );

        final loan = await createLoan(
          name: 'Bike Loan',
          direction: LoanDirection.borrowed,
          principalMinor: 20000,
          interestRateBps: 0,
          tenureMonths: 2,
          startDateUtc: now,
          linkedAccountUid: 'acc-1',
        );

        final payments = await paymentRepo.getByLoanUid(loan.uid);
        expect(payments.length, 2);

        await markPaid(loan: loan, payment: payments[0]);
        expect(txRepo.items.length, 1);
        expect(txRepo.items.values.first.type, TransactionType.expense);
        expect((await loanRepo.getByUid(loan.uid))!.status, LoanStatus.active);

        await markPaid(loan: loan, payment: payments[1]);
        expect(txRepo.items.length, 2);
        expect((await loanRepo.getByUid(loan.uid))!.status, LoanStatus.closed);
      },
    );
  });
}
