import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_cubit.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_state.dart';
import 'package:expens_manage/features/accounts/presentation/widgets/account_card.dart';
import 'package:expens_manage/features/trash/data/services/trash_service.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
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
          BlocBuilder<AccountsCubit, AccountsState>(
            builder: (BuildContext context, AccountsState state) {
              final showArchived = state is AccountsSuccess
                  ? state.showArchived
                  : false;
              return IconButton(
                tooltip: showArchived
                    ? 'Hide archived accounts'
                    : AppStrings.showArchived,
                icon: Icon(
                  showArchived ? Icons.archive_rounded : Icons.archive_outlined,
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  final nextShow = !showArchived;
                  context.read<AccountsCubit>().load(showArchived: nextShow);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          nextShow
                              ? 'Showing archived accounts'
                              : 'Hiding archived accounts',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                },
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
                      onPressed: () async {
                        final saved = await context.push<bool>(
                          AppRoutes.accountForm,
                        );
                        if (saved == true && context.mounted) {
                          await context.read<AccountsCubit>().load();
                        }
                      },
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

    return Hero(
      tag: 'account-${account.uid}',
      child: AccountCard(
        item: item,
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (String value) async {
            if (value == 'edit') {
              final saved = await context.push<bool>(
                AppRoutes.accountForm,
                extra: account,
              );
              if (saved == true && context.mounted) {
                await context.read<AccountsCubit>().load();
              }
            } else if (value == 'archive') {
              final wasArchived = account.isArchived;
              await context.read<AccountsCubit>().toggleArchive(account);
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        wasArchived
                            ? 'Account unarchived successfully'
                            : 'Account archived successfully',
                      ),
                    ),
                  );
              }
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
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: const Text(AppStrings.cancelLabel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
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
        onTap: () async {
          await context.push(AppRoutes.accountDetail, extra: account.uid);
          if (context.mounted) {
            await context.read<AccountsCubit>().load();
          }
        },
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
