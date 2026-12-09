import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_typography.dart';
import 'package:expens_manage/core/utils/currency_catalog.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/profiles/presentation/widgets/profile_switcher_sheet.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_state.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_state.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/currency_picker_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Redesigned premium Settings screen with grouped settings cards,
/// compact 3-column theme selector, language picker, profile header,
/// and full-screen sub-navigation routes.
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

  String _getLanguageLabel(String code) {
    return switch (code) {
      'en' => 'English',
      'hi' => 'हिन्दी (Hindi)',
      'gu' => 'ગુજરાતી (Gujarati)',
      _ => 'System Default',
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (BuildContext context, SettingsState state) {
          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.shellBottomClearance(context),
            ),
            children: <Widget>[
              // 1. Compact Profile Section Header
              BlocBuilder<ActiveProfileCubit, ActiveProfileState>(
                builder: (BuildContext context, ActiveProfileState profState) {
                  final active = profState.activeProfile;
                  return AppCard(
                    padding: EdgeInsets.zero,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      onTap: () => ProfileSwitcherSheet.show(context),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.person_rounded,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    active?.name ?? 'Personal',
                                    style: context.fontSemiBold16,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    active != null
                                        ? active.type.name.toUpperCase()
                                        : 'Active Profile',
                                    style: context.fontRegular12.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // 2. Preferences & Appearance Section
              Text(
                'Preferences',
                style: context.fontMedium12.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Appearance', style: context.fontSemiBold14),
                    const SizedBox(height: AppSpacing.sm),
                    // Compact 3-Column Theme Selector
                    Row(
                      children: <Widget>[
                        _ThemeOptionTile(
                          title: 'System',
                          icon: Icons.brightness_auto_rounded,
                          mode: ThemeMode.system,
                          selectedMode: state.themeMode,
                          onTap: () => context
                              .read<SettingsCubit>()
                              .setThemeMode(ThemeMode.system),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _ThemeOptionTile(
                          title: 'Light',
                          icon: Icons.wb_sunny_rounded,
                          mode: ThemeMode.light,
                          selectedMode: state.themeMode,
                          onTap: () => context
                              .read<SettingsCubit>()
                              .setThemeMode(ThemeMode.light),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _ThemeOptionTile(
                          title: 'Dark',
                          icon: Icons.nightlight_round,
                          mode: ThemeMode.dark,
                          selectedMode: state.themeMode,
                          onTap: () => context
                              .read<SettingsCubit>()
                              .setThemeMode(ThemeMode.dark),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(height: 1),
                    const SizedBox(height: AppSpacing.xs),

                    // App Language Selector Row
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.language_rounded, size: 20),
                      ),
                      title: Text('Language', style: context.fontSemiBold14),
                      subtitle: Text(
                        _getLanguageLabel(state.localeCode),
                        style: context.fontRegular12.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.language),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // 3. Financial Settings Section
              Text(
                'Financial Settings',
                style: context.fontMedium12.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              BlocBuilder<CurrencyCubit, CurrencyState>(
                builder: (BuildContext context, CurrencyState currencyState) {
                  final info = CurrencyCatalog.findByCode(
                    currencyState.defaultCurrency,
                  );

                  return AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        ListTile(
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusSm,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.currency_exchange_rounded,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            'Default Currency',
                            style: context.fontSemiBold14,
                          ),
                          subtitle: Text(
                            '${info.code} (${info.symbol})',
                            style: context.fontRegular12.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _pickDefaultCurrency(info.code),
                        ),
                        const Divider(
                          height: 1,
                          indent: AppSpacing.md,
                          endIndent: AppSpacing.md,
                        ),
                        ListTile(
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusSm,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.swap_horiz_rounded,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            'Exchange Rates',
                            style: context.fontSemiBold14,
                          ),
                          subtitle: Text(
                            '${currencyState.exchangeRates.length} manual rate(s)',
                            style: context.fontRegular12.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push(AppRoutes.exchangeRates),
                        ),
                        const Divider(
                          height: 1,
                          indent: AppSpacing.md,
                          endIndent: AppSpacing.md,
                        ),
                        ListTile(
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusSm,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(Icons.category_rounded, size: 20),
                          ),
                          title: Text(
                            l10n.categoriesTitle,
                            style: context.fontSemiBold14,
                          ),
                          subtitle: Text(
                            'Manage transaction categories and icons',
                            style: context.fontRegular12.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push(AppRoutes.categories),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // 4. App & System Settings Section
              Text(
                'Application',
                style: context.fontMedium12.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.notifications_active_rounded,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        l10n.notificationsTitle,
                        style: context.fontSemiBold14,
                      ),
                      subtitle: Text(
                        'Manage alerts and reminders',
                        style: context.fontRegular12.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.notifications),
                    ),
                    const Divider(
                      height: 1,
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                    ),
                    ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.import_export_rounded,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        l10n.importExportTitle,
                        style: context.fontSemiBold14,
                      ),
                      subtitle: Text(
                        'Import and export your financial data',
                        style: context.fontRegular12.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.importExport),
                    ),
                    const Divider(
                      height: 1,
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                    ),
                    ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                        ),
                      ),
                      title: Text('Recycle Bin', style: context.fontSemiBold14),
                      subtitle: Text(
                        'Restore deleted items (30 days)',
                        style: context.fontRegular12.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.recycleBin),
                    ),
                    const Divider(
                      height: 1,
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                    ),
                    ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.lock_outline_rounded, size: 20),
                      ),
                      title: Text('App Lock', style: context.fontSemiBold14),
                      subtitle: Text(
                        'Coming soon',
                        style: context.fontRegular12.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                        ),
                        child: Text(
                          'v2',
                          style: context.fontRegular12.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    if (state.debugLogsUnlocked) ...<Widget>[
                      const Divider(
                        height: 1,
                        indent: AppSpacing.md,
                        endIndent: AppSpacing.md,
                      ),
                      ListTile(
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusSm,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.bug_report_outlined,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          'Debug Logs',
                          style: context.fontSemiBold14,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.debugLogs),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 5. App Version Footer
              Center(
                child: InkWell(
                  onTap: () => _onVersionTap(state),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      'Expense Manager v1.0.0 (1)',
                      style: context.fontRegular12.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.title,
    required this.icon,
    required this.mode,
    required this.selectedMode,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final ThemeMode mode;
  final ThemeMode selectedMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isSelected = mode == selectedMode;
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: Material(
        color: isSelected
            ? scheme.primaryContainer
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: () async {
            await HapticFeedback.selectionClick();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  icon,
                  size: 20,
                  color: isSelected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: context.fontMedium12.copyWith(
                    color: isSelected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
