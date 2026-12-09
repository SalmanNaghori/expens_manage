import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/quick_add_transaction_sheet.dart';
import 'package:expens_manage/shared/widgets/amount_text.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Modal detail sheet for viewing a transaction and triggering Edit or Delete.
class TransactionDetailSheet extends StatelessWidget {
  /// Creates a [TransactionDetailSheet].
  const TransactionDetailSheet({
    super.key,
    required this.transaction,
    required this.currencyCode,
    this.account,
    this.toAccount,
    this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final TransactionEntry transaction;
  final String currencyCode;
  final Account? account;
  final Account? toAccount;
  final Category? category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Opens [TransactionDetailSheet] over the root navigator.
  static Future<void> show(
    BuildContext context, {
    required TransactionEntry transaction,
    String? currencyCode,
    Account? account,
    Account? toAccount,
    Category? category,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
  }) {
    final effectiveCurrency = currencyCode ?? account?.currency ?? 'INR';
    TransactionsCubit? cubit;
    try {
      cubit = context.read<TransactionsCubit>();
    } catch (_) {
      cubit = null;
    }

    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return TransactionDetailSheet(
          transaction: transaction,
          currencyCode: effectiveCurrency,
          account: account,
          toAccount: toAccount,
          category: category,
          onEdit: () async {
            Navigator.of(sheetContext).pop();
            if (onEdit != null) {
              onEdit();
            } else if (cubit != null) {
              final currentState = cubit.state;
              if (currentState is TransactionsSuccess) {
                await QuickAddTransactionSheet.show(
                  context,
                  accounts: currentState.accounts,
                  categories: currentState.categories,
                  existing: transaction,
                );
              }
            }
          },
          onDelete: () async {
            Navigator.of(sheetContext).pop();
            if (onDelete != null) {
              onDelete();
            } else if (cubit != null) {
              final deletedPartner = await cubit.deleteWithUndo(transaction);
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        deletedPartner != null
                            ? 'Deleted paired transfer'
                            : 'Transaction moved to bin',
                      ),
                      action: SnackBarAction(
                        label: 'Undo',
                        onPressed: () => cubit!.undoDelete(
                          transaction,
                          partner: deletedPartner,
                        ),
                      ),
                    ),
                  );
              }
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final typeColor = switch (transaction.type) {
      TransactionType.income => appColors.income,
      TransactionType.expense => appColors.expense,
      TransactionType.transfer => appColors.transfer,
    };
    final typeLabel = switch (transaction.type) {
      TransactionType.income => AppStrings.incomeLabel,
      TransactionType.expense => AppStrings.expenseLabel,
      TransactionType.transfer => AppStrings.transferLabel,
    };
    final title = transaction.payee.isNotEmpty
        ? transaction.payee
        : (category?.name ?? typeLabel);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                CategoryAvatar(
                  iconName: transaction.type == TransactionType.transfer
                      ? 'transfer'
                      : (category?.iconName ?? 'category'),
                  colorValue: category?.colorValue,
                  size: AppDimens.avatarLg,
                ),
                const SizedBox(width: AppSpacing.ms),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: textTheme.titleLarge),
                      const SizedBox(height: AppDimens.s2),
                      StatusChip(label: typeLabel, color: typeColor),
                    ],
                  ),
                ),
                AmountText(
                  amountMinor: transaction.amountMinor,
                  currencyCode: currencyCode,
                  type: transaction.type,
                  showSign: true,
                  style: AppTextStyles.amountMedium(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: <Widget>[
                  _DetailRow(
                    label: 'Account',
                    value: account?.name ?? 'Unknown',
                  ),
                  if (toAccount != null)
                    _DetailRow(label: 'To Account', value: toAccount!.name),
                  if (category != null)
                    _DetailRow(label: 'Category', value: category!.name),
                  _DetailRow(
                    label: AppStrings.dateLabel,
                    value: AppDateUtils.formatFullDate(
                      transaction.dateUtc,
                      locale: Localizations.maybeLocaleOf(
                        context,
                      )?.languageCode,
                    ),
                  ),
                  if (transaction.note.isNotEmpty)
                    _DetailRow(
                      label: AppStrings.noteLabel,
                      value: transaction.note,
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: scheme.error,
                    ),
                    label: Text(
                      AppStrings.deleteLabel,
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
