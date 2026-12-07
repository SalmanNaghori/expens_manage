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
import 'package:expens_manage/features/categories/presentation/controller/categories_cubit.dart';
import 'package:expens_manage/features/categories/presentation/screens/categories_screen.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/category_selector.dart';
import 'package:expens_manage/shared/widgets/staggered_entrance.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Arguments passed when navigating to [AddTransactionScreen].
class AddTransactionArgs {
  /// Creates [AddTransactionArgs].
  const AddTransactionArgs({
    required this.accounts,
    required this.categories,
    this.existing,
    this.initialType,
  });

  final List<Account> accounts;
  final List<Category> categories;
  final TransactionEntry? existing;
  final TransactionType? initialType;
}

/// Full-screen Add / Edit Transaction page opened via a native [Hero]
/// transition from the bottom-right floating action button.
class AddTransactionScreen extends StatefulWidget {
  /// Creates an [AddTransactionScreen].
  const AddTransactionScreen({
    super.key,
    required this.accounts,
    required this.categories,
    this.existing,
    this.initialType,
  });

  /// Stable [Hero] tag shared with the bottom-right FAB.
  static const String heroTag = 'add_transaction_fab_hero';

  /// Custom [CreateRectTween] for smooth circular-to-card morphing.
  static RectTween createHeroRectTween(Rect? begin, Rect? end) {
    return MaterialRectArcTween(begin: begin, end: end);
  }

  final List<Account> accounts;
  final List<Category> categories;
  final TransactionEntry? existing;
  final TransactionType? initialType;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  static const List<String> _operators = <String>['÷', '×', '−', '+'];

  late TransactionType _type;
  late String _accountUid;
  String? _toAccountUid;
  late String _categoryUid;
  late List<Category> _categories;
  late DateTime _dateUtc;
  late String _expression;
  late final TextEditingController _keyboardAmountController;
  late final TextEditingController _payeeController;
  late final TextEditingController _noteController;
  bool _useKeyboard = false;
  bool _keypadExpanded = true;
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
    _categories = List<Category>.from(widget.categories);
    _dateUtc = existing?.dateUtc ?? AppDateUtils.nowUtc();
    _expression = existing == null
        ? '0'
        : MoneyUtils.toDecimalString(existing.amountMinor);
    _keyboardAmountController = TextEditingController(
      text: _expression == '0' ? '' : _expression,
    );
    _payeeController = TextEditingController(text: existing?.payee ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');
    if (existing != null) {
      _keypadExpanded = false;
    }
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
      _keyboardAmountController.clear();
    });
  }

  void _toggleKeyboard() {
    HapticFeedback.selectionClick();
    setState(() {
      if (_useKeyboard) {
        final typed = _keyboardAmountController.text.trim();
        _expression = typed.isEmpty ? '0' : typed;
        _keypadExpanded = true;
      } else {
        final evaluated = _evaluateExpression(_expression);
        _keyboardAmountController.text = evaluated == '0' ? '' : evaluated;
      }
      _useKeyboard = !_useKeyboard;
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

  void _swapTransferAccounts() {
    if (_toAccountUid == null || _toAccountUid!.isEmpty) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      final previousFrom = _accountUid;
      _accountUid = _toAccountUid!;
      _toAccountUid = previousFrom;
      _errorText = null;
    });
  }

  Future<void> _submit({required bool addAnother}) async {
    if (_submitting) {
      return;
    }
    if (widget.accounts.isEmpty) {
      setState(() => _errorText = AppStrings.createAccountFirst);
      return;
    }
    if (_type != TransactionType.transfer &&
        _categoryUid.isEmpty &&
        _categories.isNotEmpty) {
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
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Transaction saved')));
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

    final visibleCategories = _categories.where((Category c) {
      if (_type == TransactionType.income) {
        return c.type == CategoryType.income;
      }
      return c.type == CategoryType.expense;
    }).toList();

    CategoriesCubit? categoriesCubit;
    try {
      categoriesCubit = context.read<CategoriesCubit>();
    } catch (_) {
      categoriesCubit = null;
    }

    final saveLabel = widget.existing != null
        ? 'Update'
        : switch (_type) {
            TransactionType.expense => 'Save Expense',
            TransactionType.income => 'Save Income',
            TransactionType.transfer => 'Save Transfer',
          };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          Navigator.of(context).pop(_savedAny);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: AppStrings.cancelLabel,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(_savedAny),
          ),
          title: Text(
            widget.existing == null
                ? AppStrings.addTransaction
                : 'Edit Transaction',
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border(
                top: BorderSide(color: colorScheme.outlineVariant),
              ),
            ),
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
                    style: FilledButton.styleFrom(
                      backgroundColor: typeAccent,
                      foregroundColor: AppColors.onColor(typeAccent),
                    ),
                    onPressed: _submitting
                        ? null
                        : () => _submit(addAnother: false),
                    child: Text(_submitting ? 'Saving...' : saveLabel),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: Hero(
          tag: AddTransactionScreen.heroTag,
          createRectTween: AddTransactionScreen.createHeroRectTween,
          child: Material(
            type: MaterialType.transparency,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _TypeSelectorBar(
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
                  const SizedBox(height: AppSpacing.md),
                  StaggeredEntrance(
                    index: 0,
                    child: _AmountHeroCard(
                      useKeyboard: _useKeyboard,
                      keypadExpanded: _keypadExpanded,
                      hasOperator: _hasOperator,
                      expression: _expression,
                      currencySymbol: currencySymbol,
                      type: _type,
                      typeAccent: typeAccent,
                      disableAnimations: disableAnimations,
                      keyboardController: _keyboardAmountController,
                      onEvaluate: () => _onKeypadTap('='),
                      onClear: _onClearAll,
                      onToggleKeyboard: _toggleKeyboard,
                      onToggleKeypadExpanded: () {
                        HapticFeedback.selectionClick();
                        setState(() => _keypadExpanded = !_keypadExpanded);
                      },
                    ),
                  ),
                  AnimatedSize(
                    duration: disableAnimations
                        ? AppDurations.zero
                        : AppDurations.normal,
                    curve: AppCurves.emphasized,
                    child: (!_useKeyboard && _keypadExpanded)
                        ? Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: _KeypadGrid(
                              onKeyTap: _onKeypadTap,
                              onClearAll: _onClearAll,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (widget.accounts.isEmpty)
                    AppCard(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop(false);
                          context.push(AppRoutes.accounts);
                        },
                        icon: const Icon(Icons.account_balance_wallet_outlined),
                        label: const Text(AppStrings.addAccount),
                      ),
                    )
                  else
                    StaggeredEntrance(
                      index: 1,
                      child: AppCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _AccountSelector(
                              label: _type == TransactionType.transfer
                                  ? AppStrings.fromAccountLabel
                                  : 'Account',
                              accounts: widget.accounts,
                              selectedUid: _accountUid,
                              onSelected: (String uid) {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  _accountUid = uid;
                                  _errorText = null;
                                });
                              },
                            ),
                            if (_type == TransactionType.transfer) ...<Widget>[
                              const SizedBox(height: AppSpacing.xs),
                              Center(
                                child: IconButton.filledTonal(
                                  tooltip: 'Swap accounts',
                                  onPressed: _swapTransferAccounts,
                                  icon: const Icon(Icons.swap_vert_rounded),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              _AccountSelector(
                                label: AppStrings.toAccountLabel,
                                accounts: widget.accounts,
                                selectedUid: _toAccountUid ?? '',
                                onSelected: (String uid) {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _toAccountUid = uid;
                                    _errorText = null;
                                  });
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  if (_type != TransactionType.transfer &&
                      (visibleCategories.isNotEmpty ||
                          categoriesCubit != null)) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    StaggeredEntrance(
                      index: 2,
                      child: AppCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    'Category',
                                    style: textTheme.titleSmall?.copyWith(
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                Text(
                                  _type == TransactionType.income
                                      ? 'Income'
                                      : 'Expense',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: typeAccent,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            CategorySelector(
                              categories: visibleCategories,
                              selectedCategoryUid: _categoryUid,
                              isWrap: true,
                              onCategorySelected: (String uid) {
                                setState(() {
                                  _categoryUid = uid;
                                  _errorText = null;
                                });
                              },
                              onAddCategory: categoriesCubit == null
                                  ? null
                                  : () async {
                                      final created =
                                          await openCategoryFormSheet(
                                            context,
                                            initialType:
                                                _type == TransactionType.income
                                                ? CategoryType.income
                                                : CategoryType.expense,
                                          );
                                      if (created != null && mounted) {
                                        setState(() {
                                          if (!_categories.any(
                                            (Category c) =>
                                                c.uid == created.uid,
                                          )) {
                                            _categories = <Category>[
                                              ..._categories,
                                              created,
                                            ];
                                          }
                                          _categoryUid = created.uid;
                                          _errorText = null;
                                        });
                                      }
                                    },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  StaggeredEntrance(
                    index: 3,
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            'Details',
                            style: textTheme.titleSmall?.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _DateSelectorRow(
                            dateUtc: _dateUtc,
                            onPickDate: _pickDate,
                            onSelectQuickDate: (DateTime date) {
                              HapticFeedback.selectionClick();
                              setState(() => _dateUtc = date);
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _payeeController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: AppStrings.payeeLabel,
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _noteController,
                            minLines: 1,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: AppStrings.noteLabel,
                              prefixIcon: Icon(Icons.notes_rounded),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_errorText != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.error_outline_rounded,
                            size: AppDimens.iconSm,
                            color: colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              _errorText!,
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onErrorContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeSelectorBar extends StatelessWidget {
  const _TypeSelectorBar({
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
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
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
          final icon = switch (type) {
            TransactionType.expense => Icons.arrow_upward_rounded,
            TransactionType.income => Icons.arrow_downward_rounded,
            TransactionType.transfer => Icons.swap_horiz_rounded,
          };
          final fgColor = isSelected
              ? AppColors.onColor(activeColor)
              : scheme.onSurfaceVariant;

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
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(icon, size: AppDimens.iconXs, color: fgColor),
                    const SizedBox(width: AppSpacing.xxs),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: fgColor,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _AmountHeroCard extends StatelessWidget {
  const _AmountHeroCard({
    required this.useKeyboard,
    required this.keypadExpanded,
    required this.hasOperator,
    required this.expression,
    required this.currencySymbol,
    required this.type,
    required this.typeAccent,
    required this.disableAnimations,
    required this.keyboardController,
    required this.onEvaluate,
    required this.onClear,
    required this.onToggleKeyboard,
    required this.onToggleKeypadExpanded,
  });

  final bool useKeyboard;
  final bool keypadExpanded;
  final bool hasOperator;
  final String expression;
  final String currencySymbol;
  final TransactionType type;
  final Color typeAccent;
  final bool disableAnimations;
  final TextEditingController keyboardController;
  final VoidCallback onEvaluate;
  final VoidCallback onClear;
  final VoidCallback onToggleKeyboard;
  final VoidCallback onToggleKeypadExpanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AnimatedContainer(
      duration: disableAnimations ? AppDurations.zero : AppDurations.fast,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: typeAccent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: typeAccent.withValues(alpha: 0.35),
          width: 1.25,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'Amount',
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              if (!useKeyboard && hasOperator)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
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
                    onPressed: onEvaluate,
                    child: const Text('='),
                  ),
                ),
              if (!useKeyboard && expression != '0')
                IconButton(
                  tooltip: 'Clear',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.close_rounded,
                    size: AppDimens.iconSm,
                    color: scheme.onSurfaceVariant,
                  ),
                  onPressed: onClear,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (useKeyboard)
            TextField(
              controller: keyboardController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              style: AppTextStyles.displayAmount(
                context,
                color: typeAccent,
              ).copyWith(fontSize: 40),
              decoration: InputDecoration(
                prefixText: '$currencySymbol ',
                prefixStyle: AppTextStyles.titleAmount(
                  context,
                  color: typeAccent.withValues(alpha: 0.8),
                ),
                hintText: '0',
                filled: false,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xs,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            )
          else
            GestureDetector(
              onTap: onToggleKeypadExpanded,
              child: AnimatedSwitcher(
                duration: disableAnimations
                    ? AppDurations.zero
                    : AppDurations.fast,
                child: Center(
                  key: ValueKey<TransactionType>(type),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$currencySymbol$expression',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.displayAmount(
                        context,
                        color: typeAccent,
                      ).copyWith(fontSize: 42),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: <Widget>[
              if (!useKeyboard)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: onToggleKeypadExpanded,
                  icon: Icon(
                    keypadExpanded
                        ? Icons.expand_less_rounded
                        : Icons.dialpad_rounded,
                    size: AppSpacing.iconSm,
                  ),
                  label: Text(keypadExpanded ? 'Hide keypad' : 'Expand keypad'),
                )
              else
                const SizedBox.shrink(),
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: onToggleKeyboard,
                icon: Icon(
                  useKeyboard ? Icons.dialpad_rounded : Icons.keyboard_rounded,
                  size: AppSpacing.iconSm,
                ),
                label: Text(useKeyboard ? 'Show keypad' : 'Use keyboard'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountSelector extends StatelessWidget {
  const _AccountSelector({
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

class _DateSelectorRow extends StatelessWidget {
  const _DateSelectorRow({
    required this.dateUtc,
    required this.onPickDate,
    required this.onSelectQuickDate,
  });

  final DateTime dateUtc;
  final VoidCallback onPickDate;
  final ValueChanged<DateTime> onSelectQuickDate;

  @override
  Widget build(BuildContext context) {
    final now = AppDateUtils.nowUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final selectedDay = DateTime.utc(dateUtc.year, dateUtc.month, dateUtc.day);
    final isToday = selectedDay == today;
    final isYesterday = selectedDay == yesterday;

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        ActionChip(
          avatar: const Icon(
            Icons.calendar_today_rounded,
            size: AppSpacing.iconSm,
          ),
          label: Text(AppDateUtils.formatShortDate(dateUtc)),
          onPressed: onPickDate,
        ),
        ChoiceChip(
          label: const Text('Today'),
          selected: isToday,
          onSelected: (_) => onSelectQuickDate(today),
        ),
        ChoiceChip(
          label: const Text('Yesterday'),
          selected: isYesterday,
          onSelected: (_) => onSelectQuickDate(yesterday),
        ),
      ],
    );
  }
}

class _KeypadGrid extends StatelessWidget {
  const _KeypadGrid({required this.onKeyTap, required this.onClearAll});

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
                                  color: isOperator
                                      ? scheme.primary
                                      : scheme.onSurface,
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
