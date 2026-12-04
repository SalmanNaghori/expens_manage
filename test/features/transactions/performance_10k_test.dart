import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/reports/domain/usecases/reports_calculator.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/usecases/transaction_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    '10,000 transactions filter, balance, and report aggregation stay fast',
    () {
      final now = DateTime.utc(2026, 3, 1);
      final account = Account(
        uid: 'acc-1',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'dev-1',
        name: 'Main',
        bankName: 'Bank',
        type: AccountType.savings,
        currency: 'USD',
        openingBalanceMinor: 0,
        colorValue: 0xFF0F766E,
      );

      final txs = List<TransactionEntry>.generate(10000, (int i) {
        return TransactionEntry(
          uid: 'tx-$i',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'dev-1',
          accountUid: 'acc-1',
          categoryUid: i.isEven ? 'cat-1' : 'cat-2',
          type: i % 5 == 0 ? TransactionType.income : TransactionType.expense,
          amountMinor: 1000 + (i % 500),
          payee: 'Merchant ${i % 50}',
          note: 'Item $i',
          dateUtc: DateTime.utc(2026, (i % 3) + 1, (i % 28) + 1),
        );
      });

      final stopwatch = Stopwatch()..start();

      const filter = TransactionFilter(
        searchQuery: 'merchant 1',
        type: TransactionType.expense,
      );
      final filtered = filter.apply(txs);
      final balance = AccountBalanceCalculator.calculate(
        account: account,
        transactions: txs,
      );
      final report = ReportsCalculator.build(
        transactions: txs,
        accountsWithBalances: <AccountWithBalance>[
          AccountWithBalance(account: account, balanceMinor: balance),
        ],
        categories: const <Category>[],
        loansWithSummary: const <LoanWithSummary>[],
        budgets: const <Budget>[],
        startDateUtc: DateTime.utc(2026, 1, 1),
        endDateUtc: DateTime.utc(2026, 3, 31),
      );

      stopwatch.stop();

      expect(filtered.isNotEmpty, isTrue);
      expect(report.filteredTransactions.length, 10000);
      expect(stopwatch.elapsedMilliseconds, lessThan(1500));
    },
  );
}
