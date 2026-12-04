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
import 'package:expens_manage/shared/widgets/category_avatar.dart';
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

  late TransactionType _type;
  late String _accountUid;
  String? _toAccountUid;
  late String _categoryUid;
  late DateTime _dateUtc;
  late String _expression;
  late final TextEditingController _keyboardAmountController;
  late final TextEditingController _payeeController;
  late final TextEditingController _noteController;
  bool _useKeyboard = false;
  String? _errorText;
  bool _submitting = false;
  bool _savedAny = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _type = existing?.type ?? widget.initialType ?? TransactionType.expense;
    _accountUid =
        existing?.accountUid ??
        (widget.accounts.isNotEmpty ? widget.accounts.first.uid : '');
    _toAccountUid =
        existing?.toAccountUid ??
        (widget.accounts.length > 1 ? widget.accounts[1].uid : null);
    _categoryUid = existing?.categoryUid ?? '';
    _dateUtc = existing?.dateUtc ?? AppDateUtils.nowUtc();
    _expression = existing == null
        ? '0'
        : MoneyUtils.toDecimalString(existing.amountMinor);
    _keyboardAmountController = TextEditingController(
      text: _expression == '0' ? '' : _expression,
    );
    _payeeController = TextEditingController(text: existing?.payee ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _keyboardAmountController.dispose();
    _payeeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool get _hasOperator =>
      _operators.any((String op) => _expression.contains(op));

  void _onKeypadTap(String key) {
    HapticFeedback.lightImpact();
    setState(() {
      _errorText = null;
      if (key == '⌫') {
        _expression = _expression.length <= 1
            ? '0'
            : _expression.substring(0, _expression.length - 1);
        return;
      }
      if (key == '=') {
        _expression = _evaluateExpression(_expression);
        return;
      }
      if (_expression == '0' &&
          !const <String>['.', '÷', '×', '−', '+'].contains(key)) {
        _expression = key;
      } else {
        _expression += key;
      }
    });
  }

  void _onClearAll() {
    HapticFeedback.mediumImpact();
    setState(() {
      _errorText = null;
      _expression = '0';
    });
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
    if (widget.accounts.isEmpty) {
      setState(() => _errorText = AppStrings.createAccountFirst);
      return;
    }
    if (_type != TransactionType.transfer &&
        _categoryUid.isEmpty &&
        widget.categories.isNotEmpty) {
      setState(() => _errorText = 'Please select a category.');
      return;
    }

    setState(() {
      _errorText = null;
      _submitting = true;
    });

    final rawExpr = _useKeyboard
        ? (_keyboardAmountController.text.trim().isEmpty
              ? '0'
              : _keyboardAmountController.text.trim())
        : _expression;
    final evaluated = _evaluateExpression(rawExpr);
    final selectedAccount = widget.accounts.cast<Account?>().firstWhere(
      (Account? a) => a?.uid == _accountUid,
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
      setState(() {
        _errorText = 'Enter a valid amount.';
        _submitting = false;
      });
      return;
    }

    final ok = await context.read<TransactionsCubit>().saveTransaction(
      existing: widget.existing,
      accountUid: _accountUid,
      toAccountUid: _type == TransactionType.transfer ? _toAccountUid : null,
      categoryUid: _categoryUid,
      type: _type,
      amountMinor: amountMinor,
      payee: _payeeController.text,
      note: _noteController.text,
      dateUtc: _dateUtc,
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
        setState(() {
          _expression = '0';
          _keyboardAmountController.clear();
          _payeeController.clear();
          _noteController.clear();
          _submitting = false;
        });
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
      setState(() => _submitting = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateUtc.toLocal(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _dateUtc = DateTime.utc(picked.year, picked.month, picked.day);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final typeAccent = switch (_type) {
      TransactionType.income => appColors.income,
      TransactionType.expense => appColors.expense,
      TransactionType.transfer => appColors.transfer,
    };

    final selectedAccount = widget.accounts.cast<Account?>().firstWhere(
      (Account? a) => a?.uid == _accountUid,
      orElse: () => widget.accounts.isNotEmpty ? widget.accounts.first : null,
    );
    final currencySymbol = CurrencyCatalog.findByCode(
      selectedAccount?.currency ?? 'INR',
    ).symbol;

    final visibleCategories = widget.categories.where((Category c) {
      if (_type == TransactionType.income) {
        return c.type == CategoryType.income;
      }
      return c.type == CategoryType.expense;
    }).toList();

    return PopScope(
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop && result == null && _savedAny) {
          // Caller reloads on sheet close when needed.
        }
      },
      child: Column(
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
                    selected: _type,
                    disableAnimations: disableAnimations,
                    onChanged: (TransactionType next) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _type = next;
                        _categoryUid = '';
                        _errorText = null;
                      });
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
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            if (!_useKeyboard && _hasOperator)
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
                            if (!_useKeyboard && _expression != '0')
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
                              child: _useKeyboard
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
                                        key: ValueKey<TransactionType>(_type),
                                        alignment: Alignment.centerRight,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            '$currencySymbol$_expression',
                                            textAlign: TextAlign.end,
                                            style: AppTextStyles.displayAmount(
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
                              setState(() => _useKeyboard = !_useKeyboard);
                            },
                            icon: Icon(
                              _useKeyboard
                                  ? Icons.dialpad_rounded
                                  : Icons.keyboard_rounded,
                              size: AppSpacing.iconSm,
                            ),
                            label: Text(
                              _useKeyboard ? 'Show keypad' : 'Use keyboard',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!_useKeyboard) ...<Widget>[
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
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      label: const Text(AppStrings.addAccount),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ] else ...<Widget>[
                    _AccountChipRow(
                      label: _type == TransactionType.transfer
                          ? AppStrings.fromAccountLabel
                          : 'Account',
                      accounts: widget.accounts,
                      selectedUid: _accountUid,
                      onSelected: (String uid) {
                        HapticFeedback.selectionClick();
                        setState(() => _accountUid = uid);
                      },
                    ),
                    if (_type == TransactionType.transfer) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      _AccountChipRow(
                        label: AppStrings.toAccountLabel,
                        accounts: widget.accounts,
                        selectedUid: _toAccountUid ?? '',
                        onSelected: (String uid) {
                          HapticFeedback.selectionClick();
                          setState(() => _toAccountUid = uid);
                        },
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (_type != TransactionType.transfer &&
                      visibleCategories.isNotEmpty) ...<Widget>[
                    Text(
                      'Category',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      height: 82,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: visibleCategories.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(width: AppSpacing.ms),
                        itemBuilder: (BuildContext context, int index) {
                          final cat = visibleCategories[index];
                          final isSelected = cat.uid == _categoryUid;
                          final catColor = Color(cat.colorValue);
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _categoryUid = isSelected ? '' : cat.uid;
                                _errorText = null;
                              });
                            },
                            child: SizedBox(
                              width: 66,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  AnimatedContainer(
                                    duration: disableAnimations
                                        ? AppDurations.zero
                                        : AppDurations.fast,
                                    padding: const EdgeInsets.all(AppDimens.s3),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? catColor
                                            : colorScheme.outlineVariant
                                                  .withValues(alpha: 0),
                                        width: AppDimens.s2,
                                      ),
                                    ),
                                    child: CategoryAvatar(
                                      iconName: cat.iconName,
                                      colorValue: cat.colorValue,
                                      size: AppDimens.avatarLg,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    cat.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: isSelected
                                          ? colorScheme.onSurface
                                          : colorScheme.onSurfaceVariant,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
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
                        label: Text(AppDateUtils.formatShortDate(_dateUtc)),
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
                  if (_errorText != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _errorText!,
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
                        onPressed: _submitting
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
                      onPressed: _submitting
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
      ),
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
                        ? AppColors.onHero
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

class _AccountChipRow extends StatelessWidget {
  const _AccountChipRow({
    required this.label,
    required this.accounts,
    required this.selectedUid,
    required this.onSelected,
  });

  final String label;
  final List<Account> accounts;
  final String selectedUid;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: AppDimens.chipRowHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: accounts.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              final account = accounts[index];
              final balance = CurrencyFormatter.format(
                account.openingBalanceMinor,
                currencyCode: account.currency,
              );
              return ChoiceChip(
                avatar: Container(
                  width: AppDimens.dotMd,
                  height: AppDimens.dotMd,
                  decoration: BoxDecoration(
                    color: Color(account.colorValue),
                    shape: BoxShape.circle,
                  ),
                ),
                label: Text('${account.name} · $balance'),
                selected: account.uid == selectedUid,
                onSelected: (_) => onSelected(account.uid),
              );
            },
          ),
        ),
      ],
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
