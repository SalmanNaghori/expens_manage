import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/accounts/domain/usecases/save_account_usecase.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Manages account listing, creation, editing, and archiving.
class AccountsCubit extends Cubit<AccountsState> {
  /// Creates an [AccountsCubit].
  AccountsCubit({
    required GetAccountsWithBalancesUseCase getAccountsWithBalances,
    required SaveAccountUseCase saveAccount,
    required ArchiveAccountUseCase archiveAccount,
    required Talker talker,
  }) : _getAccountsWithBalances = getAccountsWithBalances,
       _saveAccount = saveAccount,
       _archiveAccount = archiveAccount,
       _talker = talker,
       super(const AccountsInitial());

  final GetAccountsWithBalancesUseCase _getAccountsWithBalances;
  final SaveAccountUseCase _saveAccount;
  final ArchiveAccountUseCase _archiveAccount;
  final Talker _talker;

  bool _showArchived = false;

  /// Loads accounts and their computed balances.
  Future<void> load({bool? showArchived}) async {
    if (showArchived != null) {
      _showArchived = showArchived;
    }
    emit(const AccountsLoading());
    try {
      final list = await _getAccountsWithBalances(
        includeArchived: _showArchived,
      );
      if (isClosed) {
        return;
      }
      _talker.info('Loaded accounts count=${list.length}');
      emit(AccountsSuccess(accounts: list, showArchived: _showArchived));
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'AccountsCubit.load');
      if (!isClosed) {
        emit(AccountsError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'AccountsCubit.load');
      if (!isClosed) {
        emit(const AccountsError('Unable to load accounts.'));
      }
    }
  }

  /// Creates or updates an account and reloads the list.
  Future<bool> saveAccount({
    Account? existing,
    required String name,
    required String bankName,
    required AccountType type,
    required String currency,
    required int openingBalanceMinor,
    required int colorValue,
    int accentColorValue = 0,
    String accountNumberLast4 = '',
    int creditLimitMinor = 0,
    int statementDay = 0,
    int dueDay = 0,
    String notes = '',
  }) async {
    try {
      final saved = await _saveAccount(
        existing: existing,
        name: name,
        bankName: bankName,
        type: type,
        currency: currency,
        openingBalanceMinor: openingBalanceMinor,
        colorValue: colorValue,
        accentColorValue: accentColorValue,
        accountNumberLast4: accountNumberLast4,
        creditLimitMinor: creditLimitMinor,
        statementDay: statementDay,
        dueDay: dueDay,
        notes: notes,
        isArchived: existing?.isArchived ?? false,
      );
      _talker.info('Saved account uid=${saved.uid}');
      await load();
      return true;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'AccountsCubit.saveAccount');
      if (!isClosed) {
        emit(AccountsError(error.message));
      }
      return false;
    } catch (error, stack) {
      _talker.handle(error, stack, 'AccountsCubit.saveAccount');
      if (!isClosed) {
        emit(const AccountsError('Unable to save account.'));
      }
      return false;
    }
  }

  /// Archives or unarchives [account] and reloads the list.
  Future<void> toggleArchive(Account account) async {
    try {
      await _archiveAccount(account, isArchived: !account.isArchived);
      _talker.info(
        'Toggled archive account uid=${account.uid} '
        'archived=${!account.isArchived}',
      );
      await load();
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'AccountsCubit.toggleArchive');
      if (!isClosed) {
        emit(AccountsError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'AccountsCubit.toggleArchive');
      if (!isClosed) {
        emit(const AccountsError('Unable to update account status.'));
      }
    }
  }
}
