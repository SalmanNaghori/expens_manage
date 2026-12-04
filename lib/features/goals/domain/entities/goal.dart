import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';

/// Domain entity representing a flexible savings goal.
class Goal extends SyncEntity {
  /// Creates a [Goal].
  const Goal({
    required super.uid,
    super.userId,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    required super.syncStatus,
    required super.version,
    required super.deviceId,
    this.profileUid = '',
    required this.name,
    required this.iconName,
    required this.targetAmountMinor,
    this.deadlineUtc,
    this.defaultAccountUid,
    required this.colorValue,
    this.isAchieved = false,
  });

  /// Owning `Profile.uid`.
  final String profileUid;

  /// Display name of the goal (e.g. "Emergency Fund").
  final String name;

  /// Material icon identifier name.
  final String iconName;

  /// Target amount in minor units.
  final int targetAmountMinor;

  /// Optional target completion date in UTC.
  final DateTime? deadlineUtc;

  /// Optional default account UID for contributions.
  final String? defaultAccountUid;

  /// ARGB color integer.
  final int colorValue;

  /// Whether the target amount has been reached.
  final bool isAchieved;

  /// Returns a copy with updated fields.
  Goal copyWith({
    String? profileUid,
    String? name,
    String? iconName,
    int? targetAmountMinor,
    DateTime? deadlineUtc,
    bool clearDeadline = false,
    String? defaultAccountUid,
    bool clearDefaultAccount = false,
    int? colorValue,
    bool? isAchieved,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return Goal(
      uid: uid,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      syncStatus: syncStatus ?? this.syncStatus,
      version: version ?? this.version,
      deviceId: deviceId ?? this.deviceId,
      profileUid: profileUid ?? this.profileUid,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      targetAmountMinor: targetAmountMinor ?? this.targetAmountMinor,
      deadlineUtc: clearDeadline ? null : (deadlineUtc ?? this.deadlineUtc),
      defaultAccountUid: clearDefaultAccount
          ? null
          : (defaultAccountUid ?? this.defaultAccountUid),
      colorValue: colorValue ?? this.colorValue,
      isAchieved: isAchieved ?? this.isAchieved,
    );
  }

  /// Serializes this goal for JSON backup/export.
  Map<String, Object?> toJson() => <String, Object?>{
    'uid': uid,
    'userId': userId,
    'createdAtMs': createdAt.millisecondsSinceEpoch,
    'updatedAtMs': updatedAt.millisecondsSinceEpoch,
    'deletedAtMs': deletedAt?.millisecondsSinceEpoch,
    'syncStatus': syncStatus.name,
    'version': version,
    'deviceId': deviceId,
    'profileUid': profileUid,
    'name': name,
    'iconName': iconName,
    'targetAmountMinor': targetAmountMinor,
    'deadlineMs': deadlineUtc?.millisecondsSinceEpoch,
    'defaultAccountUid': defaultAccountUid,
    'colorValue': colorValue,
    'isAchieved': isAchieved,
  };

  /// Deserializes a [Goal] from JSON.
  factory Goal.fromJson(Map<String, dynamic> json) {
    final deletedAtMs = json['deletedAtMs'] as int?;
    final deadlineMs = json['deadlineMs'] as int?;
    return Goal(
      uid: json['uid'] as String,
      userId: json['userId'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        json['createdAtMs'] as int,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        json['updatedAtMs'] as int,
        isUtc: true,
      ),
      deletedAt: deletedAtMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(deletedAtMs, isUtc: true),
      syncStatus: SyncStatus.fromString((json['syncStatus'] as String?) ?? ''),
      version: (json['version'] as int?) ?? 1,
      deviceId: (json['deviceId'] as String?) ?? '',
      profileUid: (json['profileUid'] as String?) ?? '',
      name: json['name'] as String,
      iconName: (json['iconName'] as String?) ?? 'savings',
      targetAmountMinor: json['targetAmountMinor'] as int,
      deadlineUtc: deadlineMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(deadlineMs, isUtc: true),
      defaultAccountUid: json['defaultAccountUid'] as String?,
      colorValue: (json['colorValue'] as int?) ?? 0xFF0F766E,
      isAchieved: (json['isAchieved'] as bool?) ?? false,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    uid,
    userId,
    createdAt,
    updatedAt,
    deletedAt,
    syncStatus,
    version,
    deviceId,
    profileUid,
    name,
    iconName,
    targetAmountMinor,
    deadlineUtc,
    defaultAccountUid,
    colorValue,
    isAchieved,
  ];
}
