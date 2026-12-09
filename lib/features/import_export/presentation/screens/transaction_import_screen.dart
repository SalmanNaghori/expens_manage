import 'dart:io';

import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/import_export/data/services/import/bank_profile_mapper.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/import_export/presentation/controller/import_export_cubit.dart';
import 'package:expens_manage/features/import_export/presentation/controller/import_export_state.dart';
import 'package:expens_manage/shared/widgets/account_selector.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/options_picker_sheet.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen multi-step workflow for importing bank statements (CSV/XLSX).
class TransactionImportScreen extends StatelessWidget {
  /// Creates a [TransactionImportScreen].
  const TransactionImportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.transactionImportTitle)),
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
              child: CircularProgressIndicator(),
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
                      onPressed: () => context.read<ImportExportCubit>().load(),
                      child: Text(l10n.retryLabel),
                    ),
                  ],
                ),
              ),
            ),
            ImportExportReady() => _ImportStepperView(state: state),
          };
        },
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
    final colorScheme = Theme.of(context).colorScheme;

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
                AccountSelector(
                  label: 'Destination Account',
                  accounts: state.accounts.where((a) => !a.isArchived).toList(),
                  selectedUid: state.selectedAccountUid ?? '',
                  onSelected: (String uid) {
                    if (uid.isNotEmpty) {
                      cubit.selectAccount(uid);
                    }
                  },
                ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                onPressed: () => _pickFile(context),
                icon: const Icon(Icons.file_open_outlined),
                label: Text(
                  state.pickedFileName ?? 'Pick CSV / XLSX / PDF Statement',
                ),
              ),
            ],
          ),
        ),
        Step(
          title: const Text('2. Column mapping & Bank Profile'),
          isActive: state.currentStep >= 1,
          content: profile == null
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (state.profiles.isNotEmpty)
                      InkWell(
                        onTap: () async {
                          final chosen = await OptionsPickerSheet.show<String>(
                            context: context,
                            title: 'Saved Bank Profile',
                            selectedValue: profile.uid,
                            options: state.profiles.map((BankProfile p) {
                              return PickerOption<String>(
                                value: p.uid,
                                label: p.name,
                                icon: Icons.account_balance_rounded,
                              );
                            }).toList(),
                          );
                          if (chosen != null) {
                            final chosenProfile = state.profiles.firstWhere(
                              (p) => p.uid == chosen,
                            );
                            cubit.updateProfile(chosenProfile);
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Saved Bank Profile',
                            suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                          ),
                          child: Text(
                            profile.name.isNotEmpty
                                ? profile.name
                                : 'Select Profile',
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Date col: ${profile.dateColumn} · '
                      'Narration col: ${profile.narrationColumn} · '
                      '${profile.amountColumn != null ? 'Amount col: ${profile.amountColumn}' : 'Debit: ${profile.debitColumn ?? '-'} / Credit: ${profile.creditColumn ?? '-'}'}'
                      '${profile.typeColumn != null ? ' · Type col: ${profile.typeColumn}' : ''}'
                      '${profile.categoryColumn != null ? ' · Category col: ${profile.categoryColumn}' : ''}\n'
                      'Skip rows: ${profile.skipHeaderRows} · Format: ${profile.dateFormat}',
                    ),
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
                            onPressed: state.rawRows.isEmpty
                                ? null
                                : cubit.buildPreview,
                            child: const Text('Preview Rows'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
        Step(
          title: const Text('3. Preview & Validation'),
          isActive: state.currentStep >= 2,
          content: Column(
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
                      ImportRowStatus.duplicate =>
                        colorScheme.tertiaryContainer,
                      ImportRowStatus.error => colorScheme.errorContainer,
                    };
                    return ListTile(
                      dense: true,
                      title: Text(
                        row.narration.isEmpty
                            ? '(No narration)'
                            : row.narration,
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
          ),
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
          title: const Text('5. Results'),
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
                      icon: const Icon(Icons.undo_rounded),
                      label: const Text('Undo Import Batch'),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
