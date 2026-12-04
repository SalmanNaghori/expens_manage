import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/reports/domain/entities/pdf_report_config.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';

/// State for [PdfExportCubit].
class PdfExportState extends Equatable {
  /// Creates a [PdfExportState].
  const PdfExportState({
    required this.config,
    this.accounts = const <Account>[],
    this.categories = const <Category>[],
    this.tags = const <Tag>[],
    this.isLoadingOptions = true,
    this.isGenerating = false,
    this.isEmptyResult = false,
    this.pdfBytes,
    this.errorMessage,
    this.statusMessage,
  });

  final PdfReportConfig config;
  final List<Account> accounts;
  final List<Category> categories;
  final List<Tag> tags;
  final bool isLoadingOptions;
  final bool isGenerating;
  final bool isEmptyResult;
  final Uint8List? pdfBytes;
  final String? errorMessage;
  final String? statusMessage;

  PdfExportState copyWith({
    PdfReportConfig? config,
    List<Account>? accounts,
    List<Category>? categories,
    List<Tag>? tags,
    bool? isLoadingOptions,
    bool? isGenerating,
    bool? isEmptyResult,
    Uint8List? pdfBytes,
    bool clearPdf = false,
    String? errorMessage,
    bool clearError = false,
    String? statusMessage,
    bool clearStatus = false,
  }) {
    return PdfExportState(
      config: config ?? this.config,
      accounts: accounts ?? this.accounts,
      categories: categories ?? this.categories,
      tags: tags ?? this.tags,
      isLoadingOptions: isLoadingOptions ?? this.isLoadingOptions,
      isGenerating: isGenerating ?? this.isGenerating,
      isEmptyResult: isEmptyResult ?? this.isEmptyResult,
      pdfBytes: clearPdf ? null : (pdfBytes ?? this.pdfBytes),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    config,
    accounts,
    categories,
    tags,
    isLoadingOptions,
    isGenerating,
    isEmptyResult,
    pdfBytes,
    errorMessage,
    statusMessage,
  ];
}
