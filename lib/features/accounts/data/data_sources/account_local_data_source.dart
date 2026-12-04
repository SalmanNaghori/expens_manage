import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/features/accounts/data/models/account_ob.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/objectbox.g.dart' hide StorageException;

/// Local ObjectBox data source for [Account] records.
abstract interface class AccountLocalDataSource {
  /// Returns all non-deleted accounts.
  Future<List<Account>> getAll({bool includeArchived = false});

  /// Returns an account (including soft-deleted if [includeDeleted]) by [uid].
  Future<Account?> getByUid(String uid, {bool includeDeleted = false});

  /// Inserts or updates [account] in ObjectBox.
  Future<Account> put(Account account);
}

/// ObjectBox-backed [AccountLocalDataSource].
class ObjectBoxAccountLocalDataSource implements AccountLocalDataSource {
  /// Creates an [ObjectBoxAccountLocalDataSource].
  ObjectBoxAccountLocalDataSource(this._box);

  final Box<AccountOb> _box;

  @override
  Future<List<Account>> getAll({bool includeArchived = false}) async {
    try {
      Condition<AccountOb> condition = AccountOb_.deletedAtMs.isNull();
      if (!includeArchived) {
        condition = condition.and(AccountOb_.isArchived.equals(false));
      }
      final query = _box.query(condition).order(AccountOb_.name).build();
      try {
        return query.find().map((AccountOb ob) => ob.toDomain()).toList();
      } finally {
        query.close();
      }
    } catch (error) {
      throw StorageException('Failed to load accounts.', cause: error);
    }
  }

  @override
  Future<Account?> getByUid(String uid, {bool includeDeleted = false}) async {
    try {
      final existing = _findObByUid(uid);
      if (existing == null) {
        return null;
      }
      if (!includeDeleted && existing.deletedAtMs != null) {
        return null;
      }
      return existing.toDomain();
    } catch (error) {
      throw StorageException('Failed to read account $uid.', cause: error);
    }
  }

  @override
  Future<Account> put(Account account) async {
    try {
      final existing = _findObByUid(account.uid);
      final ob = AccountOb.fromDomain(account, existingId: existing?.id ?? 0);
      _box.put(ob);
      return ob.toDomain();
    } catch (error) {
      throw StorageException('Failed to save account.', cause: error);
    }
  }

  AccountOb? _findObByUid(String uid) {
    final query = _box.query(AccountOb_.uid.equals(uid)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }
}
