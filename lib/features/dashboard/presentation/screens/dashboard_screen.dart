import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_cubit.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/features/dashboard/presentation/widgets/dashboard_accounts_strip.dart';
import 'package:expens_manage/features/dashboard/presentation/widgets/dashboard_balance_hero.dart';
import 'package:expens_manage/features/dashboard/presentation/widgets/dashboard_feature_grid.dart';
import 'package:expens_manage/features/dashboard/presentation/widgets/dashboard_planning_card.dart';
import 'package:expens_manage/features/dashboard/presentation/widgets/dashboard_recent_transactions.dart';
import 'package:expens_manage/features/dashboard/presentation/widgets/dashboard_scope_bar.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_cubit.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_state.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/notification_permission_banner.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/profiles/presentation/widgets/profile_switcher_sheet.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_state.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/screens/add_transaction_screen.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:expens_manage/shared/widgets/staggered_entrance.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Minimal, information-first Home dashboard with month/account scope,
/// primary balance hero, compact accounts strip, grouped recent transactions,
/// and progressive-disclosure planning overview (Budgets, Goals, Upcoming EMIs).
class DashboardScreen extends StatelessWidget {
  /// Creates a [DashboardScreen].
  const DashboardScreen({super.key});

  String _profileName(BuildContext context) {
    final activeName = context
        .watch<ActiveProfileCubit>()
        .state
        .activeProfile
        ?.name
        .trim();
    if (activeName != null && activeName.isNotEmpty) {
      return activeName;
    }
    if (!sl.isRegistered<SharedPreferences>()) {
      return AppStrings.defaultProfileName;
    }
    final saved = sl<SharedPreferences>()
        .getString(AppStrings.profileNamePrefsKey)
        ?.trim();
    return (saved != null && saved.isNotEmpty)
        ? saved
        : AppStrings.defaultProfileName;
  }

  Future<void> _openQuickAdd(
    BuildContext context,
    DashboardSuccess state, {
    TransactionType initialType = TransactionType.expense,
  }) async {
    final dashboardCubit = context.read<DashboardCubit>();
    final saved = await context.push<bool>(
      AppRoutes.addTransaction,
      extra: AddTransactionArgs(
        accounts: state.accounts.map((a) => a.account).toList(),
        categories: state.categories,
        initialType: initialType,
      ),
    );
    if (saved == true && context.mounted) {
      await dashboardCubit.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    PermissionCubit? permCubit;
    try {
      permCubit = context.read<PermissionCubit>();
    } catch (_) {
      permCubit = null;
    }

    return MultiBlocListener(
      listeners: <BlocListener<dynamic, dynamic>>[
        BlocListener<CurrencyCubit, CurrencyState>(
          listener: (BuildContext context, CurrencyState currencyState) {
            context.read<DashboardCubit>().load();
          },
        ),
        BlocListener<ActiveProfileCubit, ActiveProfileState>(
          listener: (BuildContext context, ActiveProfileState profState) {
            context.read<DashboardCubit>().load();
          },
        ),
        if (permCubit != null)
          BlocListener<PermissionCubit, PermissionState>(
            listenWhen: (PermissionState prev, PermissionState next) =>
                !prev.justGrantedFromSettings && next.justGrantedFromSettings,
            listener: (BuildContext context, PermissionState permState) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('Notifications enabled')),
                );
              context.read<PermissionCubit>().clearJustGrantedFlag();
            },
          ),
      ],
      child: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (BuildContext context, DashboardState state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text(AppStrings.appTitle),
              actions: <Widget>[
                BlocBuilder<ActiveProfileCubit, ActiveProfileState>(
                  builder: (BuildContext ctx, ActiveProfileState profState) {
                    final name = profState.activeProfile?.name ?? 'Personal';
                    return ActionChip(
                      avatar: const Icon(
                        Icons.person_outline_rounded,
                        size: AppDimens.iconSm,
                      ),
                      label: Text(name),
                      onPressed: () => ProfileSwitcherSheet.show(ctx),
                    );
                  },
                ),
                if (state is DashboardSuccess)
                  IconButton(
                    tooltip: state.hideBalances
                        ? 'Show balances'
                        : 'Hide balances',
                    icon: AnimatedSwitcher(
                      duration: disableAnimations
                          ? AppDurations.zero
                          : AppDurations.fast,
                      child: Icon(
                        state.hideBalances
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        key: ValueKey<bool>(state.hideBalances),
                      ),
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      context.read<DashboardCubit>().toggleHideBalances();
                    },
                  ),
                IconButton(
                  tooltip: AppStrings.settingsTitle,
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => context.push(AppRoutes.settings),
                ),
              ],
            ),
            body: switch (state) {
              DashboardInitial() ||
              DashboardLoading() => const ShimmerLoader(itemCount: 4),
              DashboardError(:final message) => EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Could not load dashboard',
                subtitle: message,
                actionLabel: AppStrings.retryLabel,
                onAction: () => context.read<DashboardCubit>().load(),
              ),
              DashboardSuccess() => RefreshIndicator(
                onRefresh: () => context.read<DashboardCubit>().load(),
                child: ListView(
                  padding: EdgeInsets.only(
                    bottom: AppSpacing.shellBottomClearance(context),
                  ),
                  children: <Widget>[
                    if (permCubit != null) const NotificationPermissionBanner(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.xs,
                        AppSpacing.md,
                        AppSpacing.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${AppDateUtils.greeting()}, ${_profileName(context)}',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Here's your financial overview",
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StaggeredEntrance(
                      index: 0,
                      child: DashboardBalanceHero(state: state),
                    ),
                    StaggeredEntrance(
                      index: 1,
                      child: DashboardQuickActionsRow(
                        onAdd: () => _openQuickAdd(context, state),
                        onTransfer: () => _openQuickAdd(
                          context,
                          state,
                          initialType: TransactionType.transfer,
                        ),
                        onImport: () => context.push(AppRoutes.importExport),
                        onReports: () => context.go(AppRoutes.reports),
                      ),
                    ),
                    if (state.accounts.isNotEmpty) ...<Widget>[
                      SectionHeader(
                        title: AppStrings.accountsTitle,
                        actionLabel: 'See all',
                        onAction: () => context.push(AppRoutes.accounts),
                      ),
                      StaggeredEntrance(
                        index: 2,
                        child: DashboardAccountsStrip(
                          accounts: state.accounts,
                          selectedAccountUid: state.selectedAccountUid,
                          hideBalances: state.hideBalances,
                          onTapAccount: (String uid) {
                            final next = state.selectedAccountUid == uid
                                ? null
                                : uid;
                            context.read<DashboardCubit>().selectAccount(next);
                          },
                        ),
                      ),
                    ],
                    StaggeredEntrance(
                      index: 3,
                      child: DashboardFeatureGrid(state: state),
                    ),
                    SectionHeader(
                      title: 'Recent Activity',
                      actionLabel: state.recentTransactions.isNotEmpty
                          ? 'See all'
                          : null,
                      onAction: state.recentTransactions.isNotEmpty
                          ? () => context.go(AppRoutes.transactions)
                          : null,
                    ),
                    if (state.recentTransactions.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: AppCard(
                          child: EmptyState(
                            icon: Icons.receipt_long_rounded,
                            title: AppStrings.noTransactionsTitle,
                            subtitle: AppStrings.noTransactionsSubtitle,
                            actionLabel: AppStrings.addTransaction,
                            onAction: () => _openQuickAdd(context, state),
                          ),
                        ),
                      )
                    else
                      StaggeredEntrance(
                        index: 3,
                        child: DashboardRecentTransactions(state: state),
                      ),
                    if (state.budgets.isNotEmpty ||
                        state.goals.isNotEmpty ||
                        state.upcomingEmis.isNotEmpty) ...<Widget>[
                      const SectionHeader(title: 'Planning & Upcoming'),
                      StaggeredEntrance(
                        index: 4,
                        child: DashboardPlanningCard(state: state),
                      ),
                    ],
                  ],
                ),
              ),
            },
          );
        },
      ),
    );
  }
}
