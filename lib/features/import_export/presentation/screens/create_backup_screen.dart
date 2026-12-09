import 'dart:io';

import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/backup/domain/services/backup_service.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Full-screen workflow for generating, previewing, and sharing full ZIP archive backups.
class CreateBackupScreen extends StatefulWidget {
  /// Creates a [CreateBackupScreen].
  const CreateBackupScreen({super.key});

  @override
  State<CreateBackupScreen> createState() => _CreateBackupScreenState();
}

class _CreateBackupScreenState extends State<CreateBackupScreen> {
  final ValueNotifier<_BackupViewState> _stateNotifier =
      ValueNotifier<_BackupViewState>(const _BackupViewState());

  @override
  void dispose() {
    _stateNotifier.dispose();
    super.dispose();
  }

  Future<void> _generateBackup() async {
    _stateNotifier.value = _stateNotifier.value.copyWith(
      isGenerating: true,
      clearError: true,
    );

    try {
      final backupService = sl<BackupService>();
      final path = await backupService.exportBackupZip();
      final file = File(path);
      final size = await file.length();

      if (mounted) {
        _stateNotifier.value = _stateNotifier.value.copyWith(
          isGenerating: false,
          generatedFilePath: path,
          fileSizeBytes: size,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ZIP Backup generated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        _stateNotifier.value = _stateNotifier.value.copyWith(
          isGenerating: false,
          errorMessage: e.toString(),
        );
      }
    }
  }

  Future<void> _shareBackup(String? path) async {
    if (path == null) {
      return;
    }
    await SharePlus.instance.share(ShareParams(files: <XFile>[XFile(path)]));
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.createBackupTitle)),
      body: ValueListenableBuilder<_BackupViewState>(
        valueListenable: _stateNotifier,
        builder: (BuildContext context, _BackupViewState viewState, _) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: <Widget>[
              AppCard(
                radius: AppSpacing.radiusLg,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                          ),
                          child: Icon(
                            Icons.archive_rounded,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Full Application Backup',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Versioned ZIP archive containing manifest, checksum, entity graph, and settings',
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
                    const Divider(height: 1),
                    const SizedBox(height: AppSpacing.md),
                    const _InfoRow(
                      label: 'Archive Format',
                      value: 'ZIP (.zip archive)',
                    ),
                    const _InfoRow(
                      label: 'Schema Version',
                      value: 'v${BackupService.currentSchemaVersion}',
                    ),
                    const _InfoRow(
                      label: 'SHA-256 Verification',
                      value: 'Enabled',
                    ),
                    const _InfoRow(
                      label: 'Entities Included',
                      value:
                          'Profiles, Accounts, Categories, Transactions, Loans, Budgets, Goals, Settings',
                    ),
                    if (viewState.generatedFilePath != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      _InfoRow(
                        label: 'File Size',
                        value: _formatFileSize(viewState.fileSizeBytes),
                      ),
                      _InfoRow(
                        label: 'Generated At',
                        value: AppDateUtils.formatRelativeDateWithTime(
                          AppDateUtils.nowUtc(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (viewState.errorMessage != null) ...<Widget>[
                Text(
                  viewState.errorMessage!,
                  style: textTheme.bodyMedium?.copyWith(color: scheme.error),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (viewState.isGenerating) ...<Widget>[
                const LinearProgressIndicator(),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: Text(
                    'Generating backup archive...',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ] else if (viewState.generatedFilePath == null) ...<Widget>[
                FilledButton.icon(
                  onPressed: _generateBackup,
                  icon: const Icon(Icons.archive_rounded),
                  label: Text(l10n.createBackupTitle),
                ),
              ] else ...<Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _generateBackup,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Re-generate'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: () =>
                            _shareBackup(viewState.generatedFilePath),
                        icon: const Icon(Icons.ios_share_rounded),
                        label: const Text('Save / Share File'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _BackupViewState {
  const _BackupViewState({
    this.isGenerating = false,
    this.generatedFilePath,
    this.fileSizeBytes = 0,
    this.errorMessage,
  });

  final bool isGenerating;
  final String? generatedFilePath;
  final int fileSizeBytes;
  final String? errorMessage;

  _BackupViewState copyWith({
    bool? isGenerating,
    String? generatedFilePath,
    int? fileSizeBytes,
    String? errorMessage,
    bool clearError = false,
  }) {
    return _BackupViewState(
      isGenerating: isGenerating ?? this.isGenerating,
      generatedFilePath: generatedFilePath ?? this.generatedFilePath,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
