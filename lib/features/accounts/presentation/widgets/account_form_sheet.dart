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
      backgroundColor: Colors.transparent,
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
  late final TextEditingController _nameController;
  late final TextEditingController _bankController;
  late final TextEditingController _balanceController;
  late final TextEditingController _last4Controller;
  late final TextEditingController _creditLimitController;
  late final TextEditingController _statementDayController;
  late final TextEditingController _dueDayController;
  late final TextEditingController _notesController;
  late String _currency;
  late AccountType _type;
  late int _colorValue;
  late int _accentColorValue;
  String? _errorText;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final palette = AppChartPalette.light;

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

    _type = existing?.type ?? AccountType.savings;
    _colorValue = existing?.colorValue ?? palette.first.toARGB32();
    _accentColorValue = (existing != null && existing.accentColorValue != 0)
        ? existing.accentColorValue
        : _colorValue;

    void onFieldChanged() {
      if (mounted) {
        setState(() {});
      }
    }

    _nameController.addListener(onFieldChanged);
    _bankController.addListener(onFieldChanged);
    _balanceController.addListener(onFieldChanged);
    _last4Controller.addListener(onFieldChanged);
    _creditLimitController.addListener(onFieldChanged);
    _statementDayController.addListener(onFieldChanged);
    _dueDayController.addListener(onFieldChanged);
    _notesController.addListener(onFieldChanged);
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

    final statementDay = int.tryParse(_statementDayController.text.trim()) ?? 0;
    final dueDay = int.tryParse(_dueDayController.text.trim()) ?? 0;

    final ok = await context.read<AccountsCubit>().saveAccount(
      existing: widget.existing,
      name: _nameController.text,
      bankName: _bankController.text,
      type: _type,
      currency: _currency,
      openingBalanceMinor: openingMinor,
      colorValue: _colorValue,
      accentColorValue: _accentColorValue,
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

    int parseBalanceMinor() {
      try {
        final digits = CurrencyFormatter.decimalDigitsFor(_currency);
        return MoneyUtils.parseToMinorUnits(
          _balanceController.text.trim().isEmpty ? '0' : _balanceController.text.trim(),
          decimalDigits: digits,
        );
      } catch (_) {
        return 0;
      }
    }

    int parseCreditLimitMinor() {
      try {
        final digits = CurrencyFormatter.decimalDigitsFor(_currency);
        return MoneyUtils.parseToMinorUnits(
          _creditLimitController.text.trim().isEmpty ? '0' : _creditLimitController.text.trim(),
          decimalDigits: digits,
        );
      } catch (_) {
        return 0;
      }
    }

    final statementDay = int.tryParse(_statementDayController.text.trim()) ?? 0;
    final dueDay = int.tryParse(_dueDayController.text.trim()) ?? 0;

    final previewAccount = Account(
      uid: widget.existing?.uid ?? 'preview',
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      syncStatus: SyncStatus.synced,
      version: 1,
      deviceId: 'preview',
      name: _nameController.text.trim().isEmpty ? 'New Account' : _nameController.text.trim(),
      bankName: _bankController.text.trim(),
      type: _type,
      currency: _currency,
      openingBalanceMinor: parseBalanceMinor(),
      colorValue: _colorValue,
      accentColorValue: _accentColorValue,
      accountNumberLast4: _last4Controller.text.trim(),
      creditLimitMinor: parseCreditLimitMinor(),
      statementDay: statementDay,
      dueDay: dueDay,
      notes: _notesController.text.trim(),
    );

    final previewItem = AccountWithBalance(
      account: previewAccount,
      balanceMinor: parseBalanceMinor(),
    );

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sheetBottomPadding(context),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  widget.existing == null
                      ? AppStrings.addAccount
                      : AppStrings.editAccount,
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // Live Card Preview Header
            Text(
              'Live Card Preview',
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AccountCard(item: previewItem),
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
              selectedColorValue: _colorValue,
              onColorSelected: (int val) => setState(() {
                _colorValue = val;
              }),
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
              selectedColorValue: _accentColorValue,
              onColorSelected: (int val) => setState(() => _accentColorValue = val),
            ),

            if (_errorText != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _errorText!,
                style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
              ),
            ],
            const SizedBox(height: AppSpacing.md),

            // Submit Button
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: const Text(AppStrings.saveLabel),
            ),
          ],
        ),
      ),
    );
  }
}
