import 'package:freezed_annotation/freezed_annotation.dart';

part 'add_transaction_args.freezed.dart';

/// Navigation arguments model for Add / Edit Transaction screen.
@freezed
abstract class AddTransactionArgs with _$AddTransactionArgs {
  /// Creates an [AddTransactionArgs].
  const factory AddTransactionArgs({
    String? initialType,
    String? preselectedAccountUid,
    String? preselectedCategoryUid,
    String? editingTransactionUid,
  }) = _AddTransactionArgs;
}
