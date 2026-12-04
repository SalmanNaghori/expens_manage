import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Search bar and compact filter chips (Type, Account, Category, Date, Clear)
/// for the Activity screen.
class ActivityFilterHeader extends StatelessWidget {
  /// Creates an [ActivityFilterHeader].
  const ActivityFilterHeader({
    super.key,
    required this.searchController,
    required this.state,
    required this.onPickDateRange,
  });

  final TextEditingController searchController;
  final TransactionsSuccess state;
  final VoidCallback onPickDateRange;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TransactionsCubit>();
    final filter = state.filter;
    final scheme = Theme.of(context).colorScheme;

    String accountLabel = 'Account';
    if (filter.accountUid != null) {
      for (final a in state.accounts) {
        if (a.uid == filter.accountUid) {
          accountLabel = a.name;
          break;
        }
      }
    }

    String categoryLabel = 'Category';
    if (filter.categoryUid != null) {
      for (final c in state.categories) {
        if (c.uid == filter.categoryUid) {
          categoryLabel = c.name;
          break;
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        children: <Widget>[
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: AppStrings.searchTransactionsHint,
              fillColor: scheme.surfaceContainerLow,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: filter.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        searchController.clear();
                        cubit.updateFilter(filter.copyWith(searchQuery: ''));
                      },
                    )
                  : null,
              isDense: true,
            ),
            onChanged: (String value) {
              cubit.updateFilter(filter.copyWith(searchQuery: value));
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: AppDimens.chipHeight,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: <Widget>[
                _TypeChip(
                  label: AppStrings.expenseLabel,
                  selected: filter.type == TransactionType.expense,
                  onSelected: (bool selected) {
                    HapticFeedback.selectionClick();
                    cubit.updateFilter(
                      filter.copyWith(
                        type: TransactionType.expense,
                        clearType: !selected,
                      ),
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
                _TypeChip(
                  label: AppStrings.incomeLabel,
                  selected: filter.type == TransactionType.income,
                  onSelected: (bool selected) {
                    HapticFeedback.selectionClick();
                    cubit.updateFilter(
                      filter.copyWith(
                        type: TransactionType.income,
                        clearType: !selected,
                      ),
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
                _TypeChip(
                  label: AppStrings.transferLabel,
                  selected: filter.type == TransactionType.transfer,
                  onSelected: (bool selected) {
                    HapticFeedback.selectionClick();
                    cubit.updateFilter(
                      filter.copyWith(
                        type: TransactionType.transfer,
                        clearType: !selected,
                      ),
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
                PopupMenuButton<String?>(
                  tooltip: 'Filter by account',
                  onSelected: (String? uid) {
                    HapticFeedback.selectionClick();
                    cubit.updateFilter(
                      filter.copyWith(
                        accountUid: uid,
                        clearAccount: uid == null,
                      ),
                    );
                  },
                  itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String?>>[
                    const PopupMenuItem<String?>(
                      value: null,
                      child: Text('All accounts'),
                    ),
                    ...state.accounts.map(
                      (Account a) => PopupMenuItem<String?>(
                        value: a.uid,
                        child: Text(a.name),
                      ),
                    ),
                  ],
                  child: IgnorePointer(
                    child: FilterChip(
                      avatar: Icon(
                        Icons.account_balance_wallet_outlined,
                        size: AppDimens.iconSm,
                        color: filter.accountUid != null
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                      label: Text(accountLabel),
                      selected: filter.accountUid != null,
                      onSelected: (_) {},
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                PopupMenuButton<String?>(
                  tooltip: 'Filter by category',
                  onSelected: (String? uid) {
                    HapticFeedback.selectionClick();
                    cubit.updateFilter(
                      filter.copyWith(
                        categoryUid: uid,
                        clearCategory: uid == null,
                      ),
                    );
                  },
                  itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String?>>[
                    const PopupMenuItem<String?>(
                      value: null,
                      child: Text('All categories'),
                    ),
                    ...state.categories.map(
                      (Category c) => PopupMenuItem<String?>(
                        value: c.uid,
                        child: Text(c.name),
                      ),
                    ),
                  ],
                  child: IgnorePointer(
                    child: FilterChip(
                      avatar: Icon(
                        Icons.category_outlined,
                        size: AppDimens.iconSm,
                        color: filter.categoryUid != null
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                      label: Text(categoryLabel),
                      selected: filter.categoryUid != null,
                      onSelected: (_) {},
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                ActionChip(
                  avatar: const Icon(
                    Icons.date_range_rounded,
                    size: AppDimens.iconSm,
                  ),
                  label: Text(
                    filter.startDateUtc == null
                        ? AppStrings.dateLabel
                        : '${AppDateUtils.formatShortDate(filter.startDateUtc!)} – '
                              '${AppDateUtils.formatShortDate(filter.endDateUtc ?? filter.startDateUtc!)}',
                  ),
                  onPressed: onPickDateRange,
                ),
                if (filter.tagUid != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  FilterChip(
                    avatar: Icon(
                      Icons.label_outline_rounded,
                      size: AppDimens.iconSm,
                      color: scheme.onPrimaryContainer,
                    ),
                    label: const Text('Tag active'),
                    selected: true,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      cubit.updateFilter(filter.copyWith(clearTag: true));
                    },
                  ),
                ],
                if (filter.hasActiveFilters) ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  ActionChip(
                    label: const Text(AppStrings.filterClear),
                    onPressed: () {
                      searchController.clear();
                      cubit.clearFilters();
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
        ),
      ),
      selected: selected,
      onSelected: onSelected,
    );
  }
}
