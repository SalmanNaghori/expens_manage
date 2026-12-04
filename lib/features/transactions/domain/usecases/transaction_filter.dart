import 'package:equatable/equatable.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';

/// Filter criteria for querying/displaying transactions.
class TransactionFilter extends Equatable {
  /// Creates a [TransactionFilter].
  const TransactionFilter({
    this.searchQuery = '',
    this.accountUid,
    this.categoryUid,
    this.type,
    this.startDateUtc,
    this.endDateUtc,
    this.minAmountMinor,
    this.maxAmountMinor,
    this.tagUid,
  });

  /// Free-text search matching payee or note.
  final String searchQuery;

  /// Optional account filter.
  final String? accountUid;

  /// Optional category filter.
  final String? categoryUid;

  /// Optional transaction type filter.
  final TransactionType? type;

  /// Optional inclusive start date in UTC.
  final DateTime? startDateUtc;

  /// Optional inclusive end date in UTC.
  final DateTime? endDateUtc;

  /// Optional minimum amount in minor units.
  final int? minAmountMinor;

  /// Optional maximum amount in minor units.
  final int? maxAmountMinor;

  /// Optional custom tag filter.
  final String? tagUid;

  /// Whether any filter is active.
  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      accountUid != null ||
      categoryUid != null ||
      type != null ||
      startDateUtc != null ||
      endDateUtc != null ||
      minAmountMinor != null ||
      maxAmountMinor != null ||
      tagUid != null;

  /// Returns a copy with updated filter fields.
  TransactionFilter copyWith({
    String? searchQuery,
    String? accountUid,
    bool clearAccount = false,
    String? categoryUid,
    bool clearCategory = false,
    TransactionType? type,
    bool clearType = false,
    DateTime? startDateUtc,
    DateTime? endDateUtc,
    bool clearDateRange = false,
    int? minAmountMinor,
    int? maxAmountMinor,
    bool clearAmountRange = false,
    String? tagUid,
    bool clearTag = false,
  }) {
    return TransactionFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      accountUid: clearAccount ? null : (accountUid ?? this.accountUid),
      categoryUid: clearCategory ? null : (categoryUid ?? this.categoryUid),
      type: clearType ? null : (type ?? this.type),
      startDateUtc: clearDateRange ? null : (startDateUtc ?? this.startDateUtc),
      endDateUtc: clearDateRange ? null : (endDateUtc ?? this.endDateUtc),
      minAmountMinor: clearAmountRange
          ? null
          : (minAmountMinor ?? this.minAmountMinor),
      maxAmountMinor: clearAmountRange
          ? null
          : (maxAmountMinor ?? this.maxAmountMinor),
      tagUid: clearTag ? null : (tagUid ?? this.tagUid),
    );
  }

  /// Applies this filter to [transactions].
  List<TransactionEntry> apply(List<TransactionEntry> transactions) {
    final q = searchQuery.trim().toLowerCase();
    return transactions.where((TransactionEntry tx) {
      if (tx.isDeleted) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack = '${tx.payee} ${tx.note}'.toLowerCase();
        if (!haystack.contains(q)) {
          return false;
        }
      }
      if (accountUid != null && tx.accountUid != accountUid) {
        return false;
      }
      if (categoryUid != null && tx.categoryUid != categoryUid) {
        return false;
      }
      if (type != null && tx.type != type) {
        return false;
      }
      if (startDateUtc != null &&
          tx.dateUtc.isBefore(AppDateUtils.startOfDayUtc(startDateUtc!))) {
        return false;
      }
      if (endDateUtc != null &&
          tx.dateUtc.isAfter(AppDateUtils.endOfDayUtc(endDateUtc!))) {
        return false;
      }
      if (minAmountMinor != null && tx.amountMinor < minAmountMinor!) {
        return false;
      }
      if (maxAmountMinor != null && tx.amountMinor > maxAmountMinor!) {
        return false;
      }
      if (tagUid != null && !tx.tagUids.contains(tagUid)) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  List<Object?> get props => <Object?>[
    searchQuery,
    accountUid,
    categoryUid,
    type,
    startDateUtc,
    endDateUtc,
    minAmountMinor,
    maxAmountMinor,
    tagUid,
  ];
}
