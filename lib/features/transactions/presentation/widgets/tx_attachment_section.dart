import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Attachments section matching Reference Image 2.
class TransactionAttachmentPicker extends StatefulWidget {
  /// Creates [TransactionAttachmentPicker].
  const TransactionAttachmentPicker({
    super.key,
    this.attachmentPath,
    required this.onAttachmentPicked,
  });

  final String? attachmentPath;
  final ValueChanged<String?> onAttachmentPicked;

  @override
  State<TransactionAttachmentPicker> createState() =>
      _TransactionAttachmentPickerState();
}

class _TransactionAttachmentPickerState
    extends State<TransactionAttachmentPicker> {
  Future<void> _pickFile() async {
    await HapticFeedback.lightImpact();
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: <String>['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (files.isNotEmpty) {
        final path = files.first.path;
        if (path != null) {
          widget.onAttachmentPicked(path);
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not attach file.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final path = widget.attachmentPath;
    final fileName = path?.split('/').last;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.xs,
          ),
          child: Text(
            'Attachments (optional)',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        AppCard(
          showBorder: false,
          color: scheme.surfaceContainerHigh.withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.lg,
            horizontal: AppSpacing.md,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            onTap: _pickFile,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    ),
                    child: Icon(
                      fileName != null
                          ? Icons.file_present_rounded
                          : Icons.lock_rounded,
                      size: 28,
                      color: fileName != null
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    fileName ?? 'Add attachment',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    fileName != null
                        ? 'Tap to change attachment'
                        : 'Photos, PDFs or other files',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (fileName != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    TextButton.icon(
                      onPressed: () => widget.onAttachmentPicked(null),
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text('Remove attachment'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
