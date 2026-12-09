import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';

/// Domain entity representing a single installment in a loan amortization
/// schedule.
class LoanPayment extends SyncEntity {
  /// Creates a [LoanPayment].
  const LoanPayment({
    required super.uid,
    super.userId,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    required super.syncStatus,
    required super.version,
    required super.deviceId,
    required this.loanUid,
    required this.installmentNumber,
    required this.dueDateUtc,
    this.paidDateUtc,
    required this.totalMinor,
    required this.principalMinor,
    required this.interestMinor,
    this.linkedTransactionUid,
    this.isPaid = false,
  });

  /// Parent `Loan.uid`.
  final String loanUid;

  /// 1-based installment index.
  final int installmentNumber;

  /// Scheduled due date in UTC.
  final DateTime dueDateUtc;

  /// Actual payment date in UTC when paid.
  final DateTime? paidDateUtc;

  /// Total installment amount in minor units.
  final int totalMinor;

  /// Principal component in minor units.
  final int principalMinor;

  /// Interest component in minor units.
  final int interestMinor;

  /// Linked `TransactionEntry.uid` created when marked paid.
  final String? linkedTransactionUid;

  /// Whether this installment has been paid.
  final bool isPaid;

  /// Returns a copy with updated fields.
  LoanPayment copyWith({
    String? loanUid,
    int? installmentNumber,
    DateTime? dueDateUtc,
    DateTime? paidDateUtc,
    bool clearPaidDate = false,
    int? totalMinor,
    int? principalMinor,
    int? interestMinor,
    String? linkedTransactionUid,
    bool clearLinkedTransactionUid = false,
    bool? isPaid,
    DateTime? updatedAt,
    DateTime? deletedAt,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return LoanPayment(
      uid: uid,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      version: version ?? this.version,
      deviceId: deviceId ?? this.deviceId,
      loanUid: loanUid ?? this.loanUid,
      installmentNumber: installmentNumber ?? this.installmentNumber,
      dueDateUtc: dueDateUtc ?? this.dueDateUtc,
      paidDateUtc: clearPaidDate ? null : (paidDateUtc ?? this.paidDateUtc),
      totalMinor: totalMinor ?? this.totalMinor,
      principalMinor: principalMinor ?? this.principalMinor,
      interestMinor: interestMinor ?? this.interestMinor,
      linkedTransactionUid: clearLinkedTransactionUid
          ? null
          : (linkedTransactionUid ?? this.linkedTransactionUid),
      isPaid: isPaid ?? this.isPaid,
    );
  }

  /// Serializes this [LoanPayment] to JSON.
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
    'loanUid': loanUid,
    'installmentNumber': installmentNumber,
    'dueDateUtc': AppDateUtils.toIsoUtcString(dueDateUtc),
    'paidDateUtc': paidDateUtc == null
        ? null
        : AppDateUtils.toIsoUtcString(paidDateUtc!),
    'totalMinor': totalMinor,
    'principalMinor': principalMinor,
    'interestMinor': interestMinor,
    'linkedTransactionUid': linkedTransactionUid,
    'isPaid': isPaid,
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
    loanUid,
    installmentNumber,
    dueDateUtc,
    paidDateUtc,
    totalMinor,
    principalMinor,
    interestMinor,
    linkedTransactionUid,
    isPaid,
  ];
}
