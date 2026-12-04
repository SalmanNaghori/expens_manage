import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Grouped card displaying the most recent transactions separated by hairline
/// dividers.
class DashboardRecentTransactions extends StatelessWidget {
  /// Creates a [DashboardRecentTransactions].
  const DashboardRecentTransactions({super.key, required this.state});

  final DashboardSuccess state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final list = state.recentTransactions;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: List<Widget>.generate(list.length, (int idx) {
            final tx = list[idx];
            String txCurrency = state.displayCurrency;
            String accountName = '';
            for (final a in state.accounts) {
              if (a.account.uid == tx.accountUid) {
                txCurrency = a.account.currency;
                accountName = a.account.name;
                break;
              }
            }
            Category? cat;
            for (final c in state.categories) {
              if (c.uid == tx.categoryUid) {
                cat = c;
                break;
              }
            }

            final title = tx.payee.isNotEmpty
                ? tx.payee
                : (tx.note.isNotEmpty ? tx.note : (cat?.name ?? 'Transaction'));
            final subtitleParts = <String>[
              if (accountName.isNotEmpty) accountName,
              AppDateUtils.formatShortDate(tx.dateUtc),
            ];

            return Column(
              children: <Widget>[
                InkWell(
                  onTap: () => context.go(AppRoutes.transactions),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.ms,
                    ),
                    child: Row(
                      children: <Widget>[
                        CategoryAvatar(
                          iconName: cat?.iconName ?? 'receipt_long',
                          colorValue: cat?.colorValue,
                          size: AppDimens.avatarMd,
                        ),
                        const SizedBox(width: AppSpacing.ms),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall,
                              ),
                              Text(
                                subtitleParts.join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        AmountText(
                          amountMinor: tx.amountMinor,
                          currencyCode: txCurrency,
                          type: tx.type,
                          showSign: true,
                          hide: state.hideBalances,
                        ),
                      ],
                    ),
                  ),
                ),
                if (idx < list.length - 1) const Divider(height: 1),
              ],
            );
          }),
        ),
      ),
    );
  }
}
