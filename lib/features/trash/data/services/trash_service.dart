import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/data/models/account_ob.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/budgets/data/models/budget_ob.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/categories/data/models/category_ob.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/goals/data/models/goal_ob.dart';
import 'package:expens_manage/features/loans/data/models/loan_ob.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/transactions/data/models/transaction_ob.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:expens_manage/features/trash/domain/entities/trash_item.dart';
import 'package:expens_manage/objectbox.g.dart';

/// Manages Recycle Bin listing, 30-day restore window, cascading account
/// trash/restore, and local permanent deletion (preserving outbox tombstones).
class TrashService {
  /// Creates a [TrashService].
  const TrashService({
    required Store store,
    required AccountRepository accountRepository,
    required TransactionRepository transactionRepository,
    required LoanRepository loanRepository,
    required BudgetRepository budgetRepository,
    required CategoryRepository categoryRepository,
  }) : _store = store,
       _accountRepository = accountRepository,
       _transactionRepository = transactionRepository,
       _loanRepository = loanRepository,
       _budgetRepository = budgetRepository,
       _categoryRepository = categoryRepository;

  /// Restore window length in days.
  static const int retentionDays = 30;

  final Store _store;
  final AccountRepository _accountRepository;
  final TransactionRepository _transactionRepository;
  final LoanRepository _loanRepository;
  final BudgetRepository _budgetRepository;
  final CategoryRepository _categoryRepository;

  /// Returns all soft-deleted items within the 30-day restore window.
  Future<List<TrashItem>> getTrashItems({DateTime? nowUtc}) async {
    final now = nowUtc ?? AppDateUtils.nowUtc();
    final items = <TrashItem>[];

    int? remainingDays(int? deletedAtMs) {
      if (deletedAtMs == null) {
        return null;
      }
      final deleted = DateTime.fromMillisecondsSinceEpoch(
        deletedAtMs,
        isUtc: true,
      );
      final elapsed = now.difference(deleted).inDays;
      final remaining = retentionDays - elapsed;
      return remaining > 0 ? remaining : null;
    }

    for (final ob in _store.box<AccountOb>().getAll()) {
      final rem = remainingDays(ob.deletedAtMs);
      if (rem != null) {
        items.add(
          TrashItem(
            uid: ob.uid,
            type: TrashEntityType.account,
            title: ob.name,
            subtitle: '${ob.currency} · ${ob.type}',
            deletedAtUtc: DateTime.fromMillisecondsSinceEpoch(
              ob.deletedAtMs!,
              isUtc: true,
            ),
            daysRemaining: rem,
          ),
        );
      }
    }

    for (final ob in _store.box<TransactionOb>().getAll()) {
      final rem = remainingDays(ob.deletedAtMs);
      if (rem != null) {
        items.add(
          TrashItem(
            uid: ob.uid,
            type: TrashEntityType.transaction,
            title: ob.payee.isNotEmpty ? ob.payee : ob.type,
            subtitle: AppDateUtils.formatShortDate(
              DateTime.fromMillisecondsSinceEpoch(ob.dateMs, isUtc: true),
            ),
            deletedAtUtc: DateTime.fromMillisecondsSinceEpoch(
              ob.deletedAtMs!,
              isUtc: true,
            ),
            daysRemaining: rem,
          ),
        );
      }
    }

    for (final ob in _store.box<LoanOb>().getAll()) {
      final rem = remainingDays(ob.deletedAtMs);
      if (rem != null) {
        items.add(
          TrashItem(
            uid: ob.uid,
            type: TrashEntityType.loan,
            title: ob.name,
            subtitle: ob.direction.toUpperCase(),
            deletedAtUtc: DateTime.fromMillisecondsSinceEpoch(
              ob.deletedAtMs!,
              isUtc: true,
            ),
            daysRemaining: rem,
          ),
        );
      }
    }

    for (final ob in _store.box<BudgetOb>().getAll()) {
      final rem = remainingDays(ob.deletedAtMs);
      if (rem != null) {
        items.add(
          TrashItem(
            uid: ob.uid,
            type: TrashEntityType.budget,
            title: ob.name,
            subtitle: ob.period,
            deletedAtUtc: DateTime.fromMillisecondsSinceEpoch(
              ob.deletedAtMs!,
              isUtc: true,
            ),
            daysRemaining: rem,
          ),
        );
      }
    }

    for (final ob in _store.box<CategoryOb>().getAll()) {
      final rem = remainingDays(ob.deletedAtMs);
      if (rem != null) {
        items.add(
          TrashItem(
            uid: ob.uid,
            type: TrashEntityType.category,
            title: ob.name,
            subtitle: ob.type,
            deletedAtUtc: DateTime.fromMillisecondsSinceEpoch(
              ob.deletedAtMs!,
              isUtc: true,
            ),
            daysRemaining: rem,
          ),
        );
      }
    }

    for (final ob in _store.box<GoalOb>().getAll()) {
      final rem = remainingDays(ob.deletedAtMs);
      if (rem != null) {
        items.add(
          TrashItem(
            uid: ob.uid,
            type: TrashEntityType.goal,
            title: ob.name,
            subtitle: 'Goal',
            deletedAtUtc: DateTime.fromMillisecondsSinceEpoch(
              ob.deletedAtMs!,
              isUtc: true,
            ),
            daysRemaining: rem,
          ),
        );
      }
    }

    items.sort(
      (TrashItem a, TrashItem b) => b.deletedAtUtc.compareTo(a.deletedAtUtc),
    );
    return items;
  }

  /// Soft-deletes an account and its transactions into the Recycle Bin.
  Future<void> moveAccountToTrash(String accountUid) async {
    final txs = await _transactionRepository.getAll();
    for (final tx in txs) {
      if (tx.accountUid == accountUid || tx.toAccountUid == accountUid) {
        await _transactionRepository.delete(tx.uid);
      }
    }
    await _accountRepository.delete(accountUid);
  }

  /// Restores [item] from the Recycle Bin. Restoring an account also restores
  /// its soft-deleted transactions.
  Future<void> restoreItem(TrashItem item) async {
    switch (item.type) {
      case TrashEntityType.account:
        final box = _store.box<AccountOb>();
        final q = box.query(AccountOb_.uid.equals(item.uid)).build();
        try {
          final ob = q.findFirst();
          if (ob != null) {
            final restored = ob.toDomain().copyWith(clearDeletedAt: true);
            await _accountRepository.save(restored);
          }
        } finally {
          q.close();
        }
        final txBox = _store.box<TransactionOb>();
        final softDeletedTxs = txBox
            .getAll()
            .where(
              (TransactionOb t) =>
                  t.deletedAtMs != null &&
                  (t.accountUid == item.uid || t.toAccountUid == item.uid),
            )
            .toList();
        for (final txOb in softDeletedTxs) {
          await _transactionRepository.save(
            txOb.toDomain().copyWith(clearDeletedAt: true),
          );
        }
      case TrashEntityType.transaction:
        final box = _store.box<TransactionOb>();
        final q = box.query(TransactionOb_.uid.equals(item.uid)).build();
        try {
          final ob = q.findFirst();
          if (ob != null) {
            await _transactionRepository.save(
              ob.toDomain().copyWith(clearDeletedAt: true),
            );
          }
        } finally {
          q.close();
        }
      case TrashEntityType.loan:
        final box = _store.box<LoanOb>();
        final q = box.query(LoanOb_.uid.equals(item.uid)).build();
        try {
          final ob = q.findFirst();
          if (ob != null) {
            await _loanRepository.save(
              ob.toDomain().copyWith(clearDeletedAt: true),
            );
          }
        } finally {
          q.close();
        }
      case TrashEntityType.budget:
        final box = _store.box<BudgetOb>();
        final q = box.query(BudgetOb_.uid.equals(item.uid)).build();
        try {
          final ob = q.findFirst();
          if (ob != null) {
            await _budgetRepository.save(
              ob.toDomain().copyWith(clearDeletedAt: true),
            );
          }
        } finally {
          q.close();
        }
      case TrashEntityType.category:
        final box = _store.box<CategoryOb>();
        final q = box.query(CategoryOb_.uid.equals(item.uid)).build();
        try {
          final ob = q.findFirst();
          if (ob != null) {
            await _categoryRepository.save(
              ob.toDomain().copyWith(clearDeletedAt: true),
            );
          }
        } finally {
          q.close();
        }
      case TrashEntityType.goal:
        final box = _store.box<GoalOb>();
        final q = box.query(GoalOb_.uid.equals(item.uid)).build();
        try {
          final ob = q.findFirst();
          if (ob != null) {
            ob
              ..deletedAtMs = null
              ..updatedAtMs = AppDateUtils.nowUtc().millisecondsSinceEpoch
              ..version = ob.version + 1
              ..syncStatus = SyncStatus.pending.name;
            box.put(ob);
          }
        } finally {
          q.close();
        }
    }
  }

  /// Permanently removes [item] from local ObjectBox storage only, keeping any
  /// existing sync outbox tombstones intact.
  Future<void> deleteForever(TrashItem item) async {
    switch (item.type) {
      case TrashEntityType.account:
        _removeByUid(_store.box<AccountOb>(), AccountOb_.uid.equals(item.uid));
      case TrashEntityType.transaction:
        _removeByUid(
          _store.box<TransactionOb>(),
          TransactionOb_.uid.equals(item.uid),
        );
      case TrashEntityType.loan:
        _removeByUid(_store.box<LoanOb>(), LoanOb_.uid.equals(item.uid));
      case TrashEntityType.budget:
        _removeByUid(_store.box<BudgetOb>(), BudgetOb_.uid.equals(item.uid));
      case TrashEntityType.category:
        _removeByUid(
          _store.box<CategoryOb>(),
          CategoryOb_.uid.equals(item.uid),
        );
      case TrashEntityType.goal:
        _removeByUid(_store.box<GoalOb>(), GoalOb_.uid.equals(item.uid));
    }
  }

  void _removeByUid<T>(Box<T> box, Condition<T> condition) {
    final query = box.query(condition).build();
    try {
      query.remove();
    } finally {
      query.close();
    }
  }
}
