import 'dart:io';

import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/import_export/data/services/import/bank_profile_mapper.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/import_export/presentation/controller/import_export_cubit.dart';
import 'package:expens_manage/features/import_export/presentation/controller/import_export_state.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// 5-step Statement Import wizard + Filtered Export & Full Backup screen.
class ImportExportScreen extends StatelessWidget {
  /// Creates an [ImportExportScreen].
  const ImportExportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: AppScaffold(
        appBar: AppBar(
          title: const Text(AppStrings.importExportTitle),
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(text: 'Import'),
              Tab(text: 'Export & Backup'),
            ],
          ),
        ),
        body: BlocConsumer<ImportExportCubit, ImportExportState>(
          listener: (BuildContext context, ImportExportState state) {
            if (state is ImportExportReady && state.statusMessage != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.statusMessage!)));
            }
          },
          builder: (BuildContext context, ImportExportState state) {
            return switch (state) {
              ImportExportInitial() || ImportExportLoading() => const Center(
                child: LinearProgressIndicator(),
              ),
              ImportExportError(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(message, textAlign: TextAlign.center),
                      const SizedBox(height: AppSpacing.sm),
                      FilledButton(
                        onPressed: () =>
                            context.read<ImportExportCubit>().load(),
                        child: const Text(AppStrings.retryLabel),
                      ),
                    ],
                  ),
                ),
              ),
              ImportExportReady() => TabBarView(
                children: <Widget>[
                  _ImportStepperView(state: state),
                  _ExportBackupView(state: state),
                ],
              ),
            };
          },
        ),
      ),
    );
  }
}

class _ImportStepperView extends StatelessWidget {
  const _ImportStepperView({required this.state});

  final ImportExportReady state;

  Future<void> _pickFile(BuildContext context) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['csv', 'xlsx', 'xls', 'pdf'],
    );
    if (files.isEmpty || !context.mounted) {
      return;
    }
    final picked = files.first;
    final path = picked.path;
    if (path == null) {
      return;
    }
    final bytes = await File(path).readAsBytes();
    if (!context.mounted) {
      return;
    }
    await context.read<ImportExportCubit>().loadStatementFile(
      fileName: picked.name,
      bytes: bytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ImportExportCubit>();
    final profile = state.selectedProfile;

    return Stepper(
      currentStep: state.currentStep,
      onStepTapped: cubit.goToStep,
      controlsBuilder: (BuildContext context, ControlsDetails details) {
        return const SizedBox.shrink();
      },
      steps: <Step>[
        Step(
          title: const Text('1. Pick file & account'),
          isActive: state.currentStep >= 0,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (state.accounts.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: state.selectedAccountUid,
                  decoration: const InputDecoration(
                    labelText: AppStrings.fromAccountLabel,
                  ),
                  items: state.accounts
                      .map(
                        (Account a) => DropdownMenuItem<String>(
                          value: a.uid,
                          child: Text(a.name),
                        ),
                      )
                      .toList(),
                  onChanged: (String? val) {
                    if (val != null) {
                      cubit.selectAccount(val);
                    }
                  },
                ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                onPressed: () => _pickFile(context),
                icon: const Icon(Icons.upload_file),
                label: Text(
                  state.pickedFileName ?? 'Pick CSV / XLSX / XLS / PDF',
                ),
              ),
            ],
          ),
        ),
        Step(
          title: const Text('2. Column mapping & BankProfile'),
          isActive: state.currentStep >= 1,
          content: profile == null
              ? const SizedBox.shrink()
              : _ProfileMappingStep(state: state, profile: profile),
        ),
        Step(
          title: const Text('3. Preview & inline edit'),
          isActive: state.currentStep >= 2,
          content: _PreviewTableStep(state: state),
        ),
        Step(
          title: const Text('4. Summary & duplicates'),
          isActive: state.currentStep >= 3,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Ready: ${state.okCount} · Duplicates: ${state.duplicateCount} · Errors: ${state.errorCount}',
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Skip duplicates'),
                value: state.skipDuplicates,
                onChanged: cubit.setSkipDuplicates,
              ),
              FilledButton(
                onPressed: state.previewRows.isEmpty
                    ? null
                    : cubit.commitImport,
                child: const Text('Commit Import Batch'),
              ),
            ],
          ),
        ),
        Step(
          title: const Text('5. Committed'),
          isActive: state.currentStep >= 4,
          content: state.committedBatch == null
              ? const Text('No batch committed yet.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Imported ${state.committedBatch!.importedCount} '
                      'transactions (skipped ${state.committedBatch!.skippedDuplicateCount}).',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: cubit.undoCommittedImport,
                      icon: const Icon(Icons.undo),
                      label: const Text('Undo import'),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _ProfileMappingStep extends StatelessWidget {
  const _ProfileMappingStep({required this.state, required this.profile});

  final ImportExportReady state;
  final BankProfile profile;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ImportExportCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (state.profiles.isNotEmpty)
          DropdownButtonFormField<String>(
            initialValue: state.profiles.any((p) => p.uid == profile.uid)
                ? profile.uid
                : null,
            decoration: const InputDecoration(labelText: 'Saved BankProfile'),
            items: state.profiles
                .map(
                  (BankProfile p) => DropdownMenuItem<String>(
                    value: p.uid,
                    child: Text(p.name),
                  ),
                )
                .toList(),
            onChanged: (String? uid) {
              if (uid == null) {
                return;
              }
              final chosen = state.profiles.firstWhere((p) => p.uid == uid);
              cubit.updateProfile(chosen);
            },
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Date col: ${profile.dateColumn}, Narration col: ${profile.narrationColumn}, '
          'Skip rows: ${profile.skipHeaderRows}, Format: ${profile.dateFormat}',
        ),
        if (state.rawRows.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Sample: ${state.rawRows.take(2).map((r) => r.join(' | ')).join('\n')}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: () => cubit.saveCurrentProfile(profile),
                child: const Text('Save Profile'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: FilledButton(
                onPressed: state.rawRows.isEmpty ? null : cubit.buildPreview,
                child: const Text('Preview Rows'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PreviewTableStep extends StatelessWidget {
  const _PreviewTableStep({required this.state});

  final ImportExportReady state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ImportExportCubit>();
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 220,
          child: ListView.builder(
            itemCount: state.previewRows.length,
            itemBuilder: (BuildContext context, int index) {
              final row = state.previewRows[index];
              final statusColor = switch (row.status) {
                ImportRowStatus.ok => colorScheme.primaryContainer,
                ImportRowStatus.duplicate => colorScheme.tertiaryContainer,
                ImportRowStatus.error => colorScheme.errorContainer,
              };
              return ListTile(
                dense: true,
                title: Text(
                  row.narration.isEmpty ? '(No narration)' : row.narration,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  row.errorMessage ??
                      '${row.dateUtc == null ? '-' : AppDateUtils.formatShortDate(row.dateUtc!)} · '
                          '${row.amountMinor == null ? '-' : MoneyUtils.toDecimalString(row.amountMinor!)}',
                ),
                trailing: Chip(
                  backgroundColor: statusColor,
                  label: Text(row.status.name),
                  visualDensity: VisualDensity.compact,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FilledButton(
          onPressed: () => cubit.goToStep(3),
          child: const Text('Continue to Summary'),
        ),
      ],
    );
  }
}

class _ExportBackupView extends StatefulWidget {
  const _ExportBackupView({required this.state});

  final ImportExportReady state;

  @override
  State<_ExportBackupView> createState() => _ExportBackupViewState();
}

class _ExportBackupViewState extends State<_ExportBackupView> {
  final ValueNotifier<String?> _accountUidNotifier = ValueNotifier<String?>(
    null,
  );
  final ValueNotifier<String?> _categoryUidNotifier = ValueNotifier<String?>(
    null,
  );

  @override
  void dispose() {
    _accountUidNotifier.dispose();
    _categoryUidNotifier.dispose();
    super.dispose();
  }

  Future<void> _exportAndShare(String format) async {
    final path = await context.read<ImportExportCubit>().exportFiltered(
      format: format,
      accountUid: _accountUidNotifier.value,
      categoryUid: _categoryUidNotifier.value,
    );
    if (path != null && mounted) {
      await SharePlus.instance.share(ShareParams(files: <XFile>[XFile(path)]));
    }
  }

  Future<void> _backupAndShare(String format) async {
    final path = await context.read<ImportExportCubit>().createBackup(
      format: format,
    );
    if (path != null && mounted) {
      await SharePlus.instance.share(ShareParams(files: <XFile>[XFile(path)]));
    }
  }

  Future<void> _restoreBackup() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['json', 'xlsx'],
    );
    if (files.isEmpty || !mounted) {
      return;
    }
    final picked = files.first;
    final path = picked.path;
    if (path == null) {
      return;
    }
    final bytes = await File(path).readAsBytes();
    if (!mounted) {
      return;
    }
    await context.read<ImportExportCubit>().restoreBackup(
      fileName: picked.name,
      bytes: bytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: <Widget>[
        ValueListenableBuilder<String?>(
          valueListenable: _accountUidNotifier,
          builder: (BuildContext context, String? accountUid, _) {
            return DropdownButtonFormField<String?>(
              initialValue: accountUid,
              decoration: const InputDecoration(
                labelText: AppStrings.fromAccountLabel,
              ),
              items: <DropdownMenuItem<String?>>[
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text(AppStrings.filterAll),
                ),
                ...widget.state.accounts.map(
                  (Account a) => DropdownMenuItem<String?>(
                    value: a.uid,
                    child: Text(a.name),
                  ),
                ),
              ],
              onChanged: (String? val) => _accountUidNotifier.value = val,
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        ValueListenableBuilder<String?>(
          valueListenable: _categoryUidNotifier,
          builder: (BuildContext context, String? categoryUid, _) {
            return DropdownButtonFormField<String?>(
              initialValue: categoryUid,
              decoration: const InputDecoration(
                labelText: AppStrings.categoryLabel,
              ),
              items: <DropdownMenuItem<String?>>[
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text(AppStrings.filterAll),
                ),
                ...widget.state.categories.map(
                  (Category c) => DropdownMenuItem<String?>(
                    value: c.uid,
                    child: Text(c.name),
                  ),
                ),
              ],
              onChanged: (String? val) => _categoryUidNotifier.value = val,
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            FilledButton.icon(
              onPressed: () => _exportAndShare('xlsx'),
              icon: const Icon(Icons.table_chart_outlined),
              label: const Text('Export XLSX'),
            ),
            FilledButton.icon(
              onPressed: () => _exportAndShare('csv'),
              icon: const Icon(Icons.description_outlined),
              label: const Text('Export CSV'),
            ),
            FilledButton.icon(
              onPressed: () => _exportAndShare('pdf'),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Export PDF'),
            ),
          ],
        ),
        const Divider(height: AppSpacing.xl),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            OutlinedButton.icon(
              onPressed: () => _backupAndShare('json'),
              icon: const Icon(Icons.backup_outlined),
              label: const Text('Full Backup (JSON)'),
            ),
            OutlinedButton.icon(
              onPressed: () => _backupAndShare('xlsx'),
              icon: const Icon(Icons.backup_table_outlined),
              label: const Text('Full Backup (XLSX)'),
            ),
            FilledButton.icon(
              onPressed: _restoreBackup,
              icon: const Icon(Icons.restore),
              label: const Text('Restore Backup'),
            ),
          ],
        ),
      ],
    );
  }
}
