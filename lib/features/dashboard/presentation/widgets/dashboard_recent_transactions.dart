import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/presentation/widgets/account_card.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_cubit.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:expens_manage/features/transactions/presentation/screens/add_transaction_screen.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/transaction_detail_sheet.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Grouped card displaying recent transactions on the Home Dashboard.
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
        radius: AppDimens.categoryTileRadius,
        padding: EdgeInsets.zero,
        child: Column(
          children: List<Widget>.generate(list.length, (int idx) {
            final tx = list[idx];
            String txCurrency = state.displayCurrency;
            Account? account;
            for (final a in state.accounts) {
              if (a.account.uid == tx.accountUid) {
                txCurrency = a.account.currency;
                account = a.account;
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

            final l10n = context.l10n;
            final locale = Localizations.localeOf(context).languageCode;
            final title = tx.payee.isNotEmpty
                ? tx.payee
                : (tx.note.isNotEmpty
                      ? tx.note
                      : (cat?.name ?? l10n.transactionTitle));
            final accountName = account?.name ?? '';
            final formattedDate = AppDateUtils.formatRelativeDateWithTime(
              tx.dateUtc,
              locale: locale,
              todayLabel: l10n.todayLabel,
              yesterdayLabel: l10n.yesterdayLabel,
            );
            final subtitleStr =
                '${accountName.isNotEmpty ? '$accountName · ' : ''}$formattedDate';
            final accountColor = account == null
                ? scheme.primary
                : AppColors.resolveColor(
                    account.colorValue,
                    fallback: scheme.primary,
                  );

            return Column(
              children: <Widget>[
                InkWell(
                  onTap: () async {
                    await TransactionDetailSheet.show(
                      context,
                      transaction: tx,
                      currencyCode: txCurrency,
                      account: account,
                      category: cat,
                      onEdit: () async {
                        final saved = await context.push<bool>(
                          AppRoutes.addTransaction,
                          extra: AddTransactionArgs(
                            accounts: state.accounts
                                .map((a) => a.account)
                                .toList(),
                            categories: state.categories,
                            existing: tx,
                          ),
                        );
                        if (saved == true && context.mounted) {
                          await context.read<DashboardCubit>().load();
                        }
                      },
                      onDelete: () async {
                        final repo = sl<TransactionRepository>();
                        await repo.delete(tx.uid);
                        if (context.mounted) {
                          await context.read<DashboardCubit>().load();
                        }
                      },
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      children: <Widget>[
                        CategoryAvatar(
                          iconName: cat?.iconName ?? 'receipt_long',
                          colorValue: cat?.colorValue,
                          size: 48.0,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: <Widget>[
                                  if (account != null) ...<Widget>[
                                    Icon(
                                      AccountCard.accountIcon(account.type),
                                      size: 14,
                                      color: accountColor,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Expanded(
                                    child: Text(
                                      subtitleStr,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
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
