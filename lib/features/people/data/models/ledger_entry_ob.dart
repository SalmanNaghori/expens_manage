import 'package:objectbox/objectbox.dart';

/// ObjectBox entity for a LedgerEntry in the Udhar/split ledger (Step 10).
@Entity()
class LedgerEntryOb {
  /// Creates a [LedgerEntryOb].
  LedgerEntryOb({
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
    required this.personUid,
    required this.type,
    required this.amountMinor,
    required this.dateUtcMs,
    this.note = '',
    this.linkedTransactionUid,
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
  String personUid;
  String type;
  int amountMinor;
  int dateUtcMs;
  String note;
  String? linkedTransactionUid;
}
