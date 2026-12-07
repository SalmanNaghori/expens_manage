import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/accounts/presentation/widgets/account_card.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_cubit.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/features/reports/presentation/widgets/report_filter_sheet.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/month_picker_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet displaying detailed balance breakdown by All, Cash, and Bank accounts.
class BalanceBreakdownSheet extends StatefulWidget {
  /// Creates a [BalanceBreakdownSheet].
  const BalanceBreakdownSheet({super.key, required this.state});

  /// Current loaded dashboard state.
  final DashboardSuccess state;

  /// Displays the sheet.
  static void show(BuildContext context, DashboardSuccess state) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetCtx) => BalanceBreakdownSheet(state: state),
    );
  }

  @override
  State<BalanceBreakdownSheet> createState() => _BalanceBreakdownSheetState();
}

class _BalanceBreakdownSheetState extends State<BalanceBreakdownSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Exclude archived accounts
    final activeAccounts = widget.state.accounts
        .where((AccountWithBalance a) => !a.account.isArchived)
        .toList();

    final cashAccounts = activeAccounts.where((AccountWithBalance a) {
      final t = a.account.type;
      return t == AccountType.cash || t == AccountType.wallet;
    }).toList();

    final bankAccounts = activeAccounts.where((AccountWithBalance a) {
      final t = a.account.type;
      return t == AccountType.savings || t == AccountType.current;
    }).toList();

    int computeTotal(List<AccountWithBalance> list) {
      var sum = 0;
      for (final item in list) {
        sum += item.balanceMinor;
      }
      return sum;
    }

    final allTotal = computeTotal(activeAccounts);
    final cashTotal = computeTotal(cashAccounts);
    final bankTotal = computeTotal(bankAccounts);

    return AppBottomSheet(
      title: 'Balance Breakdown',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Theme-matched TabBar Selection Container
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: scheme.onPrimaryContainer,
              unselectedLabelColor: scheme.onSurfaceVariant,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              dividerColor: Colors.transparent,
              labelStyle: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: textTheme.titleSmall,
              tabs: const <Widget>[
                Tab(text: 'All'),
                Tab(text: 'Cash'),
                Tab(text: 'Bank'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // TabBarView Container
          SizedBox(
            height: 380,
            child: TabBarView(
              controller: _tabController,
              children: <Widget>[
                // Tab 1: All
                _AccountCategoryTab(
                  totalMinor: allTotal,
                  currencyCode: widget.state.displayCurrency,
                  items: activeAccounts,
                  emptyText: 'No active accounts available',
                  hideBalances: widget.state.hideBalances,
                ),

                // Tab 2: Cash
                _AccountCategoryTab(
                  totalMinor: cashTotal,
                  currencyCode: widget.state.displayCurrency,
                  items: cashAccounts,
                  emptyText: 'No cash or wallet accounts found',
                  hideBalances: widget.state.hideBalances,
                ),

                // Tab 3: Bank
                _AccountCategoryTab(
                  totalMinor: bankTotal,
                  currencyCode: widget.state.displayCurrency,
                  items: bankAccounts,
                  emptyText: 'No bank accounts found',
                  hideBalances: widget.state.hideBalances,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCategoryTab extends StatelessWidget {
  const _AccountCategoryTab({
    required this.totalMinor,
    required this.currencyCode,
    required this.items,
    required this.emptyText,
    required this.hideBalances,
  });

  final int totalMinor;
  final String currencyCode;
  final List<AccountWithBalance> items;
  final String emptyText;
  final bool hideBalances;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Total Balance Header for this Tab
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Combined Balance',
                style: textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              AmountText(
                amountMinor: totalMinor,
                currencyCode: currencyCode,
                hide: hideBalances,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Accounts List or Empty State
        Expanded(
          child: items.isEmpty
              ? EmptyState(
                  icon: Icons.account_balance_wallet_outlined,
                  title: emptyText,
                  subtitle: 'Accounts matching this category will appear here.',
                )
              : ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (BuildContext ctx, int idx) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (BuildContext ctx, int idx) {
                    final item = items[idx];
                    final acc = item.account;
                    final cardColor = Color(acc.colorValue);
                    final accentColor = AppColors.resolveColor(
                      acc.accentColorValue != 0 ? acc.accentColorValue : acc.colorValue,
                      fallback: scheme.primary,
                    );
                    final textColor = AppColors.onColor(cardColor);

                    return Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.25),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              AccountCard.accountIcon(acc.type),
                              size: AppSpacing.iconSm,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  acc.name,
                                  style: textTheme.titleSmall?.copyWith(
                                    color: textColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  acc.bankName.isNotEmpty
                                      ? '${acc.bankName} · ${acc.type.name.toUpperCase()}'
                                      : acc.type.name.toUpperCase(),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: textColor.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AmountText(
                            amountMinor: item.balanceMinor,
                            currencyCode: acc.currency,
                            hide: hideBalances,
                            style: textTheme.titleSmall?.copyWith(
                              color: textColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Prominent Total Balance Card featuring a top control row, 28sp bold balance,
/// and a 3-column Income / Out / Kept summary.
class DashboardBalanceHero extends StatelessWidget {
  /// Creates a [DashboardBalanceHero].
  const DashboardBalanceHero({super.key, required this.state});

  /// Current loaded dashboard state.
  final DashboardSuccess state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final appColors = context.appColors;

    final keptMinor = state.monthIncomeMinor - state.monthExpenseMinor;

    Widget mainBalanceWidget = AmountText(
      amountMinor: state.totalBalanceMinor,
      currencyCode: state.displayCurrency,
      hide: state.hideBalances,
      style: TextStyle(
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: scheme.onSurface,
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        radius: AppSpacing.radiusLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Top Row Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                // Left: "Total Balance" + right-arrow icon
                InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    BalanceBreakdownSheet.show(context, state);
                  },
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'Total Balance',
                        style: textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),

                // Right: Month selector + Hide/Unhide eye icon
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        MonthPickerSheet.show(
                          context,
                          selectedDate: state.selectedMonthUtc ?? DateTime.now(),
                          onMonthSelected: (DateTime date) {
                            context.read<DashboardCubit>().setMonth(date);
                          },
                        );
                      },
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        child: Row(
                          children: <Widget>[
                            Text(
                              AppDateUtils.formatMonthYear(
                                state.selectedMonthUtc ?? DateTime.now(),
                              ),
                              style: textTheme.labelMedium?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    IconButton(
                      icon: Icon(
                        state.hideBalances
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        size: AppSpacing.iconSm,
                        color: scheme.onSurfaceVariant,
                      ),
                      tooltip: state.hideBalances ? 'Show balance' : 'Hide balance',
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        context.read<DashboardCubit>().toggleHideBalances();
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),

            // Main Balance (28sp bold, clickable)
            InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                BalanceBreakdownSheet.show(context, state);
              },
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: mainBalanceWidget,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Three-Column Financial Summary (Income, Out, Kept)
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Row(
                children: <Widget>[
                  // Income Column
                  Expanded(
                    child: _ThreeColumnMetric(
                      icon: Icons.south_west_rounded,
                      iconBg: appColors.income.withValues(alpha: 0.16),
                      iconColor: appColors.income,
                      label: 'Income',
                      amountMinor: state.monthIncomeMinor,
                      currencyCode: state.displayCurrency,
                      hide: state.hideBalances,
                    ),
                  ),

                  Container(
                    width: 1,
                    height: 36,
                    color: scheme.outlineVariant,
                  ),

                  // Out Column
                  Expanded(
                    child: _ThreeColumnMetric(
                      icon: Icons.north_east_rounded,
                      iconBg: appColors.expense.withValues(alpha: 0.16),
                      iconColor: appColors.expense,
                      label: 'Out',
                      amountMinor: state.monthExpenseMinor,
                      currencyCode: state.displayCurrency,
                      hide: state.hideBalances,
                    ),
                  ),

                  Container(
                    width: 1,
                    height: 36,
                    color: scheme.outlineVariant,
                  ),

                  // Kept Column
                  Expanded(
                    child: _ThreeColumnMetric(
                      icon: Icons.account_balance_wallet_rounded,
                      iconBg: scheme.primaryContainer,
                      iconColor: scheme.primary,
                      label: 'Kept',
                      amountMinor: keptMinor,
                      currencyCode: state.displayCurrency,
                      hide: state.hideBalances,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThreeColumnMetric extends StatelessWidget {
  const _ThreeColumnMetric({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.amountMinor,
    required this.currencyCode,
    required this.hide,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final int amountMinor;
  final String currencyCode;
  final bool hide;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 12, color: iconColor),
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AmountText(
              amountMinor: amountMinor,
              currencyCode: currencyCode,
              hide: hide,
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Restrained warm-tonal quick action buttons (Add, Transfer, Import, Reports).
class DashboardQuickActionsRow extends StatelessWidget {
  /// Creates a [DashboardQuickActionsRow].
  const DashboardQuickActionsRow({
    super.key,
    required this.onAdd,
    required this.onTransfer,
    required this.onImport,
    required this.onReports,
  });

  final VoidCallback onAdd;
  final VoidCallback onTransfer;
  final VoidCallback onImport;
  final VoidCallback onReports;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _QuickActionTile(
              icon: Icons.add_rounded,
              accent: appColors.expense,
              label: 'Add',
              onTap: onAdd,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _QuickActionTile(
              icon: Icons.swap_horiz_rounded,
              accent: appColors.transfer,
              label: 'Transfer',
              onTap: onTransfer,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _QuickActionTile(
              icon: Icons.download_rounded,
              accent: appColors.warning,
              label: 'Import',
              onTap: onImport,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _QuickActionTile(
              icon: Icons.insights_rounded,
              accent: appColors.income,
              label: 'Reports',
              onTap: onReports,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.accent,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.ms,
        horizontal: AppSpacing.xs,
      ),
      radius: AppSpacing.radiusMd,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: AppDimens.avatarMd,
            height: AppDimens.avatarMd,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: AppDimens.iconAccount, color: accent),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: scheme.onSurface),
          ),
        ],
      ),
    );
  }
}
