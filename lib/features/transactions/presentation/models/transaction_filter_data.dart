import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_filter_data.freezed.dart';

/// Freezed model for active transaction filtering.
@freezed
abstract class TransactionFilterData with _$TransactionFilterData {
  /// Creates a [TransactionFilterData].
  const factory TransactionFilterData({
    String? accountUid,
    String? categoryUid,
    String? type,
    DateTime? startDateUtc,
    DateTime? endDateUtc,
    @Default('') String searchQuery,
  }) = _TransactionFilterData;
}
