import 'dart:ui';

import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/presentation/widgets/account_card.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_cubit.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/features/reports/presentation/widgets/report_filter_sheet.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet displaying detailed balance breakdown by Cash and Bank accounts.
class BalanceBreakdownSheet extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final cashAccounts = state.accounts.where(
      (a) => a.account.type == AccountType.cash || a.account.type == AccountType.wallet,
    ).toList();

    final bankAccounts = state.accounts.where(
      (a) => a.account.type == AccountType.savings || a.account.type == AccountType.current,
    ).toList();

    final creditAccounts = state.accounts.where(
      (a) => a.account.type == AccountType.credit,
    ).toList();

    int cashTotal = 0;
    for (final a in cashAccounts) { cashTotal += a.balanceMinor; }
    int bankTotal = 0;
    for (final a in bankAccounts) { bankTotal += a.balanceMinor; }
    int creditTotal = 0;
    for (final a in creditAccounts) { creditTotal += a.balanceMinor; }

    return AppBottomSheet(
      title: 'Balance Breakdown',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Bank Accounts Section
          if (bankAccounts.isNotEmpty) ...<Widget>[
            _BreakdownSection(
              title: 'Bank Accounts',
              totalMinor: bankTotal,
              currencyCode: state.displayCurrency,
              items: bankAccounts,
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // Cash & Wallet Accounts Section
          if (cashAccounts.isNotEmpty) ...<Widget>[
            _BreakdownSection(
              title: 'Cash & Wallet',
              totalMinor: cashTotal,
              currencyCode: state.displayCurrency,
              items: cashAccounts,
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // Credit Cards Section
          if (creditAccounts.isNotEmpty) ...<Widget>[
            _BreakdownSection(
              title: 'Credit Cards',
              totalMinor: creditTotal,
              currencyCode: state.displayCurrency,
              items: creditAccounts,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _BreakdownSection extends StatelessWidget {
  const _BreakdownSection({
    required this.title,
    required this.totalMinor,
    required this.currencyCode,
    required this.items,
  });

  final String title;
  final int totalMinor;
  final String currencyCode;
  final List<dynamic> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                title,
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              AmountText(
                amountMinor: totalMinor,
                currencyCode: currencyCode,
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),
          Column(
            children: List<Widget>.generate(items.length, (int idx) {
              final item = items[idx];
              final account = item.account;
              final accentColor = AppColors.resolveColor(
                account.accentColorValue != 0 ? account.accentColorValue : account.colorValue,
                fallback: scheme.primary,
              );

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.20),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        AccountCard.accountIcon(account.type),
                        size: AppSpacing.iconSm,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            account.name,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (account.bankName.isNotEmpty)
                            Text(
                              account.bankName,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    AmountText(
                      amountMinor: item.balanceMinor,
                      currencyCode: account.currency,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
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
                        ReportFilterSheet.show(context);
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
                      iconBg: appColors.transfer.withValues(alpha: 0.16),
                      iconColor: appColors.transfer,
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
                padding: const EdgeInsets.all(4),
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
              label: AppStrings.tabReports,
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
