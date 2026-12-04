import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/reports/domain/usecases/reports_calculator.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 3, 15);

  test('ReportsCalculator excludes transfers and computes trend, categories, '
      'top payees, cash flow, and net worth', () {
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
    final foodCat = Category(
      uid: 'cat-food',
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.synced,
      version: 1,
      deviceId: 'dev-1',
      name: 'Food',
      type: CategoryType.expense,
      iconName: 'restaurant',
      colorValue: 0xFFE57373,
    );

    final txs = <TransactionEntry>[
      TransactionEntry(
        uid: 't1',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'dev-1',
        accountUid: 'acc-1',
        categoryUid: 'cat-salary',
        type: TransactionType.income,
        amountMinor: 100000,
        payee: 'Employer',
        dateUtc: DateTime.utc(2026, 3, 1),
      ),
      TransactionEntry(
        uid: 't2',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'dev-1',
        accountUid: 'acc-1',
        categoryUid: 'cat-food',
        type: TransactionType.expense,
        amountMinor: 25000,
        payee: 'Cafe',
        dateUtc: DateTime.utc(2026, 3, 5),
      ),
      TransactionEntry(
        uid: 't3-transfer',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'dev-1',
        accountUid: 'acc-1',
        toAccountUid: 'acc-2',
        categoryUid: 'cat-food',
        type: TransactionType.transfer,
        amountMinor: 50000,
        dateUtc: DateTime.utc(2026, 3, 6),
      ),
    ];

    final borrowedLoan = Loan(
      uid: 'loan-1',
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.synced,
      version: 1,
      deviceId: 'dev-1',
      name: 'Car Loan',
      direction: LoanDirection.borrowed,
      principalMinor: 30000,
      interestRateBps: 0,
      tenureMonths: 3,
      emiMinor: 10000,
      startDateUtc: now,
      linkedAccountUid: 'acc-1',
      status: LoanStatus.active,
    );

    final snapshot = ReportsCalculator.build(
      transactions: txs,
      accountsWithBalances: <AccountWithBalance>[
        AccountWithBalance(account: account, balanceMinor: 75000),
      ],
      categories: <Category>[foodCat],
      loansWithSummary: <LoanWithSummary>[
        LoanWithSummary(
          loan: borrowedLoan,
          payments: const <Never>[],
          outstandingPrincipalMinor: 30000,
          totalInterestPaidMinor: 0,
          paidInstallments: 0,
          totalInstallments: 3,
        ),
      ],
      budgets: const <Budget>[],
      startDateUtc: DateTime.utc(2026, 3, 1),
      endDateUtc: DateTime.utc(2026, 3, 31),
    );

    expect(snapshot.totalIncomeMinor, 100000);
    expect(snapshot.totalExpenseMinor, 25000);
    expect(snapshot.netCashFlowMinor, 75000);
    expect(snapshot.netWorthMinor, 75000 - 30000);
    expect(snapshot.categoryBreakdown.single.categoryName, 'Food');
    expect(snapshot.topPayees.single.payee, 'Cafe');
  });
}
