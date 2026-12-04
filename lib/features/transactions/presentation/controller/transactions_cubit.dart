import 'dart:async';

import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/data_refresh_notifier.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:expens_manage/features/transactions/domain/usecases/delete_and_bulk_transaction_usecases.dart';
import 'package:expens_manage/features/transactions/domain/usecases/save_transaction_usecase.dart';
import 'package:expens_manage/features/transactions/domain/usecases/transaction_filter.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Manages transaction listing, filtering, grouping, quick-add, swipe actions,
/// and bulk multi-select operations.
class TransactionsCubit extends Cubit<TransactionsState> {
  /// Creates a [TransactionsCubit].
  TransactionsCubit({
    required TransactionRepository transactionRepository,
    required AccountRepository accountRepository,
    required CategoryRepository categoryRepository,
    required SaveTransactionUseCase saveTransaction,
    required DeleteTransactionUseCase deleteTransaction,
    required RestoreTransactionUseCase restoreTransaction,
    required BulkTransactionsUseCase bulkTransactions,
    DataRefreshNotifier? refreshNotifier,
    required Talker talker,
  }) : _transactionRepository = transactionRepository,
       _accountRepository = accountRepository,
       _categoryRepository = categoryRepository,
       _saveTransaction = saveTransaction,
       _deleteTransaction = deleteTransaction,
       _restoreTransaction = restoreTransaction,
       _bulkTransactions = bulkTransactions,
       _talker = talker,
       super(const TransactionsInitial()) {
    _refreshSub = refreshNotifier?.stream.listen((_) {
      if (!isClosed) {
        load();
      }
    });
  }

  final TransactionRepository _transactionRepository;
  final AccountRepository _accountRepository;
  final CategoryRepository _categoryRepository;
  final SaveTransactionUseCase _saveTransaction;
  final DeleteTransactionUseCase _deleteTransaction;
  final RestoreTransactionUseCase _restoreTransaction;
  final BulkTransactionsUseCase _bulkTransactions;
  final Talker _talker;
  StreamSubscription<void>? _refreshSub;

  @override
  Future<void> close() async {
    await _refreshSub?.cancel();
    return super.close();
  }

  TransactionFilter _filter = const TransactionFilter();
  Set<String> _selectedUids = <String>{};

  /// Loads transactions, accounts, and categories, applying active filters.
  Future<void> load() async {
    emit(const TransactionsLoading());
    try {
      final transactions = await _transactionRepository.getAll();
      final accounts = await _accountRepository.getAll();
      final categories = await _categoryRepository.getAll();
      if (isClosed) {
        return;
      }

      final filtered = _filter.apply(transactions);
      final groups = _groupByLocalDay(filtered);

      _talker.info('Loaded transactions count=${filtered.length}');
      emit(
        TransactionsSuccess(
          groups: groups,
          allTransactions: filtered,
          accounts: accounts,
          categories: categories,
          filter: _filter,
          selectedUids: Set<String>.unmodifiable(_selectedUids),
        ),
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.load');
      if (!isClosed) {
        emit(TransactionsError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.load');
      if (!isClosed) {
        emit(const TransactionsError('Unable to load transactions.'));
      }
    }
  }

  /// Updates the active [TransactionFilter] and refreshes the list.
  Future<void> updateFilter(TransactionFilter filter) async {
    _filter = filter;
    await load();
  }

  /// Clears all active filters.
  Future<void> clearFilters() async {
    _filter = const TransactionFilter();
    await load();
  }

  /// Saves a new or edited transaction (or paired transfer).
  Future<bool> saveTransaction({
    TransactionEntry? existing,
    required String accountUid,
    String? toAccountUid,
    required String categoryUid,
    required TransactionType type,
    required int amountMinor,
    String payee = '',
    String note = '',
    required DateTime dateUtc,
    List<String> tagUids = const <String>[],
  }) async {
    try {
      final saved = await _saveTransaction(
        existing: existing,
        accountUid: accountUid,
        toAccountUid: toAccountUid,
        categoryUid: categoryUid,
        type: type,
        amountMinor: amountMinor,
        payee: payee,
        note: note,
        dateUtc: dateUtc,
        tagUids: tagUids,
      );
      _talker.info(
        'Saved transaction uid=${saved.uid} type=${saved.type.name}',
      );
      await load();
      return true;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.saveTransaction');
      if (!isClosed) {
        emit(TransactionsError(error.message));
      }
      return false;
    } catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.saveTransaction');
      if (!isClosed) {
        emit(const TransactionsError('Unable to save transaction.'));
      }
      return false;
    }
  }

  /// Soft-deletes [transaction] and returns the paired partner (if any) so
  /// the caller can offer an Undo snackbar.
  Future<TransactionEntry?> deleteWithUndo(TransactionEntry transaction) async {
    try {
      TransactionEntry? partner;
      if (transaction.transferPairUid != null) {
        partner = await _transactionRepository.getByUid(
          transaction.transferPairUid!,
        );
      }
      await _deleteTransaction(transaction);
      _talker.info('Deleted transaction uid=${transaction.uid}');
      await load();
      return partner;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.deleteWithUndo');
      if (!isClosed) {
        emit(TransactionsError(error.message));
      }
      return null;
    } catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.deleteWithUndo');
      if (!isClosed) {
        emit(const TransactionsError('Unable to delete transaction.'));
      }
      return null;
    }
  }

  /// Restores a previously soft-deleted [transaction] (and optional [partner]).
  Future<void> undoDelete(
    TransactionEntry transaction, {
    TransactionEntry? partner,
  }) async {
    try {
      await _restoreTransaction(transaction, pairedPartner: partner);
      _talker.info('Restored transaction uid=${transaction.uid}');
      await load();
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.undoDelete');
      if (!isClosed) {
        emit(TransactionsError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.undoDelete');
      if (!isClosed) {
        emit(const TransactionsError('Unable to restore transaction.'));
      }
    }
  }

  /// Toggles selection of [uid] in multi-select mode.
  void toggleSelection(String uid) {
    final current = state;
    if (current is! TransactionsSuccess) {
      return;
    }
    final next = Set<String>.from(_selectedUids);
    if (!next.add(uid)) {
      next.remove(uid);
    }
    _selectedUids = next;
    emit(
      TransactionsSuccess(
        groups: current.groups,
        allTransactions: current.allTransactions,
        accounts: current.accounts,
        categories: current.categories,
        filter: current.filter,
        selectedUids: Set<String>.unmodifiable(_selectedUids),
      ),
    );
  }

  /// Clears multi-select mode.
  void clearSelection() {
    final current = state;
    if (current is! TransactionsSuccess || _selectedUids.isEmpty) {
      return;
    }
    _selectedUids = <String>{};
    emit(
      TransactionsSuccess(
        groups: current.groups,
        allTransactions: current.allTransactions,
        accounts: current.accounts,
        categories: current.categories,
        filter: current.filter,
        selectedUids: const <String>{},
      ),
    );
  }

  /// Bulk-deletes all currently selected transactions.
  Future<void> bulkDeleteSelected() async {
    final current = state;
    if (current is! TransactionsSuccess || _selectedUids.isEmpty) {
      return;
    }
    final selected = current.allTransactions
        .where((TransactionEntry tx) => _selectedUids.contains(tx.uid))
        .toList();
    try {
      await _bulkTransactions.deleteAll(selected);
      _talker.info('Bulk deleted transactions count=${selected.length}');
      _selectedUids = <String>{};
      await load();
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.bulkDeleteSelected');
      if (!isClosed) {
        emit(TransactionsError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.bulkDeleteSelected');
      if (!isClosed) {
        emit(const TransactionsError('Unable to delete selected items.'));
      }
    }
  }

  /// Bulk-updates the category of all currently selected transactions.
  Future<void> bulkUpdateCategory(String categoryUid) async {
    final current = state;
    if (current is! TransactionsSuccess || _selectedUids.isEmpty) {
      return;
    }
    final selected = current.allTransactions
        .where((TransactionEntry tx) => _selectedUids.contains(tx.uid))
        .toList();
    try {
      await _bulkTransactions.updateCategory(
        transactions: selected,
        categoryUid: categoryUid,
      );
      _talker.info('Bulk updated category count=${selected.length}');
      _selectedUids = <String>{};
      await load();
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.bulkUpdateCategory');
      if (!isClosed) {
        emit(TransactionsError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'TransactionsCubit.bulkUpdateCategory');
      if (!isClosed) {
        emit(const TransactionsError('Unable to update selected items.'));
      }
    }
  }

  List<TransactionDayGroup> _groupByLocalDay(List<TransactionEntry> items) {
    final map = <DateTime, List<TransactionEntry>>{};
    for (final tx in items) {
      final local = tx.dateUtc.toLocal();
      final dayKey = DateTime(local.year, local.month, local.day);
      map.putIfAbsent(dayKey, () => <TransactionEntry>[]).add(tx);
    }

    final sortedKeys = map.keys.toList()
      ..sort((DateTime a, DateTime b) => b.compareTo(a));

    return sortedKeys.map((DateTime day) {
      final list = map[day]!;
      var net = 0;
      for (final tx in list) {
        if (tx.type == TransactionType.income) {
          net += tx.amountMinor;
        } else if (tx.type == TransactionType.expense) {
          net -= tx.amountMinor;
        }
      }
      return TransactionDayGroup(
        dayLocal: day,
        transactions: list,
        netMinor: net,
      );
    }).toList();
  }
}
