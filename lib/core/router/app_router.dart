import 'dart:async';

import 'package:animations/animations.dart';
import 'package:expens_manage/core/bootstrap/app_initializer.dart';
import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_cubit.dart';
import 'package:expens_manage/features/accounts/presentation/screens/account_detail_screen.dart';
import 'package:expens_manage/features/accounts/presentation/screens/account_form_screen.dart';
import 'package:expens_manage/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_cubit.dart';
import 'package:expens_manage/features/budgets/presentation/screens/budgets_screen.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_cubit.dart';
import 'package:expens_manage/features/categories/presentation/screens/categories_screen.dart';
import 'package:expens_manage/features/categories/presentation/screens/category_form_screen.dart';
import 'package:expens_manage/features/categories/presentation/screens/icon_picker_screen.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_cubit.dart';
import 'package:expens_manage/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:expens_manage/features/goals/presentation/controller/goals_cubit.dart';
import 'package:expens_manage/features/goals/presentation/screens/goals_screen.dart';
import 'package:expens_manage/features/import_export/presentation/controller/import_export_cubit.dart';
import 'package:expens_manage/features/import_export/presentation/screens/create_backup_screen.dart';
import 'package:expens_manage/features/import_export/presentation/screens/import_export_screen.dart';
import 'package:expens_manage/features/import_export/presentation/screens/restore_backup_screen.dart';
import 'package:expens_manage/features/import_export/presentation/screens/transaction_export_screen.dart';
import 'package:expens_manage/features/import_export/presentation/screens/transaction_import_screen.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/loans/presentation/screens/add_loan_screen.dart';
import 'package:expens_manage/features/loans/presentation/screens/loan_detail_screen.dart';
import 'package:expens_manage/features/loans/presentation/screens/loans_screen.dart';
import 'package:expens_manage/features/more/presentation/screens/more_screen.dart';
import 'package:expens_manage/features/notifications/presentation/controller/notification_cubit.dart';
import 'package:expens_manage/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:expens_manage/features/onboarding/presentation/controller/onboarding_cubit.dart';
import 'package:expens_manage/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_cubit.dart';
import 'package:expens_manage/features/plan/presentation/screens/plan_screen.dart';
import 'package:expens_manage/features/reports/presentation/controller/pdf_export_cubit.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_cubit.dart';
import 'package:expens_manage/features/reports/presentation/screens/pdf_report_export_screen.dart';
import 'package:expens_manage/features/reports/presentation/screens/reports_screen.dart';
import 'package:expens_manage/features/reports/presentation/widgets/report_filter_sheet.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:expens_manage/features/settings/presentation/screens/exchange_rates_screen.dart';
import 'package:expens_manage/features/settings/presentation/screens/language_screen.dart';
import 'package:expens_manage/features/settings/presentation/screens/settings_screen.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/screens/add_transaction_screen.dart';
import 'package:expens_manage/features/transactions/presentation/screens/calendar_screen.dart';
import 'package:expens_manage/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/transaction_filter_sheet.dart';
import 'package:expens_manage/features/trash/presentation/controller/trash_cubit.dart';
import 'package:expens_manage/features/trash/presentation/screens/trash_screen.dart';
import 'package:expens_manage/shared/widgets/app_bottom_bar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Typed route paths for top-level and nested navigation.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String onboarding = '/onboarding';
  static const String accounts = '/accounts';
  static const String reports = '/reports';
  static const String search = '/search';
  static const String calendar = '/calendar';
  static const String transactions = '/transactions';
  static const String pdfExport = '/reports/pdf-export';
  static const String plan = '/plan';
  static const String budgets = '/budgets';
  static const String more = '/more';
  static const String categories = '/more/categories';
  static const String importExport = '/more/import-export';
  static const String createBackup = '/more/backup/create';
  static const String restoreBackup = '/more/backup/restore';
  static const String transactionImport = '/more/import/transactions';
  static const String transactionExport = '/more/export/transactions';
  static const String loans = '/more/loans';
  static const String goals = '/more/goals';
  static const String settings = '/more/settings';
  static const String notifications = '/more/notifications';
  static const String language = '/more/language';
  static const String exchangeRates = '/more/exchange-rates';
  static const String recycleBin = '/more/recycle-bin';
  static const String debugLogs = '/more/debug-logs';
  static const String addTransaction = '/add-transaction';
  static const String accountDetail = '/account-detail';
  static const String accountForm = '/account-form';
  static const String categoryForm = '/category-form';
  static const String iconPicker = '/icon-picker';
  static const String loanForm = '/loan-form';
}

/// Application [GoRouter] configuration with a 4-tab shell and bottom-right FAB.
abstract final class AppRouter {
  static CustomTransitionPage<void> _sharedAxisPage({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: AppDurations.normal,
      reverseTransitionDuration: AppDurations.normal,
      child: child,
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget pageChild,
          ) {
            if (MediaQuery.disableAnimationsOf(context)) {
              return pageChild;
            }
            return SharedAxisTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              transitionType: SharedAxisTransitionType.horizontal,
              child: pageChild,
            );
          },
    );
  }

  /// Creates the configured [GoRouter] instance.
  static GoRouter createRouter({bool requireOnboarding = false}) {
    final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: requireOnboarding
          ? AppRoutes.onboarding
          : AppRoutes.home,
      redirect: (BuildContext context, GoRouterState state) {
        if (!sl.isRegistered<AppInitializer>()) {
          return null;
        }
        final needsOnboarding = sl<AppInitializer>().needsOnboarding;
        final isOnboarding = state.matchedLocation == AppRoutes.onboarding;
        if (needsOnboarding && !isOnboarding) {
          return AppRoutes.onboarding;
        }
        if (!needsOnboarding && isOnboarding) {
          return AppRoutes.home;
        }
        return null;
      },
      routes: <RouteBase>[
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.onboarding,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<OnboardingCubit>(
                create: (_) => sl<OnboardingCubit>(),
                child: const OnboardingScreen(),
              ),
            );
          },
        ),
        StatefulShellRoute(
          navigatorContainerBuilder:
              (
                BuildContext context,
                StatefulNavigationShell navigationShell,
                List<Widget> children,
              ) {
                final disableAnimations = MediaQuery.disableAnimationsOf(
                  context,
                );
                final currentIndex = navigationShell.currentIndex;
                if (disableAnimations) {
                  return IndexedStack(index: currentIndex, children: children);
                }
                return PageTransitionSwitcher(
                  duration: AppDurations.fast,
                  transitionBuilder:
                      (
                        Widget child,
                        Animation<double> animation,
                        Animation<double> secondaryAnimation,
                      ) {
                        return FadeThroughTransition(
                          animation: animation,
                          secondaryAnimation: secondaryAnimation,
                          child: child,
                        );
                      },
                  child: KeyedSubtree(
                    key: ValueKey<int>(currentIndex),
                    child: children[currentIndex],
                  ),
                );
              },
          builder:
              (
                BuildContext context,
                GoRouterState state,
                StatefulNavigationShell navigationShell,
              ) {
                return MultiBlocProvider(
                  providers: <BlocProvider<dynamic>>[
                    BlocProvider<AccountsCubit>(
                      create: (_) => sl<AccountsCubit>()..load(),
                    ),
                    BlocProvider<ReportsCubit>(
                      create: (_) => sl<ReportsCubit>()..load(),
                    ),
                    BlocProvider<TransactionsCubit>(
                      create: (_) => sl<TransactionsCubit>()..load(),
                    ),
                  ],
                  child: _AppShellScaffold(navigationShell: navigationShell),
                );
              },
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.home,
                  builder: (BuildContext context, GoRouterState state) {
                    return BlocProvider<DashboardCubit>(
                      create: (_) => sl<DashboardCubit>()..load(),
                      child: const DashboardScreen(),
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.accounts,
                  builder: (BuildContext context, GoRouterState state) {
                    return const AccountsScreen();
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.reports,
                  builder: (BuildContext context, GoRouterState state) {
                    return const ReportsScreen();
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.search,
                  builder: (BuildContext context, GoRouterState state) {
                    return const TransactionsScreen();
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.calendar,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<TransactionsCubit>(
                create: (_) => sl<TransactionsCubit>()..load(),
                child: const CalendarScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.transactions,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<TransactionsCubit>(
                create: (_) => sl<TransactionsCubit>()..load(),
                child: const TransactionsScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.accountDetail,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final uid = state.extra as String? ?? '';
            return _sharedAxisPage(
              state: state,
              child: AccountDetailScreen(accountUid: uid),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.accountForm,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final existing = state.extra as Account?;
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<AccountsCubit>(
                create: (_) => sl<AccountsCubit>(),
                child: AccountFormScreen(existing: existing),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.categoryForm,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final args = state.extra as CategoryFormArgs?;
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<CategoriesCubit>.value(
                value: sl<CategoriesCubit>(),
                child: CategoryFormScreen(
                  existing: args?.existing,
                  initialType: args?.initialType ?? CategoryType.expense,
                ),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.iconPicker,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final initialIconId = state.extra as String? ?? 'solid:tag';
            return _sharedAxisPage(
              state: state,
              child: IconPickerScreen(initialIconId: initialIconId),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.loanForm,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final args = state.extra as AddLoanArgs?;
            final accounts = args?.accounts ?? const <Account>[];
            final child = AddLoanScreen(
              accounts: accounts,
              existingLoan: args?.existingLoan,
            );
            return _sharedAxisPage(
              state: state,
              child: args?.cubit != null
                  ? BlocProvider<LoansCubit>.value(
                      value: args!.cubit!,
                      child: child,
                    )
                  : BlocProvider<LoansCubit>(
                      create: (_) => sl<LoansCubit>()..load(),
                      child: child,
                    ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.plan,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(state: state, child: const PlanScreen());
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.budgets,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<BudgetsCubit>(
                create: (_) => sl<BudgetsCubit>()..load(),
                child: const BudgetsScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.more,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(state: state, child: const MoreScreen());
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.categories,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<CategoriesCubit>(
                create: (_) => sl<CategoriesCubit>()..load(),
                child: const CategoriesScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.importExport,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: const ImportExportScreen(),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.createBackup,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: const CreateBackupScreen(),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.restoreBackup,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: const RestoreBackupScreen(),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.transactionImport,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<ImportExportCubit>(
                create: (_) => sl<ImportExportCubit>()..load(),
                child: const TransactionImportScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.transactionExport,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<ImportExportCubit>(
                create: (_) => sl<ImportExportCubit>()..load(),
                child: const TransactionExportScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.loans,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<LoansCubit>(
                create: (_) => sl<LoansCubit>()..load(),
                child: const LoansScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.goals,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<GoalsCubit>(
                create: (_) => sl<GoalsCubit>()..load(),
                child: const GoalsScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: '${AppRoutes.loans}/:uid',
          pageBuilder: (BuildContext context, GoRouterState state) {
            final uid = state.pathParameters['uid'] ?? '';
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<LoansCubit>(
                create: (_) => sl<LoansCubit>()..load(),
                child: LoanDetailScreen(loanUid: uid),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.settings,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<SettingsCubit>.value(
                value: sl<SettingsCubit>(),
                child: const SettingsScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.notifications,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: MultiBlocProvider(
                providers: <BlocProvider<dynamic>>[
                  if (sl.isRegistered<PermissionCubit>())
                    BlocProvider<PermissionCubit>.value(
                      value: sl<PermissionCubit>(),
                    ),
                  if (sl.isRegistered<NotificationCubit>())
                    BlocProvider<NotificationCubit>.value(
                      value: sl<NotificationCubit>(),
                    ),
                ],
                child: const NotificationsScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.language,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<SettingsCubit>.value(
                value: sl<SettingsCubit>(),
                child: const LanguageScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.exchangeRates,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: const ExchangeRatesScreen(),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.recycleBin,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<TrashCubit>(
                create: (_) => sl<TrashCubit>()..load(),
                child: const TrashScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.debugLogs,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: TalkerScreen(talker: sl<Talker>()),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.addTransaction,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final args = state.extra as AddTransactionArgs?;
            return CustomTransitionPage<bool>(
              key: state.pageKey,
              transitionDuration: AppDurations.normal,
              reverseTransitionDuration: AppDurations.normal,
              child: _AddTransactionRouteLoader(args: args),
              transitionsBuilder:
                  (
                    BuildContext context,
                    Animation<double> animation,
                    Animation<double> secondaryAnimation,
                    Widget child,
                  ) {
                    if (MediaQuery.disableAnimationsOf(context)) {
                      return child;
                    }
                    return FadeTransition(opacity: animation, child: child);
                  },
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.pdfExport,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<PdfExportCubit>(
                create: (_) => sl<PdfExportCubit>()..loadOptions(),
                child: const PdfReportExportScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _AddTransactionRouteLoader extends StatefulWidget {
  const _AddTransactionRouteLoader({this.args});

  final AddTransactionArgs? args;

  @override
  State<_AddTransactionRouteLoader> createState() =>
      _AddTransactionRouteLoaderState();
}

class _AddTransactionRouteLoaderState
    extends State<_AddTransactionRouteLoader> {
  late Future<(List<Account>, List<Category>, List<Loan>)> _dataFuture;

  @override
  void initState() {
    super.initState();
    final provided = widget.args;
    if (provided != null) {
      _dataFuture = Future.value(
        (provided.accounts, provided.categories, provided.loans ?? <Loan>[]),
      );
    } else {
      _dataFuture = _fetchDefaults();
    }
  }

  Future<(List<Account>, List<Category>, List<Loan>)> _fetchDefaults() async {
    final accs = await sl<AccountRepository>().getAll();
    final cats = await sl<CategoryRepository>().getAll();
    final loans = sl.isRegistered<LoanRepository>()
        ? await sl<LoanRepository>().getAll()
        : <Loan>[];
    return (accs, cats, loans);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(List<Account>, List<Category>, List<Loan>)>(
      future: _dataFuture,
      builder:
          (
            BuildContext context,
            AsyncSnapshot<(List<Account>, List<Category>, List<Loan>)> snapshot,
          ) {
            if (!snapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final (accounts, categories, loans) = snapshot.data!;
            final existing = widget.args?.existing;
            final initialType = widget.args?.initialType;

            return MultiBlocProvider(
              providers: <BlocProvider<dynamic>>[
                BlocProvider<TransactionsCubit>(
                  create: (_) => sl<TransactionsCubit>(),
                ),
                BlocProvider<CategoriesCubit>(
                  create: (_) => sl<CategoriesCubit>()..load(),
                ),
                if (sl.isRegistered<LoansCubit>())
                  BlocProvider<LoansCubit>(
                    create: (_) => sl<LoansCubit>()..load(),
                  ),
              ],
              child: AddTransactionScreen(
                accounts: accounts,
                categories: categories,
                loans: loans,
                existing: existing,
                initialType: initialType,
              ),
            );
          },
    );
  }
}

class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  Future<void> _onFabTap(BuildContext context, int index) async {
    unawaited(HapticFeedback.lightImpact());
    switch (index) {
      case 0:
        final saved = await context.push<bool>(AppRoutes.addTransaction);
        if (saved == true && context.mounted) {
          await context.read<TransactionsCubit>().load();
        }
        break;
      case 1:
        final saved = await context.push<bool>(AppRoutes.accountForm);
        if (saved == true && context.mounted) {
          unawaited(context.read<AccountsCubit>().load());
        }
        break;
      case 2:
        unawaited(ReportFilterSheet.show(context));
        break;
      case 3:
        unawaited(TransactionFilterSheet.show(context));
        break;
    }
  }

  IconData _fabIcon(int index) {
    return switch (index) {
      0 => Icons.add_rounded,
      1 => Icons.add_rounded,
      2 => Icons.tune_rounded,
      3 => Icons.tune_rounded,
      _ => Icons.add_rounded,
    };
  }

  String _fabTooltip(int index) {
    return switch (index) {
      0 => AppStrings.addTransaction,
      1 => AppStrings.addAccount,
      2 => 'Report Filters',
      3 => 'Transaction Filters',
      _ => AppStrings.addTransaction,
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currentIndex = navigationShell.currentIndex;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final path = GoRouterState.of(context).uri.path;
    final isTopTab =
        !Navigator.of(context).canPop() &&
        (path == AppRoutes.home ||
            path == AppRoutes.accounts ||
            path == AppRoutes.reports ||
            path == AppRoutes.search);

    return Scaffold(
      extendBody: false,
      body: navigationShell,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: isTopTab
          ? Hero(
              tag: AddTransactionScreen.heroTag,
              createRectTween: AddTransactionScreen.createHeroRectTween,
              flightShuttleBuilder:
                  (
                    BuildContext flightContext,
                    Animation<double> animation,
                    HeroFlightDirection flightDirection,
                    BuildContext fromHeroContext,
                    BuildContext toHeroContext,
                  ) {
                    final Hero toHero = toHeroContext.widget as Hero;
                    return Material(
                      color: Theme.of(flightContext).colorScheme.primary,
                      shape: const CircleBorder(),
                      child: toHero.child,
                    );
                  },
              child: Material(
                color: scheme.primary,
                shape: const CircleBorder(),
                elevation: 3,
                shadowColor: AppColors.shadow,
                child: Tooltip(
                  message: _fabTooltip(currentIndex),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => unawaited(_onFabTap(context, currentIndex)),
                    child: Container(
                      width: AppSpacing.centerFabSize,
                      height: AppSpacing.centerFabSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.primary,
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: AppSpacing.md,
                            offset: Offset(0, AppSpacing.xs),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: AnimatedSwitcher(
                        duration: disableAnimations
                            ? AppDurations.zero
                            : AppDurations.fast,
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              return ScaleTransition(
                                scale: animation,
                                child: FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              );
                            },
                        child: Icon(
                          _fabIcon(currentIndex),
                          key: ValueKey<int>(currentIndex < 2 ? 0 : 1),
                          size: AppSpacing.iconLg,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
      bottomNavigationBar: AppBottomBar(
        selectedIndex: currentIndex,
        onSelectTab: (int index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == currentIndex,
          );
        },
      ),
    );
  }
}
