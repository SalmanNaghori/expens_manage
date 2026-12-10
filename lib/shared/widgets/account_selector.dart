import 'dart:math' as math;

import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/presentation/widgets/account_card.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shared, theme-aware account selector component supporting both compact wrap
/// pill chips and horizontal detail tiles.
class AccountSelector extends StatelessWidget {
  /// Creates an [AccountSelector].
  const AccountSelector({
    super.key,
    required this.label,
    required this.accounts,
    required this.selectedUid,
    required this.onSelected,
    this.disabledUid,
    this.isWrap = false,
    this.onAddAccount,
  });

  /// Section label (e.g. `'Account'`, `'From Account'`, or `'To Account'`).
  final String label;

  /// Available accounts to select from.
  final List<Account> accounts;

  /// Currently selected account UID.
  final String selectedUid;

  /// Callback when an account is selected.
  final ValueChanged<String> onSelected;

  /// Optional account UID to disable (e.g. source account in transfers).
  final String? disabledUid;

  /// When `true`, lays out accounts as compact borderless stadium pills in a Wrap.
  final bool isWrap;

  /// Optional callback to add a new account inline.
  final VoidCallback? onAddAccount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final tonalBg = context.surfaces.container;

    if (isWrap) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (label.isNotEmpty) ...<Widget>[
            Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              ...accounts.map((Account account) {
                final isSelected = account.uid == selectedUid;
                final isDisabled = account.uid == disabledUid;
                final accentColor = AppColors.resolveColor(
                  account.colorValue,
                  fallback: scheme.primary,
                );
                final bg = isSelected ? accentColor : tonalBg;
                final selectedFg = AppColors.onColor(accentColor);
                final fg = isSelected ? selectedFg : scheme.onSurface;
                final iconColor = isSelected ? selectedFg : accentColor;
                final iconData = switch (account.type) {
                  AccountType.savings ||
                  AccountType.current => Icons.account_balance_rounded,
                  AccountType.cash => Icons.payments_rounded,
                  AccountType.wallet => Icons.account_balance_wallet_rounded,
                  AccountType.credit => Icons.credit_card_rounded,
                };

                return Opacity(
                  opacity: isDisabled ? 0.38 : 1.0,
                  child: Material(
                    color: bg,
                    shape: const StadiumBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: isDisabled
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              onSelected(account.uid);
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(iconData, size: 16, color: iconColor),
                            const SizedBox(width: 6),
                            Text(
                              account.name,
                              style: textTheme.labelMedium?.copyWith(
                                color: fg,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              if (onAddAccount != null)
                Material(
                  color: tonalBg,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onAddAccount!();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.add_rounded,
                            size: 16,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.l10n.addLabel,
                            style: textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: 58,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: accounts.length,
            separatorBuilder: (BuildContext ctx, int idx) =>
                const SizedBox(width: AppSpacing.xs),
            itemBuilder: (BuildContext ctx, int idx) {
              final account = accounts[idx];
              final isSelected = account.uid == selectedUid;
              final isDisabled = account.uid == disabledUid;
              final accentColor = AppColors.resolveColor(
                account.colorValue,
                fallback: scheme.primary,
              );

              final isCredit = account.type == AccountType.credit;
              final balance = account.openingBalanceMinor;
              final outstanding = isCredit ? math.max(0, -balance) : 0;

              final balanceText = isCredit
                  ? 'Outstanding: ${CurrencyFormatter.format(outstanding, currencyCode: account.currency)}'
                  : 'Balance: ${CurrencyFormatter.format(balance, currencyCode: account.currency)}';

              final subtitleText = account.bankName.isNotEmpty
                  ? '${account.bankName} · ${AccountCard.accountTypeLabel(account.type)}'
                  : AccountCard.accountTypeLabel(account.type);

              final bg = isSelected
                  ? accentColor.withValues(alpha: 0.16)
                  : scheme.surfaceContainerLow;
              final border = isSelected
                  ? Border.all(color: accentColor, width: 1.75)
                  : Border.all(color: scheme.outlineVariant);

              return Opacity(
                opacity: isDisabled ? 0.38 : 1.0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: border,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isDisabled ? null : () => onSelected(account.uid),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: accentColor.withValues(
                                  alpha: isSelected ? 0.22 : 0.12,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                AccountCard.accountIcon(account.type),
                                size: AppSpacing.iconSm,
                                color: isSelected
                                    ? accentColor
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  account.name,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '$subtitleText · $balanceText',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: isSelected
                                        ? scheme.onSurface
                                        : scheme.onSurfaceVariant,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
