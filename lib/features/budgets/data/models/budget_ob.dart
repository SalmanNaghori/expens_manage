import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox persistence model for [Budget].
@Entity()
class BudgetOb {
  /// Creates a [BudgetOb].
  BudgetOb({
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
    this.categoryUid,
    required this.limitMinor,
    required this.period,
    required this.startDateMs,
    this.endDateMs,
    this.alertThresholdPercent = 80,
    this.rolloverEnabled = false,
  });

  /// Maps a domain [Budget] into a [BudgetOb].
  factory BudgetOb.fromDomain(Budget domain, {int existingId = 0}) {
    return BudgetOb(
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
      categoryUid: domain.categoryUid,
      limitMinor: domain.limitMinor,
      period: domain.period.name,
      startDateMs: domain.startDateUtc.toUtc().millisecondsSinceEpoch,
      endDateMs: domain.endDateUtc?.toUtc().millisecondsSinceEpoch,
      alertThresholdPercent: domain.alertThresholdPercent,
      rolloverEnabled: domain.rolloverEnabled,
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

  @Index()
  String? categoryUid;

  int limitMinor;
  String period;
  int startDateMs;
  int? endDateMs;
  int alertThresholdPercent;
  bool rolloverEnabled;

  /// Converts this ObjectBox record into a domain [Budget].
  Budget toDomain() {
    return Budget(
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
      categoryUid: categoryUid,
      limitMinor: limitMinor,
      period: BudgetPeriod.fromString(period),
      startDateUtc: DateTime.fromMillisecondsSinceEpoch(
        startDateMs,
        isUtc: true,
      ),
      endDateUtc: endDateMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(endDateMs!, isUtc: true),
      alertThresholdPercent: alertThresholdPercent,
      rolloverEnabled: rolloverEnabled,
    );
  }
}
