import 'package:expens_manage/core/bootstrap/app_initializer.dart';
import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/logging/talker_setup.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_theme.dart';
import 'package:expens_manage/features/notifications/presentation/controller/notification_cubit.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_cubit.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_state.dart';
import 'package:expens_manage/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/talker_flutter.dart';

Future<void> main() async {
  final talker = TalkerSetup.createTalker();
  TalkerSetup.configureGlobalHandlers(talker);

  TalkerSetup.runGuarded(talker, () async {
    WidgetsFlutterBinding.ensureInitialized();
    LicenseRegistry.addLicense(() async* {
      final license = await rootBundle.loadString(
        'assets/licenses/MANROPE_OFL.txt',
      );
      yield LicenseEntryWithLineBreaks(<String>['Manrope'], license);
    });
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    try {
      await _bootstrap(talker);
      runApp(const ExpenseManagerApp());
    } catch (error, stack) {
      talker.handle(error, stack, 'App startup failed');
      runApp(
        _StartupErrorApp(
          message: error.toString(),
          onRetry: () async {
            await sl.reset();
            await _bootstrap(talker);
            runApp(const ExpenseManagerApp());
          },
        ),
      );
    }
  });
}

Future<void> _bootstrap(Talker talker) async {
  if (!sl.isRegistered<AppInitializer>()) {
    await configureDependencies(talker: talker);
  }
  await sl<AppInitializer>().initialize();
}

class _StartupErrorApp extends StatefulWidget {
  const _StartupErrorApp({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  State<_StartupErrorApp> createState() => _StartupErrorAppState();
}

class _StartupErrorAppState extends State<_StartupErrorApp> {
  final ValueNotifier<bool> _retryingNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _retryingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.error_outline_rounded, size: 48),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Unable to initialize app data',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.message,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.md),
                ValueListenableBuilder<bool>(
                  valueListenable: _retryingNotifier,
                  builder: (BuildContext context, bool isRetrying, _) {
                    return FilledButton.icon(
                      onPressed: isRetrying
                          ? null
                          : () async {
                              _retryingNotifier.value = true;
                              try {
                                await widget.onRetry();
                              } finally {
                                if (mounted) {
                                  _retryingNotifier.value = false;
                                }
                              }
                            },
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(
                        isRetrying ? 'Retrying...' : context.l10n.retryLabel,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Root widget for Expense Manager.
class ExpenseManagerApp extends StatefulWidget {
  /// Creates an [ExpenseManagerApp].
  const ExpenseManagerApp({super.key});

  @override
  State<ExpenseManagerApp> createState() => _ExpenseManagerAppState();
}

class _ExpenseManagerAppState extends State<ExpenseManagerApp>
    with WidgetsBindingObserver {
  late final GoRouter _router = AppRouter.createRouter(
    requireOnboarding:
        sl.isRegistered<AppInitializer>() &&
        sl<AppInitializer>().needsOnboarding,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (sl.isRegistered<NotificationCubit>()) {
      sl<NotificationCubit>().onAppResumed();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        sl.isRegistered<NotificationCubit>()) {
      sl<NotificationCubit>().onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<SettingsCubit>.value(value: sl<SettingsCubit>()),
        BlocProvider<CurrencyCubit>.value(value: sl<CurrencyCubit>()),
        BlocProvider<ActiveProfileCubit>.value(value: sl<ActiveProfileCubit>()),
        if (sl.isRegistered<PermissionCubit>())
          BlocProvider<PermissionCubit>.value(value: sl<PermissionCubit>()),
        if (sl.isRegistered<NotificationCubit>())
          BlocProvider<NotificationCubit>.value(value: sl<NotificationCubit>()),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (BuildContext context, SettingsState state) {
          final locale = state.localeCode == 'system'
              ? null
              : Locale(state.localeCode);

          return MaterialApp.router(
            onGenerateTitle: (BuildContext ctx) => ctx.l10n.appTitle,
            locale: locale,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: state.themeMode,
            routerConfig: _router,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (BuildContext context, Widget? child) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final overlayStyle = SystemUiOverlayStyle(
                statusBarColor: const Color(0x00000000),
                statusBarIconBrightness: isDark
                    ? Brightness.light
                    : Brightness.dark,
                statusBarBrightness: isDark
                    ? Brightness.dark
                    : Brightness.light,
                systemStatusBarContrastEnforced: false,
                systemNavigationBarColor: const Color(0x00000000),
                systemNavigationBarIconBrightness: isDark
                    ? Brightness.light
                    : Brightness.dark,
                systemNavigationBarContrastEnforced: false,
              );
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: overlayStyle,
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}
