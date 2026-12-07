import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox persistence model for [TransactionEntry].
@Entity()
class TransactionOb {
  /// Creates a [TransactionOb].
  TransactionOb({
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
    required this.accountUid,
    this.toAccountUid,
    required this.categoryUid,
    required this.type,
    required this.amountMinor,
    this.payee = '',
    this.note = '',
    required this.dateMs,
    this.dedupeHash,
    this.importBatchUid,
    this.transferPairUid,
    this.tagUids = const <String>[],
    this.placeUid,
    this.personUid,
    this.isHidden = false,
  });

  /// Maps a domain [TransactionEntry] into a [TransactionOb].
  factory TransactionOb.fromDomain(
    TransactionEntry domain, {
    int existingId = 0,
  }) {
    return TransactionOb(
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
      accountUid: domain.accountUid,
      toAccountUid: domain.toAccountUid,
      categoryUid: domain.categoryUid,
      type: domain.type.name,
      amountMinor: domain.amountMinor,
      payee: domain.payee,
      note: domain.note,
      dateMs: domain.dateUtc.toUtc().millisecondsSinceEpoch,
      dedupeHash: domain.dedupeHash,
      importBatchUid: domain.importBatchUid,
      transferPairUid: domain.transferPairUid,
      placeUid: domain.placeUid,
      personUid: domain.personUid,
      isHidden: domain.isHidden,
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

  @Index()
  String accountUid;

  String? toAccountUid;

  @Index()
  String categoryUid;

  String type;
  int amountMinor;
  String payee;
  String note;

  @Index()
  int dateMs;

  @Index()
  String? dedupeHash;

  @Index()
  String? importBatchUid;

  String? transferPairUid;

  List<String> tagUids;
  String? placeUid;
  String? personUid;
  bool isHidden;

  /// Converts this ObjectBox record into a domain [TransactionEntry].
  TransactionEntry toDomain() {
    return TransactionEntry(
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
      accountUid: accountUid,
      toAccountUid: toAccountUid,
      categoryUid: categoryUid,
      type: TransactionType.fromString(type),
      amountMinor: amountMinor,
      payee: payee,
      note: note,
      dateUtc: DateTime.fromMillisecondsSinceEpoch(dateMs, isUtc: true),
      dedupeHash: dedupeHash,
      importBatchUid: importBatchUid,
      transferPairUid: transferPairUid,
      placeUid: placeUid,
      personUid: personUid,
      isHidden: isHidden,
    );
  }
}
