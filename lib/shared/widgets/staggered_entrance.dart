import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Wraps [child] in a fast, first-build-only staggered entrance animation
/// while respecting `MediaQuery.disableAnimations`.
class StaggeredEntrance extends StatefulWidget {
  /// Creates a [StaggeredEntrance].
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.maxStaggerIndex = 6,
  });

  /// Widget to animate in.
  final Widget child;

  /// Position in the list/column for stagger offset.
  final int index;

  /// Caps the stagger delay so long lists remain snappy.
  final int maxStaggerIndex;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance> {
  bool _hasAnimated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _hasAnimated = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_hasAnimated || MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    final clampedIndex = widget.index.clamp(0, widget.maxStaggerIndex);
    final delay = AppDurations.staggerStep * clampedIndex;
    return widget.child
        .animate(delay: delay)
        .fadeIn(duration: AppDurations.normal, curve: AppCurves.emphasized)
        .slideY(
          begin: 0.08,
          end: 0,
          duration: AppDurations.normal,
          curve: AppCurves.emphasized,
        );
  }
}

/// Shows a brief animated checkmark confirmation dialog after a save or import
/// commit, triggering medium haptic feedback.
Future<void> showSuccessConfirmation(
  BuildContext context, {
  String message = 'Saved',
}) async {
  await HapticFeedback.mediumImpact();
  if (!context.mounted) {
    return;
  }
  final disableAnimations = MediaQuery.disableAnimationsOf(context);
  if (disableAnimations) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    return;
  }

  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: message,
    barrierColor: AppColors.shadow,
    transitionDuration: AppDurations.fast,
    pageBuilder:
        (
          BuildContext dialogContext,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          Future<void>.delayed(const Duration(milliseconds: 650), () {
            if (dialogContext.mounted) {
              Navigator.of(dialogContext).pop();
            }
          });
          final appColors = dialogContext.appColors;
          return Center(
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(
                    dialogContext,
                  ).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: appColors.income.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 32,
                            color: appColors.income,
                          ),
                        )
                        .animate()
                        .scale(
                          begin: const Offset(0.5, 0.5),
                          end: const Offset(1, 1),
                          duration: AppDurations.normal,
                          curve: AppCurves.spring,
                        )
                        .fadeIn(duration: AppDurations.fast),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      message,
                      style: Theme.of(dialogContext).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
  );
}
