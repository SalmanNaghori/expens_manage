import 'package:objectbox/objectbox.dart';

/// ObjectBox entity for a RecurringRule (Step 11).
@Entity()
class RecurringRuleOb {
  /// Creates a [RecurringRuleOb].
  RecurringRuleOb({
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
    required this.accountUid,
    this.toAccountUid,
    required this.categoryUid,
    required this.type,
    required this.amountMinor,
    this.payee = '',
    this.note = '',
    required this.frequency,
    required this.startDateUtcMs,
    this.endDateUtcMs,
    required this.nextRunDateUtcMs,
    this.isActive = true,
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
  String accountUid;
  String? toAccountUid;
  String categoryUid;
  String type;
  int amountMinor;
  String payee;
  String note;
  String frequency;
  int startDateUtcMs;
  int? endDateUtcMs;
  int nextRunDateUtcMs;
  bool isActive;
}
