import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox persistence model for [Loan].
@Entity()
class LoanOb {
  /// Creates a [LoanOb].
  LoanOb({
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
    this.lenderName = '',
    this.description = '',
    required this.direction,
    required this.principalMinor,
    required this.interestRateBps,
    this.interestMethod = 'reducing',
    required this.tenureMonths,
    required this.emiMinor,
    required this.startDateMs,
    required this.linkedAccountUid,
    required this.status,
    this.autoRecord = false,
    this.interestCategoryUid = '',
  });

  /// Maps a domain [Loan] into a [LoanOb].
  factory LoanOb.fromDomain(Loan domain, {int existingId = 0}) {
    return LoanOb(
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
      lenderName: domain.lenderName,
      description: domain.description,
      direction: domain.direction.name,
      principalMinor: domain.principalMinor,
      interestRateBps: domain.interestRateBps,
      interestMethod: domain.interestMethod.name,
      tenureMonths: domain.tenureMonths,
      emiMinor: domain.emiMinor,
      startDateMs: domain.startDateUtc.toUtc().millisecondsSinceEpoch,
      linkedAccountUid: domain.linkedAccountUid,
      status: domain.status.name,
      autoRecord: domain.autoRecord,
      interestCategoryUid: domain.interestCategoryUid,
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
  String lenderName;
  String description;
  String direction;
  int principalMinor;
  int interestRateBps;
  String interestMethod;
  int tenureMonths;
  int emiMinor;
  int startDateMs;

  @Index()
  String linkedAccountUid;

  String status;
  bool autoRecord;
  String interestCategoryUid;

  /// Converts this ObjectBox record into a domain [Loan].
  Loan toDomain() {
    return Loan(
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
      lenderName: lenderName,
      description: description,
      direction: LoanDirection.fromString(direction),
      principalMinor: principalMinor,
      interestRateBps: interestRateBps,
      interestMethod: LoanInterestMethod.fromString(interestMethod),
      tenureMonths: tenureMonths,
      emiMinor: emiMinor,
      startDateUtc: DateTime.fromMillisecondsSinceEpoch(
        startDateMs,
        isUtc: true,
      ),
      linkedAccountUid: linkedAccountUid,
      status: LoanStatus.fromString(status),
      autoRecord: autoRecord,
      interestCategoryUid: interestCategoryUid,
    );
  }
}
