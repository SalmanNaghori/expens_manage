import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox entity for [Account].
@Entity()
class AccountOb {
  /// Creates an [AccountOb].
  AccountOb({
    this.id = 0,
    required this.uid,
    this.userId,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncStatus,
    required this.version,
    required this.deviceId,
    this.profileUid = '',
    required this.name,
    required this.bankName,
    required this.type,
    required this.currency,
    required this.openingBalanceMinor,
    required this.colorValue,
    this.accentColorValue = 0,
    this.accountNumberLast4 = '',
    this.creditLimitMinor = 0,
    this.statementDay = 0,
    this.dueDay = 0,
    this.notes = '',
    this.isArchived = false,
  });

  /// Maps a domain [Account] into an [AccountOb].
  factory AccountOb.fromDomain(Account domain, {int existingId = 0}) {
    return AccountOb(
      id: existingId,
      uid: domain.uid,
      userId: domain.userId,
      createdAtMs: domain.createdAt.toUtc().millisecondsSinceEpoch,
      updatedAtMs: domain.updatedAt.toUtc().millisecondsSinceEpoch,
      deletedAtMs: domain.deletedAt?.toUtc().millisecondsSinceEpoch,
      syncStatus: domain.syncStatus.name,
      version: domain.version,
      deviceId: domain.deviceId,
      profileUid: domain.profileUid,
      name: domain.name,
      bankName: domain.bankName,
      type: domain.type.name,
      currency: domain.currency,
      openingBalanceMinor: domain.openingBalanceMinor,
      colorValue: domain.colorValue,
      accentColorValue: domain.accentColorValue,
      accountNumberLast4: domain.accountNumberLast4,
      creditLimitMinor: domain.creditLimitMinor,
      statementDay: domain.statementDay,
      dueDay: domain.dueDay,
      notes: domain.notes,
      isArchived: domain.isArchived,
    );
  }

  @Id()
  int id;

  @Unique()
  String uid;

  String? userId;
  int createdAtMs;
  int updatedAtMs;
  int? deletedAtMs;
  String syncStatus;
  int version;
  String deviceId;

  @Index()
  String profileUid;

  String name;
  String bankName;
  String type;
  String currency;
  int openingBalanceMinor;
  int colorValue;
  int accentColorValue;
  String accountNumberLast4;
  int creditLimitMinor;
  int statementDay;
  int dueDay;
  String notes;
  bool isArchived;

  /// Converts this ObjectBox record into a domain [Account].
  Account toDomain() {
    return Account(
      uid: uid,
      userId: userId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMs, isUtc: true),
      deletedAt: deletedAtMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(deletedAtMs!, isUtc: true),
      syncStatus: SyncStatus.fromString(syncStatus),
      version: version,
      deviceId: deviceId,
      profileUid: profileUid,
      name: name,
      bankName: bankName,
      type: AccountType.fromString(type),
      currency: currency,
      openingBalanceMinor: openingBalanceMinor,
      colorValue: colorValue,
      accentColorValue: accentColorValue,
      accountNumberLast4: accountNumberLast4,
      creditLimitMinor: creditLimitMinor,
      statementDay: statementDay,
      dueDay: dueDay,
      notes: notes,
      isArchived: isArchived,
    );
  }
}
