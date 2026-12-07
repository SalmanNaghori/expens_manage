import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_cubit.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_state.dart';
import 'package:expens_manage/features/accounts/presentation/screens/account_detail_screen.dart';
import 'package:expens_manage/features/accounts/presentation/widgets/account_form_sheet.dart';
import 'package:expens_manage/features/trash/data/services/trash_service.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Screen listing accounts with computed balances and add/edit/archive actions.
class AccountsScreen extends StatelessWidget {
  /// Creates an [AccountsScreen].
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: const Text(AppStrings.accountsTitle),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.addAccount,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => AccountFormSheet.show(context),
          ),
          BlocBuilder<AccountsCubit, AccountsState>(
            builder: (BuildContext context, AccountsState state) {
              final showArchived = state is AccountsSuccess
                  ? state.showArchived
                  : false;
              return IconButton(
                tooltip: AppStrings.showArchived,
                icon: Icon(
                  showArchived ? Icons.inventory_2 : Icons.inventory_2_outlined,
                ),
                onPressed: () => context.read<AccountsCubit>().load(
                  showArchived: !showArchived,
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<AccountsCubit, AccountsState>(
        builder: (BuildContext context, AccountsState state) {
          return switch (state) {
            AccountsInitial() || AccountsLoading() => const _AccountsSkeleton(),
            AccountsError(:final message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.sm),
                    FilledButton(
                      onPressed: () => context.read<AccountsCubit>().load(),
                      child: const Text(AppStrings.retryLabel),
                    ),
                  ],
                ),
              ),
            ),
            AccountsSuccess(:final accounts) when accounts.isEmpty => Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.account_balance_outlined, size: 48),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.noAccountsTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      AppStrings.noAccountsSubtitle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton.icon(
                      onPressed: () => AccountFormSheet.show(context),
                      icon: const Icon(Icons.add),
                      label: const Text(AppStrings.addAccount),
                    ),
                  ],
                ),
              ),
            ),
            AccountsSuccess(:final accounts) => ListView.separated(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.shellBottomClearance(context),
              ),
              itemCount: accounts.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (BuildContext context, int index) {
                return _AccountTile(item: accounts[index]);
              },
            ),
          };
        },
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.item});

  final AccountWithBalance item;

  @override
  Widget build(BuildContext context) {
    final account = item.account;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Hero(
      tag: 'account-${account.uid}',
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Color(account.colorValue),
            child: Text(
              account.name.isEmpty ? '?' : account.name[0].toUpperCase(),
              style: TextStyle(color: colorScheme.onPrimary),
            ),
          ),
          title: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (account.isArchived)
                Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.xs),
                  child: Chip(
                    label: Text(
                      AppStrings.archivedBadge,
                      style: textTheme.labelSmall,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          subtitle: Text(
            '${account.bankName.isEmpty ? account.type.name : account.bankName}'
            ' · ${account.currency}',
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                CurrencyFormatter.format(
                  item.balanceMinor,
                  currencyCode: account.currency,
                ),
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (String value) async {
                  if (value == 'edit') {
                    await AccountFormSheet.show(context, existing: account);
                  } else if (value == 'archive') {
                    await context.read<AccountsCubit>().toggleArchive(account);
                  } else if (value == 'delete') {
                    final cubit = context.read<AccountsCubit>();
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (BuildContext dialogContext) {
                        return AlertDialog(
                          title: const Text('Move to recycle bin?'),
                          content: Text(
                            'Move "${account.name}" and its transactions to the Recycle Bin? You can restore them within 30 days.',
                          ),
                          actions: <Widget>[
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(false),
                              child: const Text(AppStrings.cancelLabel),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(true),
                              child: const Text('Move to bin'),
                            ),
                          ],
                        );
                      },
                    );
                    if (confirmed == true) {
                      await sl<TrashService>().moveAccountToTrash(account.uid);
                      await cubit.load();
                    }
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'edit',
                    child: Text(AppStrings.editAccount),
                  ),
                  PopupMenuItem<String>(
                    value: 'archive',
                    child: Text(
                      account.isArchived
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
          onTap: () async {
            await Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (BuildContext ctx) =>
                    BlocProvider<AccountsCubit>.value(
                      value: context.read<AccountsCubit>(),
                      child: AccountDetailScreen(accountUid: account.uid),
                    ),
              ),
            );
            if (context.mounted) {
              await context.read<AccountsCubit>().load();
            }
          },
        ),
      ),
    );
  }
}

class _AccountsSkeleton extends StatelessWidget {
  const _AccountsSkeleton();

  @override
  Widget build(BuildContext context) {
    final surfaceVariant = Theme.of(
      context,
    ).colorScheme.surfaceContainerHighest;
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 4,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext context, int index) {
        return Container(
          height: 72,
          decoration: BoxDecoration(
            color: surfaceVariant,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
        );
      },
    );
  }
}
