import 'package:objectbox/objectbox.dart';

/// ObjectBox entity for a TransactionTemplate (Step 11).
@Entity()
class TransactionTemplateOb {
  /// Creates a [TransactionTemplateOb].
  TransactionTemplateOb({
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
    required this.accountUid,
    this.toAccountUid,
    required this.categoryUid,
    required this.type,
    required this.amountMinor,
    this.payee = '',
    this.note = '',
  });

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

  String profileUid;
  String name;
  String accountUid;
  String? toAccountUid;
  String categoryUid;
  String type;
  int amountMinor;
  String payee;
  String note;
}
