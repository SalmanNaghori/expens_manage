import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';

/// Account paired with its computed current balance in integer minor units.
class AccountWithBalance extends Equatable {
  /// Creates an [AccountWithBalance].
  const AccountWithBalance({required this.account, required this.balanceMinor});

  /// Underlying account entity.
  final Account account;

  /// Computed balance: `opening + income - expense +/- transfers`.
  final int balanceMinor;

  @override
  List<Object?> get props => <Object?>[account, balanceMinor];
}

/// Pure balance calculation helper for an [Account] given [transactions].
abstract final class AccountBalanceCalculator {
  /// Computes `openingBalanceMinor + income - expense +/- transfers` for
  /// [account].
  static int calculate({
    required Account account,
    required List<TransactionEntry> transactions,
  }) {
    var balance = account.openingBalanceMinor;
    for (final tx in transactions) {
      if (tx.isDeleted || tx.accountUid != account.uid) {
        continue;
      }
      switch (tx.type) {
        case TransactionType.income:
          balance += tx.amountMinor;
        case TransactionType.expense:
          balance -= tx.amountMinor;
        case TransactionType.transfer:
          // Outgoing transfer leg carries `toAccountUid != null`; incoming
          // paired leg carries `toAccountUid == null`.
          if (tx.toAccountUid != null) {
            balance -= tx.amountMinor;
          } else {
            balance += tx.amountMinor;
          }
      }
    }
    return balance;
  }
}

/// Loads accounts along with their computed balances.
class GetAccountsWithBalancesUseCase {
  /// Creates a [GetAccountsWithBalancesUseCase].
  const GetAccountsWithBalancesUseCase({
    required AccountRepository accountRepository,
    required TransactionRepository transactionRepository,
  }) : _accountRepository = accountRepository,
       _transactionRepository = transactionRepository;

  final AccountRepository _accountRepository;
  final TransactionRepository _transactionRepository;

  /// Returns all accounts (optionally including archived) with balances.
  Future<List<AccountWithBalance>> call({bool includeArchived = false}) async {
    final accounts = await _accountRepository.getAll(
      includeArchived: includeArchived,
    );
    final transactions = await _transactionRepository.getAll();
    return accounts
        .map(
          (Account account) => AccountWithBalance(
            account: account,
            balanceMinor: AccountBalanceCalculator.calculate(
              account: account,
              transactions: transactions,
            ),
          ),
        )
        .toList();
  }
}
