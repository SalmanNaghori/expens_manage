import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_catalog.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_cubit.dart';
import 'package:expens_manage/features/accounts/presentation/widgets/account_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/color_picker_widget.dart';
import 'package:expens_manage/shared/widgets/currency_picker_sheet.dart';
import 'package:expens_manage/shared/widgets/options_picker_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen page for creating or editing an [Account].
class AccountFormScreen extends StatefulWidget {
  /// Creates an [AccountFormScreen].
  const AccountFormScreen({super.key, this.existing});

  /// Existing account when editing; `null` when creating.
  final Account? existing;

  @override
  State<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _bankController;
  late final TextEditingController _balanceController;
  late final TextEditingController _last4Controller;
  late final TextEditingController _creditLimitController;
  late final TextEditingController _statementDayController;
  late final TextEditingController _dueDayController;
  late final TextEditingController _notesController;
  late final ValueNotifier<_AccountFormData> _formNotifier;
  late final Listenable _previewListenable;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    const palette = AppChartPalette.light;

    final currency = existing?.currency ?? 'INR';
    final digits = CurrencyFormatter.decimalDigitsFor(currency);

    _nameController = TextEditingController(text: existing?.name ?? '');
    _bankController = TextEditingController(text: existing?.bankName ?? '');
    _balanceController = TextEditingController(
      text: existing == null
          ? (digits == 0 ? '0' : '0.00')
          : MoneyUtils.toDecimalString(
              existing.openingBalanceMinor,
              decimalDigits: digits,
            ),
    );
    _last4Controller = TextEditingController(
      text: existing?.accountNumberLast4 ?? '',
    );
    _creditLimitController = TextEditingController(
      text: existing == null || existing.creditLimitMinor == 0
          ? ''
          : MoneyUtils.toDecimalString(
              existing.creditLimitMinor,
              decimalDigits: digits,
            ),
    );
    _statementDayController = TextEditingController(
      text: existing == null || existing.statementDay == 0
          ? ''
          : existing.statementDay.toString(),
    );
    _dueDayController = TextEditingController(
      text: existing == null || existing.dueDay == 0
          ? ''
          : existing.dueDay.toString(),
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');

    final initialColor = existing?.colorValue ?? palette.first.toARGB32();
    final initialAccent = (existing != null && existing.accentColorValue != 0)
        ? existing.accentColorValue
        : initialColor;

    _formNotifier = ValueNotifier<_AccountFormData>(
      _AccountFormData(
        currency: currency,
        type: existing?.type ?? AccountType.savings,
        colorValue: initialColor,
        accentColorValue: initialAccent,
      ),
    );

    _previewListenable = Listenable.merge(<Listenable>[
      _nameController,
      _bankController,
      _balanceController,
      _last4Controller,
      _creditLimitController,
      _statementDayController,
      _dueDayController,
      _notesController,
      _formNotifier,
    ]);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bankController.dispose();
    _balanceController.dispose();
    _last4Controller.dispose();
    _creditLimitController.dispose();
    _statementDayController.dispose();
    _dueDayController.dispose();
    _notesController.dispose();
    _formNotifier.dispose();
    super.dispose();
  }

  Future<void> _pickCurrency() async {
    final chosen = await CurrencyPickerSheet.show(
      context,
      selectedCode: _formNotifier.value.currency,
    );
    if (chosen != null && mounted) {
      _formNotifier.value = _formNotifier.value.copyWith(currency: chosen);
    }
  }

  Future<void> _submit() async {
    _formNotifier.value = _formNotifier.value.copyWith(
      clearError: true,
      submitting: true,
    );

    final form = _formNotifier.value;
    final digits = CurrencyFormatter.decimalDigitsFor(form.currency);
    int openingMinor;
    try {
      openingMinor = MoneyUtils.parseToMinorUnits(
        _balanceController.text.trim().isEmpty ? '0' : _balanceController.text,
        decimalDigits: digits,
      );
    } on AppException catch (error) {
      _formNotifier.value = _formNotifier.value.copyWith(
        errorText: error.message,
        submitting: false,
      );
      return;
    }

    int creditLimitMinor = 0;
    if (form.type == AccountType.credit &&
        _creditLimitController.text.trim().isNotEmpty) {
      try {
        creditLimitMinor = MoneyUtils.parseToMinorUnits(
          _creditLimitController.text.trim(),
          decimalDigits: digits,
        );
      } catch (_) {}
    }

    final statementDay = int.tryParse(_statementDayController.text.trim()) ?? 0;
    final dueDay = int.tryParse(_dueDayController.text.trim()) ?? 0;

    final accountsCubit = context.read<AccountsCubit>();
    final ok = await accountsCubit.saveAccount(
      existing: widget.existing,
      name: _nameController.text,
      bankName: _bankController.text,
      type: form.type,
      currency: form.currency,
      openingBalanceMinor: openingMinor,
      colorValue: form.colorValue,
      accentColorValue: form.accentColorValue,
      accountNumberLast4: _last4Controller.text.trim(),
      creditLimitMinor: creditLimitMinor,
      statementDay: statementDay,
      dueDay: dueDay,
      notes: _notesController.text.trim(),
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
      _formNotifier.value = _formNotifier.value.copyWith(submitting: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    int parseBalanceMinor(String currency) {
      try {
        final digits = CurrencyFormatter.decimalDigitsFor(currency);
        return MoneyUtils.parseToMinorUnits(
          _balanceController.text.trim().isEmpty
              ? '0'
              : _balanceController.text.trim(),
          decimalDigits: digits,
        );
      } catch (_) {
        return 0;
      }
    }

    int parseCreditLimitMinor(String currency) {
      try {
        final digits = CurrencyFormatter.decimalDigitsFor(currency);
        return MoneyUtils.parseToMinorUnits(
          _creditLimitController.text.trim().isEmpty
              ? '0'
              : _creditLimitController.text.trim(),
          decimalDigits: digits,
        );
      } catch (_) {
        return 0;
      }
    }

    return AppScaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null
              ? AppStrings.addAccount
              : AppStrings.editAccount,
        ),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<_AccountFormData>(
          valueListenable: _formNotifier,
          builder: (context, form, _) {
            final currencyInfo = CurrencyCatalog.findByCode(form.currency);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Live Card Preview Header
                  Text(
                    'Live Card Preview',
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ListenableBuilder(
                    listenable: _previewListenable,
                    builder: (context, _) {
                      final statementDay =
                          int.tryParse(_statementDayController.text.trim()) ??
                          0;
                      final dueDay =
                          int.tryParse(_dueDayController.text.trim()) ?? 0;
                      final balanceMinor = parseBalanceMinor(form.currency);
                      final previewAccount = Account(
                        uid: widget.existing?.uid ?? 'preview',
                        createdAt: widget.existing?.createdAt ?? DateTime.now(),
                        updatedAt: DateTime.now(),
                        syncStatus: SyncStatus.synced,
                        version: 1,
                        deviceId: 'preview',
                        name: _nameController.text.trim().isEmpty
                            ? 'New Account'
                            : _nameController.text.trim(),
                        bankName: _bankController.text.trim(),
                        type: form.type,
                        currency: form.currency,
                        openingBalanceMinor: balanceMinor,
                        colorValue: form.colorValue,
                        accentColorValue: form.accentColorValue,
                        accountNumberLast4: _last4Controller.text.trim(),
                        creditLimitMinor: parseCreditLimitMinor(form.currency),
                        statementDay: statementDay,
                        dueDay: dueDay,
                        notes: _notesController.text.trim(),
                      );
                      return AccountCard(
                        item: AccountWithBalance(
                          account: previewAccount,
                          balanceMinor: balanceMinor,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Name
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: AppStrings.accountNameLabel,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Bank Name
                  TextField(
                    controller: _bankController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: AppStrings.bankNameLabel,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Type & Last 4
                  Row(
                    children: <Widget>[
                      Expanded(
                        flex: 2,
                        child: InkWell(
                          onTap: () async {
                            final chosen =
                                await OptionsPickerSheet.show<AccountType>(
                                  context: context,
                                  title: AppStrings.accountTypeLabel,
                                  selectedValue: form.type,
                                  options: AccountType.values.map((
                                    AccountType t,
                                  ) {
                                    return PickerOption<AccountType>(
                                      value: t,
                                      label: AccountCard.accountTypeLabel(t),
                                      icon: AccountCard.accountIcon(t),
                                    );
                                  }).toList(),
                                );
                            if (chosen != null) {
                              _formNotifier.value = form.copyWith(type: chosen);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: AppStrings.accountTypeLabel,
                              suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                            ),
                            child: Text(
                              AccountCard.accountTypeLabel(form.type),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        flex: 1,
                        child: TextField(
                          controller: _last4Controller,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          decoration: const InputDecoration(
                            labelText: 'Last 4 Digits',
                            counterText: '',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (form.type == AccountType.credit) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _creditLimitController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Credit Limit',
                        hintText: 'e.g. 50000.00',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            controller: _statementDayController,
                            keyboardType: TextInputType.number,
                            maxLength: 2,
                            decoration: const InputDecoration(
                              labelText: 'Statement Day (1-31)',
                              counterText: '',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TextField(
                            controller: _dueDayController,
                            keyboardType: TextInputType.number,
                            maxLength: 2,
                            decoration: const InputDecoration(
                              labelText: 'Due Day (1-31)',
                              counterText: '',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),

                  // Currency & Opening Balance
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: InkWell(
                          onTap: _pickCurrency,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Currency',
                              suffixIcon: Icon(Icons.arrow_drop_down),
                            ),
                            child: Text(
                              '${currencyInfo.flag} ${currencyInfo.code} ${currencyInfo.symbol}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _balanceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: AppStrings.openingBalanceLabel,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Notes / Description
                  TextField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Notes / Description',
                      hintText: 'Optional account details...',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Card Background Color
                  Text(
                    'Card Background Color',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ColorPickerWidget(
                    selectedColorValue: form.colorValue,
                    onColorSelected: (int val) =>
                        _formNotifier.value = form.copyWith(colorValue: val),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Card Accent Color
                  Text(
                    'Card Accent Color',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ColorPickerWidget(
                    selectedColorValue: form.accentColorValue,
                    onColorSelected: (int val) => _formNotifier.value = form
                        .copyWith(accentColorValue: val),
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
                  const SizedBox(height: AppSpacing.md),

                  // Submit Button
                  FilledButton(
                    onPressed: form.submitting ? null : _submit,
                    child: const Text(AppStrings.saveLabel),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AccountFormData {
  const _AccountFormData({
    required this.currency,
    required this.type,
    required this.colorValue,
    required this.accentColorValue,
    this.errorText,
    this.submitting = false,
  });

  final String currency;
  final AccountType type;
  final int colorValue;
  final int accentColorValue;
  final String? errorText;
  final bool submitting;

  _AccountFormData copyWith({
    String? currency,
    AccountType? type,
    int? colorValue,
    int? accentColorValue,
    String? errorText,
    bool clearError = false,
    bool? submitting,
  }) {
    return _AccountFormData(
      currency: currency ?? this.currency,
      type: type ?? this.type,
      colorValue: colorValue ?? this.colorValue,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      errorText: clearError ? null : (errorText ?? this.errorText),
      submitting: submitting ?? this.submitting,
    );
  }
}
