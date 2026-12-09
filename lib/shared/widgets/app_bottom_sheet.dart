import 'dart:math' as math;

import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Clean, theme-aware, keyboard-responsive modal bottom sheet container with a
/// top drag handle, header title bar, scrollable content area, and fixed bottom
/// action bar.
class AppBottomSheet extends StatelessWidget {
  /// Creates an [AppBottomSheet].
  const AppBottomSheet({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.bottomActions,
    this.maxHeightFraction = 0.88,
  });

  /// Sheet title header.
  final String title;

  /// Optional subtitle header text.
  final String? subtitle;

  /// Main body content (typically scrollable or containing form controls).
  final Widget child;

  /// Optional sticky bottom actions (e.g. Apply / Reset or Save / Cancel).
  final Widget? bottomActions;

  /// Maximum screen height fraction allowed for this sheet.
  final double maxHeightFraction;

  /// Displays an [AppBottomSheet] inside [context].
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? subtitle,
    required Widget child,
    Widget? bottomActions,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return AppBottomSheet(
          title: title,
          subtitle: subtitle,
          bottomActions: bottomActions,
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final paddingBottom = MediaQuery.paddingOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;

    final bottomPadding =
        math.max(viewInsetsBottom, paddingBottom) + AppSpacing.md;

    return Container(
      constraints: BoxConstraints(maxHeight: screenHeight * maxHeightFraction),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(
            bottom: viewInsetsBottom > 0 ? viewInsetsBottom : 0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Drag handle bar
              Center(
                child: Container(
                  margin: const EdgeInsets.only(
                    top: AppSpacing.sm,
                    bottom: AppSpacing.xs,
                  ),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title and Close header row
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.xs,
                  AppSpacing.xs,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            title,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                          if (subtitle != null) ...<Widget>[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Scrollable Child content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: child,
                ),
              ),

              // Optional sticky bottom action area
              if (bottomActions != null) ...<Widget>[
                const Divider(height: 1),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    bottomPadding,
                  ),
                  child: bottomActions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
