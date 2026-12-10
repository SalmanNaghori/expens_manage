import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/category_selector.dart';
import 'package:material_ui/material_ui.dart';

/// Direction, interest type, linked account, interest category, reminder, and
/// auto-record / initial disbursement switches for a loan.
class LoanFormPaymentSection extends StatelessWidget {
  /// Creates a [LoanFormPaymentSection].
  const LoanFormPaymentSection({
    super.key,
    required this.direction,
    required this.interestMethod,
    required this.accounts,
    required this.selectedAccountUid,
    required this.categories,
    required this.selectedCategoryUid,
    required this.reminderDays,
    required this.autoRecord,
    required this.addAmountToAccount,
    required this.isEditing,
    required this.isAlreadyPaying,
    required this.onDirectionChanged,
    required this.onPickInterestMethod,
    required this.onAccountSelected,
    required this.onAddAccount,
    required this.onCategorySelected,
    required this.onAddCategory,
    required this.onPickReminderDays,
    required this.onAutoRecordChanged,
    required this.onAddAmountToAccountChanged,
  });

  final LoanDirection direction;
  final LoanInterestMethod interestMethod;
  final List<Account> accounts;
  final String selectedAccountUid;
  final List<Category> categories;
  final String selectedCategoryUid;
  final int reminderDays;
  final bool autoRecord;
  final bool addAmountToAccount;
  final bool isEditing;
  final bool isAlreadyPaying;
  final ValueChanged<Set<LoanDirection>> onDirectionChanged;
  final VoidCallback onPickInterestMethod;
  final ValueChanged<String> onAccountSelected;
  final VoidCallback onAddAccount;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onAddCategory;
  final VoidCallback onPickReminderDays;
  final ValueChanged<bool> onAutoRecordChanged;
  final ValueChanged<bool> onAddAmountToAccountChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.typeAndPaymentLabel,
          style: textTheme.titleSmall?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<LoanDirection>(
          segments: <ButtonSegment<LoanDirection>>[
            ButtonSegment<LoanDirection>(
              value: LoanDirection.borrowed,
              label: Text(l10n.borrowedLabel),
              icon: const Icon(Icons.arrow_downward_rounded),
            ),
            ButtonSegment<LoanDirection>(
              value: LoanDirection.lent,
              label: Text(l10n.lentLabel),
              icon: const Icon(Icons.arrow_upward_rounded),
            ),
          ],
          selected: <LoanDirection>{direction},
          onSelectionChanged: onDirectionChanged,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.ms,
          ),
          onTap: onPickInterestMethod,
          child: Row(
            children: <Widget>[
              const Icon(Icons.percent_rounded, size: AppDimens.iconSm),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(l10n.interestTypeLabel, style: textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      interestMethod == LoanInterestMethod.reducing
                          ? l10n.reducingBalanceLabel
                          : l10n.flatRateLabel,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _LoanAccountPickerCard(
          direction: direction,
          accounts: accounts,
          selectedAccountUid: selectedAccountUid,
          onAccountSelected: onAccountSelected,
          onAddAccount: onAddAccount,
        ),
        if (categories.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          _LoanInterestCategoryCard(
            direction: direction,
            categories: categories,
            selectedCategoryUid: selectedCategoryUid,
            onCategorySelected: onCategorySelected,
            onAddCategory: onAddCategory,
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        InkWell(
          onTap: onPickReminderDays,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.reminderLabel,
              prefixIcon: const Icon(Icons.notifications_none_rounded),
              suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
            ),
            child: Text(l10n.reminderDaysBeforeLabel(reminderDays)),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: EdgeInsets.zero,
          child: SwitchListTile(
            secondary: const Icon(Icons.event_repeat_rounded),
            title: Text(l10n.recordAutomaticallyLabel),
            subtitle: Text(l10n.recordAutomaticallySubtitle),
            value: autoRecord,
            onChanged: onAutoRecordChanged,
          ),
        ),
        if (!isEditing && !isAlreadyPaying) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              secondary: Icon(
                direction == LoanDirection.borrowed
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
              ),
              title: Text(
                direction == LoanDirection.borrowed
                    ? l10n.addAmountToAccountLabel
                    : l10n.deductAmountFromAccountLabel,
              ),
              subtitle: Text(
                direction == LoanDirection.borrowed
                    ? l10n.addAmountToAccountSubtitle
                    : l10n.deductAmountFromAccountSubtitle,
              ),
              value: addAmountToAccount,
              onChanged: onAddAmountToAccountChanged,
            ),
          ),
        ],
      ],
    );
  }
}

class _LoanAccountPickerCard extends StatelessWidget {
  const _LoanAccountPickerCard({
    required this.direction,
    required this.accounts,
    required this.selectedAccountUid,
    required this.onAccountSelected,
    required this.onAddAccount,
  });

  final LoanDirection direction;
  final List<Account> accounts;
  final String selectedAccountUid;
  final ValueChanged<String> onAccountSelected;
  final VoidCallback onAddAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: AppDimens.iconSm,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                direction == LoanDirection.borrowed
                    ? l10n.payFromLabel
                    : l10n.receiveIntoLabel,
                style: textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              ...accounts.map((Account a) {
                return ChoiceChip(
                  label: Text(a.name),
                  selected: selectedAccountUid == a.uid,
                  onSelected: (_) => onAccountSelected(a.uid),
                );
              }),
              ActionChip(
                avatar: const Icon(Icons.add_rounded, size: AppDimens.iconSm),
                label: Text(l10n.addLabel),
                onPressed: onAddAccount,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoanInterestCategoryCard extends StatelessWidget {
  const _LoanInterestCategoryCard({
    required this.direction,
    required this.categories,
    required this.selectedCategoryUid,
    required this.onCategorySelected,
    required this.onAddCategory,
  });

  final LoanDirection direction;
  final List<Category> categories;
  final String selectedCategoryUid;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onAddCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final targetType = direction == LoanDirection.borrowed
        ? CategoryType.expense
        : CategoryType.income;
    final filteredCategories = categories
        .where((Category c) => c.type == targetType)
        .toList();

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.category_outlined, size: AppDimens.iconSm),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.interestCategoryLabel, style: textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          CategorySelector(
            categories: filteredCategories,
            selectedCategoryUid: selectedCategoryUid,
            isWrap: true,
            onCategorySelected: onCategorySelected,
            onAddCategory: onAddCategory,
          ),
        ],
      ),
    );
  }
}
