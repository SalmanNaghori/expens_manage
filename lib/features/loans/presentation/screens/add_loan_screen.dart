import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_text_styles.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/usecases/amortization_calculator.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/gradient_hero_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Stepper-style page for creating a new loan (Basics -> Terms -> Payment).
class AddLoanScreen extends StatefulWidget {
  /// Creates an [AddLoanScreen].
  const AddLoanScreen({super.key, required this.accounts});

  /// Available accounts for linking EMI payments.
  final List<Account> accounts;

  @override
  State<AddLoanScreen> createState() => _AddLoanScreenState();
}

class _AddLoanScreenState extends State<AddLoanScreen> {
  int _step = 0;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _lenderController = TextEditingController();
  final TextEditingController _principalController = TextEditingController();
  final TextEditingController _rateController = TextEditingController(
    text: '8.5',
  );
  final TextEditingController _tenureController = TextEditingController(
    text: '12',
  );

  LoanDirection _direction = LoanDirection.borrowed;
  late String _accountUid;
  DateTime _startDateUtc = AppDateUtils.nowUtc();
  int _reminderDays = 3;
  String? _errorText;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _accountUid = widget.accounts.first.uid;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lenderController.dispose();
    _principalController.dispose();
    _rateController.dispose();
    _tenureController.dispose();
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

  void _onContinue() {
    setState(() => _errorText = null);
    if (_step == 0) {
      if (_nameController.text.trim().isEmpty) {
        setState(() => _errorText = 'Loan name is required.');
        return;
      }
      setState(() => _step = 1);
      return;
    }
    if (_step == 1) {
      if (_tryParsePrincipalMinor() <= 0) {
        setState(() => _errorText = 'Enter a valid principal amount.');
        return;
      }
      final rate = double.tryParse(_rateController.text.trim()) ?? -1;
      if (rate < 0) {
        setState(() => _errorText = 'Enter a valid annual interest rate (%).');
        return;
      }
      if (_tryParseTenure() <= 0) {
        setState(() => _errorText = 'Enter a valid tenure in months.');
        return;
      }
      setState(() => _step = 2);
      return;
    }
    _submit();
  }

  Future<void> _submit() async {
    setState(() {
      _errorText = null;
      _submitting = true;
    });

    final principalMinor = _tryParsePrincipalMinor();
    final rateBps = _tryParseRateBps();
    final tenure = _tryParseTenure();
    final baseName = _nameController.text.trim();
    final lender = _lenderController.text.trim();
    final combinedName = lender.isNotEmpty && !baseName.contains(lender)
        ? '$baseName ($lender)'
        : baseName;

    final ok = await context.read<LoansCubit>().createLoan(
      name: combinedName,
      direction: _direction,
      principalMinor: principalMinor,
      interestRateBps: rateBps,
      tenureMonths: tenure,
      startDateUtc: _startDateUtc,
      linkedAccountUid: _accountUid,
    );

    if (!mounted) {
      return;
    }
    if (ok) {
      await HapticFeedback.lightImpact();
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } else {
      setState(() {
        _submitting = false;
        _errorText = 'Could not save loan. Please check your entries.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<CurrencyCubit>().state.defaultCurrency;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final principalMinor = _tryParsePrincipalMinor();
    final rateBps = _tryParseRateBps();
    final tenure = _tryParseTenure();
    final previewEmi = AmortizationCalculator.calculateEmiMinor(
      principalMinor: principalMinor,
      interestRateBps: rateBps,
      tenureMonths: tenure,
    );
    final totalPayable = previewEmi * tenure;
    final totalInterest = (totalPayable - principalMinor).clamp(
      0,
      totalPayable,
    );

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addLoanLabel)),
      body: SafeArea(
        child: Stepper(
          currentStep: _step,
          onStepTapped: (int index) {
            if (index <= _step) {
              setState(() {
                _errorText = null;
                _step = index;
              });
            }
          },
          onStepContinue: _submitting ? null : _onContinue,
          onStepCancel: _step == 0
              ? () => Navigator.of(context).pop(false)
              : () => setState(() {
                  _errorText = null;
                  _step -= 1;
                }),
          controlsBuilder: (BuildContext ctx, ControlsDetails details) {
            final isLast = _step == 2;
            return Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (_errorText != null) ...<Widget>[
                    Text(
                      _errorText!,
                      style: textTheme.bodySmall?.copyWith(color: scheme.error),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton(
                          onPressed: details.onStepContinue,
                          child: Text(
                            isLast
                                ? (_submitting
                                      ? 'Saving...'
                                      : AppStrings.saveLabel)
                                : 'Continue',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      OutlinedButton(
                        onPressed: details.onStepCancel,
                        child: Text(
                          _step == 0 ? AppStrings.cancelLabel : 'Back',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
          steps: <Step>[
            Step(
              title: const Text('Basics'),
              isActive: _step >= 0,
              state: _step > 0 ? StepState.complete : StepState.indexed,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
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
                    selected: <LoanDirection>{_direction},
                    onSelectionChanged: (Set<LoanDirection> s) {
                      setState(() => _direction = s.first);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Loan Name (e.g. Home Loan)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _lenderController,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: _direction == LoanDirection.borrowed
                          ? 'Lender / Bank (optional)'
                          : 'Borrower Name (optional)',
                    ),
                  ),
                ],
              ),
            ),
            Step(
              title: const Text('Terms'),
              isActive: _step >= 1,
              state: _step > 1 ? StepState.complete : StepState.indexed,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextField(
                    controller: _principalController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: AppTextStyles.amountMedium(context),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Principal Amount',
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
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Interest Rate (% p.a.)',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _tenureController,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Tenure (months)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _startDateUtc.toLocal(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => _startDateUtc = picked.toUtc());
                      }
                    },
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: AppDimens.iconSm,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Start date: ${AppDateUtils.formatShortDate(_startDateUtc)}',
                            style: textTheme.bodyMedium,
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
                ],
              ),
            ),
            Step(
              title: const Text('Payment & Historical Summary'),
              isActive: _step >= 2,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  GradientHeroCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Estimated Monthly EMI',
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.onHeroMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          CurrencyFormatter.format(
                            previewEmi,
                            currencyCode: currency,
                          ),
                          style: AppTextStyles.amountHero(
                            context,
                          ).copyWith(color: AppColors.onHero),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              'Total Interest: ${CurrencyFormatter.formatCompact(totalInterest, currencyCode: currency)}',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.onHeroMuted,
                              ),
                            ),
                            Text(
                              'Total Payable: ${CurrencyFormatter.formatCompact(totalPayable, currencyCode: currency)}',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.onHero,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Historical Summary Breakdown
                  Builder(
                    builder: (BuildContext ctx) {
                      final now = AppDateUtils.startOfDayUtc(AppDateUtils.nowUtc());
                      final start = AppDateUtils.startOfDayUtc(_startDateUtc);
                      var elapsedDueMonths = 0;
                      if (!now.isBefore(start)) {
                        elapsedDueMonths =
                            (now.year - start.year) * 12 + (now.month - start.month);
                        if (now.day >= start.day) {
                          elapsedDueMonths++;
                        }
                      }
                      elapsedDueMonths =
                          elapsedDueMonths.clamp(0, tenure > 0 ? tenure : 999);
                      final remainingMonths =
                          (tenure - elapsedDueMonths).clamp(0, tenure);

                      return AppCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Loan Repayment Summary',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            _SummaryRow(
                              label: 'Start Date',
                              value: AppDateUtils.formatShortDate(_startDateUtc),
                            ),
                            _SummaryRow(
                              label: 'Tenure',
                              value: '$tenure months',
                            ),
                            if (elapsedDueMonths > 0) ...<Widget>[
                              _SummaryRow(
                                label: 'Installments Due to Date',
                                value: '$elapsedDueMonths EMIs',
                                highlight: true,
                              ),
                              _SummaryRow(
                                label: 'Estimated Remaining EMIs',
                                value: '$remainingMonths EMIs',
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Linked Payment Account', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: widget.accounts.map((Account a) {
                      return ChoiceChip(
                        label: Text(a.name),
                        selected: _accountUid == a.uid,
                        onSelected: (_) => setState(() => _accountUid = a.uid),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<int>(
                    initialValue: _reminderDays,
                    decoration: const InputDecoration(
                      labelText: 'Remind before due date',
                    ),
                    items: const <DropdownMenuItem<int>>[
                      DropdownMenuItem<int>(value: 1, child: Text('1 day')),
                      DropdownMenuItem<int>(value: 3, child: Text('3 days')),
                      DropdownMenuItem<int>(value: 7, child: Text('7 days')),
                    ],
                    onChanged: (int? v) {
                      if (v != null) {
                        setState(() => _reminderDays = v);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
              color: highlight ? scheme.primary : scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
