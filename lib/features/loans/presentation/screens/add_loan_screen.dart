import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/usecases/amortization_calculator.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/loans/presentation/widgets/loan_form_details_section.dart';
import 'package:expens_manage/features/loans/presentation/widgets/loan_form_mode_section.dart';
import 'package:expens_manage/features/loans/presentation/widgets/loan_form_payment_section.dart';
import 'package:expens_manage/features/loans/presentation/widgets/loan_form_summary_section.dart';
import 'package:expens_manage/features/loans/presentation/widgets/loan_form_terms_section.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_date_picker_sheet.dart';
import 'package:expens_manage/shared/widgets/options_picker_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Arguments passed when navigating to [AddLoanScreen] via GoRouter.
class AddLoanArgs {
  /// Creates [AddLoanArgs].
  const AddLoanArgs({required this.accounts, this.existingLoan, this.cubit});

  /// Available accounts for linking EMI payments.
  final List<Account> accounts;

  /// Optional existing loan when editing.
  final Loan? existingLoan;

  /// Optional caller [LoansCubit] so list/detail screens refresh immediately.
  final LoansCubit? cubit;
}

/// Full-screen page for creating, migrating, or editing a loan.
class AddLoanScreen extends StatefulWidget {
  /// Creates an [AddLoanScreen].
  const AddLoanScreen({super.key, required this.accounts, this.existingLoan});

  /// Available accounts for linking EMI payments.
  final List<Account> accounts;

  /// Optional existing loan when editing.
  final Loan? existingLoan;

  @override
  State<AddLoanScreen> createState() => _AddLoanScreenState();
}

class _AddLoanScreenState extends State<AddLoanScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _lenderController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _principalController;
  late final TextEditingController _rateController;
  late final TextEditingController _tenureController;
  late final TextEditingController _customEmiController;
  late final TextEditingController _paidInstallmentsController;
  late final ValueNotifier<_AddLoanFormData> _formNotifier;
  late final Listenable _summaryListenable;

  bool get isEditing => widget.existingLoan != null;

  List<Account> get _activeAccounts =>
      widget.accounts.where((Account a) => !a.isArchived).toList();

  @override
  void initState() {
    super.initState();
    final loan = widget.existingLoan;
    final active = _activeAccounts;

    var initialName = loan?.name ?? '';
    var initialLender = loan?.lenderName ?? '';
    if (loan != null && initialLender.isEmpty) {
      final legacyMatch = RegExp(
        r'^(.+?)\s*\(([^()]+)\)$',
      ).firstMatch(initialName.trim());
      if (legacyMatch != null) {
        initialName = legacyMatch.group(1)!.trim();
        initialLender = legacyMatch.group(2)!.trim();
      }
    }

    _nameController = TextEditingController(text: initialName);
    _lenderController = TextEditingController(text: initialLender);
    _descriptionController = TextEditingController(
      text: loan?.description ?? '',
    );
    _principalController = TextEditingController(
      text: loan != null ? MoneyUtils.toDecimalString(loan.principalMinor) : '',
    );
    _rateController = TextEditingController(
      text: loan != null
          ? (loan.interestRateBps / 100).toStringAsFixed(2)
          : '8.5',
    );
    _tenureController = TextEditingController(
      text: loan?.tenureMonths.toString() ?? '12',
    );
    final calculatedEmi = loan == null
        ? 0
        : AmortizationCalculator.calculateEmiMinor(
            principalMinor: loan.principalMinor,
            interestRateBps: loan.interestRateBps,
            tenureMonths: loan.tenureMonths,
            method: loan.interestMethod,
          );
    final isCustomEmi =
        loan != null && loan.emiMinor > 0 && loan.emiMinor != calculatedEmi;
    _customEmiController = TextEditingController(
      text: isCustomEmi ? MoneyUtils.toDecimalString(loan.emiMinor) : '',
    );
    _paidInstallmentsController = TextEditingController(text: '0');

    _formNotifier = ValueNotifier<_AddLoanFormData>(
      _AddLoanFormData(
        direction: loan?.direction ?? LoanDirection.borrowed,
        interestMethod: loan?.interestMethod ?? LoanInterestMethod.reducing,
        startDateUtc: loan?.startDateUtc ?? AppDateUtils.nowUtc(),
        accountUid:
            loan?.linkedAccountUid ??
            (active.isNotEmpty ? active.first.uid : ''),
        autoRecord: loan?.autoRecord ?? false,
        interestCategoryUid: loan?.interestCategoryUid ?? '',
        accounts: widget.accounts,
      ),
    );
    _summaryListenable = Listenable.merge(<Listenable>[
      _principalController,
      _rateController,
      _tenureController,
      _customEmiController,
      _paidInstallmentsController,
      _formNotifier,
    ]);
    _loadCategories();
  }

  Future<void> _loadAccounts() async {
    if (!sl.isRegistered<AccountRepository>()) {
      return;
    }
    try {
      final fetched = await sl<AccountRepository>().getAll();
      if (!mounted) {
        return;
      }
      final current = _formNotifier.value;
      final previousUids = current.accounts.map((Account a) => a.uid).toSet();
      final active = fetched.where((Account a) => !a.isArchived).toList();
      final newlyCreated = active.where(
        (Account a) => !previousUids.contains(a.uid),
      );
      final nextAccountUid = newlyCreated.isNotEmpty
          ? newlyCreated.last.uid
          : (current.accountUid.isNotEmpty
                ? current.accountUid
                : (active.isNotEmpty ? active.first.uid : ''));
      _formNotifier.value = current.copyWith(
        accounts: fetched,
        accountUid: nextAccountUid,
      );
    } catch (_) {
      // Optional accounts refresh; keep form usable even if unavailable.
    }
  }

  Future<void> _loadCategories() async {
    if (!sl.isRegistered<CategoryRepository>()) {
      return;
    }
    try {
      final cats = await sl<CategoryRepository>().getAll();
      if (!mounted) {
        return;
      }
      _formNotifier.value = _formNotifier.value.copyWith(categories: cats);
    } catch (_) {
      // Optional categories lookup; keep form usable even if unavailable.
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lenderController.dispose();
    _descriptionController.dispose();
    _principalController.dispose();
    _rateController.dispose();
    _tenureController.dispose();
    _customEmiController.dispose();
    _paidInstallmentsController.dispose();
    _formNotifier.dispose();
    super.dispose();
  }

  int _tryParsePrincipalMinor() {
    try {
      return MoneyUtils.parseToMinorUnits(_principalController.text);
    } catch (_) {
      return 0;
    }
  }

  int _tryParseRateBps() {
    final rate = double.tryParse(_rateController.text.trim()) ?? -1;
    if (rate < 0) {
      return 0;
    }
    return (rate * 100).round();
  }

  int _tryParseTenure() {
    return int.tryParse(_tenureController.text.trim()) ?? 0;
  }

  int? _tryParseCustomEmiMinor() {
    if (_customEmiController.text.trim().isEmpty) {
      return null;
    }
    try {
      final parsed = MoneyUtils.parseToMinorUnits(_customEmiController.text);
      return parsed > 0 ? parsed : null;
    } catch (_) {
      return null;
    }
  }

  int _tryParsePaidInstallments(int tenure) {
    final parsed = int.tryParse(_paidInstallmentsController.text.trim()) ?? 0;
    return parsed.clamp(0, tenure > 0 ? tenure : 999);
  }

  Future<void> _pickFirstInstallmentDate(_AddLoanFormData form) async {
    final picked = await AppDatePickerSheet.showSingle(
      context,
      initialDate: form.startDateUtc.toLocal(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      title: context.l10n.selectDateLabel,
    );
    if (picked == null || !mounted) {
      return;
    }
    final nextDate = DateTime.utc(picked.year, picked.month, picked.day);
    _formNotifier.value = form.copyWith(startDateUtc: nextDate);
    if (form.isAlreadyPaying && !isEditing) {
      final suggested = elapsedInstallmentsSince(nextDate, _tryParseTenure());
      _paidInstallmentsController.text = suggested.toString();
    }
  }

  Future<void> _pickInterestMethod(_AddLoanFormData form) async {
    final l10n = context.l10n;
    final chosen = await showModalBottomSheet<LoanInterestMethod>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetCtx) {
        final scheme = Theme.of(sheetCtx).colorScheme;
        final textTheme = Theme.of(sheetCtx).textTheme;
        return AppBottomSheet(
          title: l10n.interestTypeLabel,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: LoanInterestMethod.values.map((
              LoanInterestMethod method,
            ) {
              final selected = form.interestMethod == method;
              final title = method == LoanInterestMethod.reducing
                  ? l10n.reducingBalanceLabel
                  : l10n.flatRateLabel;
              final subtitle = method == LoanInterestMethod.reducing
                  ? l10n.reducingBalanceSubtitle
                  : l10n.flatRateSubtitle;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  borderColor: selected ? scheme.primary : null,
                  color: selected
                      ? scheme.primaryContainer.withValues(alpha: 0.25)
                      : null,
                  onTap: () => Navigator.of(sheetCtx).pop(method),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              title,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: selected
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
    if (chosen != null && mounted) {
      _formNotifier.value = _formNotifier.value.copyWith(
        interestMethod: chosen,
      );
    }
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final form = _formNotifier.value;
    final baseName = _nameController.text.trim();
    if (baseName.isEmpty) {
      _formNotifier.value = form.copyWith(
        errorText: l10n.loanNameRequiredError,
      );
      return;
    }
    final principalMinor = _tryParsePrincipalMinor();
    if (principalMinor <= 0) {
      _formNotifier.value = form.copyWith(errorText: l10n.validLoanAmountError);
      return;
    }
    final customEmi = _tryParseCustomEmiMinor();
    final rawRate = _rateController.text.trim();
    final rate = rawRate.isEmpty && customEmi != null
        ? 0.0
        : (double.tryParse(rawRate) ?? -1);
    if (rate < 0) {
      _formNotifier.value = form.copyWith(
        errorText: l10n.validInterestRateError,
      );
      return;
    }
    final tenure = _tryParseTenure();
    if (tenure <= 0) {
      _formNotifier.value = form.copyWith(
        errorText: l10n.validTenureMonthsError,
      );
      return;
    }
    if (form.accountUid.isEmpty) {
      _formNotifier.value = form.copyWith(
        errorText: l10n.createAccountFirstError,
      );
      return;
    }

    _formNotifier.value = form.copyWith(clearError: true, submitting: true);

    final rateBps = _tryParseRateBps();
    final lender = _lenderController.text.trim();
    final description = _descriptionController.text.trim();

    final cubit = context.read<LoansCubit>();
    final bool ok;

    if (isEditing) {
      ok = await cubit.updateLoan(
        existingLoan: widget.existingLoan!,
        name: baseName,
        lenderName: lender,
        description: description,
        direction: form.direction,
        principalMinor: principalMinor,
        interestRateBps: rateBps,
        interestMethod: form.interestMethod,
        tenureMonths: tenure,
        customEmiMinor: customEmi,
        startDateUtc: form.startDateUtc,
        linkedAccountUid: form.accountUid,
        autoRecord: form.autoRecord,
        interestCategoryUid: form.interestCategoryUid,
      );
    } else {
      final paidInstallments = form.isAlreadyPaying
          ? _tryParsePaidInstallments(tenure)
          : 0;
      ok = await cubit.createLoan(
        name: baseName,
        lenderName: lender,
        description: description,
        direction: form.direction,
        principalMinor: principalMinor,
        interestRateBps: rateBps,
        interestMethod: form.interestMethod,
        tenureMonths: tenure,
        customEmiMinor: customEmi,
        startDateUtc: form.startDateUtc,
        linkedAccountUid: form.accountUid,
        initialPaidInstallments: paidInstallments,
        autoRecord: form.autoRecord,
        interestCategoryUid: form.interestCategoryUid,
        addAmountToAccount: !form.isAlreadyPaying && form.addAmountToAccount,
      );
    }

    if (!mounted) {
      return;
    }
    if (ok) {
      await HapticFeedback.lightImpact();
      if (mounted) {
        if (GoRouter.maybeOf(context) != null) {
          context.pop(true);
        } else {
          Navigator.of(context).pop(true);
        }
      }
    } else {
      _formNotifier.value = _formNotifier.value.copyWith(
        submitting: false,
        errorText: l10n.couldNotSaveLoanError,
      );
    }
  }

  void _onModeChanged(Set<bool> selection, _AddLoanFormData form) {
    final alreadyPaying = selection.first;
    if (alreadyPaying) {
      final suggested = elapsedInstallmentsSince(
        form.startDateUtc,
        _tryParseTenure(),
      );
      _paidInstallmentsController.text = suggested.toString();
    } else {
      _paidInstallmentsController.text = '0';
    }
    _formNotifier.value = form.copyWith(isAlreadyPaying: alreadyPaying);
  }

  void _onDirectionChanged(
    Set<LoanDirection> selection,
    _AddLoanFormData form,
  ) {
    _formNotifier.value = form.copyWith(direction: selection.first);
  }

  void _onSelectAccount(String accountUid, _AddLoanFormData form) {
    _formNotifier.value = form.copyWith(accountUid: accountUid);
  }

  Future<void> _onAddAccount() async {
    if (GoRouter.maybeOf(context) != null) {
      await context.push<bool>(AppRoutes.accountForm);
      await _loadAccounts();
    }
  }

  void _onSelectInterestCategory(String uid, _AddLoanFormData form) {
    _formNotifier.value = form.copyWith(interestCategoryUid: uid);
  }

  Future<void> _onAddCategory() async {
    if (GoRouter.maybeOf(context) != null) {
      await context.push<bool>(AppRoutes.categoryForm);
      await _loadCategories();
    }
  }

  Future<void> _pickReminderDays(_AddLoanFormData form) async {
    final l10n = context.l10n;
    final chosen = await OptionsPickerSheet.show<int>(
      context: context,
      title: l10n.reminderLabel,
      selectedValue: form.reminderDays,
      options: <PickerOption<int>>[
        PickerOption<int>(
          value: 1,
          label: l10n.reminderDaysBeforeLabel(1),
          icon: Icons.notifications_none_rounded,
        ),
        PickerOption<int>(
          value: 3,
          label: l10n.reminderDaysBeforeLabel(3),
          icon: Icons.notifications_none_rounded,
        ),
        PickerOption<int>(
          value: 7,
          label: l10n.reminderDaysBeforeLabel(7),
          icon: Icons.notifications_none_rounded,
        ),
      ],
    );
    if (chosen != null && mounted) {
      _formNotifier.value = _formNotifier.value.copyWith(reminderDays: chosen);
    }
  }

  void _onAutoRecordChanged(bool val, _AddLoanFormData form) {
    _formNotifier.value = form.copyWith(autoRecord: val);
  }

  void _onAddAmountToAccountChanged(bool val, _AddLoanFormData form) {
    _formNotifier.value = form.copyWith(addAmountToAccount: val);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ValueListenableBuilder<_AddLoanFormData>(
      valueListenable: _formNotifier,
      builder: (BuildContext context, _AddLoanFormData form, _) {
        final accounts = form.accounts
            .where((Account a) => !a.isArchived)
            .toList();
        return PopScope(
          canPop: !form.submitting,
          child: Scaffold(
            appBar: AppBar(
              title: Text(isEditing ? l10n.editLoanTitle : l10n.addLoanTitle),
            ),
            bottomNavigationBar: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: FilledButton.icon(
                  onPressed: form.submitting ? null : _submit,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(
                    form.submitting
                        ? l10n.savingLabel
                        : (isEditing
                              ? l10n.saveChangesLabel
                              : l10n.saveLoanLabel),
                  ),
                ),
              ),
            ),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.lg,
                ),
                children: <Widget>[
                  if (!isEditing)
                    LoanFormModeSection(
                      isAlreadyPaying: form.isAlreadyPaying,
                      direction: form.direction,
                      onSelectionChanged: (Set<bool> selection) =>
                          _onModeChanged(selection, form),
                    ),
                  LoanFormSummarySection(
                    summaryListenable: _summaryListenable,
                    currency: currency,
                    interestMethod: form.interestMethod,
                    startDateUtc: form.startDateUtc,
                    readPrincipalMinor: _tryParsePrincipalMinor,
                    readRateBps: _tryParseRateBps,
                    readTenureMonths: _tryParseTenure,
                    readCustomEmiMinor: _tryParseCustomEmiMinor,
                    calculateEndDateUtc: calculateLoanEndDateUtc,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LoanFormDetailsSection(
                    nameController: _nameController,
                    lenderController: _lenderController,
                    descriptionController: _descriptionController,
                    direction: form.direction,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LoanFormTermsSection(
                    principalController: _principalController,
                    rateController: _rateController,
                    tenureController: _tenureController,
                    customEmiController: _customEmiController,
                    paidInstallmentsController: _paidInstallmentsController,
                    summaryListenable: _summaryListenable,
                    currency: currency,
                    direction: form.direction,
                    interestMethod: form.interestMethod,
                    startDateUtc: form.startDateUtc,
                    isAlreadyPaying: form.isAlreadyPaying,
                    isEditing: isEditing,
                    onPickFirstInstallmentDate: () =>
                        _pickFirstInstallmentDate(form),
                    readPrincipalMinor: _tryParsePrincipalMinor,
                    readRateBps: _tryParseRateBps,
                    readTenureMonths: _tryParseTenure,
                    readCustomEmiMinor: _tryParseCustomEmiMinor,
                    readPaidInstallments: _tryParsePaidInstallments,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LoanFormPaymentSection(
                    direction: form.direction,
                    interestMethod: form.interestMethod,
                    accounts: accounts,
                    selectedAccountUid: form.accountUid,
                    categories: form.categories,
                    selectedCategoryUid: form.interestCategoryUid,
                    reminderDays: form.reminderDays,
                    autoRecord: form.autoRecord,
                    addAmountToAccount: form.addAmountToAccount,
                    isEditing: isEditing,
                    isAlreadyPaying: form.isAlreadyPaying,
                    onDirectionChanged: (Set<LoanDirection> selection) =>
                        _onDirectionChanged(selection, form),
                    onPickInterestMethod: () => _pickInterestMethod(form),
                    onAccountSelected: (String uid) =>
                        _onSelectAccount(uid, form),
                    onAddAccount: _onAddAccount,
                    onCategorySelected: (String uid) =>
                        _onSelectInterestCategory(uid, form),
                    onAddCategory: _onAddCategory,
                    onPickReminderDays: () => _pickReminderDays(form),
                    onAutoRecordChanged: (bool val) =>
                        _onAutoRecordChanged(val, form),
                    onAddAmountToAccountChanged: (bool val) =>
                        _onAddAmountToAccountChanged(val, form),
                  ),
                  if (form.errorText != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      form.errorText!,
                      style: textTheme.bodySmall?.copyWith(color: scheme.error),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AddLoanFormData {
  const _AddLoanFormData({
    required this.direction,
    required this.interestMethod,
    required this.startDateUtc,
    required this.accountUid,
    this.isAlreadyPaying = false,
    this.reminderDays = 1,
    this.autoRecord = false,
    this.addAmountToAccount = false,
    this.interestCategoryUid = '',
    this.accounts = const <Account>[],
    this.categories = const <Category>[],
    this.errorText,
    this.submitting = false,
  });

  final LoanDirection direction;
  final LoanInterestMethod interestMethod;
  final String accountUid;
  final DateTime startDateUtc;
  final bool isAlreadyPaying;
  final int reminderDays;
  final bool autoRecord;
  final bool addAmountToAccount;
  final String interestCategoryUid;
  final List<Account> accounts;
  final List<Category> categories;
  final String? errorText;
  final bool submitting;

  _AddLoanFormData copyWith({
    LoanDirection? direction,
    LoanInterestMethod? interestMethod,
    String? accountUid,
    DateTime? startDateUtc,
    bool? isAlreadyPaying,
    int? reminderDays,
    bool? autoRecord,
    bool? addAmountToAccount,
    String? interestCategoryUid,
    List<Account>? accounts,
    List<Category>? categories,
    String? errorText,
    bool clearError = false,
    bool? submitting,
  }) {
    return _AddLoanFormData(
      direction: direction ?? this.direction,
      interestMethod: interestMethod ?? this.interestMethod,
      accountUid: accountUid ?? this.accountUid,
      startDateUtc: startDateUtc ?? this.startDateUtc,
      isAlreadyPaying: isAlreadyPaying ?? this.isAlreadyPaying,
      reminderDays: reminderDays ?? this.reminderDays,
      autoRecord: autoRecord ?? this.autoRecord,
      addAmountToAccount: addAmountToAccount ?? this.addAmountToAccount,
      interestCategoryUid: interestCategoryUid ?? this.interestCategoryUid,
      accounts: accounts ?? this.accounts,
      categories: categories ?? this.categories,
      errorText: clearError ? null : (errorText ?? this.errorText),
      submitting: submitting ?? this.submitting,
    );
  }
}
