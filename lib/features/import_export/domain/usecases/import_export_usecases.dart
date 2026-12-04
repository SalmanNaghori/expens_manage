import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/import_export/data/services/import/bank_profile_mapper.dart';
import 'package:expens_manage/features/import_export/domain/entities/import_batch.dart';
import 'package:expens_manage/features/import_export/domain/repositories/import_export_repository.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';

/// Commits validated [ImportPreviewRow] items as a single [ImportBatch].
class CommitImportBatchUseCase {
  /// Creates a [CommitImportBatchUseCase].
  const CommitImportBatchUseCase({
    required TransactionRepository transactionRepository,
    required ImportBatchRepository importBatchRepository,
    required DeviceIdProvider deviceIdProvider,
  }) : _transactionRepository = transactionRepository,
       _importBatchRepository = importBatchRepository,
       _deviceIdProvider = deviceIdProvider;

  final TransactionRepository _transactionRepository;
  final ImportBatchRepository _importBatchRepository;
  final DeviceIdProvider _deviceIdProvider;

  /// Persists all eligible rows and creates the [ImportBatch] record.
  Future<ImportBatch> call({
    required String accountUid,
    String? bankProfileUid,
    required String fileName,
    required ImportFileType fileType,
    required List<ImportPreviewRow> rows,
    required bool skipDuplicates,
    required String fallbackCategoryUid,
  }) async {
    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();
    final batchUid = UuidUtils.generateV4();

    var importedCount = 0;
    var skippedDuplicateCount = 0;
    var errorCount = 0;

    for (final row in rows) {
      if (row.status == ImportRowStatus.error) {
        errorCount++;
        continue;
      }
      if (row.status == ImportRowStatus.duplicate && skipDuplicates) {
        skippedDuplicateCount++;
        continue;
      }
      if (row.dateUtc == null || row.amountMinor == null || row.type == null) {
        errorCount++;
        continue;
      }

      final tx = TransactionEntry(
        uid: UuidUtils.generateV4(),
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
        version: 1,
        deviceId: deviceId,
        accountUid: accountUid,
        categoryUid: row.suggestedCategoryUid ?? fallbackCategoryUid,
        type: row.type!,
        amountMinor: row.amountMinor!,
        payee: row.narration,
        note: 'Imported from $fileName',
        dateUtc: row.dateUtc!,
        dedupeHash: row.dedupeHash,
        importBatchUid: batchUid,
      );
      await _transactionRepository.save(tx);
      importedCount++;
    }

    final batch = ImportBatch(
      uid: batchUid,
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: deviceId,
      accountUid: accountUid,
      bankProfileUid: bankProfileUid,
      fileName: fileName,
      fileType: fileType,
      importedCount: importedCount,
      skippedDuplicateCount: skippedDuplicateCount,
      errorCount: errorCount,
      importedAtUtc: now,
    );

    return _importBatchRepository.save(batch);
  }
}

/// Soft-deletes all transactions belonging to an [importBatchUid] and the batch
/// itself.
class UndoImportBatchUseCase {
  /// Creates an [UndoImportBatchUseCase].
  const UndoImportBatchUseCase({
    required TransactionRepository transactionRepository,
    required ImportBatchRepository importBatchRepository,
  }) : _transactionRepository = transactionRepository,
       _importBatchRepository = importBatchRepository;

  final TransactionRepository _transactionRepository;
  final ImportBatchRepository _importBatchRepository;

  /// Undoes the committed import batch [importBatchUid] and returns the number
  /// of removed transactions.
  Future<int> call(String importBatchUid) async {
    final allTransactions = await _transactionRepository.getAll();
    final batchTxs = allTransactions
        .where((TransactionEntry tx) => tx.importBatchUid == importBatchUid)
        .toList();

    for (final tx in batchTxs) {
      await _transactionRepository.delete(tx.uid);
    }
    await _importBatchRepository.delete(importBatchUid);
    return batchTxs.length;
  }
}
