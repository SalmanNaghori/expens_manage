import 'package:animations/animations.dart';
import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_cubit.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_state.dart';
import 'package:expens_manage/features/budgets/presentation/screens/budgets_screen.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_state.dart';
import 'package:expens_manage/features/loans/presentation/screens/loans_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Plan tab hosting Budgets and Loans under a pill segmented tab bar with a
/// contextual tonal Add action in the AppBar.
class PlanScreen extends StatelessWidget {
  /// Creates a [PlanScreen].
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<BudgetsCubit>(create: (_) => sl<BudgetsCubit>()..load()),
        BlocProvider<LoansCubit>(create: (_) => sl<LoansCubit>()..load()),
      ],
      child: const _PlanView(),
    );
  }
}

class _PlanView extends StatefulWidget {
  const _PlanView();

  @override
  State<_PlanView> createState() => _PlanViewState();
}

class _PlanViewState extends State<_PlanView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final ValueNotifier<int> _activeTabNotifier = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(() {
        if (!_tabController.indexIsChanging &&
            _tabController.index != _activeTabNotifier.value) {
          _activeTabNotifier.value = _tabController.index;
        }
      });
  }

  @override
  void dispose() {
    _activeTabNotifier.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onAddPressed(BuildContext context) {
    if (_activeTabNotifier.value == 0) {
      final state = context.read<BudgetsCubit>().state;
      if (state is BudgetsSuccess) {
        openBudgetFormSheet(context, categories: state.categories);
      }
      return;
    }
    final state = context.read<LoansCubit>().state;
    if (state is LoansSuccess) {
      openAddLoanPage(context, state.accounts);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.tabPlan,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: ValueListenableBuilder<int>(
              valueListenable: _activeTabNotifier,
              builder: (BuildContext context, int activeTab, _) {
                return IconButton.filledTonal(
                  tooltip: activeTab == 0
                      ? AppStrings.addBudgetLabel
                      : AppStrings.addLoanLabel,
                  icon: const Icon(Icons.add_rounded),
                  onPressed: () => _onAddPressed(context),
                );
              },
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(AppSpacing.quickActionSize),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Container(
              height: AppSpacing.pillTabHeight,
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: TabBar(
                controller: _tabController,
                onTap: (int idx) => _activeTabNotifier.value = idx,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: scheme.surface.withValues(alpha: 0),
                indicator: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                labelColor: scheme.onPrimaryContainer,
                unselectedLabelColor: scheme.onSurfaceVariant,
                tabs: const <Tab>[
                  Tab(text: AppStrings.tabBudgets),
                  Tab(text: AppStrings.loansTitle),
                ],
              ),
            ),
          ),
        ),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: _activeTabNotifier,
        builder: (BuildContext context, int activeTab, _) {
          return PageTransitionSwitcher(
            duration: disableAnimations ? AppDurations.zero : AppDurations.fast,
            transitionBuilder:
                (
                  Widget child,
                  Animation<double> primaryAnimation,
                  Animation<double> secondaryAnimation,
                ) {
                  return FadeThroughTransition(
                    animation: primaryAnimation,
                    secondaryAnimation: secondaryAnimation,
                    child: child,
                  );
                },
            child: activeTab == 0
                ? BudgetsBody(
                    key: const ValueKey<int>(0),
                    bottomPadding: AppSpacing.shellBottomClearance(context),
                  )
                : LoansBody(
                    key: const ValueKey<int>(1),
                    bottomPadding: AppSpacing.shellBottomClearance(context),
                  ),
          );
        },
      ),
    );
  }
}
