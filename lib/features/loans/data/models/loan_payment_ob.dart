import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox persistence model for [LoanPayment].
@Entity()
class LoanPaymentOb {
  /// Creates a [LoanPaymentOb].
  LoanPaymentOb({
    this.id = 0,
    required this.uid,
    this.userId,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncStatus,
    required this.version,
    required this.deviceId,
    required this.loanUid,
    required this.installmentNumber,
    required this.dueDateMs,
    this.paidDateMs,
    required this.totalMinor,
    required this.principalMinor,
    required this.interestMinor,
    this.linkedTransactionUid,
    this.isPaid = false,
  });

  /// Maps a domain [LoanPayment] into a [LoanPaymentOb].
  factory LoanPaymentOb.fromDomain(LoanPayment domain, {int existingId = 0}) {
    return LoanPaymentOb(
      id: existingId,
      uid: domain.uid,
      userId: domain.userId,
      createdAtMs: domain.createdAt.toUtc().millisecondsSinceEpoch,
      updatedAtMs: domain.updatedAt.toUtc().millisecondsSinceEpoch,
      deletedAtMs: domain.deletedAt?.toUtc().millisecondsSinceEpoch,
      syncStatus: domain.syncStatus.name,
      version: domain.version,
      deviceId: domain.deviceId,
      loanUid: domain.loanUid,
      installmentNumber: domain.installmentNumber,
      dueDateMs: domain.dueDateUtc.toUtc().millisecondsSinceEpoch,
      paidDateMs: domain.paidDateUtc?.toUtc().millisecondsSinceEpoch,
      totalMinor: domain.totalMinor,
      principalMinor: domain.principalMinor,
      interestMinor: domain.interestMinor,
      linkedTransactionUid: domain.linkedTransactionUid,
      isPaid: domain.isPaid,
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
  String loanUid;

  int installmentNumber;
  int dueDateMs;
  int? paidDateMs;
  int totalMinor;
  int principalMinor;
  int interestMinor;
  String? linkedTransactionUid;
  bool isPaid;

  /// Converts this ObjectBox record into a domain [LoanPayment].
  LoanPayment toDomain() {
    return LoanPayment(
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
      loanUid: loanUid,
      installmentNumber: installmentNumber,
      dueDateUtc: DateTime.fromMillisecondsSinceEpoch(dueDateMs, isUtc: true),
      paidDateUtc: paidDateMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(paidDateMs!, isUtc: true),
      totalMinor: totalMinor,
      principalMinor: principalMinor,
      interestMinor: interestMinor,
      linkedTransactionUid: linkedTransactionUid,
      isPaid: isPaid,
    );
  }
}
