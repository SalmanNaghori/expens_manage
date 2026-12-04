import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/import_export/data/services/import/bank_profile_mapper.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/import_export/domain/entities/import_batch.dart';

/// Base state for [ImportExportCubit].
sealed class ImportExportState extends Equatable {
  const ImportExportState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state before data is loaded.
final class ImportExportInitial extends ImportExportState {
  const ImportExportInitial();
}

/// Loading accounts, profiles, or running import/export work.
final class ImportExportLoading extends ImportExportState {
  const ImportExportLoading();
}

/// Ready state holding the 5-step import wizard and export/backup controls.
final class ImportExportReady extends ImportExportState {
  const ImportExportReady({
    required this.accounts,
    required this.categories,
    required this.profiles,
    required this.currentStep,
    this.selectedAccountUid,
    this.selectedProfile,
    this.pickedFileName,
    this.pickedFileType,
    this.rawRows = const <List<String>>[],
    this.previewRows = const <ImportPreviewRow>[],
    this.skipDuplicates = true,
    this.committedBatch,
    this.statusMessage,
  });

  /// Active accounts.
  final List<Account> accounts;

  /// Active categories.
  final List<Category> categories;

  /// Saved bank profiles.
  final List<BankProfile> profiles;

  /// Current 0-based step in the 5-step import stepper (0..4).
  final int currentStep;

  /// Selected target account UID.
  final String? selectedAccountUid;

  /// Active bank profile mapping.
  final BankProfile? selectedProfile;

  /// Name of the picked file.
  final String? pickedFileName;

  /// Format of the picked file.
  final ImportFileType? pickedFileType;

  /// Raw 2D table extracted from the file.
  final List<List<String>> rawRows;

  /// Mapped preview rows with status chips.
  final List<ImportPreviewRow> previewRows;

  /// Whether duplicate rows are skipped during commit.
  final bool skipDuplicates;

  /// Committed batch shown on step 5.
  final ImportBatch? committedBatch;

  /// Transient success/info feedback message.
  final String? statusMessage;

  int get okCount =>
      previewRows.where((r) => r.status == ImportRowStatus.ok).length;
  int get duplicateCount =>
      previewRows.where((r) => r.status == ImportRowStatus.duplicate).length;
  int get errorCount =>
      previewRows.where((r) => r.status == ImportRowStatus.error).length;

  ImportExportReady copyWith({
    List<Account>? accounts,
    List<Category>? categories,
    List<BankProfile>? profiles,
    int? currentStep,
    String? selectedAccountUid,
    BankProfile? selectedProfile,
    String? pickedFileName,
    ImportFileType? pickedFileType,
    List<List<String>>? rawRows,
    List<ImportPreviewRow>? previewRows,
    bool? skipDuplicates,
    ImportBatch? committedBatch,
    bool clearCommittedBatch = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return ImportExportReady(
      accounts: accounts ?? this.accounts,
      categories: categories ?? this.categories,
      profiles: profiles ?? this.profiles,
      currentStep: currentStep ?? this.currentStep,
      selectedAccountUid: selectedAccountUid ?? this.selectedAccountUid,
      selectedProfile: selectedProfile ?? this.selectedProfile,
      pickedFileName: pickedFileName ?? this.pickedFileName,
      pickedFileType: pickedFileType ?? this.pickedFileType,
      rawRows: rawRows ?? this.rawRows,
      previewRows: previewRows ?? this.previewRows,
      skipDuplicates: skipDuplicates ?? this.skipDuplicates,
      committedBatch: clearCommittedBatch
          ? null
          : (committedBatch ?? this.committedBatch),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    accounts,
    categories,
    profiles,
    currentStep,
    selectedAccountUid,
    selectedProfile,
    pickedFileName,
    pickedFileType,
    rawRows,
    previewRows,
    skipDuplicates,
    committedBatch,
    statusMessage,
  ];
}

/// Import or export failure state.
final class ImportExportError extends ImportExportState {
  const ImportExportError(this.message);

  /// User-friendly error message.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
