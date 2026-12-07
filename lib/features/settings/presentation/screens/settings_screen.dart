import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_catalog.dart';
import 'package:expens_manage/features/notifications/presentation/controller/notification_cubit.dart';
import 'package:expens_manage/features/notifications/presentation/controller/notification_state.dart';
import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_cubit.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_state.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/permission_explanation_bottom_sheet.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/permission_settings_bottom_sheet.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/permission_status_tile.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/profiles/presentation/widgets/profile_switcher_sheet.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_state.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_state.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/currency_picker_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Settings screen with theme, default currency picker, exchange rates,
/// links to data management, and hidden Debug Logs unlock (tap version 7x).
class SettingsScreen extends StatefulWidget {
  /// Creates a [SettingsScreen].
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _versionTapCount = 0;

  Future<void> _onVersionTap(SettingsState state) async {
    if (state.debugLogsUnlocked) {
      await context.push(AppRoutes.debugLogs);
      return;
    }
    _versionTapCount++;
    if (_versionTapCount >= 7) {
      await context.read<SettingsCubit>().unlockDebugLogs();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Debug Logs unlocked')));
      }
    }
  }

  Future<void> _pickDefaultCurrency(String currentCode) async {
    final chosen = await CurrencyPickerSheet.show(
      context,
      selectedCode: currentCode,
    );
    if (chosen != null && mounted) {
      await context.read<CurrencyCubit>().setDefaultCurrency(chosen);
      if (mounted) {
        await context.read<SettingsCubit>().setDefaultCurrency(chosen);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (BuildContext context, SettingsState state) {
          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.shellBottomClearance(context),
            ),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Appearance',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SegmentedButton<ThemeMode>(
                        segments: const <ButtonSegment<ThemeMode>>[
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            label: Text('System'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            label: Text('Light'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                          ),
                        ],
                        selected: <ThemeMode>{state.themeMode},
                        onSelectionChanged: (Set<ThemeMode> selection) {
                          context.read<SettingsCubit>().setThemeMode(
                            selection.first,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              BlocBuilder<CurrencyCubit, CurrencyState>(
                builder: (BuildContext context, CurrencyState currencyState) {
                  final info = CurrencyCatalog.findByCode(
                    currencyState.defaultCurrency,
                  );
                  return Column(
                    children: <Widget>[
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.currency_exchange),
                          title: const Text('Currency'),
                          subtitle: Text('${info.code} ${info.symbol}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _pickDefaultCurrency(info.code),
                        ),
                      ),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.swap_horiz),
                          title: const Text('Exchange rates'),
                          subtitle: Text(
                            '${currencyState.exchangeRates.length} manual rate(s)',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push(AppRoutes.exchangeRates),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              BlocBuilder<ActiveProfileCubit, ActiveProfileState>(
                builder: (BuildContext context, ActiveProfileState profState) {
                  final active = profState.activeProfile;
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.person_outline_rounded),
                      title: const Text('Profile'),
                      subtitle: Text(
                        active == null
                            ? 'Personal'
                            : '${active.name} (${active.type.name})',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => ProfileSwitcherSheet.show(context),
                    ),
                  );
                },
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.delete_outline_rounded),
                  title: const Text('Recycle Bin'),
                  subtitle: const Text('Restore deleted items (30 days)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.recycleBin),
                ),
              ),
              const _NotificationSettingsCard(),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text(AppStrings.categoriesTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.categories),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.import_export_outlined),
                  title: const Text(AppStrings.importExportTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.importExport),
                ),
              ),
              const Card(
                child: ListTile(
                  leading: Icon(Icons.lock_outline),
                  title: Text('App Lock'),
                  subtitle: Text('Coming in v2'),
                ),
              ),
              if (state.debugLogsUnlocked)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.bug_report_outlined),
                    title: const Text('Debug Logs'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.debugLogs),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                title: const Text('Version'),
                subtitle: const Text('1.0.0+1'),
                onTap: () => _onVersionTap(state),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NotificationSettingsCard extends StatelessWidget {
  const _NotificationSettingsCard();

  @override
  Widget build(BuildContext context) {
    try {
      context.read<PermissionCubit>();
      context.read<NotificationCubit>();
    } catch (_) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: BlocBuilder<PermissionCubit, PermissionState>(
        builder: (BuildContext context, PermissionState permState) {
          return BlocBuilder<NotificationCubit, NotificationState>(
            builder: (BuildContext context, NotificationState notifState) {
              if (notifState is! NotificationLoaded) {
                return const SizedBox.shrink();
              }
              final prefs = notifState.preferences;
              final osGranted = permState.isNotificationGranted;
              final canToggleCategories = osGranted && prefs.masterEnabled;

              return Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.xs,
                      ),
                      child: Text(
                        'Notifications & Reminders',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    PermissionStatusTile(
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
                    if (!osGranted)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Text(
                          'Enable OS notification permission above before turning on reminders.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ),
                    NotificationPreferenceTile(
                      title: 'Master Reminders',
                      subtitle: osGranted
                          ? '${notifState.scheduledCount} active scheduled reminder(s)'
                          : 'Requires device notification permission',
                      value: prefs.masterEnabled,
                      enabled: osGranted,
                      onChanged: (bool val) =>
                          context.read<NotificationCubit>().updatePreferences(
                            prefs.copyWith(masterEnabled: val),
                          ),
                    ),
                    NotificationPreferenceTile(
                      title: 'Upcoming EMI Reminders',
                      subtitle: 'Remind before loan installment due dates',
                      value: prefs.emiRemindersEnabled,
                      enabled: canToggleCategories,
                      onChanged: (bool val) =>
                          context.read<NotificationCubit>().updatePreferences(
                            prefs.copyWith(emiRemindersEnabled: val),
                          ),
                    ),
                    NotificationPreferenceTile(
                      title: 'Recurring Payment Reminders',
                      subtitle: 'Notify before scheduled recurring bills',
                      value: prefs.recurringRemindersEnabled,
                      enabled: canToggleCategories,
                      onChanged: (bool val) =>
                          context.read<NotificationCubit>().updatePreferences(
                            prefs.copyWith(recurringRemindersEnabled: val),
                          ),
                    ),
                    NotificationPreferenceTile(
                      title: 'Budget Threshold Alerts',
                      subtitle: 'Warn when spending approaches category limits',
                      value: prefs.budgetAlertsEnabled,
                      enabled: canToggleCategories,
                      onChanged: (bool val) =>
                          context.read<NotificationCubit>().updatePreferences(
                            prefs.copyWith(budgetAlertsEnabled: val),
                          ),
                    ),
                    ListTile(
                      title: const Text('Reminder Timing'),
                      subtitle: Text(
                        prefs.reminderLeadDays == 0
                            ? 'On due date'
                            : '${prefs.reminderLeadDays} day(s) before due date',
                      ),
                      trailing: DropdownButton<int>(
                        value: prefs.reminderLeadDays,
                        underline: const SizedBox.shrink(),
                        items: const <DropdownMenuItem<int>>[
                          DropdownMenuItem<int>(
                            value: 0,
                            child: Text('Same day'),
                          ),
                          DropdownMenuItem<int>(
                            value: 1,
                            child: Text('1 day before'),
                          ),
                          DropdownMenuItem<int>(
                            value: 3,
                            child: Text('3 days before'),
                          ),
                        ],
                        onChanged: canToggleCategories
                            ? (int? days) {
                                if (days != null) {
                                  context
                                      .read<NotificationCubit>()
                                      .updatePreferences(
                                        prefs.copyWith(reminderLeadDays: days),
                                      );
                                }
                              }
                            : null,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
