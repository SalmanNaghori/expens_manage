import 'dart:math' as math;

import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:material_ui/material_ui.dart';

/// Premium, dual-color-tinted bank & credit card component used across Home, Accounts,
/// Account Details, and Create/Edit Account Live Preview.
class AccountCard extends StatelessWidget {
  /// Creates an [AccountCard].
  const AccountCard({
    super.key,
    required this.item,
    this.onTap,
    this.trailing,
    this.isCompact = false,
  });

  /// Account paired with its computed balance.
  final AccountWithBalance item;

  /// Optional tap handler (e.g. opens AccountDetailScreen).
  final VoidCallback? onTap;

  /// Optional trailing menu or action widget.
  final Widget? trailing;

  /// Compact mode for horizontal home overview cards.
  final bool isCompact;

  static IconData accountIcon(AccountType type) {
    return switch (type) {
      AccountType.savings => Icons.account_balance_rounded,
      AccountType.current => Icons.account_balance_wallet_rounded,
      AccountType.credit => Icons.credit_card_rounded,
      AccountType.cash => Icons.payments_rounded,
      AccountType.wallet => Icons.account_balance_wallet_outlined,
    };
  }

  static String accountTypeLabel(AccountType type) {
    return switch (type) {
      AccountType.savings => 'SAVINGS',
      AccountType.current => 'CHECKING',
      AccountType.credit => 'CREDIT CARD',
      AccountType.cash => 'CASH',
      AccountType.wallet => 'WALLET',
    };
  }

  @override
  Widget build(BuildContext context) {
    final account = item.account;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Background Color & Accent Color Single Source of Truth
    final cardColor = AppColors.resolveColor(
      account.colorValue,
      fallback: scheme.primary,
    );
    final accentColor = AppColors.resolveColor(
      account.accentColorValue != 0
          ? account.accentColorValue
          : account.colorValue,
      fallback: cardColor,
    );

    // Full Card Background Color Treatment
    final surfaceBase = isDark
        ? const Color(0xFF1E1A17)
        : const Color(0xFFFAF7F5);
    final cardBg = Color.alphaBlend(
      cardColor.withValues(alpha: isDark ? 0.32 : 0.22),
      surfaceBase,
    );

    final onCardText = AppColors.onColor(cardBg);
    final onCardMuted = onCardText.withValues(alpha: 0.78);

    final isCredit = account.type == AccountType.credit;
    final balance = item.balanceMinor;

    // Credit Card Metrics
    final outstandingMinor = isCredit ? math.max(0, -balance) : 0;
    final creditLimitMinor = account.creditLimitMinor;
    final availableCreditMinor = isCredit
        ? (creditLimitMinor > 0
              ? math.max(0, creditLimitMinor - outstandingMinor)
              : 0)
        : 0;
    final utilization = (isCredit && creditLimitMinor > 0)
        ? (outstandingMinor / creditLimitMinor).clamp(0.0, 1.0)
        : 0.0;

    final utilizationColor = utilization > 0.70
        ? scheme.error
        : (utilization > 0.30 ? scheme.tertiaryContainer : scheme.tertiary);

    final maskedNumber = account.accountNumberLast4.isNotEmpty
        ? '•••• ${account.accountNumberLast4}'
        : (isCredit ? '•••• ••••' : '');

    if (isCompact) {
      return Container(
        width: 220,
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.55),
            width: 1.5,
          ),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(
                            alpha: isDark ? 0.35 : 0.25,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          accountIcon(account.type),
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
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelLarge?.copyWith(
                                color: onCardText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              account.bankName.isNotEmpty
                                  ? account.bankName
                                  : accountTypeLabel(account.type),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: onCardMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        isCredit ? 'Outstanding' : 'Balance',
                        style: textTheme.labelSmall?.copyWith(
                          color: onCardMuted,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(
                          isCredit ? outstandingMinor : balance,
                          currencyCode: account.currency,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isCredit && outstandingMinor > 0
                              ? scheme.error
                              : onCardText,
                        ),
                      ),
                      if (maskedNumber.isNotEmpty)
                        Text(
                          maskedNumber,
                          style: textTheme.bodySmall?.copyWith(
                            color: onCardMuted,
                            fontSize: 10,
                            letterSpacing: 1,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.60),
          width: 1.5,
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Header row
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(
                          alpha: isDark ? 0.35 : 0.25,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        accountIcon(account.type),
                        size: AppSpacing.iconMd,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  account.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: onCardText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (account.isArchived)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Archived',
                                    style: textTheme.labelSmall?.copyWith(
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${account.bankName.isNotEmpty ? "${account.bankName} · " : ""}${accountTypeLabel(account.type)} ${maskedNumber.isNotEmpty ? "· $maskedNumber" : ""}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: onCardMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ?trailing,
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Balance row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          isCredit ? 'Outstanding Balance' : 'Current Balance',
                          style: textTheme.labelSmall?.copyWith(
                            color: onCardMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          CurrencyFormatter.format(
                            isCredit ? outstandingMinor : balance,
                            currencyCode: account.currency,
                          ),
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isCredit && outstandingMinor > 0
                                ? scheme.error
                                : onCardText,
                          ),
                        ),
                      ],
                    ),
                    if (isCredit && creditLimitMinor > 0)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            'Available Credit',
                            style: textTheme.labelSmall?.copyWith(
                              color: onCardMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            CurrencyFormatter.format(
                              availableCreditMinor,
                              currencyCode: account.currency,
                            ),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.tertiary,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                // Credit Card Progress Bar
                if (isCredit && creditLimitMinor > 0) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: utilization,
                      minHeight: 6,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: utilizationColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        '${(utilization * 100).toInt()}% utilized',
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          color: utilizationColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Limit: ${CurrencyFormatter.format(creditLimitMinor, currencyCode: account.currency)}',
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          color: onCardMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
