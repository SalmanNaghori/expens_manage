import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/goals/domain/entities/goal_contribution.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox entity for a contribution/withdrawal on a Goal (Step 9).
@Entity()
class GoalContributionOb {
  /// Creates a [GoalContributionOb].
  GoalContributionOb({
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
    required this.goalUid,
    required this.accountUid,
    required this.amountMinor,
    this.isWithdrawal = false,
    required this.dateUtcMs,
    this.note = '',
    this.linkedTransactionUid,
  });

  /// Maps a domain [GoalContribution] to an ObjectBox [GoalContributionOb].
  factory GoalContributionOb.fromDomain(
    GoalContribution contribution, {
    int existingId = 0,
  }) {
    return GoalContributionOb(
      id: existingId,
      uid: contribution.uid,
      userId: contribution.userId,
      createdAtMs: contribution.createdAt.millisecondsSinceEpoch,
      updatedAtMs: contribution.updatedAt.millisecondsSinceEpoch,
      deletedAtMs: contribution.deletedAt?.millisecondsSinceEpoch,
      syncStatus: contribution.syncStatus.name,
      version: contribution.version,
      deviceId: contribution.deviceId,
      profileUid: contribution.profileUid,
      goalUid: contribution.goalUid,
      accountUid: contribution.accountUid,
      amountMinor: contribution.amountMinor,
      isWithdrawal: contribution.isWithdrawal,
      dateUtcMs: contribution.dateUtc.millisecondsSinceEpoch,
      note: contribution.note,
      linkedTransactionUid: contribution.linkedTransactionUid,
    );
  }

  /// Converts this ObjectBox row to a domain [GoalContribution].
  GoalContribution toDomain() {
    return GoalContribution(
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
      goalUid: goalUid,
      accountUid: accountUid,
      amountMinor: amountMinor,
      isWithdrawal: isWithdrawal,
      dateUtc: DateTime.fromMillisecondsSinceEpoch(dateUtcMs, isUtc: true),
      note: note,
      linkedTransactionUid: linkedTransactionUid,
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

  String profileUid;
  String goalUid;
  String accountUid;
  int amountMinor;
  bool isWithdrawal;
  int dateUtcMs;
  String note;
  String? linkedTransactionUid;
}
