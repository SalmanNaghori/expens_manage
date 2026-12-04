import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';

/// Base state for [AccountsCubit].
sealed class AccountsState extends Equatable {
  const AccountsState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state before accounts are loaded.
final class AccountsInitial extends AccountsState {
  const AccountsInitial();
}

/// Loading accounts and computed balances.
final class AccountsLoading extends AccountsState {
  const AccountsLoading();
}

/// Accounts loaded successfully.
final class AccountsSuccess extends AccountsState {
  const AccountsSuccess({required this.accounts, required this.showArchived});

  /// Accounts paired with their computed balances.
  final List<AccountWithBalance> accounts;

  /// Whether archived accounts are currently included.
  final bool showArchived;

  /// Sum of active account balances in minor units.
  int get totalActiveBalanceMinor => accounts
      .where((AccountWithBalance item) => !item.account.isArchived)
      .fold<int>(
        0,
        (int sum, AccountWithBalance item) => sum + item.balanceMinor,
      );

  @override
  List<Object?> get props => <Object?>[accounts, showArchived];
}

/// Account operation failed.
final class AccountsError extends AccountsState {
  const AccountsError(this.message);

  /// User-friendly error message.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
