import 'package:expens_manage/core/basic_import.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet presenting secondary save options (Save and add another, Save as Template)
/// strictly adhering to Reference Image 1 & Phase 3 specifications.
class TxSaveOptionsSheet extends StatelessWidget {
  /// Creates a [TxSaveOptionsSheet].
  const TxSaveOptionsSheet({super.key});

  /// Displays [TxSaveOptionsSheet] and returns the selected action, or `null`.
  static Future<TxSaveOptionAction?> show(BuildContext context) {
    return showModalBottomSheet<TxSaveOptionAction?>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.4),
      builder: (BuildContext sheetContext) {
        return const TxSaveOptionsSheet();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final surfaces = context.surfaces;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        bottom: MediaQuery.paddingOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Header row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Text(
              l10n.saveOptionsTitle,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Grouped option card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: surfaces.card,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: <Widget>[
                  // Option 1: Save and add another
                  InkWell(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(
                        context,
                      ).pop(TxSaveOptionAction.saveAndAddAnother);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        height: 56,
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.add_circle_outline_rounded,
                              size: 22,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.saveAndAddAnotherLabel,
                                style: textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: surfaces.divider,
                  ),

                  // Option 2: Save as Template
                  InkWell(
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(24),
                    ),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(
                        context,
                      ).pop(TxSaveOptionAction.saveAsTemplate);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        height: 56,
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.bookmark_border_rounded,
                              size: 22,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.saveAsTemplateLabel,
                                style: textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Cancel button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: const StadiumBorder(),
                side: BorderSide(color: surfaces.divider),
                foregroundColor: surfaces.primaryDeep,
              ),
              child: Text(
                l10n.cancelLabel,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: surfaces.primaryDeep,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
