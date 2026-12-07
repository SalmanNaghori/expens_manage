import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_catalog.dart';
import 'package:expens_manage/core/utils/currency_formatter.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/shared/widgets/color_picker_widget.dart';
import 'package:expens_manage/shared/widgets/currency_picker_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet for creating or editing an [Account].
class AccountFormSheet extends StatefulWidget {
  /// Creates an [AccountFormSheet].
  const AccountFormSheet({super.key, this.existing});

  /// Existing account when editing; `null` when creating.
  final Account? existing;

  /// Displays the sheet inside [context] and returns `true` when saved.
  static Future<bool?> show(BuildContext context, {Account? existing}) {
    final cubit = context.read<AccountsCubit>();
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return BlocProvider<AccountsCubit>.value(
          value: cubit,
          child: AccountFormSheet(existing: existing),
        );
      },
    );
  }

  @override
  State<AccountFormSheet> createState() => _AccountFormSheetState();
}

class _AccountFormSheetState extends State<AccountFormSheet> {
  static const List<int> _palette = <int>[
    0xFF0F766E,
    0xFF2563EB,
    0xFF7C3AED,
    0xFFD97706,
    0xFFDC2626,
    0xFF059669,
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _bankController;
  late final TextEditingController _balanceController;
  late final TextEditingController _last4Controller;
  late final TextEditingController _creditLimitController;
  late String _currency;
  late AccountType _type;
  late int _colorValue;
  String? _errorText;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _currency =
        existing?.currency ??
        context.read<CurrencyCubit>().state.defaultCurrency;
    final digits = CurrencyFormatter.decimalDigitsFor(_currency);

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
    _last4Controller = TextEditingController(text: existing?.accountNumberLast4 ?? '');
    _creditLimitController = TextEditingController(
      text: existing == null || existing.creditLimitMinor == 0
          ? ''
          : MoneyUtils.toDecimalString(
              existing.creditLimitMinor,
              decimalDigits: digits,
            ),
    );
    _type = existing?.type ?? AccountType.savings;
    _colorValue = existing?.colorValue ?? _palette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bankController.dispose();
    _balanceController.dispose();
    _last4Controller.dispose();
    _creditLimitController.dispose();
    super.dispose();
  }

  Future<void> _pickCurrency() async {
    final chosen = await CurrencyPickerSheet.show(
      context,
      selectedCode: _currency,
    );
    if (chosen != null && mounted) {
      setState(() => _currency = chosen);
    }
  }

  Future<void> _submit() async {
    setState(() {
      _errorText = null;
      _submitting = true;
    });

    final digits = CurrencyFormatter.decimalDigitsFor(_currency);
    int openingMinor;
    try {
      openingMinor = MoneyUtils.parseToMinorUnits(
        _balanceController.text.trim().isEmpty ? '0' : _balanceController.text,
        decimalDigits: digits,
      );
    } on AppException catch (error) {
      setState(() {
        _errorText = error.message;
        _submitting = false;
      });
      return;
    }

    int creditLimitMinor = 0;
    if (_type == AccountType.credit && _creditLimitController.text.trim().isNotEmpty) {
      try {
        creditLimitMinor = MoneyUtils.parseToMinorUnits(
          _creditLimitController.text.trim(),
          decimalDigits: digits,
        );
      } catch (_) {}
    }

    final ok = await context.read<AccountsCubit>().saveAccount(
      existing: widget.existing,
      name: _nameController.text,
      bankName: _bankController.text,
      type: _type,
      currency: _currency,
      openingBalanceMinor: openingMinor,
      colorValue: _colorValue,
      accountNumberLast4: _last4Controller.text.trim(),
      creditLimitMinor: creditLimitMinor,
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
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final currencyInfo = CurrencyCatalog.findByCode(_currency);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sheetBottomPadding(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            widget.existing == null
                ? AppStrings.addAccount
                : AppStrings.editAccount,
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: AppStrings.accountNameLabel,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _bankController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: AppStrings.bankNameLabel,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<AccountType>(
                  initialValue: _type,
                  decoration: const InputDecoration(
                    labelText: AppStrings.accountTypeLabel,
                  ),
                  items: AccountType.values
                      .map(
                        (AccountType t) => DropdownMenuItem<AccountType>(
                          value: t,
                          child: Text(t.name.toUpperCase()),
                        ),
                      )
                      .toList(),
                  onChanged: (AccountType? value) {
                    if (value != null) {
                      setState(() => _type = value);
                    }
                  },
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
          if (_type == AccountType.credit) ...<Widget>[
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
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: InkWell(
                  onTap: _pickCurrency,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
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
          const SizedBox(height: AppSpacing.md),
          ColorPickerWidget(
            selectedColorValue: _colorValue,
            onColorSelected: (int val) => setState(() => _colorValue = val),
          ),
          if (_errorText != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _errorText!,
              style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: const Text(AppStrings.saveLabel),
          ),
        ],
      ),
    );
  }
}
