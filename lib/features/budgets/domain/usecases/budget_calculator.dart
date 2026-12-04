import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';

/// Visual health state for a budget based on spent percentage vs threshold.
enum BudgetHealthStatus { green, amber, red }

///Inclusive UTC date range for a budget period.
class BudgetPeriodWindow extends Equatable {
  /// Creates a [BudgetPeriodWindow].
  const BudgetPeriodWindow({required this.startUtc, required this.endUtc});

  /// Inclusive period start (`00:00:00.000Z`).
  final DateTime startUtc;

  /// Inclusive period end (`23:59:59.999Z`).
  final DateTime endUtc;

  /// Whether [dateUtc] falls within `[startUtc, endUtc]`.
  bool contains(DateTime dateUtc) {
    final utc = AppDateUtils.toUtc(dateUtc);
    return !utc.isBefore(startUtc) && !utc.isAfter(endUtc);
  }

  @override
  List<Object?> get props => <Object?>[startUtc, endUtc];
}

/// Computed budget progress for a single [Budget].
class BudgetProgress extends Equatable {
  /// Creates a [BudgetProgress].
  const BudgetProgress({
    required this.budget,
    required this.window,
    required this.spentMinor,
    required this.rolloverMinor,
    required this.effectiveLimitMinor,
    required this.remainingMinor,
    required this.usedPercent,
    required this.health,
    required this.matchingTransactions,
  });

  /// Underlying budget configuration.
  final Budget budget;

  /// Active period window.
  final BudgetPeriodWindow window;

  /// Total spent in minor units during [window].
  final int spentMinor;

  /// Unused limit carried over from the preceding period (0 if disabled).
  final int rolloverMinor;

  /// `budget.limitMinor + rolloverMinor`.
  final int effectiveLimitMinor;

  /// `effectiveLimitMinor - spentMinor` (may be negative when over budget).
  final int remainingMinor;

  /// Integer percentage of [effectiveLimitMinor] spent.
  final int usedPercent;

  /// Green / amber / red status.
  final BudgetHealthStatus health;

  /// Expense transactions counted toward this budget in [window].
  final List<TransactionEntry> matchingTransactions;

  /// Clamped progress value in `0.0..1.0` for `LinearProgressIndicator`.
  double get clampedRatio {
    if (effectiveLimitMinor <= 0) {
      return 0.0;
    }
    return (spentMinor / effectiveLimitMinor).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => <Object?>[
    budget,
    window,
    spentMinor,
    rolloverMinor,
    effectiveLimitMinor,
    remainingMinor,
    usedPercent,
    health,
    matchingTransactions,
  ];
}

/// Pure budget period and spending calculator.
abstract final class BudgetCalculator {
  /// Computes the active [BudgetPeriodWindow] containing [referenceDateUtc].
  static BudgetPeriodWindow currentWindow({
    required Budget budget,
    required DateTime referenceDateUtc,
  }) {
    final ref = AppDateUtils.startOfDayUtc(referenceDateUtc);
    switch (budget.period) {
      case BudgetPeriod.monthly:
        final start = DateTime.utc(ref.year, ref.month, 1);
        final lastDay = DateTime.utc(ref.year, ref.month + 1, 0);
        return BudgetPeriodWindow(
          startUtc: start,
          endUtc: AppDateUtils.endOfDayUtc(lastDay),
        );
      case BudgetPeriod.weekly:
        final anchor = AppDateUtils.startOfDayUtc(budget.startDateUtc);
        final diffDays = ref.difference(anchor).inDays;
        final weekOffset = diffDays >= 0
            ? (diffDays ~/ 7)
            : -(((-diffDays) + 6) ~/ 7);
        final start = anchor.add(Duration(days: weekOffset * 7));
        final end = AppDateUtils.endOfDayUtc(
          start.add(const Duration(days: 6)),
        );
        return BudgetPeriodWindow(startUtc: start, endUtc: end);
      case BudgetPeriod.custom:
        final start = AppDateUtils.startOfDayUtc(budget.startDateUtc);
        final end = AppDateUtils.endOfDayUtc(
          budget.endDateUtc ?? start.add(const Duration(days: 29)),
        );
        return BudgetPeriodWindow(startUtc: start, endUtc: end);
    }
  }

  /// Computes the immediately preceding [BudgetPeriodWindow] for rollover.
  static BudgetPeriodWindow? previousWindow({
    required Budget budget,
    required BudgetPeriodWindow current,
  }) {
    switch (budget.period) {
      case BudgetPeriod.monthly:
        final prevMonthLastDay = current.startUtc.subtract(
          const Duration(days: 1),
        );
        final start = DateTime.utc(
          prevMonthLastDay.year,
          prevMonthLastDay.month,
          1,
        );
        return BudgetPeriodWindow(
          startUtc: start,
          endUtc: AppDateUtils.endOfDayUtc(prevMonthLastDay),
        );
      case BudgetPeriod.weekly:
        final start = current.startUtc.subtract(const Duration(days: 7));
        final end = AppDateUtils.endOfDayUtc(
          start.add(const Duration(days: 6)),
        );
        return BudgetPeriodWindow(startUtc: start, endUtc: end);
      case BudgetPeriod.custom:
        return null;
    }
  }

  /// Evaluates [budget] against [transactions] as of [referenceDateUtc].
  static BudgetProgress evaluate({
    required Budget budget,
    required List<TransactionEntry> transactions,
    required DateTime referenceDateUtc,
  }) {
    final window = currentWindow(
      budget: budget,
      referenceDateUtc: referenceDateUtc,
    );

    final matching = _filterExpenses(
      budget: budget,
      transactions: transactions,
      window: window,
    );
    final spentMinor = matching.fold<int>(
      0,
      (int sum, TransactionEntry tx) => sum + tx.amountMinor,
    );

    var rolloverMinor = 0;
    if (budget.rolloverEnabled) {
      final prev = previousWindow(budget: budget, current: window);
      if (prev != null) {
        final prevSpent = _filterExpenses(
          budget: budget,
          transactions: transactions,
          window: prev,
        ).fold<int>(0, (int sum, TransactionEntry tx) => sum + tx.amountMinor);
        rolloverMinor = math.max(0, budget.limitMinor - prevSpent);
      }
    }

    final effectiveLimit = budget.limitMinor + rolloverMinor;
    final remaining = effectiveLimit - spentMinor;
    final usedPercent = effectiveLimit <= 0
        ? 0
        : ((spentMinor * 100) / effectiveLimit).round();

    final BudgetHealthStatus health;
    if (spentMinor > effectiveLimit) {
      health = BudgetHealthStatus.red;
    } else if (usedPercent >= budget.alertThresholdPercent) {
      health = BudgetHealthStatus.amber;
    } else {
      health = BudgetHealthStatus.green;
    }

    return BudgetProgress(
      budget: budget,
      window: window,
      spentMinor: spentMinor,
      rolloverMinor: rolloverMinor,
      effectiveLimitMinor: effectiveLimit,
      remainingMinor: remaining,
      usedPercent: usedPercent,
      health: health,
      matchingTransactions: matching,
    );
  }

  static List<TransactionEntry> _filterExpenses({
    required Budget budget,
    required List<TransactionEntry> transactions,
    required BudgetPeriodWindow window,
  }) {
    return transactions.where((TransactionEntry tx) {
      if (tx.isDeleted || tx.type != TransactionType.expense) {
        return false;
      }
      if (budget.categoryUid != null && tx.categoryUid != budget.categoryUid) {
        return false;
      }
      return window.contains(tx.dateUtc);
    }).toList();
  }
}
