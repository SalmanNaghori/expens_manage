import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_file_service.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_report_service.dart';
import 'package:expens_manage/features/reports/domain/entities/pdf_report_config.dart';
import 'package:expens_manage/features/reports/domain/usecases/build_pdf_report_data_usecase.dart';
import 'package:expens_manage/features/reports/presentation/controller/pdf_export_state.dart';
import 'package:expens_manage/features/tags/domain/repositories/tag_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Manages PDF report configuration, generation, cancellation, preview,
/// saving, and sharing.
class PdfExportCubit extends Cubit<PdfExportState> {
  /// Creates a [PdfExportCubit].
  PdfExportCubit({
    required BuildPdfReportDataUseCase buildReportData,
    required PdfReportService pdfReportService,
    required PdfFileService pdfFileService,
    required AccountRepository accountRepository,
    required CategoryRepository categoryRepository,
    required TagRepository tagRepository,
    required ActiveProfileCubit activeProfileCubit,
    required Talker talker,
  }) : _buildReportData = buildReportData,
       _pdfReportService = pdfReportService,
       _pdfFileService = pdfFileService,
       _accountRepository = accountRepository,
       _categoryRepository = categoryRepository,
       _tagRepository = tagRepository,
       _activeProfileCubit = activeProfileCubit,
       _talker = talker,
       super(
         PdfExportState(
           config: PdfReportConfig(
             reportType: PdfReportType.monthlyFinancial,
             startDateUtc: _monthStartUtc(),
             endDateUtc: AppDateUtils.nowUtc(),
             profileName:
                 activeProfileCubit.state.activeProfile?.name ?? 'Personal',
           ),
         ),
       );

  final BuildPdfReportDataUseCase _buildReportData;
  final PdfReportService _pdfReportService;
  final PdfFileService _pdfFileService;
  final AccountRepository _accountRepository;
  final CategoryRepository _categoryRepository;
  final TagRepository _tagRepository;
  final ActiveProfileCubit _activeProfileCubit;
  final Talker _talker;

  int _generationSeq = 0;

  static DateTime _monthStartUtc() {
    final now = AppDateUtils.nowUtc();
    return DateTime.utc(now.year, now.month, 1);
  }

  /// Loads accounts, categories, and tags for filter controls.
  Future<void> loadOptions() async {
    try {
      final accounts = await _accountRepository.getAll();
      final categories = await _categoryRepository.getAll();
      final tags = await _tagRepository.getAll();
      final profileName =
          _activeProfileCubit.state.activeProfile?.name ?? 'Personal';
      if (!isClosed) {
        emit(
          state.copyWith(
            accounts: accounts,
            categories: categories,
            tags: tags,
            config: state.config.copyWith(profileName: profileName),
            isLoadingOptions: false,
          ),
        );
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'PdfExportCubit.loadOptions');
      if (!isClosed) {
        emit(
          state.copyWith(
            isLoadingOptions: false,
            errorMessage: 'Unable to load filter options.',
          ),
        );
      }
    }
  }

  /// Updates [config] and clears any previously generated preview bytes.
  void updateConfig(PdfReportConfig config) {
    emit(
      state.copyWith(
        config: config,
        clearPdf: true,
        isEmptyResult: false,
        clearError: true,
        clearStatus: true,
      ),
    );
  }

  /// Generates the PDF report for the active [PdfExportState.config].
  Future<void> generatePreview() async {
    if (state.isGenerating) {
      return;
    }
    final seq = ++_generationSeq;
    emit(
      state.copyWith(
        isGenerating: true,
        isEmptyResult: false,
        clearPdf: true,
        clearError: true,
        clearStatus: true,
      ),
    );

    try {
      final data = await _buildReportData(state.config);
      if (isClosed || seq != _generationSeq) {
        return;
      }
      if (data.isEmpty) {
        emit(state.copyWith(isGenerating: false, isEmptyResult: true));
        return;
      }
      final bytes = await _pdfReportService.generate(data);
      if (isClosed || seq != _generationSeq) {
        return;
      }
      _talker.info(
        'Generated PDF report type=${state.config.reportType.name} bytes=${bytes.length}',
      );
      emit(state.copyWith(isGenerating: false, pdfBytes: bytes));
    } catch (error, stack) {
      _talker.handle(error, stack, 'PdfExportCubit.generatePreview');
      if (!isClosed && seq == _generationSeq) {
        emit(
          state.copyWith(
            isGenerating: false,
            errorMessage: 'Failed to generate PDF report.',
          ),
        );
      }
    }
  }

  /// Cancels an in-flight generation request.
  void cancelGeneration() {
    if (state.isGenerating) {
      _generationSeq++;
      emit(state.copyWith(isGenerating: false));
    }
  }

  /// Saves the generated PDF to temporary storage and emits the path message.
  Future<void> savePdf() async {
    final bytes = state.pdfBytes;
    if (bytes == null) {
      return;
    }
    try {
      final file = await _pdfFileService.saveTempFile(bytes, state.config);
      if (!isClosed) {
        emit(state.copyWith(statusMessage: 'Saved PDF: ${file.path}'));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'PdfExportCubit.savePdf');
      if (!isClosed) {
        emit(state.copyWith(errorMessage: 'Unable to save PDF file.'));
      }
    }
  }

  /// Shares the generated PDF via the system share sheet.
  Future<void> sharePdf() async {
    final bytes = state.pdfBytes;
    if (bytes == null) {
      return;
    }
    try {
      await _pdfFileService.sharePdf(bytes, state.config);
    } catch (error, stack) {
      _talker.handle(error, stack, 'PdfExportCubit.sharePdf');
      if (!isClosed) {
        emit(state.copyWith(errorMessage: 'Unable to share PDF file.'));
      }
    }
  }
}
