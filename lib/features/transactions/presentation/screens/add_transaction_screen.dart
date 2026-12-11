import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_cubit.dart';
import 'package:expens_manage/features/categories/presentation/screens/category_form_screen.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/recurring/data/models/transaction_template_ob.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/tx_attachment_section.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/tx_category_section.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/tx_date_time_selector.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/tx_input_fields.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/tx_keypad_grid.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/tx_save_options_sheet.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/tx_split_save_button.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/tx_type_selector_bar.dart';
import 'package:expens_manage/shared/widgets/account_selector.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_date_picker_sheet.dart';
import 'package:expens_manage/shared/widgets/staggered_entrance.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Navigation arguments passed when navigating to [AddTransactionScreen].
class AddTransactionArgs {
  /// Creates [AddTransactionArgs].
  const AddTransactionArgs({
    required this.accounts,
    required this.categories,
    this.loans,
    this.existing,
    this.initialType,
  });

  final List<Account> accounts;
  final List<Category> categories;
  final List<Loan>? loans;
  final TransactionEntry? existing;
  final TransactionType? initialType;
}

class _AddTxFormState {
  const _AddTxFormState({
    required this.type,
    required this.accountUid,
    this.toAccountUid,
    required this.categoryUid,
    this.loanUid,
    this.attachmentPath,
    required this.categories,
    this.loans = const <Loan>[],
    required this.dateUtc,
    required this.expression,
    this.useKeyboard = true,
    this.keypadExpanded = false,
    this.accountExpanded = true,
    this.categoryExpanded = true,
    this.loanExpanded = true,
    this.errorText,
    this.submitting = false,
    this.savedAny = false,
  });

  final TransactionType type;
  final String accountUid;
  final String? toAccountUid;
  final String categoryUid;
  final String? loanUid;
  final String? attachmentPath;
  final List<Category> categories;
  final List<Loan> loans;
  final DateTime dateUtc;
  final String expression;
  final bool useKeyboard;
  final bool keypadExpanded;
  final bool accountExpanded;
  final bool categoryExpanded;
  final bool loanExpanded;
  final String? errorText;
  final bool submitting;
  final bool savedAny;

  _AddTxFormState copyWith({
    TransactionType? type,
    String? accountUid,
    String? toAccountUid,
    String? categoryUid,
    String? loanUid,
    bool clearLoanUid = false,
    String? attachmentPath,
    bool clearAttachment = false,
    List<Category>? categories,
    List<Loan>? loans,
    DateTime? dateUtc,
    String? expression,
    bool? useKeyboard,
    bool? keypadExpanded,
    bool? accountExpanded,
    bool? categoryExpanded,
    bool? loanExpanded,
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
      loanUid: clearLoanUid ? null : (loanUid ?? this.loanUid),
      attachmentPath: clearAttachment
          ? null
          : (attachmentPath ?? this.attachmentPath),
      categories: categories ?? this.categories,
      loans: loans ?? this.loans,
      dateUtc: dateUtc ?? this.dateUtc,
      expression: expression ?? this.expression,
      useKeyboard: useKeyboard ?? this.useKeyboard,
      keypadExpanded: keypadExpanded ?? this.keypadExpanded,
      accountExpanded: accountExpanded ?? this.accountExpanded,
      categoryExpanded: categoryExpanded ?? this.categoryExpanded,
      loanExpanded: loanExpanded ?? this.loanExpanded,
      errorText: clearError ? null : (errorText ?? this.errorText),
      submitting: submitting ?? this.submitting,
      savedAny: savedAny ?? this.savedAny,
    );
  }
}

/// Full-screen Add / Edit Transaction page matching Reference Image 2 & Reference Image 1.
class AddTransactionScreen extends StatefulWidget {
  /// Creates an [AddTransactionScreen].
  const AddTransactionScreen({
    super.key,
    required this.accounts,
    required this.categories,
    this.loans,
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
  final List<Loan>? loans;
  final TransactionEntry? existing;
  final TransactionType? initialType;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  static const List<String> _operators = <String>['÷', '×', '−', '+'];

  late List<Account> _accounts;
  late final ValueNotifier<_AddTxFormState> _formNotifier;
  late final TextEditingController _keyboardAmountController;
  late final TextEditingController _payeeController;
  late final TextEditingController _noteController;

  List<Account> get _activeAccounts =>
      _accounts.where((Account a) => !a.isArchived).toList();

  @override
  void initState() {
    super.initState();
    _accounts = List<Account>.from(widget.accounts);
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
        loans: List<Loan>.from(widget.loans ?? <Loan>[]),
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

  Future<void> _addNewAccount() async {
    final saved = await context.push<bool>(AppRoutes.accountForm);
    if (saved == true && mounted) {
      final freshAccounts = await sl<AccountRepository>().getAll();
      setState(() {
        _accounts = freshAccounts;
      });
      final active = _activeAccounts;
      if (active.isNotEmpty) {
        final newestUid = active.last.uid;
        _formNotifier.value = _formNotifier.value.copyWith(
          accountUid: _formNotifier.value.accountUid.isEmpty
              ? newestUid
              : _formNotifier.value.accountUid,
          clearError: true,
        );
      }
    }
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
    final l10n = context.l10n;
    if (_activeAccounts.isEmpty) {
      _formNotifier.value = form.copyWith(
        errorText: l10n.createAccountFirstError,
      );
      return;
    }
    if (form.type == TransactionType.transfer &&
        (form.toAccountUid == null ||
            form.toAccountUid!.isEmpty ||
            form.toAccountUid == form.accountUid)) {
      _formNotifier.value = form.copyWith(
        errorText: l10n.selectDifferentAccountError,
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
          clearAttachment: true,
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

  Future<void> _saveAsTemplate() async {
    final form = _formNotifier.value;
    final payee = _payeeController.text.trim();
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
    int amountMinor = 0;
    try {
      amountMinor = MoneyUtils.parseToMinorUnits(
        evaluated,
        decimalDigits: digits,
      );
    } catch (_) {}

    try {
      final store = sl<ObjectBoxStore>().store;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final template = TransactionTemplateOb(
        uid: const Uuid().v4(),
        createdAtMs: nowMs,
        updatedAtMs: nowMs,
        syncStatus: 'synced',
        version: 1,
        deviceId: 'device',
        name: payee.isEmpty ? 'Template' : payee,
        accountUid: form.accountUid,
        toAccountUid: form.type == TransactionType.transfer
            ? form.toAccountUid
            : null,
        categoryUid: form.categoryUid,
        type: form.type.name,
        amountMinor: amountMinor,
        payee: payee,
        note: _noteController.text,
      );
      store.box<TransactionTemplateOb>().put(template);
      await HapticFeedback.lightImpact();
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.templateSavedSuccess)),
          );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.templateSaveFailed)),
          );
      }
    }
  }

  Future<void> _pickDate() async {
    final current = _formNotifier.value.dateUtc.toLocal();
    final picked = await AppDatePickerSheet.showSingle(
      context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      title: context.l10n.selectDateLabel,
    );
    if (picked != null && mounted) {
      final updated = DateTime(
        picked.year,
        picked.month,
        picked.day,
        current.hour,
        current.minute,
      );
      _formNotifier.value = _formNotifier.value.copyWith(
        dateUtc: updated.toUtc(),
      );
    }
  }

  Future<void> _pickTime() async {
    final currentLocal = _formNotifier.value.dateUtc.toLocal();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(currentLocal),
    );
    if (picked != null && mounted) {
      final updatedLocal = DateTime(
        currentLocal.year,
        currentLocal.month,
        currentLocal.day,
        picked.hour,
        picked.minute,
      );
      _formNotifier.value = _formNotifier.value.copyWith(
        dateUtc: updatedLocal.toUtc(),
      );
    }
  }

  Future<void> _openSaveOptions() async {
    final action = await TxSaveOptionsSheet.show(context);
    if (!mounted || action == null) {
      return;
    }
    if (action == TxSaveOptionAction.saveAndAddAnother) {
      await _submit(addAnother: true);
    } else if (action == TxSaveOptionAction.saveAsTemplate) {
      await _saveAsTemplate();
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
        final mainButtonLabel = widget.existing != null
            ? l10n.updateLabel
            : l10n.addTransactionTitle;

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
                tooltip: l10n.cancelLabel,
                onPressed: () => _popRoute(form.savedAny),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              title: Text(
                widget.existing == null
                    ? l10n.transactionTitle
                    : l10n.editTransactionTitle,
                style: textTheme.titleLarge,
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
                child: TransactionSplitSaveButton(
                  label: form.submitting ? l10n.savingLabel : mainButtonLabel,
                  typeAccent: typeAccent,
                  submitting: form.submitting,
                  onSubmit: () => _submit(addAnother: false),
                  onOpenSaveOptions: _openSaveOptions,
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
                      color: Theme.of(flightContext).scaffoldBackgroundColor,
                      child: toHero.child,
                    );
                  },
              child: Material(
                color: Theme.of(context).scaffoldBackgroundColor,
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
                            TxTypeSelectorBar(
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

                            // 2, 3, 4. Compact Connected Input Block (Name, Amount, Description)
                            StaggeredEntrance(
                              index: 0,
                              child: TransactionInputFields(
                                type: form.type,
                                typeAccent: typeAccent,
                                payeeController: _payeeController,
                                noteController: _noteController,
                                keyboardController: _keyboardAmountController,
                                useKeyboard: form.useKeyboard,
                                keypadExpanded: form.keypadExpanded,
                                expression: form.expression,
                                evaluatedPreview: evaluatedPreview,
                                currencyCode: currencyCode,
                                currencySymbol: currencySymbol,
                                disableAnimations: disableAnimations,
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

                            // 5. Date & Time Row
                            StaggeredEntrance(
                              index: 1,
                              child: TransactionDateTimeSelector(
                                dateUtc: form.dateUtc,
                                onPickDate: _pickDate,
                                onPickTime: _pickTime,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            // 6. Account section (Collapsible)
                            StaggeredEntrance(
                              index: 2,
                              child: AppCard(
                                showBorder: false,
                                radius: AppSpacing.radiusXl,
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    InkWell(
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusMd,
                                      ),
                                      onTap: () {
                                        _formNotifier.value = form.copyWith(
                                          accountExpanded:
                                              !form.accountExpanded,
                                        );
                                      },
                                      child: Row(
                                        children: <Widget>[
                                          Icon(
                                            Icons
                                                .account_balance_wallet_outlined,
                                            size: AppDimens.iconMd,
                                            color: colorScheme.onSurface,
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  form.type ==
                                                          TransactionType
                                                              .transfer
                                                      ? l10n.fromAccountLabel
                                                      : l10n.accountSectionLabel,
                                                  style: textTheme.titleSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: colorScheme
                                                            .onSurface,
                                                      ),
                                                ),
                                                Text(
                                                  l10n.selectAccountSubtitle,
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                        color: colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            form.accountExpanded
                                                ? Icons
                                                      .keyboard_arrow_up_rounded
                                                : Icons
                                                      .keyboard_arrow_down_rounded,
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (form.accountExpanded) ...<Widget>[
                                      const SizedBox(height: AppSpacing.sm),
                                      if (activeAccounts.isEmpty)
                                        OutlinedButton.icon(
                                          onPressed: _addNewAccount,
                                          icon: const Icon(
                                            Icons
                                                .account_balance_wallet_outlined,
                                          ),
                                          label: Text(l10n.addAccountLabel),
                                        )
                                      else
                                        AccountSelector(
                                          label: '',
                                          accounts: activeAccounts,
                                          selectedUid: form.accountUid,
                                          isWrap: true,
                                          onAddAccount: _addNewAccount,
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
                                            tooltip: l10n.swapAccountsTooltip,
                                            onPressed: _swapTransferAccounts,
                                            icon: const Icon(
                                              Icons.swap_vert_rounded,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        AccountSelector(
                                          label: l10n.toAccountLabel,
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
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            // 7. Category section (Collapsible, hidden for Transfer)
                            if (form.type !=
                                TransactionType.transfer) ...<Widget>[
                              StaggeredEntrance(
                                index: 3,
                                child: TxCategorySection(
                                  categories: visibleCategories,
                                  selectedCategoryUid: form.categoryUid,
                                  typeAccent: typeAccent,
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
                                                          TransactionType.income
                                                      ? CategoryType.income
                                                      : CategoryType.expense,
                                                ),
                                              );
                                          if (created != null && mounted) {
                                            final nextCats =
                                                form.categories.any(
                                                  (Category c) =>
                                                      c.uid == created.uid,
                                                )
                                                ? form.categories
                                                : <Category>[
                                                    ...form.categories,
                                                    created,
                                                  ];
                                            _formNotifier.value = _formNotifier
                                                .value
                                                .copyWith(
                                                  categories: nextCats,
                                                  categoryUid: created.uid,
                                                  clearError: true,
                                                );
                                          }
                                        },
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],

                            // 8. Lend or borrow section (Collapsible)
                            StaggeredEntrance(
                              index: 4,
                              child: AppCard(
                                showBorder: false,
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    InkWell(
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusMd,
                                      ),
                                      onTap: () {
                                        _formNotifier.value = form.copyWith(
                                          loanExpanded: !form.loanExpanded,
                                        );
                                      },
                                      child: Row(
                                        children: <Widget>[
                                          Icon(
                                            Icons.credit_card_outlined,
                                            size: AppDimens.iconMd,
                                            color: colorScheme.onSurface,
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  l10n.lendOrBorrowLabel,
                                                  style: textTheme.titleSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: colorScheme
                                                            .onSurface,
                                                      ),
                                                ),
                                                Text(
                                                  l10n.selectLendOrBorrowSubtitle,
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                        color: colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            form.loanExpanded
                                                ? Icons
                                                      .keyboard_arrow_up_rounded
                                                : Icons
                                                      .keyboard_arrow_down_rounded,
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (form.loanExpanded) ...<Widget>[
                                      const SizedBox(height: AppSpacing.sm),
                                      Wrap(
                                        spacing: AppSpacing.sm,
                                        runSpacing: AppSpacing.sm,
                                        children: <Widget>[
                                          ...form.loans.map((Loan loan) {
                                            final isSelected =
                                                form.loanUid == loan.uid;
                                            final tonalBg =
                                                context.surfaces.container;
                                            return Material(
                                              color: isSelected
                                                  ? typeAccent
                                                  : tonalBg,
                                              shape: const StadiumBorder(),
                                              clipBehavior: Clip.antiAlias,
                                              child: InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                onTap: () {
                                                  HapticFeedback.selectionClick();
                                                  _formNotifier.value = form
                                                      .copyWith(
                                                        loanUid: !isSelected
                                                            ? loan.uid
                                                            : null,
                                                        clearLoanUid:
                                                            isSelected,
                                                      );
                                                },
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 9,
                                                      ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: <Widget>[
                                                      Icon(
                                                        Icons
                                                            .credit_card_rounded,
                                                        size: 16,
                                                        color: isSelected
                                                            ? AppColors.onColor(
                                                                typeAccent,
                                                              )
                                                            : colorScheme.error,
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Text(
                                                        loan.name,
                                                        style: textTheme
                                                            .labelMedium
                                                            ?.copyWith(
                                                              color: isSelected
                                                                  ? AppColors.onColor(
                                                                      typeAccent,
                                                                    )
                                                                  : colorScheme
                                                                        .onSurface,
                                                              fontWeight:
                                                                  isSelected
                                                                  ? FontWeight
                                                                        .w700
                                                                  : FontWeight
                                                                        .w600,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                          }),
                                          Material(
                                            color: context.surfaces.container,
                                            shape: const StadiumBorder(),
                                            clipBehavior: Clip.antiAlias,
                                            child: InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              onTap: () {
                                                openAddLoanPage(
                                                  context,
                                                  activeAccounts,
                                                );
                                              },
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 9,
                                                    ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: <Widget>[
                                                    Icon(
                                                      Icons.add_rounded,
                                                      size: 16,
                                                      color:
                                                          colorScheme.primary,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      l10n.addLabel,
                                                      style: textTheme
                                                          .labelMedium
                                                          ?.copyWith(
                                                            color: colorScheme
                                                                .primary,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            // 9. Attachments section (optional)
                            StaggeredEntrance(
                              index: 5,
                              child: TransactionAttachmentPicker(
                                attachmentPath: form.attachmentPath,
                                onAttachmentPicked: (String? path) {
                                  _formNotifier.value = form.copyWith(
                                    attachmentPath: path,
                                    clearAttachment: path == null,
                                  );
                                },
                              ),
                            ),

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
                              child: TxKeypadGrid(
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
