import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:expens_manage/features/transactions/presentation/screens/add_transaction_screen.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/activity_date_group.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/activity_filter_header.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/transaction_detail_sheet.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Activity screen with refined search, Type/Account/Category/Date filters,
/// date-grouped warm ledger cards, swipe edit/delete with undo, detail sheet,
/// and multi-select bulk actions.
class TransactionsScreen extends StatefulWidget {
  /// Creates a [TransactionsScreen].
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openQuickAdd(
    TransactionsSuccess state, {
    TransactionEntry? existing,
  }) async {
    final cubit = context.read<TransactionsCubit>();
    final saved = await context.push<bool>(
      AppRoutes.addTransaction,
      extra: AddTransactionArgs(
        accounts: state.accounts,
        categories: state.categories,
        existing: existing,
      ),
    );
    if (saved == true && mounted) {
      await cubit.load();
    }
  }

  Future<void> _pickDateRange(TransactionsSuccess state) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (range != null && mounted) {
      await context.read<TransactionsCubit>().updateFilter(
        state.filter.copyWith(
          startDateUtc: range.start.toUtc(),
          endDateUtc: range.end.toUtc(),
        ),
      );
    }
  }

  Future<void> _deleteWithUndo(TransactionEntry tx) async {
    final cubit = context.read<TransactionsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final partner = await cubit.deleteWithUndo(tx);
    if (!mounted) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(AppStrings.transactionDeleted),
          action: SnackBarAction(
            label: AppStrings.undoLabel,
            onPressed: () => cubit.undoDelete(tx, partner: partner),
          ),
        ),
      );
  }

  Future<void> _showBulkCategoryPicker(TransactionsSuccess state) async {
    final selectedCategoryUid = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return SimpleDialog(
          title: const Text(AppStrings.changeCategoryLabel),
          children: state.categories
              .map(
                (Category c) => SimpleDialogOption(
                  onPressed: () => Navigator.of(dialogContext).pop(c.uid),
                  child: Row(
                    children: <Widget>[
                      CategoryAvatar(
                        iconName: c.iconName,
                        colorValue: c.colorValue,
                        size: AppDimens.avatarMd,
                      ),
                      const SizedBox(width: AppSpacing.ms),
                      Text(c.name),
                    ],
                  ),
                ),
              )
              .toList(),
        );
      },
    );
    if (selectedCategoryUid != null && mounted) {
      await context.read<TransactionsCubit>().bulkUpdateCategory(
        selectedCategoryUid,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultCurrency = context
        .watch<CurrencyCubit>()
        .state
        .defaultCurrency;

    return BlocBuilder<TransactionsCubit, TransactionsState>(
      builder: (BuildContext context, TransactionsState state) {
        final isMultiSelect =
            state is TransactionsSuccess && state.isMultiSelect;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isMultiSelect
                  ? '${state.selectedUids.length} selected'
                  : AppStrings.tabActivity,
            ),
            leading: isMultiSelect
                ? IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () =>
                        context.read<TransactionsCubit>().clearSelection(),
                  )
                : null,
            actions: isMultiSelect
                ? <Widget>[
                    IconButton(
                      tooltip: AppStrings.changeCategoryLabel,
                      icon: const Icon(Icons.label_outline_rounded),
                      onPressed: () => _showBulkCategoryPicker(state),
                    ),
                    IconButton(
                      tooltip: AppStrings.deleteLabel,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        context.read<TransactionsCubit>().bulkDeleteSelected();
                      },
                    ),
                  ]
                : <Widget>[
                    if (state is TransactionsSuccess)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: IconButton.filledTonal(
                          tooltip: AppStrings.addTransaction,
                          icon: const Icon(Icons.add_rounded),
                          onPressed: () => _openQuickAdd(state),
                        ),
                      ),
                  ],
          ),
          body: switch (state) {
            TransactionsInitial() || TransactionsLoading() =>
              const ShimmerLoader(itemCount: 6, showHeroCard: false),
            TransactionsError(:final message) => EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load transactions',
              subtitle: message,
              actionLabel: AppStrings.retryLabel,
              onAction: () => context.read<TransactionsCubit>().load(),
            ),
            TransactionsSuccess() => Column(
              children: <Widget>[
                ActivityFilterHeader(
                  searchController: _searchController,
                  state: state,
                  onPickDateRange: () => _pickDateRange(state),
                ),
                Expanded(
                  child: state.groups.isEmpty
                      ? EmptyState(
                          icon: Icons.receipt_long_rounded,
                          title: AppStrings.noTransactionsTitle,
                          subtitle: AppStrings.noTransactionsSubtitle,
                          actionLabel: AppStrings.addTransaction,
                          onAction: () => _openQuickAdd(state),
                        )
                      : _buildList(context, state, defaultCurrency),
                ),
              ],
            ),
          },
        );
      },
    );
  }

  Widget _buildList(
    BuildContext context,
    TransactionsSuccess state,
    String defaultCurrency,
  ) {
    final accountsByUid = <String, Account>{
      for (final a in state.accounts) a.uid: a,
    };
    final categoriesByUid = <String, Category>{
      for (final c in state.categories) c.uid: c,
    };

    return RefreshIndicator(
      onRefresh: () => context.read<TransactionsCubit>().load(),
      child: CustomScrollView(
        slivers: <Widget>[
          for (final group in state.groups)
            ActivityDateGroup(
              group: group,
              defaultCurrency: defaultCurrency,
              accountsByUid: accountsByUid,
              categoriesByUid: categoriesByUid,
              selectedUids: state.selectedUids,
              isMultiSelect: state.isMultiSelect,
              onEditTransaction: (TransactionEntry tx) =>
                  _openQuickAdd(state, existing: tx),
              onDeleteTransaction: _deleteWithUndo,
              onTapTransaction: (TransactionEntry tx) {
                final account = accountsByUid[tx.accountUid];
                final toAccount = tx.toAccountUid == null
                    ? null
                    : accountsByUid[tx.toAccountUid!];
                final category = categoriesByUid[tx.categoryUid];
                TransactionDetailSheet.show(
                  context,
                  transaction: tx,
                  currencyCode: account?.currency ?? defaultCurrency,
                  account: account,
                  toAccount: toAccount,
                  category: category,
                  onEdit: () => _openQuickAdd(state, existing: tx),
                  onDelete: () => _deleteWithUndo(tx),
                );
              },
            ),
          SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.shellBottomClearance(context)),
          ),
        ],
      ),
    );
  }
}
