import 'dart:async';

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
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:expens_manage/features/tags/presentation/controller/tags_cubit.dart';
import 'package:expens_manage/features/tags/presentation/controller/tags_state.dart';
import 'package:expens_manage/features/tags/presentation/screens/tags_screen.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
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
  late List<String> _tagUids;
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
    _categories = List<Category>.from(widget.categories);
    _tagUids = List<String>.from(existing?.tagUids ?? const <String>[]);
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
      _keyboardAmountController.clear();
    });
  }

  void _toggleKeyboard() {
    HapticFeedback.selectionClick();
    setState(() {
      if (_useKeyboard) {
        final typed = _keyboardAmountController.text.trim();
        _expression = typed.isEmpty ? '0' : typed;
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
      tagUids: _tagUids,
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
          _tagUids.clear();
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

    TagsCubit? tagsCubit;
    try {
      tagsCubit = context.read<TagsCubit>();
    } catch (_) {
      tagsCubit = null;
    }
    CategoriesCubit? categoriesCubit;
    try {
      categoriesCubit = context.read<CategoriesCubit>();
    } catch (_) {
      categoriesCubit = null;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          Navigator.of(context).pop(_savedAny);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          leading: IconButton(
            tooltip: 'Close',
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
                    child: Text(
                      _submitting ? 'Saving...' : AppStrings.saveLabel,
                    ),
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
                    ),
                  ),
                  if (!_useKeyboard) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    StaggeredEntrance(
                      index: 1,
                      child: _KeypadGrid(
                        onKeyTap: _onKeypadTap,
                        onClearAll: _onClearAll,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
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
                    StaggeredEntrance(
                      index: 2,
                      child: _AccountSelector(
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
                    ),
                    if (_type == TransactionType.transfer) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      _AccountSelector(
                        label: AppStrings.toAccountLabel,
                        accounts: widget.accounts,
                        selectedUid: _toAccountUid ?? '',
                        onSelected: (String uid) {
                          HapticFeedback.selectionClick();
                          setState(() => _toAccountUid = uid);
                        },
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (_type != TransactionType.transfer &&
                      (visibleCategories.isNotEmpty ||
                          categoriesCubit != null)) ...<Widget>[
                    Text(
                      'Category',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    StaggeredEntrance(
                      index: 3,
                      child: SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount:
                              visibleCategories.length +
                              (categoriesCubit != null ? 1 : 0),
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(width: AppSpacing.ms),
                          itemBuilder: (BuildContext context, int index) {
                            if (index == visibleCategories.length) {
                              return _InlineAddCategoryChip(
                                onTap: () async {
                                  unawaited(HapticFeedback.selectionClick());
                                  final created = await openCategoryFormSheet(
                                    context,
                                    initialType: _type == TransactionType.income
                                        ? CategoryType.income
                                        : CategoryType.expense,
                                  );
                                  if (created != null && mounted) {
                                    setState(() {
                                      if (!_categories.any(
                                        (Category c) => c.uid == created.uid,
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
                              );
                            }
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
                                      padding: const EdgeInsets.all(
                                        AppDimens.s3,
                                      ),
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
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  StaggeredEntrance(
                    index: 4,
                    child: Column(
                      children: <Widget>[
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
                                AppDateUtils.formatShortDate(_dateUtc),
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
                        if (tagsCubit != null) ...<Widget>[
                          const SizedBox(height: AppSpacing.md),
                          _CustomTagsSelector(
                            selectedTagUids: _tagUids,
                            onToggleTag: (String uid) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                if (_tagUids.contains(uid)) {
                                  _tagUids.remove(uid);
                                } else {
                                  _tagUids.add(uid);
                                }
                              });
                            },
                            onCreateTag: () async {
                              unawaited(HapticFeedback.selectionClick());
                              final created = await openTagFormSheet(context);
                              if (created != null && mounted) {
                                setState(() {
                                  if (!_tagUids.contains(created.uid)) {
                                    _tagUids.add(created.uid);
                                  }
                                });
                              }
                            },
                          ),
                        ],
                      ],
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

class _AmountHeroCard extends StatelessWidget {
  const _AmountHeroCard({
    required this.useKeyboard,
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
  });

  final bool useKeyboard;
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.ms,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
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
              Expanded(
                child: useKeyboard
                    ? TextField(
                        controller: keyboardController,
                        keyboardType: const TextInputType.numberWithOptions(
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
                          key: ValueKey<TransactionType>(type),
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              '$currencySymbol$expression',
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
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              onPressed: onToggleKeyboard,
              icon: Icon(
                useKeyboard ? Icons.dialpad_rounded : Icons.keyboard_rounded,
                size: AppSpacing.iconSm,
              ),
              label: Text(useKeyboard ? 'Show keypad' : 'Use keyboard'),
            ),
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
                                  color: scheme.onSurface,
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

class _InlineAddCategoryChip extends StatelessWidget {
  const _InlineAddCategoryChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 66,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: AppDimens.avatarLg + AppDimens.s6,
              height: AppDimens.avatarLg + AppDimens.s6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.surfaceContainerLow,
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Icon(
                Icons.add_rounded,
                size: AppDimens.iconMd,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Add',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomTagsSelector extends StatelessWidget {
  const _CustomTagsSelector({
    required this.selectedTagUids,
    required this.onToggleTag,
    required this.onCreateTag,
  });

  final List<String> selectedTagUids;
  final ValueChanged<String> onToggleTag;
  final VoidCallback onCreateTag;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Tags',
          style: textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        BlocBuilder<TagsCubit, TagsState>(
          builder: (BuildContext context, TagsState state) {
            final tags = switch (state) {
              TagsSuccess(:final tags) => tags,
              _ => const <Tag>[],
            };
            return SizedBox(
              height: AppDimens.chipHeight,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  ...tags.map((Tag tag) {
                    final isSelected = selectedTagUids.contains(tag.uid);
                    final tagColor = Color(tag.colorValue);
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: FilterChip(
                        avatar: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: tagColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        label: Text(tag.name),
                        selected: isSelected,
                        onSelected: (_) => onToggleTag(tag.uid),
                      ),
                    );
                  }),
                  ActionChip(
                    avatar: Icon(
                      Icons.add_rounded,
                      size: AppDimens.iconSm,
                      color: scheme.primary,
                    ),
                    label: Text(
                      'New tag',
                      style: TextStyle(color: scheme.primary),
                    ),
                    onPressed: onCreateTag,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
