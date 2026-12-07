import 'package:equatable/equatable.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';

/// Predefined date ranges for quick filtering.
enum DateRangePreset {
  all,
  today,
  yesterday,
  thisWeek,
  thisMonth,
  lastMonth,
  custom;

  /// Human-readable label.
  String get label => switch (this) {
    DateRangePreset.all => 'All Time',
    DateRangePreset.today => 'Today',
    DateRangePreset.yesterday => 'Yesterday',
    DateRangePreset.thisWeek => 'This Week',
    DateRangePreset.thisMonth => 'This Month',
    DateRangePreset.lastMonth => 'Last Month',
    DateRangePreset.custom => 'Custom Range',
  };
}

/// Supported sorting options for search results.
enum TransactionSortOption {
  newestFirst,
  oldestFirst,
  highestAmount,
  lowestAmount;

  /// Human-readable label.
  String get label => switch (this) {
    TransactionSortOption.newestFirst => 'Newest First',
    TransactionSortOption.oldestFirst => 'Oldest First',
    TransactionSortOption.highestAmount => 'Highest Amount',
    TransactionSortOption.lowestAmount => 'Lowest Amount',
  };
}

/// Comprehensive filter and sorting criteria for querying transactions.
class TransactionFilter extends Equatable {
  /// Creates a [TransactionFilter].
  const TransactionFilter({
    this.searchQuery = '',
    this.accountUids = const <String>{},
    this.categoryUids = const <String>{},
    this.accountUid,
    this.categoryUid,
    this.type,
    this.datePreset = DateRangePreset.all,
    this.startDateUtc,
    this.endDateUtc,
    this.minAmountMinor,
    this.maxAmountMinor,
    this.sortOption = TransactionSortOption.newestFirst,
  });

  /// Free-text search matching payee, note, or amount string.
  final String searchQuery;

  /// Set of selected account UIDs (multiple selection).
  final Set<String> accountUids;

  /// Set of selected category UIDs (multiple selection).
  final Set<String> categoryUids;

  /// Optional single account filter (backwards compatibility).
  final String? accountUid;

  /// Optional single category filter (backwards compatibility).
  final String? categoryUid;

  /// Optional transaction type filter (Income, Expense, Transfer).
  final TransactionType? type;

  /// Date range preset selection.
  final DateRangePreset datePreset;

  /// Optional inclusive start date in UTC.
  final DateTime? startDateUtc;

  /// Optional inclusive end date in UTC.
  final DateTime? endDateUtc;

  /// Optional minimum amount in minor units.
  final int? minAmountMinor;

  /// Optional maximum amount in minor units.
  final int? maxAmountMinor;

  /// Active sorting order.
  final TransactionSortOption sortOption;

  /// Whether any filter (other than default sorting) is active.
  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      accountUids.isNotEmpty ||
      categoryUids.isNotEmpty ||
      accountUid != null ||
      categoryUid != null ||
      type != null ||
      datePreset != DateRangePreset.all ||
      startDateUtc != null ||
      endDateUtc != null ||
      minAmountMinor != null ||
      maxAmountMinor != null;

  /// Number of active filter rules applied.
  int get activeFilterCount {
    var count = 0;
    if (searchQuery.trim().isNotEmpty) count++;
    if (accountUids.isNotEmpty || accountUid != null) count++;
    if (categoryUids.isNotEmpty || categoryUid != null) count++;
    if (type != null) count++;
    if (datePreset != DateRangePreset.all || startDateUtc != null) count++;
    if (minAmountMinor != null || maxAmountMinor != null) count++;
    return count;
  }

  /// Returns a copy with updated filter fields.
  TransactionFilter copyWith({
    String? searchQuery,
    Set<String>? accountUids,
    Set<String>? categoryUids,
    String? accountUid,
    bool clearAccount = false,
    String? categoryUid,
    bool clearCategory = false,
    TransactionType? type,
    bool clearType = false,
    DateRangePreset? datePreset,
    DateTime? startDateUtc,
    DateTime? endDateUtc,
    bool clearDateRange = false,
    int? minAmountMinor,
    int? maxAmountMinor,
    bool clearAmountRange = false,
    TransactionSortOption? sortOption,
  }) {
    return TransactionFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      accountUids: accountUids ?? this.accountUids,
      categoryUids: categoryUids ?? this.categoryUids,
      accountUid: clearAccount ? null : (accountUid ?? this.accountUid),
      categoryUid: clearCategory ? null : (categoryUid ?? this.categoryUid),
      type: clearType ? null : (type ?? this.type),
      datePreset: datePreset ?? this.datePreset,
      startDateUtc: clearDateRange ? null : (startDateUtc ?? this.startDateUtc),
      endDateUtc: clearDateRange ? null : (endDateUtc ?? this.endDateUtc),
      minAmountMinor: clearAmountRange
          ? null
          : (minAmountMinor ?? this.minAmountMinor),
      maxAmountMinor: clearAmountRange
          ? null
          : (maxAmountMinor ?? this.maxAmountMinor),
      sortOption: sortOption ?? this.sortOption,
    );
  }

  /// Applies this filter criteria and sorting order to [transactions].
  List<TransactionEntry> apply(List<TransactionEntry> transactions) {
    final q = searchQuery.trim().toLowerCase();
    final now = AppDateUtils.nowUtc();
    final localNow = DateTime.now();

    // Resolve date bounds based on datePreset or explicit dates.
    DateTime? resolvedStart = startDateUtc;
    DateTime? resolvedEnd = endDateUtc;

    if (datePreset != DateRangePreset.all &&
        datePreset != DateRangePreset.custom) {
      switch (datePreset) {
        case DateRangePreset.today:
          resolvedStart = DateTime.utc(now.year, now.month, now.day);
          resolvedEnd = now;
        case DateRangePreset.yesterday:
          final yest = now.subtract(const Duration(days: 1));
          resolvedStart = DateTime.utc(yest.year, yest.month, yest.day);
          resolvedEnd = DateTime.utc(
            yest.year,
            yest.month,
            yest.day,
            23,
            59,
            59,
          );
        case DateRangePreset.thisWeek:
          final weekday = localNow.weekday; // 1 = Monday
          final monday = localNow.subtract(Duration(days: weekday - 1));
          resolvedStart = DateTime.utc(monday.year, monday.month, monday.day);
          resolvedEnd = now;
        case DateRangePreset.thisMonth:
          resolvedStart = DateTime.utc(now.year, now.month, 1);
          resolvedEnd = now;
        case DateRangePreset.lastMonth:
          final lastMonthYear = now.month == 1 ? now.year - 1 : now.year;
          final lastMonthNum = now.month == 1 ? 12 : now.month - 1;
          final lastDay = DateTime(lastMonthYear, lastMonthNum + 1, 0).day;
          resolvedStart = DateTime.utc(lastMonthYear, lastMonthNum, 1);
          resolvedEnd = DateTime.utc(
            lastMonthYear,
            lastMonthNum,
            lastDay,
            23,
            59,
            59,
          );
        case DateRangePreset.all:
        case DateRangePreset.custom:
          break;
      }
    }

    final filtered = transactions.where((TransactionEntry tx) {
      if (tx.isDeleted) {
        return false;
      }

      // Free-text query matching payee, note, or amount formatted string
      if (q.isNotEmpty) {
        final decimal = MoneyUtils.toDecimalString(tx.amountMinor);
        final haystack = '${tx.payee} ${tx.note} $decimal ${tx.amountMinor}'
            .toLowerCase();
        if (!haystack.contains(q)) {
          return false;
        }
      }

      // Account filter
      if (accountUids.isNotEmpty) {
        final matchAccount =
            accountUids.contains(tx.accountUid) ||
            (tx.toAccountUid != null && accountUids.contains(tx.toAccountUid));
        if (!matchAccount) {
          return false;
        }
      } else if (accountUid != null && tx.accountUid != accountUid) {
        return false;
      }

      // Category filter
      if (categoryUids.isNotEmpty) {
        if (!categoryUids.contains(tx.categoryUid)) {
          return false;
        }
      } else if (categoryUid != null && tx.categoryUid != categoryUid) {
        return false;
      }

      // Type filter
      if (type != null && tx.type != type) {
        return false;
      }

      // Date range filter
      if (resolvedStart != null &&
          tx.dateUtc.isBefore(AppDateUtils.startOfDayUtc(resolvedStart))) {
        return false;
      }
      if (resolvedEnd != null &&
          tx.dateUtc.isAfter(AppDateUtils.endOfDayUtc(resolvedEnd))) {
        return false;
      }

      // Amount filter
      if (minAmountMinor != null && tx.amountMinor < minAmountMinor!) {
        return false;
      }
      if (maxAmountMinor != null && tx.amountMinor > maxAmountMinor!) {
        return false;
      }

      return true;
    }).toList();

    // Sort filtered results
    filtered.sort((TransactionEntry a, TransactionEntry b) {
      return switch (sortOption) {
        TransactionSortOption.newestFirst => b.dateUtc.compareTo(a.dateUtc),
        TransactionSortOption.oldestFirst => a.dateUtc.compareTo(b.dateUtc),
        TransactionSortOption.highestAmount => b.amountMinor.compareTo(
          a.amountMinor,
        ),
        TransactionSortOption.lowestAmount => a.amountMinor.compareTo(
          b.amountMinor,
        ),
      };
    });

    return filtered;
  }

  @override
  List<Object?> get props => <Object?>[
    searchQuery,
    accountUids,
    categoryUids,
    accountUid,
    categoryUid,
    type,
    datePreset,
    startDateUtc,
    endDateUtc,
    minAmountMinor,
    maxAmountMinor,
    sortOption,
  ];
}
