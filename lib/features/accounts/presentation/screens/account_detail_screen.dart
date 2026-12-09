import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_cubit.dart';
import 'package:expens_manage/features/accounts/presentation/widgets/account_card.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/transaction_detail_sheet.dart';
import 'package:expens_manage/features/trash/data/services/trash_service.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Screen displaying account details, total income, total expenses, and
/// account-specific transaction history.
class AccountDetailScreen extends StatefulWidget {
  /// Creates an [AccountDetailScreen].
  const AccountDetailScreen({super.key, required this.accountUid});

  /// Unique identifier of the target account.
  final String accountUid;

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailData {
  const _AccountDetailData({
    this.account,
    this.transactions = const <TransactionEntry>[],
    this.categories = const <Category>[],
    this.balanceMinor = 0,
    this.totalIncomeMinor = 0,
    this.totalExpenseMinor = 0,
    this.loading = true,
  });

  final Account? account;
  final List<TransactionEntry> transactions;
  final List<Category> categories;
  final int balanceMinor;
  final int totalIncomeMinor;
  final int totalExpenseMinor;
  final bool loading;

  _AccountDetailData copyWith({
    Account? account,
    List<TransactionEntry>? transactions,
    List<Category>? categories,
    int? balanceMinor,
    int? totalIncomeMinor,
    int? totalExpenseMinor,
    bool? loading,
  }) {
    return _AccountDetailData(
      account: account ?? this.account,
      transactions: transactions ?? this.transactions,
      categories: categories ?? this.categories,
      balanceMinor: balanceMinor ?? this.balanceMinor,
      totalIncomeMinor: totalIncomeMinor ?? this.totalIncomeMinor,
      totalExpenseMinor: totalExpenseMinor ?? this.totalExpenseMinor,
      loading: loading ?? this.loading,
    );
  }
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  final ValueNotifier<_AccountDetailData> _dataNotifier =
      ValueNotifier<_AccountDetailData>(const _AccountDetailData());

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _dataNotifier.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    _dataNotifier.value = _dataNotifier.value.copyWith(loading: true);
    final accountRepo = sl<AccountRepository>();
    final txRepo = sl<TransactionRepository>();
    final catRepo = sl<CategoryRepository>();

    final acc = await accountRepo.getByUid(widget.accountUid);
    final allTxs = await txRepo.getAll();
    final allCats = await catRepo.getAll();

    if (acc == null) {
      if (mounted) {
        _dataNotifier.value = _dataNotifier.value.copyWith(loading: false);
      }
      return;
    }

    final accTxs = allTxs.where((tx) {
      if (tx.isDeleted) return false;
      return tx.accountUid == acc.uid || tx.toAccountUid == acc.uid;
    }).toList()..sort((a, b) => b.dateUtc.compareTo(a.dateUtc));

    var balance = acc.openingBalanceMinor;
    var income = 0;
    var expense = 0;

    for (final tx in accTxs) {
      if (tx.type == TransactionType.income && tx.accountUid == acc.uid) {
        balance += tx.amountMinor;
        income += tx.amountMinor;
      } else if (tx.type == TransactionType.expense &&
          tx.accountUid == acc.uid) {
        balance -= tx.amountMinor;
        expense += tx.amountMinor;
      } else if (tx.type == TransactionType.transfer) {
        if (tx.accountUid == acc.uid) {
          balance -= tx.amountMinor;
        }
        if (tx.toAccountUid == acc.uid) {
          balance += tx.amountMinor;
        }
      }
    }

    if (mounted) {
      _dataNotifier.value = _AccountDetailData(
        account: acc,
        transactions: accTxs,
        categories: allCats,
        balanceMinor: balance,
        totalIncomeMinor: income,
        totalExpenseMinor: expense,
        loading: false,
      );
    }
  }

  Future<void> _editAccount() async {
    final account = _dataNotifier.value.account;
    if (account == null) return;
    final saved = await context.push<bool>(
      AppRoutes.accountForm,
      extra: account,
    );
    if (saved == true && mounted) {
      await context.read<AccountsCubit>().load();
      await _loadData();
    }
  }

  Future<void> _confirmArchive() async {
    final account = _dataNotifier.value.account;
    if (account == null) return;
    final isArchived = account.isArchived;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(isArchived ? 'Unarchive Account?' : 'Archive Account?'),
          content: Text(
            isArchived
                ? 'Unarchiving "${account.name}" will restore it to your active Accounts list.'
                : 'Archiving "${account.name}" will hide it from your active accounts while preserving its balance and transaction history.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppStrings.cancelLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(isArchived ? 'Unarchive' : 'Archive'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      final accountsCubit = context.read<AccountsCubit>();
      await accountsCubit.toggleArchive(account);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                isArchived
                    ? 'Account unarchived successfully'
                    : 'Account archived successfully',
              ),
            ),
          );
        if (!isArchived) {
          context.pop();
        } else {
          await _loadData();
        }
      }
    }
  }

  Future<void> _confirmDelete() async {
    final data = _dataNotifier.value;
    final account = data.account;
    if (account == null) return;
    final txCount = data.transactions.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Move to Recycle Bin?'),
          content: Text(
            txCount > 0
                ? 'This account has $txCount associated transaction(s). Moving "${account.name}" to the Recycle Bin will safely soft-delete this account for 30 days.'
                : 'Move "${account.name}" to the Recycle Bin? You can restore it within 30 days.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppStrings.cancelLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Move to Bin'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await sl<TrashService>().moveAccountToTrash(account.uid);
      if (!mounted) return;
      final cubit = context.read<AccountsCubit>();
      await cubit.load();
      if (mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final appColors = context.appColors;

    return ValueListenableBuilder<_AccountDetailData>(
      valueListenable: _dataNotifier,
      builder: (BuildContext context, _AccountDetailData data, _) {
        if (data.loading) {
          return AppScaffold(
            appBar: AppBar(title: const Text('Account Details')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final acc = data.account;
        if (acc == null) {
          return AppScaffold(
            appBar: AppBar(title: const Text('Account Details')),
            body: const EmptyState(
              icon: Icons.account_balance_outlined,
              title: 'Account not found',
              subtitle: 'This account may have been deleted or archived.',
            ),
          );
        }

        return AppScaffold(
          appBar: AppBar(
            title: Text(acc.name),
            actions: <Widget>[
              IconButton(
                tooltip: AppStrings.editAccount,
                icon: const Icon(Icons.edit_outlined),
                onPressed: _editAccount,
              ),
              PopupMenuButton<String>(
                onSelected: (String action) async {
                  if (action == 'archive') {
                    await _confirmArchive();
                  } else if (action == 'delete') {
                    await _confirmDelete();
                  }
                },
                itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'archive',
                    child: Text(
                      acc.isArchived
                          ? AppStrings.unarchiveAction
                          : AppStrings.archiveAction,
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'delete',
                    child: Text(AppStrings.deleteLabel),
                  ),
                ],
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _loadData,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: <Widget>[
                AccountCard(
                  item: AccountWithBalance(
                    account: acc,
                    balanceMinor: data.balanceMinor,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppCard(
                        padding: const EdgeInsets.all(AppSpacing.ms),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Total Income',
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            AmountText(
                              amountMinor: data.totalIncomeMinor,
                              currencyCode: acc.currency,
                              style: AppTextStyles.amountSmall(context),
                              color: appColors.income,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppCard(
                        padding: const EdgeInsets.all(AppSpacing.ms),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Total Expenses',
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            AmountText(
                              amountMinor: data.totalExpenseMinor,
                              currencyCode: acc.currency,
                              style: AppTextStyles.amountSmall(context),
                              color: appColors.expense,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Account History (${data.transactions.length})',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (data.transactions.isEmpty)
                  const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No transactions yet',
                    subtitle: 'Transactions for this account will appear here.',
                  )
                else
                  ...List<Widget>.generate(data.transactions.length, (int i) {
                    final tx = data.transactions[i];
                    Category? category;
                    for (final c in data.categories) {
                      if (c.uid == tx.categoryUid) {
                        category = c;
                        break;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        onTap: () async {
                          await TransactionDetailSheet.show(
                            context,
                            transaction: tx,
                            currencyCode: acc.currency,
                          );
                          await _loadData();
                        },
                        child: Row(
                          children: <Widget>[
                            CategoryAvatar(
                              iconName: category?.iconName ?? 'category',
                              colorValue: category?.colorValue,
                              size: AppDimens.avatarMd,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    tx.payee.isEmpty
                                        ? (category?.name ?? 'Transaction')
                                        : tx.payee,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleSmall,
                                  ),
                                  Text(
                                    AppDateUtils.formatShortDate(tx.dateUtc),
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AmountText(
                              amountMinor: tx.amountMinor,
                              currencyCode: acc.currency,
                              type: tx.type,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}
