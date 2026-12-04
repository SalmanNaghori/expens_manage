import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_theme.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/features/dashboard/presentation/widgets/dashboard_feature_grid.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'DashboardFeatureGrid expands, collapses, and navigates to Custom Tags',
    (WidgetTester tester) async {
      String? navigatedTo;
      final router = GoRouter(
        initialLocation: '/',
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (BuildContext context, GoRouterState state) {
              return const Scaffold(
                body: SingleChildScrollView(
                  child: DashboardFeatureGrid(
                    state: DashboardSuccess(
                      displayCurrency: 'INR',
                      totalBalanceMinor: 100000,
                      monthIncomeMinor: 50000,
                      monthExpenseMinor: 20000,
                      accounts: [],
                      categories: [],
                      budgets: [],
                      upcomingEmis: [],
                      recentTransactions: [],
                      hideBalances: false,
                    ),
                  ),
                ),
              );
            },
          ),
          GoRoute(
            path: AppRoutes.tags,
            builder: (BuildContext context, GoRouterState state) {
              navigatedTo = AppRoutes.tags;
              return const Scaffold(body: Text('Tags Route'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
      );
      await tester.pumpAndSettle();

      expect(find.text('Finance Tools'), findsOneWidget);
      expect(find.text('Budgets'), findsOneWidget);
      expect(find.text('Loans'), findsOneWidget);
      expect(find.text('Savings Goals'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Custom Tags'), findsNothing);

      await tester.tap(find.text('All (8)'));
      await tester.pumpAndSettle();

      expect(find.text('Custom Tags'), findsOneWidget);
      expect(find.text('Accounts'), findsOneWidget);
      expect(find.text('Reports'), findsOneWidget);
      expect(find.text('Import & Export'), findsOneWidget);

      await tester.tap(find.text('Custom Tags'));
      await tester.pumpAndSettle();

      expect(navigatedTo, AppRoutes.tags);
      expect(find.text('Tags Route'), findsOneWidget);
    },
  );
}
