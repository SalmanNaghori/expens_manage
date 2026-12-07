import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';

/// Transaction classification.
enum TransactionType {
  income,
  expense,
  transfer;

  /// Parses [value] into a [TransactionType], defaulting to
  /// [TransactionType.expense].
  static TransactionType fromString(String value) {
    return switch (value) {
      'income' => TransactionType.income,
      'transfer' => TransactionType.transfer,
      _ => TransactionType.expense,
    };
  }
}

/// Domain entity representing an income, expense, or transfer transaction.
class TransactionEntry extends SyncEntity {
  /// Creates a [TransactionEntry].
  const TransactionEntry({
    required super.uid,
    super.userId,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    required super.syncStatus,
    required super.version,
    required super.deviceId,
    this.profileUid = '',
    required this.accountUid,
    this.toAccountUid,
    required this.categoryUid,
    required this.type,
    required this.amountMinor,
    this.payee = '',
    this.note = '',
    required this.dateUtc,
    this.dedupeHash,
    this.importBatchUid,
    this.transferPairUid,
    this.placeUid,
    this.personUid,
    this.isHidden = false,
  });

  /// Owning `Profile.uid`.
  final String profileUid;

  /// Source or primary account `uid`.
  final String accountUid;

  /// Destination account `uid` for transfers; `null` for income/expense.
  final String? toAccountUid;

  /// Category `uid`.
  final String categoryUid;

  /// Transaction type (income, expense, or transfer).
  final TransactionType type;

  /// Positive amount in integer minor units.
  final int amountMinor;

  /// Payee / merchant / counterparty name.
  final String payee;

  /// Optional user note or bank narration.
  final String note;

  /// Transaction date in UTC.
  final DateTime dateUtc;

  /// Deduplication hash for statement imports.
  final String? dedupeHash;

  /// `ImportBatch.uid` if created via statement import.
  final String? importBatchUid;

  /// Paired transfer transaction `uid` when [type] is [TransactionType.transfer].
  final String? transferPairUid;

  /// Optional `Place.uid`.
  final String? placeUid;

  /// Optional `Person.uid`.
  final String? personUid;

  /// Whether this transaction is hidden from the Home list.
  final bool isHidden;

  /// Returns a copy with updated fields.
  TransactionEntry copyWith({
    String? profileUid,
    String? accountUid,
    String? toAccountUid,
    String? categoryUid,
    TransactionType? type,
    int? amountMinor,
    String? payee,
    String? note,
    DateTime? dateUtc,
    String? dedupeHash,
    String? importBatchUid,
    String? transferPairUid,
    String? placeUid,
    String? personUid,
    bool? isHidden,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return TransactionEntry(
      uid: uid,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      syncStatus: syncStatus ?? this.syncStatus,
      version: version ?? this.version,
      deviceId: deviceId ?? this.deviceId,
      profileUid: profileUid ?? this.profileUid,
      accountUid: accountUid ?? this.accountUid,
      toAccountUid: toAccountUid ?? this.toAccountUid,
      categoryUid: categoryUid ?? this.categoryUid,
      type: type ?? this.type,
      amountMinor: amountMinor ?? this.amountMinor,
      payee: payee ?? this.payee,
      note: note ?? this.note,
      dateUtc: dateUtc ?? this.dateUtc,
      dedupeHash: dedupeHash ?? this.dedupeHash,
      importBatchUid: importBatchUid ?? this.importBatchUid,
      transferPairUid: transferPairUid ?? this.transferPairUid,
      placeUid: placeUid ?? this.placeUid,
      personUid: personUid ?? this.personUid,
      isHidden: isHidden ?? this.isHidden,
    );
  }

  /// Serializes this [TransactionEntry] to JSON.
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
    'accountUid': accountUid,
    'toAccountUid': toAccountUid,
    'categoryUid': categoryUid,
    'type': type.name,
    'amountMinor': amountMinor,
    'payee': payee,
    'note': note,
    'dateUtc': AppDateUtils.toIsoUtcString(dateUtc),
    'dedupeHash': dedupeHash,
    'importBatchUid': importBatchUid,
    'transferPairUid': transferPairUid,
    'placeUid': placeUid,
    'personUid': personUid,
    'isHidden': isHidden,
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
    accountUid,
    toAccountUid,
    categoryUid,
    type,
    amountMinor,
    payee,
    note,
    dateUtc,
    dedupeHash,
    importBatchUid,
    transferPairUid,
    placeUid,
    personUid,
    isHidden,
  ];
}
