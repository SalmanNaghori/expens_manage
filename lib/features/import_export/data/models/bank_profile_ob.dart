import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox persistence model for [BankProfile].
@Entity()
class BankProfileOb {
  /// Creates a [BankProfileOb].
  BankProfileOb({
    this.id = 0,
    required this.uid,
    this.userId,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncStatus,
    required this.version,
    required this.deviceId,
    required this.name,
    required this.dateColumn,
    required this.narrationColumn,
    this.debitColumn,
    this.creditColumn,
    this.amountColumn,
    this.balanceColumn,
    required this.dateFormat,
    this.skipHeaderRows = 1,
    this.delimiter = ',',
  });

  /// Maps a domain [BankProfile] into a [BankProfileOb].
  factory BankProfileOb.fromDomain(BankProfile domain, {int existingId = 0}) {
    return BankProfileOb(
      id: existingId,
      uid: domain.uid,
      userId: domain.userId,
      createdAtMs: domain.createdAt.toUtc().millisecondsSinceEpoch,
      updatedAtMs: domain.updatedAt.toUtc().millisecondsSinceEpoch,
      deletedAtMs: domain.deletedAt?.toUtc().millisecondsSinceEpoch,
      syncStatus: domain.syncStatus.name,
      version: domain.version,
      deviceId: domain.deviceId,
      name: domain.name,
      dateColumn: domain.dateColumn,
      narrationColumn: domain.narrationColumn,
      debitColumn: domain.debitColumn,
      creditColumn: domain.creditColumn,
      amountColumn: domain.amountColumn,
      balanceColumn: domain.balanceColumn,
      dateFormat: domain.dateFormat,
      skipHeaderRows: domain.skipHeaderRows,
      delimiter: domain.delimiter,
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

  String name;
  int dateColumn;
  int narrationColumn;
  int? debitColumn;
  int? creditColumn;
  int? amountColumn;
  int? balanceColumn;
  String dateFormat;
  int skipHeaderRows;
  String delimiter;

  /// Converts this ObjectBox record into a domain [BankProfile].
  BankProfile toDomain() {
    return BankProfile(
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
      name: name,
      dateColumn: dateColumn,
      narrationColumn: narrationColumn,
      debitColumn: debitColumn,
      creditColumn: creditColumn,
      amountColumn: amountColumn,
      balanceColumn: balanceColumn,
      dateFormat: dateFormat,
      skipHeaderRows: skipHeaderRows,
      delimiter: delimiter,
    );
  }
}
