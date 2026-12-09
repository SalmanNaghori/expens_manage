import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_catalog.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/shared/widgets/account_selector.dart';
import 'package:expens_manage/shared/widgets/app_date_picker_sheet.dart';
import 'package:expens_manage/shared/widgets/category_selector.dart';
import 'package:expens_manage/shared/widgets/staggered_entrance.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Quick-add / edit bottom sheet with compact 4x4 calculator keypad,
/// horizontal account & category chips, collapsible keypad, and sticky action
/// bar.
class QuickAddTransactionSheet extends StatefulWidget {
  /// Creates a [QuickAddTransactionSheet].
  const QuickAddTransactionSheet({
    super.key,
    required this.accounts,
    required this.categories,
    this.existing,
    this.initialType,
  });

  /// Available active accounts.
  final List<Account> accounts;

  /// Available active categories.
  final List<Category> categories;

  /// Existing transaction when editing; `null` when creating.
  final TransactionEntry? existing;

  /// Optional initial transaction type when creating.
  final TransactionType? initialType;

  /// Opens the bottom sheet on the root navigator so it covers [AppBottomBar].
  static Future<bool?> show(
    BuildContext context, {
    required List<Account> accounts,
    required List<Category> categories,
    TransactionEntry? existing,
    TransactionType? initialType,
  }) {
    final cubit = context.read<TransactionsCubit>();
    return showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return BlocProvider<TransactionsCubit>.value(
          value: cubit,
          child: QuickAddTransactionSheet(
            accounts: accounts,
            categories: categories,
            existing: existing,
            initialType: initialType,
          ),
        );
      },
    );
  }

  @override
  State<QuickAddTransactionSheet> createState() =>
      _QuickAddTransactionSheetState();
}

class _QuickAddTransactionSheetState extends State<QuickAddTransactionSheet> {
  static const List<String> _operators = <String>['÷', '×', '−', '+'];

  late final ValueNotifier<_QuickAddFormData> _formNotifier;
  late final TextEditingController _keyboardAmountController;
  late final TextEditingController _payeeController;
  late final TextEditingController _noteController;
  bool _savedAny = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final initialExpr = existing == null
        ? '0'
        : MoneyUtils.toDecimalString(existing.amountMinor);
    _formNotifier = ValueNotifier<_QuickAddFormData>(
      _QuickAddFormData(
        type: existing?.type ?? widget.initialType ?? TransactionType.expense,
        accountUid:
            existing?.accountUid ??
            (widget.accounts.isNotEmpty ? widget.accounts.first.uid : ''),
        toAccountUid:
            existing?.toAccountUid ??
            (widget.accounts.length > 1 ? widget.accounts[1].uid : null),
        categoryUid: existing?.categoryUid ?? '',
        dateUtc: existing?.dateUtc ?? AppDateUtils.nowUtc(),
        expression: initialExpr,
      ),
    );
    _keyboardAmountController = TextEditingController(
      text: initialExpr == '0' ? '' : initialExpr,
    );
    _payeeController = TextEditingController(text: existing?.payee ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _keyboardAmountController.dispose();
    _payeeController.dispose();
    _noteController.dispose();
    _formNotifier.dispose();
    super.dispose();
  }

  bool _hasOperator(String expr) =>
      _operators.any((String op) => expr.contains(op));

  void _onKeypadTap(String key) {
    HapticFeedback.lightImpact();
    final form = _formNotifier.value;
    String nextExpr = form.expression;
    if (key == '⌫') {
      nextExpr = nextExpr.length <= 1
          ? '0'
          : nextExpr.substring(0, nextExpr.length - 1);
    } else if (key == '=') {
      nextExpr = _evaluateExpression(nextExpr);
    } else if (nextExpr == '0' &&
        !const <String>['.', '÷', '×', '−', '+'].contains(key)) {
      nextExpr = key;
    } else {
      nextExpr += key;
    }
    _formNotifier.value = form.copyWith(expression: nextExpr, clearError: true);
  }

  void _onClearAll() {
    HapticFeedback.mediumImpact();
    _formNotifier.value = _formNotifier.value.copyWith(
      expression: '0',
      clearError: true,
    );
  }

  String _evaluateExpression(String expr) {
    final normalized = expr
        .replaceAll('÷', '/')
        .replaceAll('×', '*')
        .replaceAll('−', '-')
        .trim();
    final match = RegExp(
      r'^(-?\d+(?:\.\d+)?)\s*([+\-*/])\s*(\d+(?:\.\d+)?)$',
    ).firstMatch(normalized);
    if (match == null) {
      return normalized;
    }
    final left = double.tryParse(match.group(1)!) ?? 0;
    final op = match.group(2)!;
    final right = double.tryParse(match.group(3)!) ?? 0;
    final result = switch (op) {
      '+' => left + right,
      '-' => left - right,
      '*' => left * right,
      '/' => right == 0 ? left : left / right,
      _ => left,
    };
    final minor = (result * 100).round();
    return MoneyUtils.toDecimalString(minor);
  }

  Future<void> _submit({required bool addAnother}) async {
    final form = _formNotifier.value;
    if (widget.accounts.isEmpty) {
      _formNotifier.value = form.copyWith(
        errorText: AppStrings.createAccountFirst,
      );
      return;
    }
    if (form.type != TransactionType.transfer &&
        form.categoryUid.isEmpty &&
        widget.categories.isNotEmpty) {
      _formNotifier.value = form.copyWith(
        errorText: 'Please select a category.',
      );
      return;
    }

    _formNotifier.value = form.copyWith(clearError: true, submitting: true);

    final rawExpr = form.useKeyboard
        ? (_keyboardAmountController.text.trim().isEmpty
              ? '0'
              : _keyboardAmountController.text.trim())
        : form.expression;
    final evaluated = _evaluateExpression(rawExpr);
    final selectedAccount = widget.accounts.cast<Account?>().firstWhere(
      (Account? a) => a?.uid == form.accountUid,
      orElse: () => null,
    );
    final digits = selectedAccount == null
        ? 2
        : CurrencyFormatter.decimalDigitsFor(selectedAccount.currency);
    int amountMinor;
    try {
      amountMinor = MoneyUtils.parseToMinorUnits(
        evaluated,
        decimalDigits: digits,
      );
    } catch (_) {
      _formNotifier.value = _formNotifier.value.copyWith(
        errorText: 'Enter a valid amount.',
        submitting: false,
      );
      return;
    }

    final ok = await context.read<TransactionsCubit>().saveTransaction(
      existing: widget.existing,
      accountUid: form.accountUid,
      toAccountUid: form.type == TransactionType.transfer
          ? form.toAccountUid
          : null,
      categoryUid: form.categoryUid,
      type: form.type,
      amountMinor: amountMinor,
      payee: _payeeController.text,
      note: _noteController.text,
      dateUtc: form.dateUtc,
    );

    if (!mounted) {
      return;
    }

    if (ok) {
      _savedAny = true;
      if (addAnother && widget.existing == null) {
        await HapticFeedback.lightImpact();
        if (!mounted) {
          return;
        }
        _keyboardAmountController.clear();
        _payeeController.clear();
        _noteController.clear();
        _formNotifier.value = _formNotifier.value.copyWith(
          expression: '0',
          submitting: false,
        );
      } else {
        await showSuccessConfirmation(
          context,
          message: widget.existing == null ? 'Transaction saved' : 'Updated',
        );
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      }
    } else {
      _formNotifier.value = _formNotifier.value.copyWith(submitting: false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await AppDatePickerSheet.showSingle(
      context,
      initialDate: _formNotifier.value.dateUtc.toLocal(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      title: AppStrings.dateLabel,
    );
    if (picked != null && mounted) {
      _formNotifier.value = _formNotifier.value.copyWith(
        dateUtc: DateTime.utc(picked.year, picked.month, picked.day),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return PopScope(
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop && result == null && _savedAny) {
          // Caller reloads on sheet close when needed.
        }
      },
      child: ValueListenableBuilder<_QuickAddFormData>(
        valueListenable: _formNotifier,
        builder: (context, form, _) {
          final typeAccent = switch (form.type) {
            TransactionType.income => appColors.income,
            TransactionType.expense => appColors.expense,
            TransactionType.transfer => appColors.transfer,
          };

          final selectedAccount = widget.accounts.cast<Account?>().firstWhere(
            (Account? a) => a?.uid == form.accountUid,
            orElse: () =>
                widget.accounts.isNotEmpty ? widget.accounts.first : null,
          );
          final currencySymbol = CurrencyCatalog.findByCode(
            selectedAccount?.currency ?? 'INR',
          ).symbol;

          final visibleCategories = widget.categories.where((Category c) {
            if (form.type == TransactionType.income) {
              return c.type == CategoryType.income;
            }
            return c.type == CategoryType.expense;
          }).toList();

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _TypeSelectorRow(
                        selected: form.type,
                        disableAnimations: disableAnimations,
                        onChanged: (TransactionType next) {
                          HapticFeedback.selectionClick();
                          _formNotifier.value = form.copyWith(
                            type: next,
                            categoryUid: '',
                            clearError: true,
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.ms),
                      AnimatedContainer(
                        duration: disableAnimations
                            ? AppDurations.zero
                            : AppDurations.fast,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.ms,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusLg,
                          ),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                if (!form.useKeyboard &&
                                    _hasOperator(form.expression))
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      right: AppSpacing.xs,
                                    ),
                                    child: FilledButton.tonal(
                                      style: FilledButton.styleFrom(
                                        minimumSize: const Size(
                                          AppDimens.keypadEqualsMinWidth,
                                          AppDimens.keypadEqualsHeight,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.ms,
                                        ),
                                      ),
                                      onPressed: () => _onKeypadTap('='),
                                      child: const Text('='),
                                    ),
                                  ),
                                if (!form.useKeyboard && form.expression != '0')
                                  IconButton(
                                    tooltip: 'Clear',
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      Icons.close_rounded,
                                      size: AppDimens.iconSm,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    onPressed: _onClearAll,
                                  ),
                                Expanded(
                                  child: form.useKeyboard
                                      ? TextField(
                                          controller: _keyboardAmountController,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          textAlign: TextAlign.end,
                                          style: AppTextStyles.displayAmount(
                                            context,
                                            color: typeAccent,
                                          ),
                                          decoration: InputDecoration(
                                            prefixText: currencySymbol,
                                            hintText: '0',
                                            filled: false,
                                            contentPadding: EdgeInsets.zero,
                                            border: InputBorder.none,
                                            enabledBorder: InputBorder.none,
                                            focusedBorder: InputBorder.none,
                                          ),
                                        )
                                      : AnimatedSwitcher(
                                          duration: disableAnimations
                                              ? AppDurations.zero
                                              : AppDurations.fast,
                                          child: Align(
                                            key: ValueKey<TransactionType>(
                                              form.type,
                                            ),
                                            alignment: Alignment.centerRight,
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                '$currencySymbol${form.expression}',
                                                textAlign: TextAlign.end,
                                                style:
                                                    AppTextStyles.displayAmount(
                                                      context,
                                                      color: typeAccent,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  _formNotifier.value = form.copyWith(
                                    useKeyboard: !form.useKeyboard,
                                  );
                                },
                                icon: Icon(
                                  form.useKeyboard
                                      ? Icons.dialpad_rounded
                                      : Icons.keyboard_rounded,
                                  size: AppSpacing.iconSm,
                                ),
                                label: Text(
                                  form.useKeyboard
                                      ? 'Show keypad'
                                      : 'Use keyboard',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!form.useKeyboard) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        _CalculatorKeypad(
                          onKeyTap: _onKeypadTap,
                          onClearAll: _onClearAll,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      if (widget.accounts.isEmpty) ...<Widget>[
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop(false);
                            context.push(AppRoutes.accounts);
                          },
                          icon: const Icon(
                            Icons.account_balance_wallet_outlined,
                          ),
                          label: const Text(AppStrings.addAccount),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ] else ...<Widget>[
                        AccountSelector(
                          label: form.type == TransactionType.transfer
                              ? AppStrings.fromAccountLabel
                              : 'Account',
                          accounts: widget.accounts,
                          selectedUid: form.accountUid,
                          onSelected: (String uid) {
                            HapticFeedback.selectionClick();
                            _formNotifier.value = form.copyWith(
                              accountUid: uid,
                            );
                          },
                        ),
                        if (form.type == TransactionType.transfer) ...<Widget>[
                          const SizedBox(height: AppSpacing.sm),
                          AccountSelector(
                            label: AppStrings.toAccountLabel,
                            accounts: widget.accounts,
                            selectedUid: form.toAccountUid ?? '',
                            disabledUid: form.accountUid,
                            onSelected: (String uid) {
                              HapticFeedback.selectionClick();
                              _formNotifier.value = form.copyWith(
                                toAccountUid: uid,
                              );
                            },
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (form.type != TransactionType.transfer &&
                          visibleCategories.isNotEmpty) ...<Widget>[
                        Text(
                          'Category',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        CategorySelector(
                          categories: visibleCategories,
                          selectedCategoryUid: form.categoryUid,
                          onCategorySelected: (String uid) {
                            _formNotifier.value = form.copyWith(
                              categoryUid: uid,
                              clearError: true,
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: _payeeController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: AppStrings.payeeLabel,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          ActionChip(
                            avatar: const Icon(
                              Icons.calendar_today_rounded,
                              size: AppSpacing.iconSm,
                            ),
                            label: Text(
                              AppDateUtils.formatShortDate(form.dateUtc),
                            ),
                            onPressed: _pickDate,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _noteController,
                        decoration: const InputDecoration(
                          labelText: AppStrings.noteLabel,
                        ),
                      ),
                      if (form.errorText != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          form.errorText!,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: Row(
                    children: <Widget>[
                      if (widget.existing == null) ...<Widget>[
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(
                                AppSpacing.buttonHeight,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                              ),
                            ),
                            onPressed: form.submitting
                                ? null
                                : () => _submit(addAnother: true),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                AppStrings.saveAndAddAnotherLabel,
                                maxLines: 1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Expanded(
                        child: FilledButton(
                          onPressed: form.submitting
                              ? null
                              : () => _submit(addAnother: false),
                          child: const Text(AppStrings.saveLabel),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickAddFormData {
  const _QuickAddFormData({
    required this.type,
    required this.accountUid,
    required this.toAccountUid,
    required this.categoryUid,
    required this.dateUtc,
    required this.expression,
    this.useKeyboard = false,
    this.errorText,
    this.submitting = false,
  });

  final TransactionType type;
  final String accountUid;
  final String? toAccountUid;
  final String categoryUid;
  final DateTime dateUtc;
  final String expression;
  final bool useKeyboard;
  final String? errorText;
  final bool submitting;

  _QuickAddFormData copyWith({
    TransactionType? type,
    String? accountUid,
    String? toAccountUid,
    String? categoryUid,
    DateTime? dateUtc,
    String? expression,
    bool? useKeyboard,
    String? errorText,
    bool clearError = false,
    bool? submitting,
  }) {
    return _QuickAddFormData(
      type: type ?? this.type,
      accountUid: accountUid ?? this.accountUid,
      toAccountUid: toAccountUid ?? this.toAccountUid,
      categoryUid: categoryUid ?? this.categoryUid,
      dateUtc: dateUtc ?? this.dateUtc,
      expression: expression ?? this.expression,
      useKeyboard: useKeyboard ?? this.useKeyboard,
      errorText: clearError ? null : (errorText ?? this.errorText),
      submitting: submitting ?? this.submitting,
    );
  }
}

class _TypeSelectorRow extends StatelessWidget {
  const _TypeSelectorRow({
    required this.selected,
    required this.disableAnimations,
    required this.onChanged,
  });

  final TransactionType selected;
  final bool disableAnimations;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: TransactionType.values.map((TransactionType type) {
          final isSelected = type == selected;
          final activeColor = switch (type) {
            TransactionType.expense => appColors.expense,
            TransactionType.income => appColors.income,
            TransactionType.transfer => appColors.transfer,
          };
          final label = switch (type) {
            TransactionType.expense => AppStrings.expenseLabel,
            TransactionType.income => AppStrings.incomeLabel,
            TransactionType.transfer => AppStrings.transferLabel,
          };
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(type),
              child: AnimatedContainer(
                duration: disableAnimations
                    ? AppDurations.zero
                    : AppDurations.fast,
                curve: AppCurves.emphasized,
                padding: const EdgeInsets.symmetric(vertical: AppDimens.s10),
                decoration: BoxDecoration(
                  color: isSelected ? activeColor : null,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: isSelected
                        ? AppColors.onColor(activeColor)
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CalculatorKeypad extends StatelessWidget {
  const _CalculatorKeypad({required this.onKeyTap, required this.onClearAll});

  final ValueChanged<String> onKeyTap;
  final VoidCallback onClearAll;

  static const List<List<String>> _rows = <List<String>>[
    <String>['7', '8', '9', '÷'],
    <String>['4', '5', '6', '×'],
    <String>['1', '2', '3', '−'],
    <String>['.', '0', '⌫', '+'],
  ];

  static const Set<String> _operators = <String>{'÷', '×', '−', '+'};

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: _rows.map((List<String> row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
          child: Row(
            children: row.map((String key) {
              final isOperator = _operators.contains(key);
              final bgColor = isOperator
                  ? scheme.surfaceContainer
                  : scheme.surfaceContainerLow;
              final fgColor = scheme.onSurface;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimens.s3),
                  child: Material(
                    color: bgColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      side: BorderSide(color: scheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onKeyTap(key),
                      onLongPress: key == '⌫' ? onClearAll : null,
                      child: SizedBox(
                        height: AppDimens.keypadKeyHeight,
                        child: Center(
                          child: Text(
                            key,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: fgColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
