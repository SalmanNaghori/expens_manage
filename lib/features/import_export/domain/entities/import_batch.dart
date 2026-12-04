import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';

/// Supported statement import file formats.
enum ImportFileType {
  csv,
  xlsx,
  xls,
  pdf;

  /// Parses [value] into an [ImportFileType], defaulting to
  /// [ImportFileType.csv].
  static ImportFileType fromString(String value) {
    return switch (value) {
      'xlsx' => ImportFileType.xlsx,
      'xls' => ImportFileType.xls,
      'pdf' => ImportFileType.pdf,
      _ => ImportFileType.csv,
    };
  }
}

/// Domain entity representing a committed statement import batch (enables undo).
class ImportBatch extends SyncEntity {
  /// Creates an [ImportBatch].
  const ImportBatch({
    required super.uid,
    super.userId,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    required super.syncStatus,
    required super.version,
    required super.deviceId,
    required this.accountUid,
    this.bankProfileUid,
    required this.fileName,
    required this.fileType,
    required this.importedCount,
    required this.skippedDuplicateCount,
    required this.errorCount,
    required this.importedAtUtc,
  });

  /// Target `Account.uid` for the imported transactions.
  final String accountUid;

  /// Optional `BankProfile.uid` used to parse the statement.
  final String? bankProfileUid;

  /// Original file name (without full path or sensitive contents).
  final String fileName;

  /// Format of the imported file.
  final ImportFileType fileType;

  /// Number of newly imported transactions.
  final int importedCount;

  /// Number of rows skipped as duplicates.
  final int skippedDuplicateCount;

  /// Number of rows that failed validation/parsing.
  final int errorCount;

  /// Timestamp of import in UTC.
  final DateTime importedAtUtc;

  /// Returns a copy with updated fields.
  ImportBatch copyWith({
    String? accountUid,
    String? bankProfileUid,
    String? fileName,
    ImportFileType? fileType,
    int? importedCount,
    int? skippedDuplicateCount,
    int? errorCount,
    DateTime? importedAtUtc,
    DateTime? updatedAt,
    DateTime? deletedAt,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return ImportBatch(
      uid: uid,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      version: version ?? this.version,
      deviceId: deviceId ?? this.deviceId,
      accountUid: accountUid ?? this.accountUid,
      bankProfileUid: bankProfileUid ?? this.bankProfileUid,
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      importedCount: importedCount ?? this.importedCount,
      skippedDuplicateCount:
          skippedDuplicateCount ?? this.skippedDuplicateCount,
      errorCount: errorCount ?? this.errorCount,
      importedAtUtc: importedAtUtc ?? this.importedAtUtc,
    );
  }

  /// Serializes this [ImportBatch] to JSON.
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
    'accountUid': accountUid,
    'bankProfileUid': bankProfileUid,
    'fileName': fileName,
    'fileType': fileType.name,
    'importedCount': importedCount,
    'skippedDuplicateCount': skippedDuplicateCount,
    'errorCount': errorCount,
    'importedAtUtc': AppDateUtils.toIsoUtcString(importedAtUtc),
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
    accountUid,
    bankProfileUid,
    fileName,
    fileType,
    importedCount,
    skippedDuplicateCount,
    errorCount,
    importedAtUtc,
  ];
}
