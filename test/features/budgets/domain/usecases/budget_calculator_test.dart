import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 3, 15);

  Budget buildBudget({
    String? categoryUid,
    int limitMinor = 50000,
    BudgetPeriod period = BudgetPeriod.monthly,
    DateTime? startDateUtc,
    DateTime? endDateUtc,
    int alertThresholdPercent = 80,
    bool rolloverEnabled = false,
  }) {
    return Budget(
      uid: 'bud-1',
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: 'dev-1',
      name: 'Food Budget',
      categoryUid: categoryUid,
      limitMinor: limitMinor,
      period: period,
      startDateUtc: startDateUtc ?? DateTime.utc(2026, 3, 1),
      endDateUtc: endDateUtc,
      alertThresholdPercent: alertThresholdPercent,
      rolloverEnabled: rolloverEnabled,
    );
  }

  TransactionEntry buildTx({
    required String uid,
    required String categoryUid,
    required TransactionType type,
    required int amountMinor,
    required DateTime dateUtc,
    DateTime? deletedAt,
  }) {
    return TransactionEntry(
      uid: uid,
      createdAt: now,
      updatedAt: now,
      deletedAt: deletedAt,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: 'dev-1',
      accountUid: 'acc-1',
      categoryUid: categoryUid,
      type: type,
      amountMinor: amountMinor,
      dateUtc: dateUtc,
    );
  }

  group('BudgetCalculator period boundaries', () {
    test('monthly window covers 1st 00:00Z to last day 23:59:59.999Z', () {
      final budget = buildBudget(period: BudgetPeriod.monthly);
      final window = BudgetCalculator.currentWindow(
        budget: budget,
        referenceDateUtc: DateTime.utc(2026, 2, 18),
      );
      expect(window.startUtc, DateTime.utc(2026, 2, 1));
      expect(window.endUtc, DateTime.utc(2026, 2, 28, 23, 59, 59, 999));
    });

    test('weekly window aligns to 7-day intervals from startDateUtc', () {
      final budget = buildBudget(
        period: BudgetPeriod.weekly,
        startDateUtc: DateTime.utc(2026, 3, 2), // Monday
      );
      final window = BudgetCalculator.currentWindow(
        budget: budget,
        referenceDateUtc: DateTime.utc(2026, 3, 11), // Next week Wednesday
      );
      expect(window.startUtc, DateTime.utc(2026, 3, 9));
      expect(window.endUtc, DateTime.utc(2026, 3, 15, 23, 59, 59, 999));
    });

    test('custom window uses startDateUtc and endDateUtc', () {
      final budget = buildBudget(
        period: BudgetPeriod.custom,
        startDateUtc: DateTime.utc(2026, 3, 10),
        endDateUtc: DateTime.utc(2026, 3, 20),
      );
      final window = BudgetCalculator.currentWindow(
        budget: budget,
        referenceDateUtc: DateTime.utc(2026, 3, 15),
      );
      expect(window.startUtc, DateTime.utc(2026, 3, 10));
      expect(window.endUtc, DateTime.utc(2026, 3, 20, 23, 59, 59, 999));
    });
  });

  group('BudgetCalculator spending, health, and rollover', () {
    test(
      'filters category expenses, excludes transfers/deleted, and computes green/amber/red',
      () {
        final txs = <TransactionEntry>[
          buildTx(
            uid: 't1',
            categoryUid: 'cat-food',
            type: TransactionType.expense,
            amountMinor: 35000,
            dateUtc: DateTime.utc(2026, 3, 5),
          ),
          buildTx(
            uid: 't2',
            categoryUid: 'cat-other',
            type: TransactionType.expense,
            amountMinor: 10000,
            dateUtc: DateTime.utc(2026, 3, 6),
          ),
          buildTx(
            uid: 't3-transfer',
            categoryUid: 'cat-food',
            type: TransactionType.transfer,
            amountMinor: 20000,
            dateUtc: DateTime.utc(2026, 3, 7),
          ),
          buildTx(
            uid: 't4-deleted',
            categoryUid: 'cat-food',
            type: TransactionType.expense,
            amountMinor: 99999,
            dateUtc: DateTime.utc(2026, 3, 8),
            deletedAt: now,
          ),
        ];

        final greenBudget = buildBudget(
          categoryUid: 'cat-food',
          limitMinor: 50000,
          alertThresholdPercent: 80,
        );
        final green = BudgetCalculator.evaluate(
          budget: greenBudget,
          transactions: txs,
          referenceDateUtc: now,
        );
        expect(green.spentMinor, 35000);
        expect(green.remainingMinor, 15000);
        expect(green.usedPercent, 70);
        expect(green.health, BudgetHealthStatus.green);

        final amberBudget = buildBudget(
          categoryUid: 'cat-food',
          limitMinor: 40000,
          alertThresholdPercent: 80,
        );
        final amber = BudgetCalculator.evaluate(
          budget: amberBudget,
          transactions: txs,
          referenceDateUtc: now,
        );
        expect(amber.usedPercent, 88);
        expect(amber.health, BudgetHealthStatus.amber);

        final overallRedBudget = buildBudget(
          categoryUid: null, // overall expenses = 35000 + 10000 = 45000
          limitMinor: 40000,
        );
        final red = BudgetCalculator.evaluate(
          budget: overallRedBudget,
          transactions: txs,
          referenceDateUtc: now,
        );
        expect(red.spentMinor, 45000);
        expect(red.remainingMinor, -5000);
        expect(red.health, BudgetHealthStatus.red);
      },
    );

    test('rollover adds unused previous period budget to effective limit', () {
      final budget = buildBudget(
        categoryUid: 'cat-food',
        limitMinor: 50000,
        period: BudgetPeriod.monthly,
        rolloverEnabled: true,
      );

      final txs = <TransactionEntry>[
        // February spent 30,000 -> 20,000 unused rolls over to March
        buildTx(
          uid: 'feb-1',
          categoryUid: 'cat-food',
          type: TransactionType.expense,
          amountMinor: 30000,
          dateUtc: DateTime.utc(2026, 2, 10),
        ),
        // March spent 55,000
        buildTx(
          uid: 'mar-1',
          categoryUid: 'cat-food',
          type: TransactionType.expense,
          amountMinor: 55000,
          dateUtc: DateTime.utc(2026, 3, 12),
        ),
      ];

      final progress = BudgetCalculator.evaluate(
        budget: budget,
        transactions: txs,
        referenceDateUtc: DateTime.utc(2026, 3, 15),
      );

      expect(progress.rolloverMinor, 20000);
      expect(progress.effectiveLimitMinor, 70000);
      expect(progress.spentMinor, 55000);
      expect(progress.remainingMinor, 15000);
      expect(progress.health, BudgetHealthStatus.green);
    });
  });
}
