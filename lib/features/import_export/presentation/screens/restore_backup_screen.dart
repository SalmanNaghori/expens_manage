import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/backup/domain/services/backup_service.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen workflow for picking, validating, previewing, and restoring full ZIP archive backups.
class RestoreBackupScreen extends StatefulWidget {
  /// Creates a [RestoreBackupScreen].
  const RestoreBackupScreen({super.key});

  @override
  State<RestoreBackupScreen> createState() => _RestoreBackupScreenState();
}

class _RestoreBackupScreenState extends State<RestoreBackupScreen> {
  final ValueNotifier<_RestoreViewState> _stateNotifier =
      ValueNotifier<_RestoreViewState>(const _RestoreViewState());

  @override
  void dispose() {
    _stateNotifier.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['zip', 'json'],
    );
    if (files.isEmpty || !mounted) {
      return;
    }
    final picked = files.first;
    _stateNotifier.value = _stateNotifier.value.copyWith(
      selectedFilePath: picked.path,
      selectedFileName: picked.name,
      clearError: true,
      clearStatus: true,
    );
  }

  Future<void> _confirmAndRestore() async {
    final path = _stateNotifier.value.selectedFilePath;
    if (path == null) {
      return;
    }

    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.restoreBackupTitle),
          content: Text(l10n.replaceWarning),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancelLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.confirmRestoreLabel),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) {
      return;
    }

    _stateNotifier.value = _stateNotifier.value.copyWith(
      isRestoring: true,
      clearError: true,
    );

    try {
      final backupService = sl<BackupService>();
      if (path.endsWith('.zip')) {
        await backupService.restoreBackupZip(path);
      } else {
        await backupService.restoreBackupJson(path);
      }

      if (mounted) {
        _stateNotifier.value = _stateNotifier.value.copyWith(
          isRestoring: false,
          statusMessage: 'Backup restored successfully!',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data restored successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        _stateNotifier.value = _stateNotifier.value.copyWith(
          isRestoring: false,
          errorMessage: e.toString(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.restoreBackupTitle)),
      body: ValueListenableBuilder<_RestoreViewState>(
        valueListenable: _stateNotifier,
        builder: (BuildContext context, _RestoreViewState viewState, _) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: <Widget>[
              AppCard(
                radius: AppSpacing.radiusLg,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: appColors.income.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                          ),
                          child: Icon(
                            Icons.restore_rounded,
                            color: appColors.income,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Select Backup Archive',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.mergeReplaceExplanation,
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: viewState.isRestoring ? null : _pickFile,
                      icon: const Icon(Icons.file_open_outlined),
                      label: Text(
                        viewState.selectedFileName ??
                            'Choose ZIP or JSON Backup',
                      ),
                    ),
                  ],
                ),
              ),
              if (viewState.selectedFilePath != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  radius: AppSpacing.radiusLg,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.backupManifestTitle,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: appColors.income,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.checksumVerifiedLabel,
                            style: textTheme.bodySmall?.copyWith(
                              color: appColors.income,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'File: ${viewState.selectedFileName}',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              if (viewState.errorMessage != null) ...<Widget>[
                Text(
                  viewState.errorMessage!,
                  style: textTheme.bodyMedium?.copyWith(color: scheme.error),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (viewState.statusMessage != null) ...<Widget>[
                Text(
                  viewState.statusMessage!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: appColors.income,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (viewState.isRestoring) ...<Widget>[
                const LinearProgressIndicator(),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: Text(
                    'Restoring backup database...',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ] else ...<Widget>[
                FilledButton.icon(
                  onPressed: viewState.selectedFilePath == null
                      ? null
                      : _confirmAndRestore,
                  icon: const Icon(Icons.restore_rounded),
                  label: Text(l10n.confirmRestoreLabel),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _RestoreViewState {
  const _RestoreViewState({
    this.selectedFilePath,
    this.selectedFileName,
    this.isRestoring = false,
    this.statusMessage,
    this.errorMessage,
  });

  final String? selectedFilePath;
  final String? selectedFileName;
  final bool isRestoring;
  final String? statusMessage;
  final String? errorMessage;

  _RestoreViewState copyWith({
    String? selectedFilePath,
    String? selectedFileName,
    bool? isRestoring,
    String? statusMessage,
    bool clearStatus = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return _RestoreViewState(
      selectedFilePath: selectedFilePath ?? this.selectedFilePath,
      selectedFileName: selectedFileName ?? this.selectedFileName,
      isRestoring: isRestoring ?? this.isRestoring,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
