import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 1, 1);

  Account buildAccount({required String uid, int openingMinor = 10000}) {
    return Account(
      uid: uid,
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: 'dev-1',
      name: 'Account $uid',
      bankName: 'Bank',
      type: AccountType.savings,
      currency: 'USD',
      openingBalanceMinor: openingMinor,
      colorValue: 0xFF0F766E,
    );
  }

  TransactionEntry buildTx({
    required String uid,
    required String accountUid,
    String? toAccountUid,
    required TransactionType type,
    required int amountMinor,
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
      accountUid: accountUid,
      toAccountUid: toAccountUid,
      categoryUid: 'cat-1',
      type: type,
      amountMinor: amountMinor,
      dateUtc: now,
    );
  }

  group('AccountBalanceCalculator', () {
    test('computes opening + income - expense +/- paired transfers', () {
      final checking = buildAccount(uid: 'acc-1', openingMinor: 10000);
      final savings = buildAccount(uid: 'acc-2', openingMinor: 5000);

      final txs = <TransactionEntry>[
        // Income on checking: +25000
        buildTx(
          uid: 't1',
          accountUid: 'acc-1',
          type: TransactionType.income,
          amountMinor: 25000,
        ),
        // Expense on checking: -4500
        buildTx(
          uid: 't2',
          accountUid: 'acc-1',
          type: TransactionType.expense,
          amountMinor: 4500,
        ),
        // Paired transfer: checking -> savings for 3000
        buildTx(
          uid: 't3-out',
          accountUid: 'acc-1',
          toAccountUid: 'acc-2',
          type: TransactionType.transfer,
          amountMinor: 3000,
        ),
        buildTx(
          uid: 't3-in',
          accountUid: 'acc-2',
          type: TransactionType.transfer,
          amountMinor: 3000,
        ),
        // Soft-deleted expense should be ignored
        buildTx(
          uid: 't4-deleted',
          accountUid: 'acc-1',
          type: TransactionType.expense,
          amountMinor: 99999,
          deletedAt: now,
        ),
      ];

      expect(
        AccountBalanceCalculator.calculate(
          account: checking,
          transactions: txs,
        ),
        10000 + 25000 - 4500 - 3000,
      );
      expect(
        AccountBalanceCalculator.calculate(account: savings, transactions: txs),
        5000 + 3000,
      );
    });
  });
}
