import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/import_export/presentation/controller/import_export_cubit.dart';
import 'package:expens_manage/features/import_export/presentation/controller/import_export_state.dart';
import 'package:expens_manage/shared/widgets/account_selector.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/category_selector.dart';
import 'package:expens_manage/shared/widgets/options_picker_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Full-screen workflow for configuring and generating filtered CSV/XLSX/PDF transaction exports.
class TransactionExportScreen extends StatefulWidget {
  /// Creates a [TransactionExportScreen].
  const TransactionExportScreen({super.key});

  @override
  State<TransactionExportScreen> createState() =>
      _TransactionExportScreenState();
}

class _TransactionExportScreenState extends State<TransactionExportScreen> {
  final ValueNotifier<_ExportFilterState> _filterNotifier =
      ValueNotifier<_ExportFilterState>(const _ExportFilterState());

  @override
  void dispose() {
    _filterNotifier.dispose();
    super.dispose();
  }

  Future<void> _exportAndShare() async {
    final filter = _filterNotifier.value;
    _filterNotifier.value = filter.copyWith(isExporting: true);
    try {
      final path = await context.read<ImportExportCubit>().exportFiltered(
        format: filter.selectedFormat,
        accountUid: filter.selectedAccountUid,
        categoryUid: filter.selectedCategoryUid,
      );
      if (!mounted) {
        return;
      }
      if (path != null) {
        await SharePlus.instance.share(
          ShareParams(files: <XFile>[XFile(path)]),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No transactions matched your filter.')),
        );
      }
    } finally {
      if (mounted) {
        _filterNotifier.value = _filterNotifier.value.copyWith(
          isExporting: false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.transactionExportTitle)),
      body: BlocBuilder<ImportExportCubit, ImportExportState>(
        builder: (BuildContext context, ImportExportState state) {
          if (state is! ImportExportReady) {
            return const Center(child: CircularProgressIndicator());
          }

          final activeAccounts = state.accounts
              .where((a) => !a.isArchived)
              .toList();

          return ValueListenableBuilder<_ExportFilterState>(
            valueListenable: _filterNotifier,
            builder: (BuildContext context, _ExportFilterState filter, _) {
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: <Widget>[
                  AppCard(
                    radius: AppSpacing.radiusLg,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (activeAccounts.isNotEmpty) ...<Widget>[
                          AccountSelector(
                            label: 'Account (optional)',
                            accounts: activeAccounts,
                            selectedUid: filter.selectedAccountUid ?? '',
                            onSelected: (String uid) {
                              final next = filter.selectedAccountUid == uid
                                  ? null
                                  : (uid.isEmpty ? null : uid);
                              _filterNotifier.value = filter.copyWith(
                                selectedAccountUid: next,
                                clearAccount: next == null,
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        if (state.categories.isNotEmpty) ...<Widget>[
                          Text(
                            'Category (optional)',
                            style: textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          CategorySelector(
                            categories: state.categories,
                            selectedCategoryUid:
                                filter.selectedCategoryUid ?? '',
                            isWrap: true,
                            onCategorySelected: (String uid) {
                              final next = filter.selectedCategoryUid == uid
                                  ? null
                                  : (uid.isEmpty ? null : uid);
                              _filterNotifier.value = filter.copyWith(
                                selectedCategoryUid: next,
                                clearCategory: next == null,
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        InkWell(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                          onTap: () async {
                            final chosen =
                                await OptionsPickerSheet.show<String>(
                                  context: context,
                                  title: 'Export File Format',
                                  selectedValue: filter.selectedFormat,
                                  options: const <PickerOption<String>>[
                                    PickerOption<String>(
                                      value: 'csv',
                                      label: 'CSV Data Interchange (.csv)',
                                      icon: Icons.description_outlined,
                                    ),
                                    PickerOption<String>(
                                      value: 'xlsx',
                                      label: 'Excel Spreadsheet (.xlsx)',
                                      icon: Icons.table_chart_outlined,
                                    ),
                                    PickerOption<String>(
                                      value: 'pdf',
                                      label: 'PDF Statement / Report (.pdf)',
                                      icon: Icons.picture_as_pdf_outlined,
                                    ),
                                  ],
                                );
                            if (chosen != null) {
                              _filterNotifier.value = filter.copyWith(
                                selectedFormat: chosen,
                              );
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Export File Format',
                              suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                            ),
                            child: Text(
                              filter.selectedFormat == 'csv'
                                  ? 'CSV Data Interchange (.csv)'
                                  : (filter.selectedFormat == 'xlsx'
                                        ? 'Excel Spreadsheet (.xlsx)'
                                        : 'PDF Statement / Report (.pdf)'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    onPressed: filter.isExporting ? null : _exportAndShare,
                    icon: const Icon(Icons.ios_share_rounded),
                    label: Text(
                      filter.isExporting
                          ? 'Generating...'
                          : 'Generate & Share ${filter.selectedFormat.toUpperCase()}',
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ExportFilterState {
  const _ExportFilterState({
    this.selectedAccountUid,
    this.selectedCategoryUid,
    this.selectedFormat = 'csv',
    this.isExporting = false,
  });

  final String? selectedAccountUid;
  final String? selectedCategoryUid;
  final String selectedFormat;
  final bool isExporting;

  _ExportFilterState copyWith({
    String? selectedAccountUid,
    bool clearAccount = false,
    String? selectedCategoryUid,
    bool clearCategory = false,
    String? selectedFormat,
    bool? isExporting,
  }) {
    return _ExportFilterState(
      selectedAccountUid: clearAccount
          ? null
          : (selectedAccountUid ?? this.selectedAccountUid),
      selectedCategoryUid: clearCategory
          ? null
          : (selectedCategoryUid ?? this.selectedCategoryUid),
      selectedFormat: selectedFormat ?? this.selectedFormat,
      isExporting: isExporting ?? this.isExporting,
    );
  }
}
