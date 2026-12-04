import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal compact strip of accounts for quick balance check and filtering.
class DashboardAccountsStrip extends StatelessWidget {
  /// Creates a [DashboardAccountsStrip].
  const DashboardAccountsStrip({
    super.key,
    required this.accounts,
    required this.selectedAccountUid,
    required this.hideBalances,
    required this.onTapAccount,
  });

  final List<AccountWithBalance> accounts;
  final String? selectedAccountUid;
  final bool hideBalances;
  final ValueChanged<String> onTapAccount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: accounts.length,
        separatorBuilder: (BuildContext ctx, int idx) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext ctx, int idx) {
          final item = accounts[idx];
          final acc = item.account;
          final selected = acc.uid == selectedAccountUid;
          final color = Color(acc.colorValue);

          return SizedBox(
            width: 164,
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.ms),
              color: selected
                  ? scheme.primaryContainer.withValues(alpha: 0.45)
                  : null,
              borderColor: selected ? scheme.primary : null,
              onTap: () => onTapAccount(acc.uid),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: AppDimens.dotMd,
                        height: AppDimens.dotMd,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          acc.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelLarge,
                        ),
                      ),
                    ],
                  ),
                  AmountText(
                    amountMinor: item.balanceMinor,
                    currencyCode: acc.currency,
                    hide: hideBalances,
                    style: AppTextStyles.amountMedium(context),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
