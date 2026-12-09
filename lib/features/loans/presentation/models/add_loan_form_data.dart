import 'package:freezed_annotation/freezed_annotation.dart';

part 'add_loan_form_data.freezed.dart';

/// Form state model for Add/Edit Loan screen.
@freezed
abstract class AddLoanFormData with _$AddLoanFormData {
  /// Creates an [AddLoanFormData].
  const factory AddLoanFormData({
    @Default('') String name,
    @Default('given') String direction,
    @Default(0) int principalMinor,
    @Default(0.0) double annualInterestRate,
    @Default(12) int tenureMonths,
    @Default('reducing') String interestMethod,
    @Default('') String accountUid,
    @Default(false) bool useCustomEmi,
    @Default(0) int customEmiMinor,
    @Default(1) int reminderDays,
  }) = _AddLoanFormData;
}
