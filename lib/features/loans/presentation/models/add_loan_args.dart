import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'add_loan_args.freezed.dart';

/// Navigation arguments for Add/Edit Loan Screen.
@freezed
abstract class AddLoanArgs with _$AddLoanArgs {
  /// Creates an [AddLoanArgs].
  const factory AddLoanArgs({
    @Default(<Account>[]) List<Account> accounts,
    Loan? existingLoan,
    LoansCubit? cubit,
  }) = _AddLoanArgs;
}
