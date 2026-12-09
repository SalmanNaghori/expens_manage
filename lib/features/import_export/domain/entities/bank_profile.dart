import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';

/// Domain entity storing a reusable column-mapping profile for bank statements.
class BankProfile extends SyncEntity {
  /// Creates a [BankProfile].
  const BankProfile({
    required super.uid,
    super.userId,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    required super.syncStatus,
    required super.version,
    required super.deviceId,
    required this.name,
    required this.dateColumn,
    required this.narrationColumn,
    this.debitColumn,
    this.creditColumn,
    this.amountColumn,
    this.balanceColumn,
    this.typeColumn,
    this.categoryColumn,
    required this.dateFormat,
    this.skipHeaderRows = 1,
    this.delimiter = ',',
  });

  /// User-facing profile name (e.g. `'HDFC Savings CSV'`).
  final String name;

  /// 0-based column index for transaction date.
  final int dateColumn;

  /// 0-based column index for narration / description.
  final int narrationColumn;

  /// 0-based column index for debit amount (when split columns).
  final int? debitColumn;

  /// 0-based column index for credit amount (when split columns).
  final int? creditColumn;

  /// 0-based column index for single signed/Dr-Cr amount column.
  final int? amountColumn;

  /// Optional 0-based column index for running balance.
  final int? balanceColumn;

  /// Optional 0-based column index for explicit transaction type
  /// (e.g. Income, Expense, EMI, Transfer).
  final int? typeColumn;

  /// Optional 0-based column index for category name.
  final int? categoryColumn;

  /// Date format pattern compatible with `DateFormat` (e.g. `'dd/MM/yyyy'`).
  final String dateFormat;

  /// Number of leading header rows to skip before data rows begin.
  final int skipHeaderRows;

  /// Field delimiter for CSV files.
  final String delimiter;

  /// Returns a copy with updated fields.
  BankProfile copyWith({
    String? name,
    int? dateColumn,
    int? narrationColumn,
    int? debitColumn,
    int? creditColumn,
    int? amountColumn,
    int? balanceColumn,
    int? typeColumn,
    int? categoryColumn,
    String? dateFormat,
    int? skipHeaderRows,
    String? delimiter,
    DateTime? updatedAt,
    DateTime? deletedAt,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return BankProfile(
      uid: uid,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      version: version ?? this.version,
      deviceId: deviceId ?? this.deviceId,
      name: name ?? this.name,
      dateColumn: dateColumn ?? this.dateColumn,
      narrationColumn: narrationColumn ?? this.narrationColumn,
      debitColumn: debitColumn ?? this.debitColumn,
      creditColumn: creditColumn ?? this.creditColumn,
      amountColumn: amountColumn ?? this.amountColumn,
      balanceColumn: balanceColumn ?? this.balanceColumn,
      typeColumn: typeColumn ?? this.typeColumn,
      categoryColumn: categoryColumn ?? this.categoryColumn,
      dateFormat: dateFormat ?? this.dateFormat,
      skipHeaderRows: skipHeaderRows ?? this.skipHeaderRows,
      delimiter: delimiter ?? this.delimiter,
    );
  }

  /// Serializes this [BankProfile] to JSON.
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
    'name': name,
    'dateColumn': dateColumn,
    'narrationColumn': narrationColumn,
    'debitColumn': debitColumn,
    'creditColumn': creditColumn,
    'amountColumn': amountColumn,
    'balanceColumn': balanceColumn,
    'dateFormat': dateFormat,
    'skipHeaderRows': skipHeaderRows,
    'delimiter': delimiter,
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
    name,
    dateColumn,
    narrationColumn,
    debitColumn,
    creditColumn,
    amountColumn,
    balanceColumn,
    typeColumn,
    categoryColumn,
    dateFormat,
    skipHeaderRows,
    delimiter,
  ];
}
