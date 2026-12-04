import 'package:expens_manage/features/accounts/domain/entities/account.dart';

/// Contract for managing [Account] persistence.
abstract interface class AccountRepository {
  /// Returns all non-deleted accounts.
  Future<List<Account>> getAll({bool includeArchived = false});

  /// Returns the account matching [uid], or `null` if not found or deleted.
  Future<Account?> getByUid(String uid);

  /// Creates or updates [account] and enqueues an outbox item.
  Future<Account> save(Account account);

  /// Soft-deletes the account matching [uid] and enqueues a delete outbox item.
  Future<void> delete(String uid);
}
