import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/theme/app_typography.dart';
import 'package:expens_manage/core/utils/currency_catalog.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_cubit.dart';
import 'package:expens_manage/features/categories/presentation/screens/category_form_screen.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/shared/widgets/account_selector.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_date_picker_sheet.dart';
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

class _AddTxFormState {
  const _AddTxFormState({
    required this.type,
    required this.accountUid,
    this.toAccountUid,
    required this.categoryUid,
    required this.categories,
    required this.dateUtc,
    required this.expression,
    this.useKeyboard = true,
    this.keypadExpanded = false,
    this.errorText,
    this.submitting = false,
    this.savedAny = false,
  });

  final TransactionType type;
  final String accountUid;
  final String? toAccountUid;
  final String categoryUid;
  final List<Category> categories;
  final DateTime dateUtc;
  final String expression;
  final bool useKeyboard;
  final bool keypadExpanded;
  final String? errorText;
  final bool submitting;
  final bool savedAny;

  _AddTxFormState copyWith({
    TransactionType? type,
    String? accountUid,
    String? toAccountUid,
    String? categoryUid,
    List<Category>? categories,
    DateTime? dateUtc,
    String? expression,
    bool? useKeyboard,
    bool? keypadExpanded,
    String? errorText,
    bool clearError = false,
    bool? submitting,
    bool? savedAny,
  }) {
    return _AddTxFormState(
      type: type ?? this.type,
      accountUid: accountUid ?? this.accountUid,
      toAccountUid: toAccountUid ?? this.toAccountUid,
      categoryUid: categoryUid ?? this.categoryUid,
      categories: categories ?? this.categories,
      dateUtc: dateUtc ?? this.dateUtc,
      expression: expression ?? this.expression,
      useKeyboard: useKeyboard ?? this.useKeyboard,
      keypadExpanded: keypadExpanded ?? this.keypadExpanded,
      errorText: clearError ? null : (errorText ?? this.errorText),
      submitting: submitting ?? this.submitting,
      savedAny: savedAny ?? this.savedAny,
    );
  }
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

  late final ValueNotifier<_AddTxFormState> _formNotifier;
  late final TextEditingController _keyboardAmountController;
  late final TextEditingController _payeeController;
  late final TextEditingController _noteController;

  List<Account> get _activeAccounts =>
      widget.accounts.where((Account a) => !a.isArchived).toList();

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final activeAccounts = _activeAccounts;
    final initialExpr = existing == null
        ? '0'
        : MoneyUtils.toDecimalString(existing.amountMinor);
    _formNotifier = ValueNotifier<_AddTxFormState>(
      _AddTxFormState(
        type: existing?.type ?? widget.initialType ?? TransactionType.expense,
        accountUid:
            existing?.accountUid ??
            (activeAccounts.isNotEmpty ? activeAccounts.first.uid : ''),
        toAccountUid:
            existing?.toAccountUid ??
            (activeAccounts.length > 1 ? activeAccounts[1].uid : null),
        categoryUid: existing?.categoryUid ?? '',
        categories: List<Category>.from(widget.categories),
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
    _formNotifier.dispose();
    _keyboardAmountController.dispose();
    _payeeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool _hasOperator(String expr) =>
      _operators.any((String op) => expr.contains(op));

  void _onKeypadTap(String key) {
    HapticFeedback.lightImpact();
    final form = _formNotifier.value;
    if (key == '⌫') {
      final next = form.expression.length <= 1
          ? '0'
          : form.expression.substring(0, form.expression.length - 1);
      _formNotifier.value = form.copyWith(expression: next, clearError: true);
      return;
    }
    if (key == '=') {
      _formNotifier.value = form.copyWith(
        expression: _evaluateExpression(form.expression),
        clearError: true,
      );
      return;
    }
    if (key == '00') {
      final nextExpr = form.expression == '0' ? '0' : '${form.expression}00';
      _formNotifier.value = form.copyWith(
        expression: nextExpr,
        clearError: true,
      );
      return;
    }
    final nextExpr =
        form.expression == '0' &&
            !const <String>['.', '÷', '×', '−', '+'].contains(key)
        ? key
        : '${form.expression}$key';
    _formNotifier.value = form.copyWith(expression: nextExpr, clearError: true);
  }

  void _onClearAll() {
    HapticFeedback.mediumImpact();
    _keyboardAmountController.clear();
    _formNotifier.value = _formNotifier.value.copyWith(
      expression: '0',
      clearError: true,
    );
  }

  void _toggleKeyboard() {
    HapticFeedback.selectionClick();
    final form = _formNotifier.value;
    if (form.useKeyboard) {
      FocusScope.of(context).unfocus();
      final typed = _keyboardAmountController.text.trim();
      _formNotifier.value = form.copyWith(
        expression: typed.isEmpty ? '0' : typed,
        keypadExpanded: true,
        useKeyboard: false,
      );
    } else {
      final evaluated = _evaluateExpression(form.expression);
      _keyboardAmountController.text = evaluated == '0' ? '' : evaluated;
      _formNotifier.value = form.copyWith(
        expression: evaluated,
        keypadExpanded: false,
        useKeyboard: true,
      );
    }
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
    if (result == result.roundToDouble()) {
      return result.toInt().toString();
    }
    return result.toStringAsFixed(2);
  }

  void _swapTransferAccounts() {
    HapticFeedback.selectionClick();
    final form = _formNotifier.value;
    final currentTo = form.toAccountUid;
    if (currentTo == null || currentTo.isEmpty) {
      return;
    }
    _formNotifier.value = form.copyWith(
      accountUid: currentTo,
      toAccountUid: form.accountUid,
    );
  }

  void _popRoute(bool result) {
    if (GoRouter.maybeOf(context) != null) {
      context.pop(result);
    } else {
      Navigator.of(context).pop(result);
    }
  }

  Future<void> _submit({required bool addAnother}) async {
    final form = _formNotifier.value;
    if (form.submitting) {
      return;
    }
    if (_activeAccounts.isEmpty) {
      _formNotifier.value = form.copyWith(
        errorText: AppStrings.createAccountFirst,
      );
      return;
    }
    if (form.type == TransactionType.transfer &&
        (form.toAccountUid == null ||
            form.toAccountUid!.isEmpty ||
            form.toAccountUid == form.accountUid)) {
      _formNotifier.value = form.copyWith(
        errorText: 'Please select a different destination account.',
      );
      return;
    }
    if (form.type != TransactionType.transfer &&
        form.categoryUid.isEmpty &&
        form.categories.isNotEmpty) {
      _formNotifier.value = form.copyWith(
        errorText: context.l10n.selectCategoryError,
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
    final selectedAccount = _activeAccounts.cast<Account?>().firstWhere(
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
        errorText: context.l10n.validAmountError,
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
          savedAny: true,
        );
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.transactionSavedMessage)),
          );
      } else {
        _formNotifier.value = _formNotifier.value.copyWith(savedAny: true);
        await showSuccessConfirmation(
          context,
          message: widget.existing == null
              ? context.l10n.transactionSavedMessage
              : context.l10n.updatedMessage,
        );
        if (mounted) {
          _popRoute(true);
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

    CategoriesCubit? categoriesCubit;
    try {
      categoriesCubit = context.read<CategoriesCubit>();
    } catch (_) {
      categoriesCubit = null;
    }

    return ValueListenableBuilder<_AddTxFormState>(
      valueListenable: _formNotifier,
      builder: (BuildContext context, _AddTxFormState form, _) {
        final typeAccent = switch (form.type) {
          TransactionType.income => appColors.income,
          TransactionType.expense => appColors.expense,
          TransactionType.transfer => appColors.transfer,
        };

        final activeAccounts = _activeAccounts;
        final selectedAccount = activeAccounts.cast<Account?>().firstWhere(
          (Account? a) => a?.uid == form.accountUid,
          orElse: () => activeAccounts.isNotEmpty ? activeAccounts.first : null,
        );
        final currencyCode = selectedAccount?.currency ?? 'INR';
        final currencySymbol = CurrencyCatalog.findByCode(currencyCode).symbol;

        final visibleCategories = form.categories.where((Category c) {
          if (form.type == TransactionType.income) {
            return c.type == CategoryType.income;
          }
          return c.type == CategoryType.expense;
        }).toList();

        final hasOp = _hasOperator(form.expression);
        final preview = hasOp ? _evaluateExpression(form.expression) : null;
        final evaluatedPreview = (preview != null && preview != form.expression)
            ? preview
            : null;

        final l10n = context.l10n;
        final saveLabel = widget.existing != null
            ? l10n.updateLabel
            : switch (form.type) {
                TransactionType.expense => l10n.saveExpenseLabel,
                TransactionType.income => l10n.saveIncomeLabel,
                TransactionType.transfer => l10n.saveTransferLabel,
              };

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (!didPop) {
              _popRoute(form.savedAny);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: AppStrings.cancelLabel,
                onPressed: () => _popRoute(form.savedAny),
                icon: const Icon(Icons.close_rounded),
              ),
              title: Text(
                widget.existing == null
                    ? AppStrings.addTransaction
                    : AppStrings.editTransaction,
              ),
            ),
            bottomNavigationBar: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: <Widget>[
                    if (widget.existing == null) ...<Widget>[
                      Expanded(
                        child: OutlinedButton(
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
                        style: FilledButton.styleFrom(
                          backgroundColor: typeAccent,
                          foregroundColor: AppColors.onColor(typeAccent),
                        ),
                        onPressed: form.submitting
                            ? null
                            : () => _submit(addAnother: false),
                        child: Text(
                          form.submitting ? l10n.savingLabel : saveLabel,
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
              flightShuttleBuilder:
                  (
                    BuildContext flightContext,
                    Animation<double> animation,
                    HeroFlightDirection flightDirection,
                    BuildContext fromHeroContext,
                    BuildContext toHeroContext,
                  ) {
                    final Hero toHero = toHeroContext.widget as Hero;
                    return Material(
                      color: Theme.of(flightContext).colorScheme.surface,
                      child: toHero.child,
                    );
                  },
              child: Material(
                color: colorScheme.surface,
                child: Column(
                  children: <Widget>[
                    Expanded(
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
                            // 1. Transaction type selector: Expense / Income / Transfer
                            _TypeSelectorBar(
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
                            const SizedBox(height: AppSpacing.sm),
                            // 2. Description / Transaction Title
                            StaggeredEntrance(
                              index: 0,
                              child: AppCard(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: TextField(
                                  controller: _payeeController,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    labelText: 'Description / Title',
                                    hintText: 'e.g. Grocery, Salary, Rent',
                                    prefixIcon: Icon(Icons.edit_note_rounded),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            // 3. Amount input with currency symbol/code & calculator icon
                            StaggeredEntrance(
                              index: 1,
                              child: _AmountHeroCard(
                                useKeyboard: form.useKeyboard,
                                keypadExpanded: form.keypadExpanded,
                                evaluatedPreview: evaluatedPreview,
                                expression: form.expression,
                                currencyCode: currencyCode,
                                currencySymbol: currencySymbol,
                                type: form.type,
                                typeAccent: typeAccent,
                                disableAnimations: disableAnimations,
                                keyboardController: _keyboardAmountController,
                                onClear: _onClearAll,
                                onToggleKeyboard: _toggleKeyboard,
                                onToggleKeypadExpanded: () {
                                  HapticFeedback.selectionClick();
                                  _formNotifier.value = form.copyWith(
                                    keypadExpanded: !form.keypadExpanded,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            // 4. Optional Note
                            StaggeredEntrance(
                              index: 2,
                              child: AppCard(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: TextField(
                                  controller: _noteController,
                                  minLines: 1,
                                  maxLines: 3,
                                  decoration: const InputDecoration(
                                    labelText: 'Note (Optional)',
                                    prefixIcon: Icon(Icons.notes_rounded),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            // 5. Date selector
                            StaggeredEntrance(
                              index: 3,
                              child: AppCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm,
                                ),
                                child: _DateSelectorRow(
                                  dateUtc: form.dateUtc,
                                  onPickDate: _pickDate,
                                  onSelectQuickDate: (DateTime date) {
                                    HapticFeedback.selectionClick();
                                    _formNotifier.value = form.copyWith(
                                      dateUtc: date,
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            // 6. Account / Bank selector (must appear before Category)
                            if (activeAccounts.isEmpty)
                              AppCard(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    _popRoute(false);
                                    context.push(AppRoutes.accounts);
                                  },
                                  icon: const Icon(
                                    Icons.account_balance_wallet_outlined,
                                  ),
                                  label: const Text(AppStrings.addAccount),
                                ),
                              )
                            else
                              StaggeredEntrance(
                                index: 4,
                                child: AppCard(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      AccountSelector(
                                        label:
                                            form.type ==
                                                TransactionType.transfer
                                            ? AppStrings.fromAccountLabel
                                            : 'Account',
                                        accounts: activeAccounts,
                                        selectedUid: form.accountUid,
                                        onSelected: (String uid) {
                                          HapticFeedback.selectionClick();
                                          String? nextTo = form.toAccountUid;
                                          if (form.type ==
                                                  TransactionType.transfer &&
                                              nextTo == uid) {
                                            nextTo = activeAccounts
                                                .where(
                                                  (Account a) => a.uid != uid,
                                                )
                                                .map((Account a) => a.uid)
                                                .firstOrNull;
                                          }
                                          _formNotifier.value = form.copyWith(
                                            accountUid: uid,
                                            toAccountUid: nextTo,
                                            clearError: true,
                                          );
                                        },
                                      ),
                                      if (form.type ==
                                          TransactionType.transfer) ...<Widget>[
                                        const SizedBox(height: AppSpacing.xs),
                                        Center(
                                          child: IconButton.filledTonal(
                                            tooltip: 'Swap accounts',
                                            onPressed: _swapTransferAccounts,
                                            icon: const Icon(
                                              Icons.swap_vert_rounded,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        AccountSelector(
                                          label: AppStrings.toAccountLabel,
                                          accounts: activeAccounts,
                                          selectedUid: form.toAccountUid ?? '',
                                          disabledUid: form.accountUid,
                                          onSelected: (String uid) {
                                            HapticFeedback.selectionClick();
                                            _formNotifier.value = form.copyWith(
                                              toAccountUid: uid,
                                              clearError: true,
                                            );
                                          },
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            // 7. Category selector (hidden for Transfer)
                            if (form.type != TransactionType.transfer &&
                                (visibleCategories.isNotEmpty ||
                                    categoriesCubit != null)) ...<Widget>[
                              const SizedBox(height: AppSpacing.sm),
                              StaggeredEntrance(
                                index: 5,
                                child: AppCard(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: Text(
                                              'Category',
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                    color:
                                                        colorScheme.onSurface,
                                                  ),
                                            ),
                                          ),
                                          Text(
                                            form.type == TransactionType.income
                                                ? 'Income'
                                                : 'Expense',
                                            style: textTheme.labelSmall
                                                ?.copyWith(color: typeAccent),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      CategorySelector(
                                        categories: visibleCategories,
                                        selectedCategoryUid: form.categoryUid,
                                        isWrap: true,
                                        onCategorySelected: (String uid) {
                                          _formNotifier.value = form.copyWith(
                                            categoryUid: uid,
                                            clearError: true,
                                          );
                                        },
                                        onAddCategory: categoriesCubit == null
                                            ? null
                                            : () async {
                                                final created = await context
                                                    .push<Category>(
                                                      AppRoutes.categoryForm,
                                                      extra: CategoryFormArgs(
                                                        initialType:
                                                            form.type ==
                                                                TransactionType
                                                                    .income
                                                            ? CategoryType
                                                                  .income
                                                            : CategoryType
                                                                  .expense,
                                                      ),
                                                    );
                                                if (created != null &&
                                                    mounted) {
                                                  final nextCats =
                                                      form.categories.any(
                                                        (Category c) =>
                                                            c.uid ==
                                                            created.uid,
                                                      )
                                                      ? form.categories
                                                      : <Category>[
                                                          ...form.categories,
                                                          created,
                                                        ];
                                                  _formNotifier
                                                      .value = _formNotifier
                                                      .value
                                                      .copyWith(
                                                        categories: nextCats,
                                                        categoryUid:
                                                            created.uid,
                                                        clearError: true,
                                                      );
                                                }
                                              },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (form.errorText != null) ...<Widget>[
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
                                        form.errorText!,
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
                    AnimatedSize(
                      duration: disableAnimations
                          ? AppDurations.zero
                          : AppDurations.normal,
                      curve: AppCurves.emphasized,
                      child: (!form.useKeyboard && form.keypadExpanded)
                          ? Container(
                              decoration: BoxDecoration(
                                color: colorScheme.surface,
                                border: Border(
                                  top: BorderSide(
                                    color: colorScheme.outlineVariant,
                                  ),
                                ),
                              ),
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.ms,
                                AppSpacing.sm,
                                AppSpacing.ms,
                                AppSpacing.xs,
                              ),
                              child: _KeypadGrid(
                                hasOperator: hasOp,
                                typeAccent: typeAccent,
                                onKeyTap: _onKeypadTap,
                                onClearAll: _onClearAll,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
        children:
            const <TransactionType>[
              TransactionType.expense,
              TransactionType.income,
              TransactionType.transfer,
            ].map((TransactionType type) {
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
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimens.s10,
                    ),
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
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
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
    required this.evaluatedPreview,
    required this.expression,
    required this.currencyCode,
    required this.currencySymbol,
    required this.type,
    required this.typeAccent,
    required this.disableAnimations,
    required this.keyboardController,
    required this.onClear,
    required this.onToggleKeyboard,
    required this.onToggleKeypadExpanded,
  });

  final bool useKeyboard;
  final bool keypadExpanded;
  final String? evaluatedPreview;
  final String expression;
  final String currencyCode;
  final String currencySymbol;
  final TransactionType type;
  final Color typeAccent;
  final bool disableAnimations;
  final TextEditingController keyboardController;
  final VoidCallback onClear;
  final VoidCallback onToggleKeyboard;
  final VoidCallback onToggleKeypadExpanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: disableAnimations ? AppDurations.zero : AppDurations.fast,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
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
                '${context.l10n.amountLabel} · $currencyCode',
                style: context.fontMedium12.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              if (!useKeyboard && expression != '0')
                IconButton(
                  tooltip: context.l10n.clearLabel,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.close_rounded,
                    size: AppDimens.iconSm,
                    color: scheme.onSurfaceVariant,
                  ),
                  onPressed: onClear,
                ),
              if (!useKeyboard)
                IconButton(
                  tooltip: 'Close calculator',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.calculate_rounded,
                    size: AppDimens.iconMd,
                    color: typeAccent,
                  ),
                  onPressed: onToggleKeyboard,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (useKeyboard)
            TextField(
              controller: keyboardController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.start,
              style: AppTextStyles.displayAmount(
                context,
                color: typeAccent,
              ).copyWith(fontSize: 34),
              decoration: InputDecoration(
                prefixText: '$currencySymbol ',
                prefixStyle: AppTextStyles.titleAmount(
                  context,
                  color: typeAccent.withValues(alpha: 0.8),
                ).copyWith(fontSize: 28),
                hintText: '0',
                filled: false,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xs,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                suffixIcon: IconButton(
                  tooltip: 'Open calculator',
                  icon: Icon(Icons.calculate_outlined, color: typeAccent),
                  onPressed: onToggleKeyboard,
                ),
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
                      ).copyWith(fontSize: 36),
                    ),
                  ),
                ),
              ),
            ),
          if (!useKeyboard && evaluatedPreview != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Text(
                '= $currencySymbol$evaluatedPreview',
                textAlign: TextAlign.center,
                style: context.fontMedium14.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.xxs),
        ],
      ),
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
          label: Text(context.l10n.todayLabel),
          selected: isToday,
          onSelected: (_) => onSelectQuickDate(today),
        ),
        ChoiceChip(
          label: Text(context.l10n.yesterdayLabel),
          selected: isYesterday,
          onSelected: (_) => onSelectQuickDate(yesterday),
        ),
      ],
    );
  }
}

class _KeypadGrid extends StatelessWidget {
  const _KeypadGrid({
    required this.hasOperator,
    required this.typeAccent,
    required this.onKeyTap,
    required this.onClearAll,
  });

  final bool hasOperator;
  final Color typeAccent;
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
    const keyHeight = 40.0;

    Widget buildKey({
      required String label,
      required VoidCallback onTap,
      VoidCallback? onLongPress,
      int flex = 1,
      Color? bgColor,
      Color? fgColor,
      BorderSide? side,
    }) {
      return Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.s3),
          child: Material(
            color: bgColor ?? scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              side: side ?? BorderSide(color: scheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              onLongPress: onLongPress,
              child: SizedBox(
                height: keyHeight,
                child: Center(
                  child: Text(
                    label,
                    style: context.fontSemiBold16.copyWith(
                      color: fgColor ?? scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ..._rows.map((List<String> row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Row(
              children: row.map((String key) {
                final isOperator = _operators.contains(key);
                return buildKey(
                  label: key,
                  bgColor: isOperator
                      ? scheme.surfaceContainer
                      : scheme.surfaceContainerLow,
                  fgColor: isOperator ? typeAccent : scheme.onSurface,
                  onTap: () => onKeyTap(key),
                  onLongPress: key == '⌫' ? onClearAll : null,
                );
              }).toList(),
            ),
          );
        }),
        Row(
          children: <Widget>[
            buildKey(
              label: 'C',
              bgColor: scheme.surfaceContainer,
              fgColor: scheme.onSurfaceVariant,
              onTap: onClearAll,
            ),
            buildKey(
              label: '00',
              bgColor: scheme.surfaceContainerLow,
              fgColor: scheme.onSurface,
              onTap: () => onKeyTap('00'),
            ),
            buildKey(
              label: '=',
              flex: 2,
              bgColor: hasOperator
                  ? typeAccent
                  : typeAccent.withValues(alpha: 0.14),
              fgColor: hasOperator ? AppColors.onColor(typeAccent) : typeAccent,
              side: BorderSide(
                color: hasOperator
                    ? typeAccent
                    : typeAccent.withValues(alpha: 0.35),
              ),
              onTap: () => onKeyTap('='),
            ),
          ],
        ),
      ],
    );
  }
}
