import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/reports/domain/entities/pdf_report_config.dart';
import 'package:expens_manage/features/reports/presentation/controller/pdf_export_cubit.dart';
import 'package:expens_manage/features/reports/presentation/controller/pdf_export_state.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

/// Screen for configuring, previewing, saving, sharing, and printing
/// accountant-ready PDF financial reports.
class PdfReportExportScreen extends StatelessWidget {
  /// Creates a [PdfReportExportScreen].
  const PdfReportExportScreen({super.key});

  Future<void> _pickDateRange(
    BuildContext context,
    PdfExportState state,
  ) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2015),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(
        start: state.config.startDateUtc.toLocal(),
        end: state.config.endDateUtc.toLocal(),
      ),
    );
    if (picked != null && context.mounted) {
      context.read<PdfExportCubit>().updateConfig(
        state.config.copyWith(
          startDateUtc: picked.start.toUtc(),
          endDateUtc: picked.end.toUtc(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PdfExportCubit, PdfExportState>(
      listener: (BuildContext context, PdfExportState state) {
        final msg = state.statusMessage ?? state.errorMessage;
        if (msg != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(msg)));
        }
      },
      builder: (BuildContext context, PdfExportState state) {
        final cubit = context.read<PdfExportCubit>();
        final cfg = state.config;
        final scheme = Theme.of(context).colorScheme;

        if (state.pdfBytes != null) {
          return AppScaffold(
            appBar: AppBar(
              title: Text(cfg.reportType.label),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => cubit.updateConfig(cfg),
              ),
              actions: <Widget>[
                IconButton(
                  tooltip: 'Save PDF',
                  icon: const Icon(Icons.save_alt_rounded),
                  onPressed: cubit.savePdf,
                ),
                IconButton(
                  tooltip: 'Share PDF',
                  icon: const Icon(Icons.share_rounded),
                  onPressed: cubit.sharePdf,
                ),
              ],
            ),
            body: PdfPreview(
              build: (_) async => state.pdfBytes!,
              canChangeOrientation: false,
              canChangePageFormat: false,
              allowPrinting: true,
              allowSharing: true,
            ),
          );
        }

        return AppScaffold(
          appBar: AppBar(title: const Text('PDF Report Studio')),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: <Widget>[
              Text(
                'Report Type',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: PdfReportType.values.map((PdfReportType type) {
                  return ChoiceChip(
                    label: Text(type.label),
                    selected: cfg.reportType == type,
                    onSelected: (_) =>
                        cubit.updateConfig(cfg.copyWith(reportType: type)),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.date_range_rounded),
                  title: const Text('Reporting Period'),
                  subtitle: Text(
                    '${AppDateUtils.formatShortDate(cfg.startDateUtc)} – '
                    '${AppDateUtils.formatShortDate(cfg.endDateUtc)}',
                  ),
                  trailing: const Icon(Icons.edit_calendar_outlined),
                  onTap: () => _pickDateRange(context, state),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (state.accounts.isNotEmpty)
                DropdownButtonFormField<String?>(
                  initialValue: cfg.accountUid,
                  decoration: const InputDecoration(labelText: 'Account Scope'),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All Accounts'),
                    ),
                    ...state.accounts.map(
                      (Account a) => DropdownMenuItem<String?>(
                        value: a.uid,
                        child: Text('${a.name} (${a.currency})'),
                      ),
                    ),
                  ],
                  onChanged: (String? uid) => cubit.updateConfig(
                    cfg.copyWith(accountUid: uid, clearAccount: uid == null),
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Transaction Type',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                children: <Widget>[
                  ChoiceChip(
                    label: const Text('All'),
                    selected: cfg.transactionType == null,
                    onSelected: (_) => cubit.updateConfig(
                      cfg.copyWith(clearTransactionType: true),
                    ),
                  ),
                  ...TransactionType.values.map((TransactionType t) {
                    return ChoiceChip(
                      label: Text(t.name.toUpperCase()),
                      selected: cfg.transactionType == t,
                      onSelected: (_) =>
                          cubit.updateConfig(cfg.copyWith(transactionType: t)),
                    );
                  }),
                ],
              ),
              if (state.categories.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Filter Categories (optional)',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: state.categories.take(12).map((Category c) {
                    final selected = cfg.categoryUids.contains(c.uid);
                    return FilterChip(
                      label: Text(c.name),
                      selected: selected,
                      onSelected: (bool on) {
                        final next = Set<String>.from(cfg.categoryUids);
                        if (on) {
                          next.add(c.uid);
                        } else {
                          next.remove(c.uid);
                        }
                        cubit.updateConfig(cfg.copyWith(categoryUids: next));
                      },
                    );
                  }).toList(),
                ),
              ],
              if (state.tags.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Filter Tags (optional)',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: state.tags.map((Tag tag) {
                    final selected = cfg.tagUids.contains(tag.uid);
                    return FilterChip(
                      label: Text(tag.name),
                      selected: selected,
                      onSelected: (bool on) {
                        final next = Set<String>.from(cfg.tagUids);
                        if (on) {
                          next.add(tag.uid);
                        } else {
                          next.remove(tag.uid);
                        }
                        cubit.updateConfig(cfg.copyWith(tagUids: next));
                      },
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      title: const Text('Include Charts & Breakdowns'),
                      value: cfg.includeCharts,
                      onChanged: (bool val) =>
                          cubit.updateConfig(cfg.copyWith(includeCharts: val)),
                    ),
                    SwitchListTile(
                      title: const Text('Include Detailed Transactions'),
                      value: cfg.includeTransactions,
                      onChanged: (bool val) => cubit.updateConfig(
                        cfg.copyWith(includeTransactions: val),
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('Include Account Summaries'),
                      value: cfg.includeAccountSummaries,
                      onChanged: (bool val) => cubit.updateConfig(
                        cfg.copyWith(includeAccountSummaries: val),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.isEmptyResult) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                const EmptyState(
                  icon: Icons.description_outlined,
                  title: 'No data for this selection',
                  subtitle:
                      'Try widening the date range or clearing category/tag filters.',
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              if (state.isGenerating) ...<Widget>[
                const LinearProgressIndicator(),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: cubit.cancelGeneration,
                  child: const Text('Cancel Generation'),
                ),
              ] else
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                  ),
                  onPressed: cubit.generatePreview,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Preview & Export PDF'),
                ),
            ],
          ),
        );
      },
    );
  }
}
