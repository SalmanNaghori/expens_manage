import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';

/// Domain entity representing a contribution or withdrawal on a [Goal].
class GoalContribution extends SyncEntity {
  /// Creates a [GoalContribution].
  const GoalContribution({
    required super.uid,
    super.userId,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    required super.syncStatus,
    required super.version,
    required super.deviceId,
    this.profileUid = '',
    required this.goalUid,
    required this.accountUid,
    required this.amountMinor,
    this.isWithdrawal = false,
    required this.dateUtc,
    this.note = '',
    this.linkedTransactionUid,
  });

  /// Owning `Profile.uid`.
  final String profileUid;

  /// Parent `Goal.uid`.
  final String goalUid;

  /// Source/destination `Account.uid`.
  final String accountUid;

  /// Positive amount in minor units.
  final int amountMinor;

  /// `true` when funds are withdrawn from the goal instead of added.
  final bool isWithdrawal;

  /// Contribution date in UTC.
  final DateTime dateUtc;

  /// Optional note.
  final String note;

  /// Optional linked transaction UID.
  final String? linkedTransactionUid;

  /// Returns a copy with updated fields.
  GoalContribution copyWith({
    String? profileUid,
    String? goalUid,
    String? accountUid,
    int? amountMinor,
    bool? isWithdrawal,
    DateTime? dateUtc,
    String? note,
    String? linkedTransactionUid,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return GoalContribution(
      uid: uid,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      syncStatus: syncStatus ?? this.syncStatus,
      version: version ?? this.version,
      deviceId: deviceId ?? this.deviceId,
      profileUid: profileUid ?? this.profileUid,
      goalUid: goalUid ?? this.goalUid,
      accountUid: accountUid ?? this.accountUid,
      amountMinor: amountMinor ?? this.amountMinor,
      isWithdrawal: isWithdrawal ?? this.isWithdrawal,
      dateUtc: dateUtc ?? this.dateUtc,
      note: note ?? this.note,
      linkedTransactionUid: linkedTransactionUid ?? this.linkedTransactionUid,
    );
  }

  /// Serializes this contribution for JSON backup/export.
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
    'goalUid': goalUid,
    'accountUid': accountUid,
    'amountMinor': amountMinor,
    'isWithdrawal': isWithdrawal,
    'dateUtcMs': dateUtc.millisecondsSinceEpoch,
    'note': note,
    'linkedTransactionUid': linkedTransactionUid,
  };

  /// Deserializes a [GoalContribution] from JSON.
  factory GoalContribution.fromJson(Map<String, dynamic> json) {
    final deletedAtMs = json['deletedAtMs'] as int?;
    return GoalContribution(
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
      goalUid: json['goalUid'] as String,
      accountUid: json['accountUid'] as String,
      amountMinor: json['amountMinor'] as int,
      isWithdrawal: (json['isWithdrawal'] as bool?) ?? false,
      dateUtc: DateTime.fromMillisecondsSinceEpoch(
        json['dateUtcMs'] as int,
        isUtc: true,
      ),
      note: (json['note'] as String?) ?? '',
      linkedTransactionUid: json['linkedTransactionUid'] as String?,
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
    goalUid,
    accountUid,
    amountMinor,
    isWithdrawal,
    dateUtc,
    note,
    linkedTransactionUid,
  ];
}
