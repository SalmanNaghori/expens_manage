import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal paged carousel of colored gradient account cards.
class AccountCarousel extends StatefulWidget {
  /// Creates an [AccountCarousel].
  const AccountCarousel({
    super.key,
    required this.accounts,
    this.onAccountTap,
    this.hideBalances = false,
  });

  /// Accounts with computed balances.
  final List<AccountWithBalance> accounts;

  /// Optional tap callback per account.
  final ValueChanged<AccountWithBalance>? onAccountTap;

  /// Whether to mask balance figures.
  final bool hideBalances;

  @override
  State<AccountCarousel> createState() => _AccountCarouselState();
}

class _AccountCarouselState extends State<AccountCarousel> {
  late final PageController _pageController = PageController(
    viewportFraction: 0.88,
  );

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.accounts.isEmpty) {
      return const SizedBox.shrink();
    }

    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: AppDimens.accountCarouselHeight,
      child: PageView.builder(
        controller: _pageController,
        padEnds: false,
        itemCount: widget.accounts.length,
        itemBuilder: (BuildContext context, int index) {
          final item = widget.accounts[index];
          final accent = Color(item.account.colorValue);
          final startColor =
              Color.lerp(accent, context.appColors.heroStart, 0.25) ?? accent;
          final endColor = Color.lerp(accent, AppColors.onHero, 0.14) ?? accent;

          return Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? AppSpacing.md : AppSpacing.sm,
              right: index == widget.accounts.length - 1 ? AppSpacing.md : 0,
            ),
            child: Hero(
              tag: 'account-${item.account.uid}',
              child: AppCard(
                radius: AppSpacing.radiusXl,
                padding: const EdgeInsets.all(AppSpacing.ml),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[startColor, endColor],
                ),
                onTap: widget.onAccountTap == null
                    ? null
                    : () => widget.onAccountTap!(item),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: AppDimens.avatarMd,
                          height: AppDimens.avatarMd,
                          decoration: BoxDecoration(
                            color: AppColors.heroOverlay,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusSm,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.account_balance_wallet_rounded,
                            size: AppDimens.iconAccount,
                            color: AppColors.onHero,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.ms),
                        Expanded(
                          child: Text(
                            item.account.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.onHero,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.heroOverlay,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusSheet,
                            ),
                          ),
                          child: Text(
                            item.account.currency,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.onHero,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          item.account.bankName.isEmpty
                              ? item.account.type.name.toUpperCase()
                              : item.account.bankName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.onHeroMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        AmountText(
                          amountMinor: item.balanceMinor,
                          currencyCode: item.account.currency,
                          hide: widget.hideBalances,
                          color: AppColors.onHero,
                          style: AppTextStyles.titleAmount(
                            context,
                            color: AppColors.onHero,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
