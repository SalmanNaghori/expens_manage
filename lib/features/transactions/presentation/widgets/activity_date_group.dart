import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Sticky date header and a single grouped warm [AppCard] containing all
/// transactions for that day separated by 1px hairline dividers.
class ActivityDateGroup extends StatelessWidget {
  /// Creates an [ActivityDateGroup].
  const ActivityDateGroup({
    super.key,
    required this.group,
    required this.defaultCurrency,
    required this.accountsByUid,
    required this.categoriesByUid,
    required this.selectedUids,
    required this.isMultiSelect,
    required this.onTapTransaction,
    required this.onEditTransaction,
    required this.onDeleteTransaction,
  });

  final TransactionDayGroup group;
  final String defaultCurrency;
  final Map<String, Account> accountsByUid;
  final Map<String, Category> categoriesByUid;
  final Set<String> selectedUids;
  final bool isMultiSelect;
  final ValueChanged<TransactionEntry> onTapTransaction;
  final ValueChanged<TransactionEntry> onEditTransaction;
  final ValueChanged<TransactionEntry> onDeleteTransaction;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return SliverMainAxisGroup(
      slivers: <Widget>[
        SliverPersistentHeader(
          pinned: true,
          delegate: _StickyDateHeaderDelegate(
            dateLabel: AppDateUtils.formatShortDate(group.dayLocal),
            netLabel: CurrencyFormatter.format(
              group.netMinor,
              currencyCode: defaultCurrency,
            ),
            netColor: group.netMinor >= 0
                ? appColors.income
                : appColors.expense,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: List<Widget>.generate(group.transactions.length, (
                  int idx,
                ) {
                  final tx = group.transactions[idx];
                  final account = accountsByUid[tx.accountUid];
                  final category = categoriesByUid[tx.categoryUid];
                  final selected = selectedUids.contains(tx.uid);

                  return Column(
                    children: <Widget>[
                      Dismissible(
                        key: ValueKey<String>(tx.uid),
                        resizeDuration: disableAnimations
                            ? AppDurations.zero
                            : AppDurations.fast,
                        background: Container(
                          color: scheme.surfaceContainer,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: AppSpacing.md),
                          child: Icon(
                            Icons.edit_rounded,
                            color: scheme.onSurface,
                          ),
                        ),
                        secondaryBackground: Container(
                          color: appColors.expense.withValues(alpha: 0.16),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: AppSpacing.md),
                          child: Icon(
                            Icons.delete_rounded,
                            color: appColors.expense,
                          ),
                        ),
                        confirmDismiss: (DismissDirection direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            onEditTransaction(tx);
                            return false;
                          }
                          await HapticFeedback.mediumImpact();
                          return true;
                        },
                        onDismissed: (_) => onDeleteTransaction(tx),
                        child: _TransactionRow(
                          transaction: tx,
                          account: account,
                          category: category,
                          currencyCode: account?.currency ?? defaultCurrency,
                          selected: selected,
                          onTap: () {
                            if (isMultiSelect) {
                              HapticFeedback.selectionClick();
                              context.read<TransactionsCubit>().toggleSelection(
                                tx.uid,
                              );
                            } else {
                              onTapTransaction(tx);
                            }
                          },
                          onLongPress: () {
                            HapticFeedback.mediumImpact();
                            context.read<TransactionsCubit>().toggleSelection(
                              tx.uid,
                            );
                          },
                        ),
                      ),
                      if (idx < group.transactions.length - 1)
                        const Divider(height: 1),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.transaction,
    required this.account,
    required this.category,
    required this.currencyCode,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final TransactionEntry transaction;
  final Account? account;
  final Category? category;
  final String currencyCode;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final title = transaction.payee.isNotEmpty
        ? transaction.payee
        : (category?.name ??
              (transaction.type == TransactionType.transfer
                  ? l10n.transferLabel
                  : l10n.transactionTitle));

    final subtitleParts = <String>[
      if (account != null && account!.name.isNotEmpty) account!.name,
      AppDateUtils.formatRelativeDateWithTime(
        transaction.dateUtc,
        locale: locale,
        todayLabel: l10n.todayLabel,
        yesterdayLabel: l10n.yesterdayLabel,
      ),
      if (category != null && transaction.payee.isNotEmpty) category!.name,
      if (transaction.note.isNotEmpty) transaction.note,
    ];

    return Material(
      color: selected ? scheme.surfaceContainerHigh : scheme.surface,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: <Widget>[
              if (selected)
                CircleAvatar(
                  radius: 26,
                  backgroundColor: scheme.primary,
                  child: Icon(
                    Icons.check_rounded,
                    color: scheme.onPrimary,
                    size: AppDimens.iconMd,
                  ),
                )
              else
                CategoryAvatar(
                  iconName: transaction.type == TransactionType.transfer
                      ? 'transfer'
                      : (category?.iconName ?? 'category'),
                  colorValue: category?.colorValue,
                  size: 52.0,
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
                    if (subtitleParts.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        subtitleParts.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AmountText(
                amountMinor: transaction.amountMinor,
                currencyCode: currencyCode,
                type: transaction.type,
                showSign: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StickyDateHeaderDelegate extends SliverPersistentHeaderDelegate {
  _StickyDateHeaderDelegate({
    required this.dateLabel,
    required this.netLabel,
    required this.netColor,
  });

  final String dateLabel;
  final String netLabel;
  final Color netColor;

  @override
  double get minExtent => AppDimens.stickyHeaderHeight;

  @override
  double get maxExtent => AppDimens.stickyHeaderHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      color: scheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      alignment: Alignment.center,
      child: Row(
        children: <Widget>[
          Text(
            dateLabel,
            style: textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Text(
            netLabel,
            style: textTheme.labelMedium?.copyWith(
              color: netColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyDateHeaderDelegate oldDelegate) {
    return oldDelegate.dateLabel != dateLabel ||
        oldDelegate.netLabel != netLabel ||
        oldDelegate.netColor != netColor;
  }
}
