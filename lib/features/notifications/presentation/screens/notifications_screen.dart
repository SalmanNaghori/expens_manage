import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_typography.dart';
import 'package:expens_manage/features/notifications/presentation/controller/notification_cubit.dart';
import 'package:expens_manage/features/notifications/presentation/controller/notification_state.dart';
import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_cubit.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_state.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/permission_explanation_bottom_sheet.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/permission_settings_bottom_sheet.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/permission_status_tile.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/options_picker_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen Notifications & Reminders Configuration Screen.
class NotificationsScreen extends StatelessWidget {
  /// Creates a [NotificationsScreen].
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: BlocBuilder<PermissionCubit, PermissionState>(
        builder: (BuildContext context, PermissionState permState) {
          return BlocBuilder<NotificationCubit, NotificationState>(
            builder: (BuildContext context, NotificationState notifState) {
              if (notifState is NotificationLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (notifState is NotificationError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(notifState.message, textAlign: TextAlign.center),
                        const SizedBox(height: AppSpacing.sm),
                        FilledButton(
                          onPressed: () =>
                              context.read<NotificationCubit>().reconcile(),
                          child: Text(l10n.retryLabel),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final prefs = (notifState as NotificationLoaded).preferences;
              final osGranted = permState.isNotificationGranted;
              final canToggleCategories = osGranted && prefs.masterEnabled;

              return ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: <Widget>[
                  // 1. OS Permission Status Banner Card
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: PermissionStatusTile(
                      status: permState.notificationStatus,
                      onEnable: () async {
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
                      onOpenSettings: () =>
                          context.read<PermissionCubit>().openSettings(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 2. Master Reminders Toggle
                  Text(
                    'General',
                    style: context.fontMedium12.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: SwitchListTile(
                      title: Text(
                        l10n.masterRemindersTitle,
                        style: context.fontSemiBold14,
                      ),
                      subtitle: Text(
                        osGranted
                            ? '${notifState.scheduledCount} active scheduled reminder(s)'
                            : 'Requires device notification permission',
                        style: context.fontRegular12.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      value: prefs.masterEnabled,
                      onChanged: osGranted
                          ? (bool val) => context
                                .read<NotificationCubit>()
                                .updatePreferences(
                                  prefs.copyWith(masterEnabled: val),
                                )
                          : null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 3. Financial Category Reminders
                  Text(
                    'Financial Alerts',
                    style: context.fontMedium12.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        NotificationPreferenceTile(
                          title: l10n.upcomingEmiRemindersTitle,
                          subtitle: l10n.upcomingEmiRemindersSubtitle,
                          value: prefs.emiRemindersEnabled,
                          enabled: canToggleCategories,
                          onChanged: (bool val) => context
                              .read<NotificationCubit>()
                              .updatePreferences(
                                prefs.copyWith(emiRemindersEnabled: val),
                              ),
                        ),
                        const Divider(
                          height: 1,
                          indent: AppSpacing.md,
                          endIndent: AppSpacing.md,
                        ),
                        NotificationPreferenceTile(
                          title: l10n.recurringPaymentRemindersTitle,
                          subtitle: l10n.recurringPaymentRemindersSubtitle,
                          value: prefs.recurringRemindersEnabled,
                          enabled: canToggleCategories,
                          onChanged: (bool val) => context
                              .read<NotificationCubit>()
                              .updatePreferences(
                                prefs.copyWith(recurringRemindersEnabled: val),
                              ),
                        ),
                        const Divider(
                          height: 1,
                          indent: AppSpacing.md,
                          endIndent: AppSpacing.md,
                        ),
                        NotificationPreferenceTile(
                          title: l10n.budgetThresholdAlertsTitle,
                          subtitle: l10n.budgetThresholdAlertsSubtitle,
                          value: prefs.budgetAlertsEnabled,
                          enabled: canToggleCategories,
                          onChanged: (bool val) => context
                              .read<NotificationCubit>()
                              .updatePreferences(
                                prefs.copyWith(budgetAlertsEnabled: val),
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 4. Reminder Timing Section
                  Text(
                    'Schedule & Timing',
                    style: context.fontMedium12.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      title: Text(
                        l10n.reminderTimingTitle,
                        style: context.fontSemiBold14,
                      ),
                      subtitle: Text(
                        prefs.reminderLeadDays == 0
                            ? l10n.sameDay
                            : '${prefs.reminderLeadDays} day(s) before due date',
                        style: context.fontRegular12.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                      onTap: canToggleCategories
                          ? () async {
                              final chosen = await OptionsPickerSheet.show<int>(
                                context: context,
                                title: l10n.reminderTimingTitle,
                                selectedValue: prefs.reminderLeadDays,
                                options: <PickerOption<int>>[
                                  PickerOption<int>(
                                    value: 0,
                                    label: l10n.sameDay,
                                    icon: Icons.today_rounded,
                                  ),
                                  PickerOption<int>(
                                    value: 1,
                                    label: l10n.oneDayBefore,
                                    icon: Icons.event_repeat_rounded,
                                  ),
                                  PickerOption<int>(
                                    value: 3,
                                    label: l10n.threeDaysBefore,
                                    icon: Icons.date_range_rounded,
                                  ),
                                ],
                              );
                              if (chosen != null && context.mounted) {
                                await context
                                    .read<NotificationCubit>()
                                    .updatePreferences(
                                      prefs.copyWith(reminderLeadDays: chosen),
                                    );
                              }
                            }
                          : null,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
