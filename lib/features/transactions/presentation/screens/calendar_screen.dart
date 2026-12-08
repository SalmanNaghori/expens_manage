import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:expens_manage/features/transactions/presentation/screens/add_transaction_screen.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/activity_date_group.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/daily_transaction_calendar.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/transaction_detail_sheet.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Dedicated Calendar screen displaying daily activity totals, monthly summary
/// (Income, Expense, Net), and day-filtered transactions list.
class CalendarScreen extends StatefulWidget {
  /// Creates a [CalendarScreen].
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();

  Future<void> _openQuickAdd(
    TransactionsSuccess state, {
    TransactionEntry? existing,
    DateTime? date,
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

  @override
  Widget build(BuildContext context) {
    final defaultCurrency = context
        .watch<CurrencyCubit>()
        .state
        .defaultCurrency;
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<TransactionsCubit, TransactionsState>(
      builder: (BuildContext context, TransactionsState state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Calendar'),
            leading: Navigator.of(context).canPop()
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                : null,
            actions: <Widget>[
              if (state is TransactionsSuccess)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: TextButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      context.push(AppRoutes.transactions);
                    },
                    child: Text(
                      'See all',
                      style: TextStyle(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          floatingActionButton: state is TransactionsSuccess
              ? FloatingActionButton(
                  onPressed: () => _openQuickAdd(state, date: _selectedDate),
                  tooltip: AppStrings.addTransaction,
                  child: const Icon(Icons.add_rounded),
                )
              : null,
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
            TransactionsSuccess() => _buildCalendarBody(
              context,
              state,
              defaultCurrency,
            ),
          },
        );
      },
    );
  }

  Widget _buildCalendarBody(
    BuildContext context,
    TransactionsSuccess state,
    String defaultCurrency,
  ) {
    final selectedDateStr = DateFormat('EEEE, MMMM d').format(_selectedDate);

    final filteredGroups = state.groups.where((g) {
      return g.dayLocal.year == _selectedDate.year &&
          g.dayLocal.month == _selectedDate.month &&
          g.dayLocal.day == _selectedDate.day;
    }).toList();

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
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: DailyTransactionCalendar(
                transactions: state.allTransactions,
                currencyCode: defaultCurrency,
                selectedDate: _selectedDate,
                onDateSelected: (DateTime date) {
                  setState(() {
                    _selectedDate = date;
                  });
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Text(
                selectedDateStr,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          if (filteredGroups.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: AppCard(
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No transactions found',
                    subtitle: 'No transactions for this day',
                  ),
                ),
              ),
            )
          else
            ...<Widget>[
              for (final group in filteredGroups)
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
            ],
          SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.shellBottomClearance(context)),
          ),
        ],
      ),
    );
  }
}
