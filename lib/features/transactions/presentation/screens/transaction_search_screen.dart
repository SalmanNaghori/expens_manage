import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/usecases/transaction_filter.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/transaction_detail_sheet.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/transaction_filter_sheet.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Dedicated Transaction Search and Filter screen for Tab 4.
class TransactionSearchScreen extends StatefulWidget {
  /// Creates a [TransactionSearchScreen].
  const TransactionSearchScreen({super.key});

  @override
  State<TransactionSearchScreen> createState() =>
      _TransactionSearchScreenState();
}

class _TransactionSearchScreenState extends State<TransactionSearchScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    final cubit = context.read<TransactionsCubit>();
    final current = cubit.state;
    if (current is TransactionsSuccess) {
      cubit.updateFilter(current.filter.copyWith(searchQuery: query));
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  Future<void> _openFilterSheet(
    BuildContext context,
    TransactionsSuccess state,
  ) async {
    await TransactionFilterSheet.show(context);
  }

  Future<void> _openSortSheet(
    BuildContext context,
    TransactionsSuccess state,
  ) async {
    final cubit = context.read<TransactionsCubit>();
    final result = await showModalBottomSheet<TransactionSortOption>(
      context: context,
      useRootNavigator: true,
      builder: (BuildContext sheetCtx) {
        final scheme = Theme.of(sheetCtx).colorScheme;
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Sort Transactions',
                style: Theme.of(sheetCtx).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              ...TransactionSortOption.values.map((TransactionSortOption opt) {
                final selected = opt == state.filter.sortOption;
                return ListTile(
                  title: Text(opt.label),
                  trailing: selected
                      ? Icon(Icons.check_rounded, color: scheme.primary)
                      : null,
                  onTap: () => Navigator.of(sheetCtx).pop(opt),
                );
              }),
            ],
          ),
        );
      },
    );

    if (result != null) {
      await cubit.updateFilter(state.filter.copyWith(sortOption: result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AppScaffold(
      appBar: AppBar(title: const Text('Search & Filter')),
      body: BlocBuilder<TransactionsCubit, TransactionsState>(
        builder: (BuildContext context, TransactionsState state) {
          return switch (state) {
            TransactionsInitial() ||
            TransactionsLoading() => const ShimmerLoader(itemCount: 5),
            TransactionsError(:final message) => EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Could not search transactions',
              subtitle: message,
              actionLabel: 'Retry',
              onAction: () => context.read<TransactionsCubit>().load(),
            ),
            TransactionsSuccess() => Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search title, notes, or amount...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: _clearSearch,
                                  )
                                : null,
                            isDense: true,
                          ),
                          onChanged: _onSearchChanged,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Stack(
                        children: <Widget>[
                          IconButton.outlined(
                            tooltip: 'Filters',
                            icon: const Icon(Icons.tune_rounded),
                            onPressed: () => _openFilterSheet(context, state),
                          ),
                          if (state.filter.activeFilterCount > 0)
                            Positioned(
                              right: 2,
                              top: 2,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${state.filter.activeFilterCount}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: scheme.onPrimary,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      IconButton.outlined(
                        tooltip: 'Sort',
                        icon: const Icon(Icons.sort_rounded),
                        onPressed: () => _openSortSheet(context, state),
                      ),
                    ],
                  ),
                ),
                if (state.filter.hasActiveFilters)
                  _ActiveFilterChips(
                    filter: state.filter,
                    accounts: state.accounts,
                    categories: state.categories,
                    onClearAll: () =>
                        context.read<TransactionsCubit>().clearFilters(),
                    onRemove: (TransactionFilter nextFilter) => context
                        .read<TransactionsCubit>()
                        .updateFilter(nextFilter),
                  ),
                Expanded(
                  child: state.allTransactions.isEmpty
                      ? (state.filter.hasActiveFilters
                            ? EmptyState(
                                icon: Icons.search_off_rounded,
                                title: 'No matching transactions',
                                subtitle:
                                    'Try loosening your search keywords or active filters.',
                                actionLabel: 'Clear filters',
                                onAction: () {
                                  _searchController.clear();
                                  context
                                      .read<TransactionsCubit>()
                                      .clearFilters();
                                },
                              )
                            : const EmptyState(
                                icon: Icons.receipt_long_outlined,
                                title: 'No transactions yet',
                                subtitle:
                                    'Tap + to add your first transaction.',
                              ))
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.xs,
                            AppSpacing.md,
                            AppSpacing.shellBottomClearance(context),
                          ),
                          itemCount: state.allTransactions.length,
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(height: AppSpacing.xs),
                          itemBuilder: (BuildContext context, int index) {
                            final tx = state.allTransactions[index];
                            Account? account;
                            for (final a in state.accounts) {
                              if (a.uid == tx.accountUid) {
                                account = a;
                                break;
                              }
                            }
                            Category? category;
                            for (final c in state.categories) {
                              if (c.uid == tx.categoryUid) {
                                category = c;
                                break;
                              }
                            }

                            return _SearchResultTile(
                              transaction: tx,
                              account: account,
                              category: category,
                              onTap: () async {
                                await TransactionDetailSheet.show(
                                  context,
                                  transaction: tx,
                                  currencyCode: account?.currency ?? 'INR',
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          };
        },
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({
    required this.transaction,
    required this.account,
    required this.category,
    required this.onTap,
  });

  final TransactionEntry transaction;
  final Account? account;
  final Category? category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final title = transaction.payee.isEmpty
        ? (category?.name ?? 'Transaction')
        : transaction.payee;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          CategoryAvatar(
            iconName: category?.iconName ?? 'category',
            colorValue: category?.colorValue,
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
                Text(
                  '${account?.name ?? context.l10n.accountSectionLabel} · ${AppDateUtils.formatRelativeDateWithTime(transaction.dateUtc, locale: Localizations.localeOf(context).languageCode, todayLabel: context.l10n.todayLabel, yesterdayLabel: context.l10n.yesterdayLabel)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          AmountText(
            amountMinor: transaction.amountMinor,
            currencyCode: account?.currency ?? 'INR',
            type: transaction.type,
          ),
        ],
      ),
    );
  }
}

class _ActiveFilterChips extends StatelessWidget {
  const _ActiveFilterChips({
    required this.filter,
    required this.accounts,
    required this.categories,
    required this.onClearAll,
    required this.onRemove,
  });

  final TransactionFilter filter;
  final List<Account> accounts;
  final List<Category> categories;
  final VoidCallback onClearAll;
  final ValueChanged<TransactionFilter> onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          ActionChip(
            label: const Text('Clear All'),
            avatar: const Icon(Icons.close_rounded, size: 14),
            onPressed: onClearAll,
          ),
          const SizedBox(width: AppSpacing.xs),
          if (filter.datePreset != DateRangePreset.all)
            Chip(
              label: Text(filter.datePreset.label),
              onDeleted: () =>
                  onRemove(filter.copyWith(datePreset: DateRangePreset.all)),
            ),
          if (filter.type != null) ...<Widget>[
            const SizedBox(width: AppSpacing.xs),
            Chip(
              label: Text(filter.type!.name.toUpperCase()),
              onDeleted: () => onRemove(filter.copyWith(clearType: true)),
            ),
          ],
          if (filter.accountUids.isNotEmpty) ...<Widget>[
            const SizedBox(width: AppSpacing.xs),
            Chip(
              label: Text('${filter.accountUids.length} Account(s)'),
              onDeleted: () =>
                  onRemove(filter.copyWith(accountUids: const <String>{})),
            ),
          ],
          if (filter.categoryUids.isNotEmpty) ...<Widget>[
            const SizedBox(width: AppSpacing.xs),
            Chip(
              label: Text('${filter.categoryUids.length} Category(s)'),
              onDeleted: () =>
                  onRemove(filter.copyWith(categoryUids: const <String>{})),
            ),
          ],
          if (filter.minAmountMinor != null ||
              filter.maxAmountMinor != null) ...<Widget>[
            const SizedBox(width: AppSpacing.xs),
            Chip(
              label: const Text('Amount range'),
              onDeleted: () =>
                  onRemove(filter.copyWith(clearAmountRange: true)),
            ),
          ],
        ],
      ),
    );
  }
}

class _SearchFilterSheet extends StatefulWidget {
  const _SearchFilterSheet({
    required this.initialFilter,
    required this.accounts,
    required this.categories,
  });

  final TransactionFilter initialFilter;
  final List<Account> accounts;
  final List<Category> categories;

  @override
  State<_SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterStateData {
  const _SearchFilterStateData({
    required this.datePreset,
    this.type,
    required this.accountUids,
    required this.categoryUids,
  });

  final DateRangePreset datePreset;
  final TransactionType? type;
  final Set<String> accountUids;
  final Set<String> categoryUids;

  _SearchFilterStateData copyWith({
    DateRangePreset? datePreset,
    TransactionType? type,
    bool clearType = false,
    Set<String>? accountUids,
    Set<String>? categoryUids,
  }) {
    return _SearchFilterStateData(
      datePreset: datePreset ?? this.datePreset,
      type: clearType ? null : (type ?? this.type),
      accountUids: accountUids ?? this.accountUids,
      categoryUids: categoryUids ?? this.categoryUids,
    );
  }
}

class _SearchFilterSheetState extends State<_SearchFilterSheet> {
  late final ValueNotifier<_SearchFilterStateData> _filterNotifier;
  late final TextEditingController _minAmountController;
  late final TextEditingController _maxAmountController;

  @override
  void initState() {
    super.initState();
    final f = widget.initialFilter;
    _filterNotifier = ValueNotifier<_SearchFilterStateData>(
      _SearchFilterStateData(
        datePreset: f.datePreset,
        type: f.type,
        accountUids: Set<String>.from(f.accountUids),
        categoryUids: Set<String>.from(f.categoryUids),
      ),
    );
    _minAmountController = TextEditingController(
      text: f.minAmountMinor == null
          ? ''
          : MoneyUtils.toDecimalString(f.minAmountMinor!),
    );
    _maxAmountController = TextEditingController(
      text: f.maxAmountMinor == null
          ? ''
          : MoneyUtils.toDecimalString(f.maxAmountMinor!),
    );
  }

  @override
  void dispose() {
    _filterNotifier.dispose();
    _minAmountController.dispose();
    _maxAmountController.dispose();
    super.dispose();
  }

  void _apply() {
    int? minMinor;
    int? maxMinor;

    try {
      if (_minAmountController.text.trim().isNotEmpty) {
        minMinor = MoneyUtils.parseToMinorUnits(
          _minAmountController.text.trim(),
        );
      }
      if (_maxAmountController.text.trim().isNotEmpty) {
        maxMinor = MoneyUtils.parseToMinorUnits(
          _maxAmountController.text.trim(),
        );
      }
    } catch (_) {}

    final current = _filterNotifier.value;
    final updated = widget.initialFilter.copyWith(
      datePreset: current.datePreset,
      type: current.type,
      clearType: current.type == null,
      accountUids: current.accountUids,
      categoryUids: current.categoryUids,
      minAmountMinor: minMinor,
      maxAmountMinor: maxMinor,
      clearAmountRange: minMinor == null && maxMinor == null,
    );

    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ValueListenableBuilder<_SearchFilterStateData>(
      valueListenable: _filterNotifier,
      builder: (BuildContext context, _SearchFilterStateData filter, _) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sheetBottomPadding(context),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Filter Transactions', style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              Text('Date Range', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: DateRangePreset.values.map((DateRangePreset preset) {
                  return ChoiceChip(
                    label: Text(preset.label),
                    selected: filter.datePreset == preset,
                    onSelected: (_) => _filterNotifier.value = filter.copyWith(
                      datePreset: preset,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Transaction Type', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                children: <Widget>[
                  ChoiceChip(
                    label: const Text('All'),
                    selected: filter.type == null,
                    onSelected: (_) => _filterNotifier.value = filter.copyWith(
                      clearType: true,
                    ),
                  ),
                  ...TransactionType.values.map((TransactionType t) {
                    return ChoiceChip(
                      label: Text(t.name.toUpperCase()),
                      selected: filter.type == t,
                      onSelected: (_) =>
                          _filterNotifier.value = filter.copyWith(type: t),
                    );
                  }),
                ],
              ),
              if (widget.accounts.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Text('Accounts', style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: widget.accounts.map((Account acc) {
                    final selected = filter.accountUids.contains(acc.uid);
                    return FilterChip(
                      label: Text(acc.name),
                      selected: selected,
                      onSelected: (bool on) {
                        final next = Set<String>.from(filter.accountUids);
                        if (on) {
                          next.add(acc.uid);
                        } else {
                          next.remove(acc.uid);
                        }
                        _filterNotifier.value = filter.copyWith(
                          accountUids: next,
                        );
                      },
                    );
                  }).toList(),
                ),
              ],
              if (widget.categories.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Text('Categories', style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: widget.categories.map((Category cat) {
                    final selected = filter.categoryUids.contains(cat.uid);
                    return FilterChip(
                      label: Text(cat.name),
                      selected: selected,
                      onSelected: (bool on) {
                        final next = Set<String>.from(filter.categoryUids);
                        if (on) {
                          next.add(cat.uid);
                        } else {
                          next.remove(cat.uid);
                        }
                        _filterNotifier.value = filter.copyWith(
                          categoryUids: next,
                        );
                      },
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Text('Amount Range', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _minAmountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Min Amount',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: _maxAmountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Max Amount',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: _apply,
                child: const Text('Apply Filters'),
              ),
            ],
          ),
        );
      },
    );
  }
}
