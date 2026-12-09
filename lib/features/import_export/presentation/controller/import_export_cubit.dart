import 'dart:io';
import 'dart:typed_data';

import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/backup/domain/services/backup_service.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/import_export/data/services/export/export_service.dart';
import 'package:expens_manage/features/import_export/data/services/import/bank_profile_mapper.dart';
import 'package:expens_manage/features/import_export/data/services/import/csv_parser.dart';
import 'package:expens_manage/features/import_export/data/services/import/pdf_parser.dart';
import 'package:expens_manage/features/import_export/data/services/import/xlsx_parser.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/import_export/domain/entities/import_batch.dart';
import 'package:expens_manage/features/import_export/domain/repositories/import_export_repository.dart';
import 'package:expens_manage/features/import_export/domain/usecases/import_export_usecases.dart';
import 'package:expens_manage/features/import_export/presentation/controller/import_export_state.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Orchestrates the 5-step statement import stepper, filtered exports, and
/// full JSON/XLSX backup & restore.
///
/// Logs only stages, counts, and error types via [Talker] — never financial
/// amounts, narrations, account numbers, or file contents.
class ImportExportCubit extends Cubit<ImportExportState> {
  /// Creates an [ImportExportCubit].
  ImportExportCubit({
    required AccountRepository accountRepository,
    required CategoryRepository categoryRepository,
    required TransactionRepository transactionRepository,
    required LoanRepository loanRepository,
    required BudgetRepository budgetRepository,
    required BankProfileRepository bankProfileRepository,
    required StatementCsvParser csvParser,
    required StatementXlsxParser xlsxParser,
    required StatementPdfParser pdfParser,
    required BankProfileMapper mapper,
    required CommitImportBatchUseCase commitImportBatch,
    required UndoImportBatchUseCase undoImportBatch,
    required ExportService exportService,
    required BackupService backupService,
    required CurrencyCubit currencyCubit,
    required DeviceIdProvider deviceIdProvider,
    required Talker talker,
  }) : _accountRepository = accountRepository,
       _categoryRepository = categoryRepository,
       _transactionRepository = transactionRepository,
       _loanRepository = loanRepository,
       _budgetRepository = budgetRepository,
       _bankProfileRepository = bankProfileRepository,
       _csvParser = csvParser,
       _xlsxParser = xlsxParser,
       _pdfParser = pdfParser,
       _mapper = mapper,
       _commitImportBatch = commitImportBatch,
       _undoImportBatch = undoImportBatch,
       _exportService = exportService,
       _backupService = backupService,
       _currencyCubit = currencyCubit,
       _deviceIdProvider = deviceIdProvider,
       _talker = talker,
       super(const ImportExportInitial());

  final AccountRepository _accountRepository;
  final CategoryRepository _categoryRepository;
  final TransactionRepository _transactionRepository;
  final LoanRepository _loanRepository;
  final BudgetRepository _budgetRepository;
  final BankProfileRepository _bankProfileRepository;
  final StatementCsvParser _csvParser;
  final StatementXlsxParser _xlsxParser;
  final StatementPdfParser _pdfParser;
  final BankProfileMapper _mapper;
  final CommitImportBatchUseCase _commitImportBatch;
  final UndoImportBatchUseCase _undoImportBatch;
  final ExportService _exportService;
  final BackupService _backupService;
  final CurrencyCubit _currencyCubit;
  final DeviceIdProvider _deviceIdProvider;
  final Talker _talker;

  /// Loads accounts, categories, and saved bank profiles.
  Future<void> load() async {
    emit(const ImportExportLoading());
    try {
      final accounts = await _accountRepository.getAll();
      final categories = await _categoryRepository.getAll();
      final profiles = await _bankProfileRepository.getAll();
      if (isClosed) {
        return;
      }

      final defaultProfile = profiles.isNotEmpty
          ? profiles.first
          : await _buildDefaultProfile();

      _talker.info(
        'ImportExport loaded accounts=${accounts.length}, '
        'profiles=${profiles.length}',
      );
      emit(
        ImportExportReady(
          accounts: accounts,
          categories: categories,
          profiles: profiles,
          currentStep: 0,
          selectedAccountUid: accounts.isNotEmpty ? accounts.first.uid : null,
          selectedProfile: defaultProfile,
        ),
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.load');
      if (!isClosed) {
        emit(ImportExportError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.load');
      if (!isClosed) {
        emit(const ImportExportError('Failed to load import/export data.'));
      }
    }
  }

  /// Selects target [accountUid] for import.
  void selectAccount(String accountUid) {
    final current = state;
    if (current is! ImportExportReady) {
      return;
    }
    emit(current.copyWith(selectedAccountUid: accountUid));
  }

  /// Parses picked statement [bytes] into raw rows and advances to Step 2.
  Future<void> loadStatementFile({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final current = state;
    if (current is! ImportExportReady) {
      return;
    }
    if (current.selectedAccountUid == null) {
      emit(
        current.copyWith(
          statusMessage: 'Please create or select an account first.',
        ),
      );
      return;
    }

    emit(const ImportExportLoading());
    try {
      final ext = fileName.split('.').last.toLowerCase();
      final ImportFileType fileType;
      final List<List<String>> rows;

      if (ext == 'csv') {
        fileType = ImportFileType.csv;
        rows = await _csvParser.parse(
          bytes,
          delimiter: current.selectedProfile?.delimiter ?? ',',
        );
      } else if (ext == 'xlsx' || ext == 'xls') {
        fileType = ext == 'xls' ? ImportFileType.xls : ImportFileType.xlsx;
        rows = await _xlsxParser.parse(bytes);
      } else if (ext == 'pdf') {
        fileType = ImportFileType.pdf;
        rows = await _pdfParser.parse(bytes);
      } else {
        throw ParseException('Unsupported file extension ".$ext".');
      }

      if (isClosed) {
        return;
      }
      final detectedProfile = current.selectedProfile == null
          ? null
          : StatementColumnDetector.detect(
              rows,
              fallback: current.selectedProfile!,
            );
      _talker.info(
        'Import stage=parsed type=${fileType.name} rows=${rows.length}',
      );
      emit(
        current.copyWith(
          pickedFileName: fileName,
          pickedFileType: fileType,
          rawRows: rows,
          selectedProfile: detectedProfile,
          currentStep: 1,
          clearCommittedBatch: true,
          clearStatusMessage: true,
        ),
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.loadStatementFile');
      if (!isClosed) {
        emit(current.copyWith(statusMessage: error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.loadStatementFile');
      if (!isClosed) {
        emit(current.copyWith(statusMessage: 'Unable to parse selected file.'));
      }
    }
  }

  /// Updates the active [BankProfile] mapping.
  void updateProfile(BankProfile profile) {
    final current = state;
    if (current is! ImportExportReady) {
      return;
    }
    emit(current.copyWith(selectedProfile: profile));
  }

  /// Persists the current [BankProfile] for reuse.
  Future<void> saveCurrentProfile(BankProfile profile) async {
    final current = state;
    if (current is! ImportExportReady) {
      return;
    }
    try {
      final saved = await _bankProfileRepository.save(profile);
      final profiles = await _bankProfileRepository.getAll();
      if (isClosed) {
        return;
      }
      _talker.info('Saved BankProfile uid=${saved.uid}');
      emit(
        current.copyWith(
          profiles: profiles,
          selectedProfile: saved,
          statusMessage: 'Profile saved.',
        ),
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.saveCurrentProfile');
      if (!isClosed) {
        emit(current.copyWith(statusMessage: error.message));
      }
    }
  }

  /// Maps raw rows using the active [BankProfile] and advances to Step 3.
  Future<void> buildPreview() async {
    final current = state;
    if (current is! ImportExportReady ||
        current.selectedProfile == null ||
        current.selectedAccountUid == null) {
      return;
    }

    try {
      final existing = await _transactionRepository.getAll();
      if (isClosed) {
        return;
      }
      final preview = _mapper.mapRows(
        rawRows: current.rawRows,
        profile: current.selectedProfile!,
        accountUid: current.selectedAccountUid!,
        categories: current.categories,
        existingTransactions: existing,
      );
      _talker.info(
        'Import stage=preview total=${preview.length} '
        'ok=${preview.where((r) => r.status == ImportRowStatus.ok).length} '
        'dup=${preview.where((r) => r.status == ImportRowStatus.duplicate).length} '
        'err=${preview.where((r) => r.status == ImportRowStatus.error).length}',
      );
      emit(
        current.copyWith(
          previewRows: preview,
          currentStep: 2,
          clearStatusMessage: true,
        ),
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.buildPreview');
      if (!isClosed) {
        emit(current.copyWith(statusMessage: error.message));
      }
    }
  }

  /// Inline-edits a preview row at [index].
  void updatePreviewRow(int index, ImportPreviewRow updated) {
    final current = state;
    if (current is! ImportExportReady ||
        index < 0 ||
        index >= current.previewRows.length) {
      return;
    }
    final next = List<ImportPreviewRow>.from(current.previewRows);
    next[index] = updated;
    emit(current.copyWith(previewRows: next));
  }

  /// Toggles `"Skip duplicates"` on Step 4.
  void setSkipDuplicates(bool skip) {
    final current = state;
    if (current is! ImportExportReady) {
      return;
    }
    emit(current.copyWith(skipDuplicates: skip));
  }

  /// Moves to step [step] (0..4).
  void goToStep(int step) {
    final current = state;
    if (current is! ImportExportReady) {
      return;
    }
    emit(current.copyWith(currentStep: step.clamp(0, 4)));
  }

  /// Commits eligible preview rows as one [ImportBatch] and advances to Step 5.
  Future<void> commitImport() async {
    final current = state;
    if (current is! ImportExportReady ||
        current.selectedAccountUid == null ||
        current.pickedFileName == null ||
        current.pickedFileType == null) {
      return;
    }

    emit(const ImportExportLoading());
    try {
      final fallbackCategoryUid = current.categories.isNotEmpty
          ? current.categories.first.uid
          : '';
      final batch = await _commitImportBatch(
        accountUid: current.selectedAccountUid!,
        bankProfileUid: current.selectedProfile?.uid,
        fileName: current.pickedFileName!,
        fileType: current.pickedFileType!,
        rows: current.previewRows,
        skipDuplicates: current.skipDuplicates,
        fallbackCategoryUid: fallbackCategoryUid,
      );
      if (isClosed) {
        return;
      }
      _talker.info(
        'Import stage=committed batch=${batch.uid} '
        'imported=${batch.importedCount} '
        'skipped=${batch.skippedDuplicateCount}',
      );
      emit(
        current.copyWith(
          committedBatch: batch,
          currentStep: 4,
          clearStatusMessage: true,
        ),
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.commitImport');
      if (!isClosed) {
        emit(current.copyWith(statusMessage: error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.commitImport');
      if (!isClosed) {
        emit(current.copyWith(statusMessage: 'Failed to commit import batch.'));
      }
    }
  }

  /// Undoes the committed [ImportBatch] on Step 5.
  Future<void> undoCommittedImport() async {
    final current = state;
    if (current is! ImportExportReady || current.committedBatch == null) {
      return;
    }

    final batchUid = current.committedBatch!.uid;
    try {
      final removedCount = await _undoImportBatch(batchUid);
      if (isClosed) {
        return;
      }
      _talker.info('Import stage=undone batch=$batchUid removed=$removedCount');
      emit(
        current.copyWith(
          clearCommittedBatch: true,
          currentStep: 0,
          rawRows: const <List<String>>[],
          previewRows: const <ImportPreviewRow>[],
          statusMessage: 'Undid import ($removedCount transactions removed).',
        ),
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.undoCommittedImport');
      if (!isClosed) {
        emit(current.copyWith(statusMessage: error.message));
      }
    }
  }

  /// Exports filtered data to CSV, XLSX, or PDF and returns the written file
  /// path for sharing.
  Future<String?> exportFiltered({
    required String format,
    String? accountUid,
    String? categoryUid,
    DateTime? startDateUtc,
    DateTime? endDateUtc,
  }) async {
    try {
      final accounts = await _accountRepository.getAll(includeArchived: true);
      final categories = await _categoryRepository.getAll();
      final allTxs = await _transactionRepository.getAll();
      final loans = await _loanRepository.getAll();
      final budgets = await _budgetRepository.getAll();

      final filteredTxs = allTxs.where((TransactionEntry tx) {
        if (accountUid != null && tx.accountUid != accountUid) {
          return false;
        }
        if (categoryUid != null && tx.categoryUid != categoryUid) {
          return false;
        }
        if (startDateUtc != null &&
            tx.dateUtc.isBefore(AppDateUtils.startOfDayUtc(startDateUtc))) {
          return false;
        }
        if (endDateUtc != null &&
            tx.dateUtc.isAfter(AppDateUtils.endOfDayUtc(endDateUtc))) {
          return false;
        }
        return true;
      }).toList();

      final accountsByUid = <String, Account>{
        for (final a in accounts) a.uid: a,
      };
      final categoriesByUid = <String, Category>{
        for (final c in categories) c.uid: c,
      };

      final defaultCurrency = _currencyCubit.state.defaultCurrency;
      final Uint8List bytes;
      if (format == 'csv') {
        bytes = await _exportService.exportTransactionsCsv(
          transactions: filteredTxs,
          accountsByUid: accountsByUid,
          categoriesByUid: categoriesByUid,
          fallbackCurrency: defaultCurrency,
        );
      } else if (format == 'xlsx') {
        bytes = await _exportService.exportMultiSheetXlsx(
          transactions: filteredTxs,
          accounts: accounts,
          loans: loans,
          budgets: budgets,
          categoriesByUid: categoriesByUid,
        );
      } else {
        bytes = await _exportService.exportTransactionsPdf(
          transactions: filteredTxs,
          accountsByUid: accountsByUid,
          categoriesByUid: categoriesByUid,
        );
      }

      final dir = await getTemporaryDirectory();
      final ts = AppDateUtils.nowUtc().millisecondsSinceEpoch;
      final file = File(
        '${dir.path}${Platform.pathSeparator}expens_manage_export_$ts.$format',
      );
      await file.writeAsBytes(bytes);
      _talker.info('Exported $format count=${filteredTxs.length}');
      return file.path;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.exportFiltered');
      return null;
    } catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.exportFiltered');
      return null;
    }
  }

  /// Creates a full JSON or XLSX backup file and returns its path.
  Future<String?> createBackup({required String format}) async {
    try {
      final defaultCurrency = _currencyCubit.state.defaultCurrency;
      if (format == 'xlsx') {
        return await _backupService.exportBackupXlsx(
          defaultCurrency: defaultCurrency,
        );
      }
      return await _backupService.exportBackupJson(
        defaultCurrency: defaultCurrency,
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.createBackup');
      final current = state;
      if (!isClosed && current is ImportExportReady) {
        emit(current.copyWith(statusMessage: error.message));
      }
      return null;
    }
  }

  /// Restores a full JSON or XLSX backup from [bytes] and reloads state.
  Future<void> restoreBackup({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final current = state;
    if (current is! ImportExportReady) {
      return;
    }
    emit(const ImportExportLoading());
    try {
      final fallbackCurrency = _currencyCubit.state.defaultCurrency;
      final ext = fileName.split('.').last.toLowerCase();
      if (ext == 'xlsx') {
        await _backupService.restoreBackupFromXlsxBytes(
          bytes,
          fallbackCurrency: fallbackCurrency,
        );
      } else {
        await _backupService.restoreBackupFromJsonString(
          String.fromCharCodes(bytes),
          fallbackCurrency: fallbackCurrency,
        );
      }
      await load();
      final refreshed = state;
      if (!isClosed && refreshed is ImportExportReady) {
        emit(refreshed.copyWith(statusMessage: 'Backup restored.'));
      }
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'ImportExportCubit.restoreBackup');
      if (!isClosed) {
        emit(current.copyWith(statusMessage: error.message));
      }
    }
  }

  Future<BankProfile> _buildDefaultProfile() async {
    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();
    return BankProfile(
      uid: UuidUtils.generateV4(),
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      version: 1,
      deviceId: deviceId,
      name: 'Default CSV / Excel',
      dateColumn: 0,
      narrationColumn: 1,
      debitColumn: 2,
      creditColumn: 3,
      dateFormat: 'dd/MM/yyyy',
      skipHeaderRows: 1,
      delimiter: ',',
    );
  }
}
