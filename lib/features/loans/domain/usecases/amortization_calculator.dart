import 'dart:math' as math;

import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';

/// Pure amortization math in integer minor units.
abstract final class AmortizationCalculator {
  /// Computes the standard monthly EMI in minor units for [principalMinor],
  /// annual [interestRateBps] (basis points, e.g. `850` = `8.50%`), and
  /// [tenureMonths].
  static int calculateEmiMinor({
    required int principalMinor,
    required int interestRateBps,
    required int tenureMonths,
    LoanInterestMethod method = LoanInterestMethod.reducing,
  }) {
    if (principalMinor <= 0 || tenureMonths <= 0) {
      return 0;
    }
    if (interestRateBps <= 0) {
      return (principalMinor / tenureMonths).round();
    }
    if (method == LoanInterestMethod.flat) {
      final totalInterest =
          principalMinor * (interestRateBps / 10000.0) * (tenureMonths / 12.0);
      return ((principalMinor + totalInterest) / tenureMonths).round();
    }
    final monthlyRate = interestRateBps / 10000.0 / 12.0;
    final factor = math.pow(1 + monthlyRate, tenureMonths).toDouble();
    final emi = (principalMinor * monthlyRate * factor) / (factor - 1);
    return emi.round();
  }

  /// Generates a full reducing-balance (or zero-interest) amortization schedule
  /// of [LoanPayment] rows whose `principalMinor` values sum exactly to
  /// [loan.principalMinor].
  static List<LoanPayment> generateSchedule({
    required Loan loan,
    required String deviceId,
  }) {
    if (loan.principalMinor <= 0 || loan.tenureMonths <= 0) {
      return const <LoanPayment>[];
    }

    final now = AppDateUtils.nowUtc();
    final emi = loan.emiMinor > 0
        ? loan.emiMinor
        : calculateEmiMinor(
            principalMinor: loan.principalMinor,
            interestRateBps: loan.interestRateBps,
            tenureMonths: loan.tenureMonths,
            method: loan.interestMethod,
          );

    if (loan.interestRateBps <= 0) {
      if (emi * loan.tenureMonths > loan.principalMinor) {
        return _generateCustomEmiSchedule(
          loan: loan,
          emiMinor: emi,
          deviceId: deviceId,
          now: now,
        );
      }
      return _generateZeroInterestSchedule(
        loan: loan,
        deviceId: deviceId,
        now: now,
      );
    }

    final monthlyRate = loan.interestRateBps / 10000.0 / 12.0;
    final isFlat = loan.interestMethod == LoanInterestMethod.flat;
    final flatInterest = (loan.principalMinor * monthlyRate).round();
    var remainingPrincipal = loan.principalMinor;
    final payments = <LoanPayment>[];

    for (var i = 1; i <= loan.tenureMonths; i++) {
      if (remainingPrincipal <= 0) {
        break;
      }
      final dueDate = _addMonthsUtc(loan.startDateUtc, i);
      final interest = isFlat
          ? flatInterest
          : (remainingPrincipal * monthlyRate).round();
      final isLast = i == loan.tenureMonths;

      var principal = isLast ? remainingPrincipal : (emi - interest);
      if (principal <= 0) {
        principal = remainingPrincipal < emi ? remainingPrincipal : 1;
      }
      if (principal > remainingPrincipal) {
        principal = remainingPrincipal;
      }

      remainingPrincipal -= principal;
      final total = principal + interest;

      payments.add(
        LoanPayment(
          uid: UuidUtils.generateV4(),
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: deviceId,
          loanUid: loan.uid,
          installmentNumber: i,
          dueDateUtc: dueDate,
          totalMinor: total,
          principalMinor: principal,
          interestMinor: interest,
        ),
      );
    }

    return payments;
  }

  /// Applies a [prepaymentMinor] to unpaid installments of [existingSchedule],
  /// recalculating remaining principal and interest while keeping paid rows
  /// intact.
  static List<LoanPayment> applyPrepayment({
    required Loan loan,
    required List<LoanPayment> existingSchedule,
    required int prepaymentMinor,
    required String deviceId,
  }) {
    if (prepaymentMinor <= 0) {
      return existingSchedule;
    }

    final paidRows =
        existingSchedule.where((LoanPayment p) => p.isPaid).toList()..sort(
          (LoanPayment a, LoanPayment b) =>
              a.installmentNumber.compareTo(b.installmentNumber),
        );
    final unpaidRows =
        existingSchedule.where((LoanPayment p) => !p.isPaid).toList()..sort(
          (LoanPayment a, LoanPayment b) =>
              a.installmentNumber.compareTo(b.installmentNumber),
        );

    if (unpaidRows.isEmpty) {
      return existingSchedule;
    }

    final unpaidPrincipal = unpaidRows.fold<int>(
      0,
      (int sum, LoanPayment p) => sum + p.principalMinor,
    );
    var remainingPrincipal = (unpaidPrincipal - prepaymentMinor).clamp(
      0,
      unpaidPrincipal,
    );

    if (remainingPrincipal == 0) {
      return paidRows;
    }

    final now = AppDateUtils.nowUtc();
    final monthlyRate = loan.interestRateBps / 10000.0 / 12.0;
    final emi = loan.emiMinor > 0
        ? loan.emiMinor
        : calculateEmiMinor(
            principalMinor: loan.principalMinor,
            interestRateBps: loan.interestRateBps,
            tenureMonths: loan.tenureMonths,
          );

    final recalculated = <LoanPayment>[...paidRows];
    var nextInstallment = paidRows.isEmpty
        ? 1
        : paidRows.last.installmentNumber + 1;

    for (var i = 0; i < unpaidRows.length && remainingPrincipal > 0; i++) {
      final template = unpaidRows[i];
      final interest = loan.interestRateBps <= 0
          ? 0
          : (remainingPrincipal * monthlyRate).round();
      final isLast = i == unpaidRows.length - 1;

      var principal = isLast ? remainingPrincipal : (emi - interest);
      if (principal <= 0) {
        principal = remainingPrincipal < emi ? remainingPrincipal : 1;
      }
      if (principal > remainingPrincipal) {
        principal = remainingPrincipal;
      }
      remainingPrincipal -= principal;

      recalculated.add(
        LoanPayment(
          uid: UuidUtils.generateV4(),
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: deviceId,
          loanUid: loan.uid,
          installmentNumber: nextInstallment++,
          dueDateUtc: template.dueDateUtc,
          totalMinor: principal + interest,
          principalMinor: principal,
          interestMinor: interest,
        ),
      );
    }

    return recalculated;
  }

  /// Recalculates schedule for an edited loan while preserving confirmed paid installments.
  static List<LoanPayment> recalculateScheduleForEditedLoan({
    required Loan loan,
    required List<LoanPayment> paidPayments,
    required String deviceId,
  }) {
    if (paidPayments.isEmpty) {
      return generateSchedule(loan: loan, deviceId: deviceId);
    }

    final sortedPaid = List<LoanPayment>.from(paidPayments)
      ..sort((a, b) => a.installmentNumber.compareTo(b.installmentNumber));

    final paidPrincipalSum = sortedPaid.fold<int>(
      0,
      (sum, p) => sum + p.principalMinor,
    );

    final remainingPrincipal = (loan.principalMinor - paidPrincipalSum).clamp(
      0,
      loan.principalMinor,
    );

    if (remainingPrincipal == 0) {
      return sortedPaid;
    }

    final remainingTenure = (loan.tenureMonths - sortedPaid.length).clamp(
      1,
      999,
    );
    final now = AppDateUtils.nowUtc();
    final emi = loan.emiMinor > 0
        ? loan.emiMinor
        : calculateEmiMinor(
            principalMinor: remainingPrincipal,
            interestRateBps: loan.interestRateBps,
            tenureMonths: remainingTenure,
            method: loan.interestMethod,
          );

    final result = <LoanPayment>[...sortedPaid];
    var currentBalance = remainingPrincipal;
    final monthlyRate = loan.interestRateBps / 10000.0 / 12.0;
    final flatInterest = loan.interestRateBps <= 0
        ? 0
        : (remainingPrincipal * monthlyRate).round();

    for (var i = 1; i <= remainingTenure && currentBalance > 0; i++) {
      final installmentNum = sortedPaid.length + i;
      final dueDate = _addMonthsUtc(loan.startDateUtc, installmentNum);
      final isLast = i == remainingTenure;

      final interest = loan.interestRateBps <= 0
          ? 0
          : loan.interestMethod == LoanInterestMethod.flat
          ? flatInterest
          : (currentBalance * monthlyRate).round();

      var principal = isLast ? currentBalance : (emi - interest);
      if (principal <= 0) {
        principal = currentBalance < emi ? currentBalance : 1;
      }
      if (principal > currentBalance) {
        principal = currentBalance;
      }

      currentBalance -= principal;
      final total = principal + interest;

      result.add(
        LoanPayment(
          uid: UuidUtils.generateV4(),
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: deviceId,
          loanUid: loan.uid,
          installmentNumber: installmentNum,
          dueDateUtc: dueDate,
          totalMinor: total,
          principalMinor: principal,
          interestMinor: interest,
        ),
      );
    }

    return result;
  }

  static List<LoanPayment> _generateCustomEmiSchedule({
    required Loan loan,
    required int emiMinor,
    required String deviceId,
    required DateTime now,
  }) {
    final basePrincipal = loan.principalMinor ~/ loan.tenureMonths;
    var remainingPrincipal = loan.principalMinor;
    final payments = <LoanPayment>[];

    for (var i = 1; i <= loan.tenureMonths; i++) {
      final isLast = i == loan.tenureMonths;
      final principal = isLast ? remainingPrincipal : basePrincipal;
      remainingPrincipal -= principal;
      final interest = (emiMinor - principal).clamp(0, emiMinor);

      payments.add(
        LoanPayment(
          uid: UuidUtils.generateV4(),
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: deviceId,
          loanUid: loan.uid,
          installmentNumber: i,
          dueDateUtc: _addMonthsUtc(loan.startDateUtc, i),
          totalMinor: principal + interest,
          principalMinor: principal,
          interestMinor: interest,
        ),
      );
    }
    return payments;
  }

  static List<LoanPayment> _generateZeroInterestSchedule({
    required Loan loan,
    required String deviceId,
    required DateTime now,
  }) {
    final baseInstallment = loan.principalMinor ~/ loan.tenureMonths;
    var remaining = loan.principalMinor;
    final payments = <LoanPayment>[];

    for (var i = 1; i <= loan.tenureMonths; i++) {
      final isLast = i == loan.tenureMonths;
      final principal = isLast ? remaining : baseInstallment;
      remaining -= principal;

      payments.add(
        LoanPayment(
          uid: UuidUtils.generateV4(),
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: deviceId,
          loanUid: loan.uid,
          installmentNumber: i,
          dueDateUtc: _addMonthsUtc(loan.startDateUtc, i),
          totalMinor: principal,
          principalMinor: principal,
          interestMinor: 0,
        ),
      );
    }
    return payments;
  }

  static DateTime _addMonthsUtc(DateTime date, int monthsToAdd) {
    final utc = AppDateUtils.toUtc(date);
    final totalMonths = (utc.year * 12 + (utc.month - 1)) + monthsToAdd;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final maxDay = DateTime.utc(targetYear, targetMonth + 1, 0).day;
    final targetDay = utc.day > maxDay ? maxDay : utc.day;
    return DateTime.utc(targetYear, targetMonth, targetDay);
  }
}
