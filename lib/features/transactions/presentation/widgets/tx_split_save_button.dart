import 'package:expens_manage/core/basic_import.dart';
import 'package:material_ui/material_ui.dart';

/// Fixed bottom split save action button matching Reference Image 2:
/// connected pill control with main save section on left and chevron dropdown on right.
class TransactionSplitSaveButton extends StatelessWidget {
  /// Creates [TransactionSplitSaveButton].
  const TransactionSplitSaveButton({
    super.key,
    required this.label,
    required this.typeAccent,
    required this.submitting,
    required this.onSubmit,
    required this.onOpenSaveOptions,
  });

  final String label;
  final Color typeAccent;
  final bool submitting;
  final VoidCallback onSubmit;
  final VoidCallback onOpenSaveOptions;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final onPrimary = colorScheme.onPrimary;

    return SizedBox(
      height: 52,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Material(
              color: colorScheme.primary,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(26),
                right: Radius.circular(6),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: submitting ? null : onSubmit,
                child: Center(
                  child: submitting
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: onPrimary,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.save_rounded,
                              size: 20,
                              color: onPrimary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              label,
                              style: AppTextStyles.button(
                                context,
                                color: onPrimary,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 2),
          Material(
            color: colorScheme.primary,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(6),
              right: Radius.circular(26),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: submitting ? null : onOpenSaveOptions,
              child: SizedBox(
                width: 54,
                height: 52,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
