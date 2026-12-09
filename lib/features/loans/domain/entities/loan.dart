import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';

/// Whether the user borrowed or lent the loan.
enum LoanDirection {
  borrowed,
  lent;

  /// Parses [value] into a [LoanDirection], defaulting to
  /// [LoanDirection.borrowed].
  static LoanDirection fromString(String value) {
    return switch (value) {
      'lent' => LoanDirection.lent,
      _ => LoanDirection.borrowed,
    };
  }
}

/// Lifecycle status of a loan.
enum LoanStatus {
  active,
  closed;

  /// Parses [value] into a [LoanStatus], defaulting to [LoanStatus.active].
  static LoanStatus fromString(String value) {
    return switch (value) {
      'closed' => LoanStatus.closed,
      _ => LoanStatus.active,
    };
  }
}

/// Method used to calculate interest.
enum LoanInterestMethod {
  reducing,
  flat;

  /// Parses [value] into a [LoanInterestMethod], defaulting to
  /// [LoanInterestMethod.reducing].
  static LoanInterestMethod fromString(String value) {
    return switch (value) {
      'flat' => LoanInterestMethod.flat,
      _ => LoanInterestMethod.reducing,
    };
  }
}

/// Domain entity representing a borrowed or lent loan.
class Loan extends SyncEntity {
  /// Creates a [Loan].
  const Loan({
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
    this.lenderName = '',
    this.description = '',
    required this.direction,
    required this.principalMinor,
    required this.interestRateBps,
    this.interestMethod = LoanInterestMethod.reducing,
    required this.tenureMonths,
    required this.emiMinor,
    required this.startDateUtc,
    required this.linkedAccountUid,
    required this.status,
    this.autoRecord = false,
    this.interestCategoryUid = '',
  });

  /// Owning `Profile.uid`.
  final String profileUid;

  /// Display title of the loan.
  final String name;

  /// Optional bank, lender, or borrower name.
  final String lenderName;

  /// Optional loan description / notes.
  final String description;

  /// Borrowed vs lent direction.
  final LoanDirection direction;

  /// Principal amount in integer minor units.
  final int principalMinor;

  /// Annual interest rate in basis points (e.g. `850` = `8.50%`).
  final int interestRateBps;

  /// Method used for interest calculation (reducing vs flat).
  final LoanInterestMethod interestMethod;

  /// Loan tenure in months.
  final int tenureMonths;

  /// Monthly installment amount in integer minor units.
  final int emiMinor;

  /// Start date in UTC.
  final DateTime startDateUtc;

  /// Linked `Account.uid` used for EMI payments.
  final String linkedAccountUid;

  /// Current loan status.
  final LoanStatus status;

  /// Whether due installments are recorded automatically on app open.
  final bool autoRecord;

  /// Optional category UID for interest/EMI transactions.
  final String interestCategoryUid;

  /// Returns a copy with updated fields.
  Loan copyWith({
    String? profileUid,
    String? name,
    String? lenderName,
    String? description,
    LoanDirection? direction,
    int? principalMinor,
    int? interestRateBps,
    LoanInterestMethod? interestMethod,
    int? tenureMonths,
    int? emiMinor,
    DateTime? startDateUtc,
    String? linkedAccountUid,
    LoanStatus? status,
    bool? autoRecord,
    String? interestCategoryUid,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return Loan(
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
      lenderName: lenderName ?? this.lenderName,
      description: description ?? this.description,
      direction: direction ?? this.direction,
      principalMinor: principalMinor ?? this.principalMinor,
      interestRateBps: interestRateBps ?? this.interestRateBps,
      interestMethod: interestMethod ?? this.interestMethod,
      tenureMonths: tenureMonths ?? this.tenureMonths,
      emiMinor: emiMinor ?? this.emiMinor,
      startDateUtc: startDateUtc ?? this.startDateUtc,
      linkedAccountUid: linkedAccountUid ?? this.linkedAccountUid,
      status: status ?? this.status,
      autoRecord: autoRecord ?? this.autoRecord,
      interestCategoryUid: interestCategoryUid ?? this.interestCategoryUid,
    );
  }

  /// Serializes this [Loan] to JSON.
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
    'lenderName': lenderName,
    'description': description,
    'direction': direction.name,
    'principalMinor': principalMinor,
    'interestRateBps': interestRateBps,
    'interestMethod': interestMethod.name,
    'tenureMonths': tenureMonths,
    'emiMinor': emiMinor,
    'startDateUtc': AppDateUtils.toIsoUtcString(startDateUtc),
    'linkedAccountUid': linkedAccountUid,
    'status': status.name,
    'autoRecord': autoRecord,
    'interestCategoryUid': interestCategoryUid,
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
    lenderName,
    description,
    direction,
    principalMinor,
    interestRateBps,
    interestMethod,
    tenureMonths,
    emiMinor,
    startDateUtc,
    linkedAccountUid,
    status,
    autoRecord,
    interestCategoryUid,
  ];
}
