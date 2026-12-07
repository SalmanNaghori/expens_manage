import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_cubit.dart';
import 'package:expens_manage/features/accounts/presentation/widgets/account_form_sheet.dart';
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
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  Account? _account;
  List<TransactionEntry> _transactions = <TransactionEntry>[];
  List<Category> _categories = <Category>[];
  int _balanceMinor = 0;
  int _totalIncomeMinor = 0;
  int _totalExpenseMinor = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final accountRepo = sl<AccountRepository>();
    final txRepo = sl<TransactionRepository>();
    final catRepo = sl<CategoryRepository>();

    final acc = await accountRepo.getByUid(widget.accountUid);
    final allTxs = await txRepo.getAll();
    final allCats = await catRepo.getAll();

    if (acc == null) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }

    final accTxs = allTxs.where((tx) {
      if (tx.isDeleted) return false;
      return tx.accountUid == acc.uid || tx.toAccountUid == acc.uid;
    }).toList()
      ..sort((a, b) => b.dateUtc.compareTo(a.dateUtc));

    var balance = acc.openingBalanceMinor;
    var income = 0;
    var expense = 0;

    for (final tx in accTxs) {
      if (tx.type == TransactionType.income && tx.accountUid == acc.uid) {
        balance += tx.amountMinor;
        income += tx.amountMinor;
      } else if (tx.type == TransactionType.expense && tx.accountUid == acc.uid) {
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
      setState(() {
        _account = acc;
        _transactions = accTxs;
        _categories = allCats;
        _balanceMinor = balance;
        _totalIncomeMinor = income;
        _totalExpenseMinor = expense;
        _loading = false;
      });
    }
  }

  Future<void> _editAccount() async {
    if (_account == null) return;
    final saved = await AccountFormSheet.show(context, existing: _account);
    if (saved == true && mounted) {
      await context.read<AccountsCubit>().load();
      await _loadData();
    }
  }

  Future<void> _confirmDelete() async {
    if (_account == null) return;
    final txCount = _transactions.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Move to Recycle Bin?'),
          content: Text(
            txCount > 0
                ? 'This account has $txCount associated transaction(s). Moving "${_account!.name}" to the Recycle Bin will safely soft-delete this account for 30 days.'
                : 'Move "${_account!.name}" to the Recycle Bin? You can restore it within 30 days.',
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
      await sl<TrashService>().moveAccountToTrash(_account!.uid);
      if (mounted) {
        await context.read<AccountsCubit>().load();
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final appColors = context.appColors;

    if (_loading) {
      return AppScaffold(
        appBar: AppBar(title: const Text('Account Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_account == null) {
      return AppScaffold(
        appBar: AppBar(title: const Text('Account Details')),
        body: const EmptyState(
          icon: Icons.account_balance_outlined,
          title: 'Account not found',
          subtitle: 'This account may have been deleted or archived.',
        ),
      );
    }

    final acc = _account!;
    final color = Color(acc.colorValue);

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
                await context.read<AccountsCubit>().toggleArchive(acc);
                await _loadData();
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
            GradientHeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Chip(
                        avatar: Icon(Icons.account_balance_wallet, size: 16, color: AppColors.onColor(color)),
                        label: Text(
                          acc.type.name.toUpperCase(),
                          style: TextStyle(color: AppColors.onColor(color), fontWeight: FontWeight.w700),
                        ),
                        backgroundColor: AppColors.heroOverlay,
                        side: BorderSide.none,
                      ),
                      Text(
                        acc.currency,
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.onHeroMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Current Balance',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.onHeroMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    CurrencyFormatter.format(_balanceMinor, currencyCode: acc.currency),
                    style: AppTextStyles.displayAmount(context, color: AppColors.onHero),
                  ),
                  if (acc.bankName.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      acc.bankName,
                      style: textTheme.bodySmall?.copyWith(color: AppColors.onHeroMuted),
                    ),
                  ],
                ],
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
                          amountMinor: _totalIncomeMinor,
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
                          amountMinor: _totalExpenseMinor,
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
              'Account History (${_transactions.length})',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_transactions.isEmpty)
              const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No transactions yet',
                subtitle: 'Transactions for this account will appear here.',
              )
            else
              ...List<Widget>.generate(_transactions.length, (int i) {
                final tx = _transactions[i];
                Category? category;
                for (final c in _categories) {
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
  }
}
