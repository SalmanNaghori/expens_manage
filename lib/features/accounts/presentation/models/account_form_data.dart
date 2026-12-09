import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_form_data.freezed.dart';

/// Form state data model for creating or editing an account.
@freezed
abstract class AccountFormData with _$AccountFormData {
  /// Creates an [AccountFormData].
  const factory AccountFormData({
    @Default('') String name,
    @Default('') String bankName,
    @Default('savings') String typeName,
    @Default('INR') String currency,
    @Default(0) int openingBalanceMinor,
    @Default(0xFFC93D22) int colorValue,
    @Default(0) int accentColorValue,
  }) = _AccountFormData;
}
