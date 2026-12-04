import 'dart:ui';

import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Warm-tonal primary balance card displaying total/account balance, net
/// cash flow, and monthly income vs expense summary.
class DashboardBalanceHero extends StatelessWidget {
  /// Creates a [DashboardBalanceHero].
  const DashboardBalanceHero({super.key, required this.state});

  /// Current loaded dashboard state.
  final DashboardSuccess state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final netMinor = state.monthIncomeMinor - state.monthExpenseMinor;

    Widget amountWidget = AnimatedCounter(
      amountMinor: state.totalBalanceMinor,
      currencyCode: state.displayCurrency,
      hide: false,
      style: AppTextStyles.amountHero(context),
      color: scheme.onSurface,
    );

    if (state.hideBalances) {
      amountWidget = ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: AppDimens.hideBlurSigma,
          sigmaY: AppDimens.hideBlurSigma,
        ),
        child: amountWidget,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        radius: AppSpacing.radiusXl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    state.selectedAccountUid == null
                        ? 'Total Balance'
                        : 'Account Balance',
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                StatusChip(
                  label: state.hideBalances
                      ? 'Net ••••'
                      : 'Net ${netMinor >= 0 ? '+' : ''}${CurrencyFormatter.formatCompact(netMinor, currencyCode: state.displayCurrency)}',
                  color: netMinor >= 0 ? appColors.income : appColors.expense,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            amountWidget,
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.ms,
              ),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _SummaryMetric(
                      icon: Icons.arrow_downward_rounded,
                      color: appColors.income,
                      label: AppStrings.incomeLabel,
                      amountMinor: state.monthIncomeMinor,
                      currencyCode: state.displayCurrency,
                      hide: state.hideBalances,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: AppDimens.s32,
                    color: scheme.outlineVariant,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _SummaryMetric(
                      icon: Icons.arrow_upward_rounded,
                      color: appColors.expense,
                      label: AppStrings.expenseLabel,
                      amountMinor: state.monthExpenseMinor,
                      currencyCode: state.displayCurrency,
                      hide: state.hideBalances,
                    ),
                  ),
                ],
              ),
            ),
            if (state.missingRateCurrencies.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              InkWell(
                onTap: () => context.push(AppRoutes.exchangeRates),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Text(
                    'Missing rate for ${state.missingRateCurrencies.join(', ')} · Tap to set',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.icon,
    required this.color,
    required this.label,
    required this.amountMinor,
    required this.currencyCode,
    required this.hide,
  });

  final IconData icon;
  final Color color;
  final String label;
  final int amountMinor;
  final String currencyCode;
  final bool hide;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Container(
          width: AppDimens.avatarMd,
          height: AppDimens.avatarMd,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: AppDimens.iconSm, color: color),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: AnimatedCounter(
                  amountMinor: amountMinor,
                  currencyCode: currencyCode,
                  hide: hide,
                  style: AppTextStyles.amountSmall(context),
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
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
