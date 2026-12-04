import 'dart:async';

import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_cubit.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_state.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/permission_explanation_bottom_sheet.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/permission_settings_bottom_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Compact animated reminder banner positioned below the `AppBar` when
/// notifications are not granted and the 24-hour reminder interval allows.
class NotificationPermissionBanner extends StatelessWidget {
  /// Creates a [NotificationPermissionBanner].
  const NotificationPermissionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final appColors = context.appColors;

    return BlocBuilder<PermissionCubit, PermissionState>(
      builder: (BuildContext context, PermissionState state) {
        final visible = state.canShowReminderBanner;
        return AnimatedSize(
          duration: AppDurations.normal,
          curve: AppCurves.emphasized,
          child: visible
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: AppDimens.avatarMd,
                          height: AppDimens.avatarMd,
                          decoration: BoxDecoration(
                            color: appColors.transfer.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.notifications_active_outlined,
                            size: AppDimens.iconSm,
                            color: appColors.transfer,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'Enable payment reminders',
                                style: textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Get notified about upcoming EMIs, recurring payments, and budget alerts.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        TextButton(
                          onPressed: () async {
                            unawaited(HapticFeedback.selectionClick());
                            final cubit = context.read<PermissionCubit>();
                            if (!cubit.state.hasShownIntro &&
                                cubit.state.notificationStatus ==
                                    AppPermissionStatus.notRequested) {
                              await openPermissionExplanationSheet(context);
                              return;
                            }
                            final res = await cubit.requestNotifications();
                            if (context.mounted &&
                                (res == AppPermissionStatus.permanentlyDenied ||
                                    res == AppPermissionStatus.restricted)) {
                              await openPermissionSettingsSheet(context);
                            }
                          },
                          child: const Text('Enable'),
                        ),
                        IconButton(
                          tooltip: 'Dismiss',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.close_rounded,
                            size: AppDimens.iconSm,
                            color: scheme.onSurfaceVariant,
                          ),
                          onPressed: () {
                            unawaited(HapticFeedback.selectionClick());
                            unawaited(
                              context
                                  .read<PermissionCubit>()
                                  .recordNotNowOrDismiss(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        );
      },
    );
  }
}
