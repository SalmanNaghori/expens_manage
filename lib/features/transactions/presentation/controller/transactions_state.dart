import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/usecases/transaction_filter.dart';

/// A group of transactions sharing the same local calendar day.
class TransactionDayGroup extends Equatable {
  /// Creates a [TransactionDayGroup].
  const TransactionDayGroup({
    required this.dayLocal,
    required this.transactions,
    required this.netMinor,
  });

  /// Local calendar day (`year`, `month`, `day`).
  final DateTime dayLocal;

  /// Transactions on [dayLocal].
  final List<TransactionEntry> transactions;

  /// Net income minus expense for this day (excluding transfers).
  final int netMinor;

  @override
  List<Object?> get props => <Object?>[dayLocal, transactions, netMinor];
}

/// Base state for [TransactionsCubit].
sealed class TransactionsState extends Equatable {
  const TransactionsState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state before transactions are loaded.
final class TransactionsInitial extends TransactionsState {
  const TransactionsInitial();
}

/// Loading transactions.
final class TransactionsLoading extends TransactionsState {
  const TransactionsLoading();
}

/// Transactions loaded successfully.
final class TransactionsSuccess extends TransactionsState {
  const TransactionsSuccess({
    required this.groups,
    required this.allTransactions,
    required this.accounts,
    required this.categories,
    required this.filter,
    required this.selectedUids,
  });

  /// Filtered transactions grouped by local day.
  final List<TransactionDayGroup> groups;

  /// Filtered flat list of transactions.
  final List<TransactionEntry> allTransactions;

  /// Active accounts lookup.
  final List<Account> accounts;

  /// Active categories lookup.
  final List<Category> categories;

  /// Active search and filter criteria.
  final TransactionFilter filter;

  /// Selected transaction UIDs in multi-select mode.
  final Set<String> selectedUids;

  /// Whether multi-select mode is active.
  bool get isMultiSelect => selectedUids.isNotEmpty;

  @override
  List<Object?> get props => <Object?>[
    groups,
    allTransactions,
    accounts,
    categories,
    filter,
    selectedUids,
  ];
}

/// Transaction operation failed.
final class TransactionsError extends TransactionsState {
  const TransactionsError(this.message);

  /// User-friendly error message.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
