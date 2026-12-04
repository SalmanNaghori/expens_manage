import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/goals/domain/entities/goal.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox entity for a flexible savings Goal (Step 9).
@Entity()
class GoalOb {
  /// Creates a [GoalOb].
  GoalOb({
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
    required this.iconName,
    required this.targetAmountMinor,
    this.deadlineMs,
    this.defaultAccountUid,
    required this.colorValue,
    this.isAchieved = false,
  });

  /// Maps a domain [Goal] to an ObjectBox [GoalOb].
  factory GoalOb.fromDomain(Goal goal, {int existingId = 0}) {
    return GoalOb(
      id: existingId,
      uid: goal.uid,
      userId: goal.userId,
      createdAtMs: goal.createdAt.millisecondsSinceEpoch,
      updatedAtMs: goal.updatedAt.millisecondsSinceEpoch,
      deletedAtMs: goal.deletedAt?.millisecondsSinceEpoch,
      syncStatus: goal.syncStatus.name,
      version: goal.version,
      deviceId: goal.deviceId,
      profileUid: goal.profileUid,
      name: goal.name,
      iconName: goal.iconName,
      targetAmountMinor: goal.targetAmountMinor,
      deadlineMs: goal.deadlineUtc?.millisecondsSinceEpoch,
      defaultAccountUid: goal.defaultAccountUid,
      colorValue: goal.colorValue,
      isAchieved: goal.isAchieved,
    );
  }

  /// Converts this ObjectBox row to a domain [Goal].
  Goal toDomain() {
    return Goal(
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
      iconName: iconName,
      targetAmountMinor: targetAmountMinor,
      deadlineUtc: deadlineMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(deadlineMs!, isUtc: true),
      defaultAccountUid: defaultAccountUid,
      colorValue: colorValue,
      isAchieved: isAchieved,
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
  String name;
  String iconName;
  int targetAmountMinor;
  int? deadlineMs;
  String? defaultAccountUid;
  int colorValue;
  bool isAchieved;
}
