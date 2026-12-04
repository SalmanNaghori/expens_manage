import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';

/// Budget recurrence period.
enum BudgetPeriod {
  monthly,
  weekly,
  custom;

  /// Parses [value] into a [BudgetPeriod], defaulting to [BudgetPeriod.monthly].
  static BudgetPeriod fromString(String value) {
    return switch (value) {
      'weekly' => BudgetPeriod.weekly,
      'custom' => BudgetPeriod.custom,
      _ => BudgetPeriod.monthly,
    };
  }
}

/// Domain entity representing a spending budget (per-category or overall).
class Budget extends SyncEntity {
  /// Creates a [Budget].
  const Budget({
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
    this.categoryUid,
    required this.limitMinor,
    required this.period,
    required this.startDateUtc,
    this.endDateUtc,
    this.alertThresholdPercent = 80,
    this.rolloverEnabled = false,
  });

  /// Owning `Profile.uid`.
  final String profileUid;

  /// Display name of the budget.
  final String name;

  /// Target `Category.uid`; `null` means overall spending budget.
  final String? categoryUid;

  /// Budget cap in integer minor units.
  final int limitMinor;

  /// Recurrence period.
  final BudgetPeriod period;

  /// Period start date in UTC.
  final DateTime startDateUtc;

  /// Optional custom period end date in UTC.
  final DateTime? endDateUtc;

  /// Percentage (0–100) at which to trigger a budget alert notification.
  final int alertThresholdPercent;

  /// Whether unused budget carries forward to the next period.
  final bool rolloverEnabled;

  /// Returns a copy with updated fields.
  Budget copyWith({
    String? profileUid,
    String? name,
    String? categoryUid,
    int? limitMinor,
    BudgetPeriod? period,
    DateTime? startDateUtc,
    DateTime? endDateUtc,
    int? alertThresholdPercent,
    bool? rolloverEnabled,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return Budget(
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
      categoryUid: categoryUid ?? this.categoryUid,
      limitMinor: limitMinor ?? this.limitMinor,
      period: period ?? this.period,
      startDateUtc: startDateUtc ?? this.startDateUtc,
      endDateUtc: endDateUtc ?? this.endDateUtc,
      alertThresholdPercent:
          alertThresholdPercent ?? this.alertThresholdPercent,
      rolloverEnabled: rolloverEnabled ?? this.rolloverEnabled,
    );
  }

  /// Serializes this [Budget] to JSON.
  Map<String, Object?> toJson() => <String, Object?>{
    'uid': uid,
    'userId': userId,
    'createdAt': AppDateUtils.toIsoUtcString(createdAt),
    'updatedAt': AppDateUtils.toIsoUtcString(updatedAt),
    'deletedAt': deletedAt == null
        ? null
        : AppDateUtils.toIsoUtcString(deletedAt!),
    'syncStatus': syncStatus.name,
    'version': version,
    'deviceId': deviceId,
    'profileUid': profileUid,
    'name': name,
    'categoryUid': categoryUid,
    'limitMinor': limitMinor,
    'period': period.name,
    'startDateUtc': AppDateUtils.toIsoUtcString(startDateUtc),
    'endDateUtc': endDateUtc == null
        ? null
        : AppDateUtils.toIsoUtcString(endDateUtc!),
    'alertThresholdPercent': alertThresholdPercent,
    'rolloverEnabled': rolloverEnabled,
  };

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
    categoryUid,
    limitMinor,
    period,
    startDateUtc,
    endDateUtc,
    alertThresholdPercent,
    rolloverEnabled,
  ];
}
