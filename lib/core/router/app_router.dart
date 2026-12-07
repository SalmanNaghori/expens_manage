import 'package:animations/animations.dart';
import 'package:expens_manage/core/bootstrap/app_initializer.dart';
import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_cubit.dart';
import 'package:expens_manage/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_cubit.dart';
import 'package:expens_manage/features/budgets/presentation/screens/budgets_screen.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_cubit.dart';
import 'package:expens_manage/features/categories/presentation/screens/categories_screen.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_cubit.dart';
import 'package:expens_manage/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:expens_manage/features/goals/presentation/controller/goals_cubit.dart';
import 'package:expens_manage/features/goals/presentation/screens/goals_screen.dart';
import 'package:expens_manage/features/import_export/presentation/controller/import_export_cubit.dart';
import 'package:expens_manage/features/import_export/presentation/screens/import_export_screen.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/loans/presentation/screens/loan_detail_screen.dart';
import 'package:expens_manage/features/loans/presentation/screens/loans_screen.dart';
import 'package:expens_manage/features/more/presentation/screens/more_screen.dart';
import 'package:expens_manage/features/onboarding/presentation/controller/onboarding_cubit.dart';
import 'package:expens_manage/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:expens_manage/features/plan/presentation/screens/plan_screen.dart';
import 'package:expens_manage/features/reports/presentation/controller/pdf_export_cubit.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_cubit.dart';
import 'package:expens_manage/features/reports/presentation/screens/pdf_report_export_screen.dart';
import 'package:expens_manage/features/reports/presentation/screens/reports_screen.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:expens_manage/features/settings/presentation/screens/exchange_rates_screen.dart';
import 'package:expens_manage/features/settings/presentation/screens/settings_screen.dart';
import 'package:expens_manage/features/tags/presentation/controller/tags_cubit.dart';
import 'package:expens_manage/features/tags/presentation/screens/tags_screen.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/screens/add_transaction_screen.dart';
import 'package:expens_manage/features/transactions/presentation/screens/transactions_screen.dart';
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
  static const String transactions = '/transactions';
  static const String reports = '/reports';
  static const String pdfExport = '/reports/pdf-export';
  static const String plan = '/plan';
  static const String budgets = '/budgets';
  static const String more = '/more';
  static const String accounts = '/more/accounts';
  static const String categories = '/more/categories';
  static const String importExport = '/more/import-export';
  static const String loans = '/more/loans';
  static const String goals = '/more/goals';
  static const String tags = '/more/tags';
  static const String settings = '/more/settings';
  static const String exchangeRates = '/more/exchange-rates';
  static const String recycleBin = '/more/recycle-bin';
  static const String debugLogs = '/more/debug-logs';
  static const String addTransaction = '/add-transaction';
}

/// Application [GoRouter] configuration with a floating 4-tab + center Add
/// Material 3 shell.
abstract final class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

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
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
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
          parentNavigatorKey: _rootNavigatorKey,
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
                return _AppShellScaffold(navigationShell: navigationShell);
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
                  path: AppRoutes.transactions,
                  builder: (BuildContext context, GoRouterState state) {
                    return BlocProvider<TransactionsCubit>(
                      create: (_) => sl<TransactionsCubit>()..load(),
                      child: const TransactionsScreen(),
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.reports,
                  builder: (BuildContext context, GoRouterState state) {
                    return BlocProvider<ReportsCubit>(
                      create: (_) => sl<ReportsCubit>()..load(),
                      child: const ReportsScreen(),
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.plan,
                  builder: (BuildContext context, GoRouterState state) {
                    return const PlanScreen();
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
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
          parentNavigatorKey: _rootNavigatorKey,
          path: AppRoutes.more,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(state: state, child: const MoreScreen());
          },
        ),
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
          path: AppRoutes.accounts,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<AccountsCubit>(
                create: (_) => sl<AccountsCubit>()..load(),
                child: const AccountsScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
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
          parentNavigatorKey: _rootNavigatorKey,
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
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
          path: AppRoutes.importExport,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<ImportExportCubit>(
                create: (_) => sl<ImportExportCubit>()..load(),
                child: const ImportExportScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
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
          parentNavigatorKey: _rootNavigatorKey,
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
          parentNavigatorKey: _rootNavigatorKey,
          path: AppRoutes.tags,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: BlocProvider<TagsCubit>(
                create: (_) => sl<TagsCubit>()..load(),
                child: const TagsScreen(),
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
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
          parentNavigatorKey: _rootNavigatorKey,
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
          parentNavigatorKey: _rootNavigatorKey,
          path: AppRoutes.exchangeRates,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: const ExchangeRatesScreen(),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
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
          parentNavigatorKey: _rootNavigatorKey,
          path: AppRoutes.debugLogs,
          pageBuilder: (BuildContext context, GoRouterState state) {
            return _sharedAxisPage(
              state: state,
              child: TalkerScreen(talker: sl<Talker>()),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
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
  late Future<(List<Account>, List<Category>)> _dataFuture;

  @override
  void initState() {
    super.initState();
    final provided = widget.args;
    if (provided != null) {
      _dataFuture = Future<(List<Account>, List<Category>)>.value((
        provided.accounts,
        provided.categories,
      ));
    } else {
      _dataFuture = _loadData();
    }
  }

  Future<(List<Account>, List<Category>)> _loadData() async {
    final accounts = await sl<AccountRepository>().getAll();
    final categories = await sl<CategoryRepository>().getAll();
    return (accounts, categories);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(List<Account>, List<Category>)>(
      future: _dataFuture,
      builder:
          (
            BuildContext context,
            AsyncSnapshot<(List<Account>, List<Category>)> snapshot,
          ) {
            final data = snapshot.data;
            if (data == null) {
              return const Scaffold(
                body: Hero(
                  tag: AddTransactionScreen.heroTag,
                  createRectTween: AddTransactionScreen.createHeroRectTween,
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            return MultiBlocProvider(
              providers: <BlocProvider<dynamic>>[
                BlocProvider<TransactionsCubit>(
                  create: (_) => sl<TransactionsCubit>(),
                ),
                BlocProvider<CategoriesCubit>(
                  create: (_) => sl<CategoriesCubit>()..load(),
                ),
                BlocProvider<TagsCubit>(create: (_) => sl<TagsCubit>()..load()),
              ],
              child: AddTransactionScreen(
                accounts: data.$1,
                categories: data.$2,
                existing: widget.args?.existing,
                initialType: widget.args?.initialType,
              ),
            );
          },
    );
  }
}

class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final currentIndex = navigationShell.currentIndex;
    final scheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: <Widget>[
          navigationShell,
          Positioned(
            right: AppSpacing.md,
            bottom:
                AppSpacing.bottomBarHeight +
                AppSpacing.ms +
                AppSpacing.sm +
                bottomInset,
            child: Hero(
              tag: AddTransactionScreen.heroTag,
              createRectTween: AddTransactionScreen.createHeroRectTween,
              child: Material(
                color: scheme.primary,
                shape: const CircleBorder(),
                elevation: 0,
                shadowColor: AppColors.shadow,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.push<bool>(AppRoutes.addTransaction);
                  },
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
                    child: Icon(
                      Icons.add_rounded,
                      size: AppSpacing.iconLg,
                      color: scheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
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
