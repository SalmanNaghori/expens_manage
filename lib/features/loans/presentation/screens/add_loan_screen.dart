import 'package:expens_manage/core/di/injection.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/usecases/amortization_calculator.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_date_picker_sheet.dart';
import 'package:expens_manage/shared/widgets/category_selector.dart';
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

  int _elapsedInstallmentsSince(DateTime startDateUtc, int tenure) {
    final now = AppDateUtils.startOfDayUtc(AppDateUtils.nowUtc());
    final start = AppDateUtils.startOfDayUtc(startDateUtc);
    if (!start.isBefore(now)) {
      return 0;
    }
    var months = (now.year - start.year) * 12 + (now.month - start.month);
    if (now.day >= start.day) {
      months++;
    }
    return months.clamp(0, tenure > 0 ? tenure : 999);
  }

  DateTime _calculateEndDateUtc(DateTime startDateUtc, int tenureMonths) {
    if (tenureMonths <= 0) {
      return startDateUtc;
    }
    final targetMonth = startDateUtc.month + tenureMonths;
    final yearOffset = (targetMonth - 1) ~/ 12;
    final month = ((targetMonth - 1) % 12) + 1;
    final lastDay = DateTime.utc(
      startDateUtc.year + yearOffset,
      month + 1,
      0,
    ).day;
    final day = startDateUtc.day.clamp(1, lastDay);
    return DateTime.utc(startDateUtc.year + yearOffset, month, day);
  }

  Future<void> _pickFirstInstallmentDate(_AddLoanFormData form) async {
    final picked = await AppDatePickerSheet.showSingle(
      context,
      initialDate: form.startDateUtc.toLocal(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      title: AppStrings.dateLabel,
    );
    if (picked == null || !mounted) {
      return;
    }
    final nextDate = DateTime.utc(picked.year, picked.month, picked.day);
    _formNotifier.value = form.copyWith(startDateUtc: nextDate);
    if (form.isAlreadyPaying && !isEditing) {
      final suggested = _elapsedInstallmentsSince(nextDate, _tryParseTenure());
      _paidInstallmentsController.text = suggested.toString();
    }
  }

  Future<void> _pickInterestMethod(_AddLoanFormData form) async {
    final chosen = await showModalBottomSheet<LoanInterestMethod>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetCtx) {
        final scheme = Theme.of(sheetCtx).colorScheme;
        final textTheme = Theme.of(sheetCtx).textTheme;
        return AppBottomSheet(
          title: 'Interest type',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: LoanInterestMethod.values.map((
              LoanInterestMethod method,
            ) {
              final selected = form.interestMethod == method;
              final title = method == LoanInterestMethod.reducing
                  ? 'Reducing balance'
                  : 'Flat rate';
              final subtitle = method == LoanInterestMethod.reducing
                  ? 'Interest calculated on remaining principal each month'
                  : 'Interest calculated on original principal for the full term';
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
    final form = _formNotifier.value;
    final baseName = _nameController.text.trim();
    if (baseName.isEmpty) {
      _formNotifier.value = form.copyWith(errorText: 'Loan name is required.');
      return;
    }
    final principalMinor = _tryParsePrincipalMinor();
    if (principalMinor <= 0) {
      _formNotifier.value = form.copyWith(
        errorText: 'Enter a valid loan amount.',
      );
      return;
    }
    final rate = double.tryParse(_rateController.text.trim()) ?? -1;
    if (rate < 0) {
      _formNotifier.value = form.copyWith(
        errorText: 'Enter a valid annual interest rate (%).',
      );
      return;
    }
    final tenure = _tryParseTenure();
    if (tenure <= 0) {
      _formNotifier.value = form.copyWith(
        errorText: 'Enter a valid tenure in months.',
      );
      return;
    }
    if (form.accountUid.isEmpty) {
      _formNotifier.value = form.copyWith(
        errorText: AppStrings.createAccountFirst,
      );
      return;
    }

    _formNotifier.value = form.copyWith(clearError: true, submitting: true);

    final rateBps = _tryParseRateBps();
    final customEmi = _tryParseCustomEmiMinor();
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
        errorText: 'Could not save loan. Please check your entries.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accounts = _activeAccounts;

    return ValueListenableBuilder<_AddLoanFormData>(
      valueListenable: _formNotifier,
      builder: (BuildContext context, _AddLoanFormData form, _) {
        return PopScope(
          canPop: !form.submitting,
          child: Scaffold(
            appBar: AppBar(title: Text(isEditing ? 'Edit loan' : 'Add loan')),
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
                        ? 'Saving...'
                        : (isEditing ? 'Save changes' : 'Save loan'),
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
                  if (!isEditing) ...<Widget>[
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: const <ButtonSegment<bool>>[
                        ButtonSegment<bool>(
                          value: false,
                          label: Text('New loan'),
                        ),
                        ButtonSegment<bool>(
                          value: true,
                          label: Text('Already paying'),
                        ),
                      ],
                      selected: <bool>{form.isAlreadyPaying},
                      onSelectionChanged: (Set<bool> selection) {
                        final alreadyPaying = selection.first;
                        if (alreadyPaying) {
                          final suggested = _elapsedInstallmentsSince(
                            form.startDateUtc,
                            _tryParseTenure(),
                          );
                          _paidInstallmentsController.text = suggested
                              .toString();
                        } else {
                          _paidInstallmentsController.text = '0';
                        }
                        _formNotifier.value = form.copyWith(
                          isAlreadyPaying: alreadyPaying,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      form.isAlreadyPaying
                          ? 'Started earlier. Instalments paid before today are counted, and no transactions are created for them.'
                          : (form.direction == LoanDirection.borrowed
                                ? 'Starts now. You can add the money you received to an account.'
                                : 'Starts now. You can deduct the money you lent from an account.'),
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // Live Summary 2x2 Grid
                  Text(
                    'Summary',
                    style: textTheme.titleSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ListenableBuilder(
                    listenable: _summaryListenable,
                    builder: (BuildContext context, _) {
                      final principalMinor = _tryParsePrincipalMinor();
                      final rateBps = _tryParseRateBps();
                      final tenure = _tryParseTenure();
                      final customEmi = _tryParseCustomEmiMinor();
                      final hasInputs = principalMinor > 0 && tenure > 0;

                      final computedEmi = hasInputs
                          ? AmortizationCalculator.calculateEmiMinor(
                              principalMinor: principalMinor,
                              interestRateBps: rateBps,
                              tenureMonths: tenure,
                              method: form.interestMethod,
                            )
                          : 0;
                      final monthlyEmi = customEmi ?? computedEmi;
                      final totalRepay = hasInputs ? monthlyEmi * tenure : 0;
                      final totalInterest = hasInputs
                          ? (totalRepay - principalMinor).clamp(0, totalRepay)
                          : 0;
                      final endDate = hasInputs
                          ? _calculateEndDateUtc(form.startDateUtc, tenure)
                          : null;

                      return AppCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: _SummaryCell(
                                    label: 'Monthly instalment',
                                    value: hasInputs
                                        ? CurrencyFormatter.format(
                                            monthlyEmi,
                                            currencyCode: currency,
                                          )
                                        : '—',
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: _SummaryCell(
                                    label: 'Total interest',
                                    value: hasInputs
                                        ? CurrencyFormatter.format(
                                            totalInterest,
                                            currencyCode: currency,
                                          )
                                        : '—',
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: AppSpacing.lg),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: _SummaryCell(
                                    label: 'Total to repay',
                                    value: hasInputs
                                        ? CurrencyFormatter.format(
                                            totalRepay,
                                            currencyCode: currency,
                                          )
                                        : '—',
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: _SummaryCell(
                                    label: 'Ends',
                                    value: endDate != null
                                        ? AppDateUtils.formatMonthYear(endDate)
                                        : '—',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Loan Section
                  Text(
                    'Loan',
                    style: textTheme.titleSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Loan name, e.g. Home loan',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _lenderController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: form.direction == LoanDirection.borrowed
                          ? 'Bank or lender (optional)'
                          : 'Borrower name (optional)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _descriptionController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Terms Section
                  Text(
                    'Terms from your lender',
                    style: textTheme.titleSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _principalController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: form.direction == LoanDirection.borrowed
                          ? 'Amount borrowed'
                          : 'Amount lent',
                      prefixIcon: const Icon(Icons.account_balance_outlined),
                      prefixText: '${CurrencyFormatter.symbolFor(currency)} ',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _rateController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Rate (% a year)',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _tenureController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Term (months)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _customEmiController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Monthly instalment (optional)',
                      hintText: 'Auto-calculated if left blank',
                      prefixIcon: const Icon(Icons.calculate_outlined),
                      prefixText: '${CurrencyFormatter.symbolFor(currency)} ',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.ms,
                    ),
                    onTap: () => _pickFirstInstallmentDate(form),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: AppDimens.iconSm,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'First instalment',
                                style: textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppDateUtils.formatShortDate(form.startDateUtc),
                                style: textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Change',
                          style: textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (form.isAlreadyPaying && !isEditing) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    ListenableBuilder(
                      listenable: _summaryListenable,
                      builder: (BuildContext context, _) {
                        final principalMinor = _tryParsePrincipalMinor();
                        final rateBps = _tryParseRateBps();
                        final tenure = _tryParseTenure();
                        final customEmi = _tryParseCustomEmiMinor();
                        final paidCount = _tryParsePaidInstallments(tenure);
                        final remainingCount = (tenure - paidCount).clamp(
                          0,
                          tenure,
                        );
                        final emi =
                            customEmi ??
                            (principalMinor > 0 && tenure > 0
                                ? AmortizationCalculator.calculateEmiMinor(
                                    principalMinor: principalMinor,
                                    interestRateBps: rateBps,
                                    tenureMonths: tenure,
                                    method: form.interestMethod,
                                  )
                                : 0);
                        final stillOwedMinor = remainingCount * emi;

                        return Row(
                          children: <Widget>[
                            Expanded(
                              child: TextField(
                                controller: _paidInstallmentsController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Instalments paid',
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: AppCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.ms,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Still owed (w/ int.)',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      principalMinor > 0 && tenure > 0
                                          ? CurrencyFormatter.format(
                                              stillOwedMinor,
                                              currencyCode: currency,
                                            )
                                          : '—',
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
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
                  ],
                  const SizedBox(height: AppSpacing.lg),

                  // Type & Payment Section
                  Text(
                    'Type and payment',
                    style: textTheme.titleSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<LoanDirection>(
                    segments: const <ButtonSegment<LoanDirection>>[
                      ButtonSegment<LoanDirection>(
                        value: LoanDirection.borrowed,
                        label: Text('Borrowed'),
                        icon: Icon(Icons.arrow_downward_rounded),
                      ),
                      ButtonSegment<LoanDirection>(
                        value: LoanDirection.lent,
                        label: Text('Lent'),
                        icon: Icon(Icons.arrow_upward_rounded),
                      ),
                    ],
                    selected: <LoanDirection>{form.direction},
                    onSelectionChanged: (Set<LoanDirection> s) {
                      _formNotifier.value = form.copyWith(direction: s.first);
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.ms,
                    ),
                    onTap: () => _pickInterestMethod(form),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.percent_rounded,
                          size: AppDimens.iconSm,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Interest type',
                                style: textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                form.interestMethod ==
                                        LoanInterestMethod.reducing
                                    ? 'Reducing balance'
                                    : 'Flat rate',
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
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
                              form.direction == LoanDirection.borrowed
                                  ? 'Pay from'
                                  : 'Receive into',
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
                                selected: form.accountUid == a.uid,
                                onSelected: (_) {
                                  _formNotifier.value = form.copyWith(
                                    accountUid: a.uid,
                                  );
                                },
                              );
                            }),
                            ActionChip(
                              avatar: const Icon(
                                Icons.add_rounded,
                                size: AppDimens.iconSm,
                              ),
                              label: const Text('Add'),
                              onPressed: () {
                                if (GoRouter.maybeOf(context) != null) {
                                  context.push(AppRoutes.accounts);
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (form.categories.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.category_outlined,
                                size: AppDimens.iconSm,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                'Interest category',
                                style: textTheme.titleSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          CategorySelector(
                            categories: form.categories
                                .where(
                                  (Category c) =>
                                      c.type ==
                                      (form.direction == LoanDirection.borrowed
                                          ? CategoryType.expense
                                          : CategoryType.income),
                                )
                                .toList(),
                            selectedCategoryUid: form.interestCategoryUid,
                            isWrap: true,
                            onCategorySelected: (String uid) {
                              _formNotifier.value = form.copyWith(
                                interestCategoryUid: uid,
                              );
                            },
                            onAddCategory: () async {
                              if (GoRouter.maybeOf(context) != null) {
                                await context.push<bool>(
                                  AppRoutes.categoryForm,
                                );
                                await _loadCategories();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  InkWell(
                    onTap: () async {
                      final chosen = await OptionsPickerSheet.show<int>(
                        context: context,
                        title: 'Reminder',
                        selectedValue: form.reminderDays,
                        options: const <PickerOption<int>>[
                          PickerOption<int>(
                            value: 1,
                            label: '1 day before',
                            icon: Icons.notifications_none_rounded,
                          ),
                          PickerOption<int>(
                            value: 3,
                            label: '3 days before',
                            icon: Icons.notifications_none_rounded,
                          ),
                          PickerOption<int>(
                            value: 7,
                            label: '7 days before',
                            icon: Icons.notifications_none_rounded,
                          ),
                        ],
                      );
                      if (chosen != null) {
                        _formNotifier.value = form.copyWith(
                          reminderDays: chosen,
                        );
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Reminder',
                        prefixIcon: Icon(Icons.notifications_none_rounded),
                        suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                      ),
                      child: Text('${form.reminderDays} day(s) before'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: SwitchListTile(
                      secondary: const Icon(Icons.event_repeat_rounded),
                      title: const Text('Record automatically'),
                      subtitle: const Text(
                        'Each instalment on its due date, from the account it is paid from, when app opens',
                      ),
                      value: form.autoRecord,
                      onChanged: (bool val) {
                        _formNotifier.value = form.copyWith(autoRecord: val);
                      },
                    ),
                  ),
                  if (!isEditing && !form.isAlreadyPaying) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: SwitchListTile(
                        secondary: Icon(
                          form.direction == LoanDirection.borrowed
                              ? Icons.south_west_rounded
                              : Icons.north_east_rounded,
                        ),
                        title: Text(
                          form.direction == LoanDirection.borrowed
                              ? 'Add the amount to this account'
                              : 'Deduct the amount from this account',
                        ),
                        subtitle: Text(
                          form.direction == LoanDirection.borrowed
                              ? 'Records the money you received into the selected account.'
                              : 'Records the money you lent from the selected account.',
                        ),
                        value: form.addAmountToAccount,
                        onChanged: (bool val) {
                          _formNotifier.value = form.copyWith(
                            addAmountToAccount: val,
                          );
                        },
                      ),
                    ),
                  ],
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

class _SummaryCell extends StatelessWidget {
  const _SummaryCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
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
      categories: categories ?? this.categories,
      errorText: clearError ? null : (errorText ?? this.errorText),
      submitting: submitting ?? this.submitting,
    );
  }
}
