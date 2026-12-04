import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_catalog.dart';
import 'package:expens_manage/core/utils/currency_converter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_state.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Screen for viewing and editing manual exchange rates relative to the
/// active default currency.
class ExchangeRatesScreen extends StatelessWidget {
  /// Creates an [ExchangeRatesScreen].
  const ExchangeRatesScreen({super.key});

  Future<void> _editRate(
    BuildContext context, {
    required String fromCurrency,
    required String toCurrency,
    ExchangeRateEntry? existing,
  }) async {
    final cubit = context.read<CurrencyCubit>();
    final controller = TextEditingController(
      text: existing == null ? '' : existing.rate.toString(),
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('1 $fromCurrency = ? $toCurrency'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Rate ($toCurrency per 1 $fromCurrency)',
            ),
          ),
          actions: <Widget>[
            if (existing != null)
              TextButton(
                onPressed: () async {
                  await cubit.removeExchangeRate(
                    fromCurrency: fromCurrency,
                    toCurrency: toCurrency,
                  );
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop(false);
                  }
                },
                child: const Text('Clear'),
              ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppStrings.cancelLabel),
            ),
            FilledButton(
              onPressed: () async {
                final parsed = double.tryParse(controller.text.trim());
                if (parsed == null || parsed <= 0) {
                  return;
                }
                await cubit.setExchangeRate(
                  fromCurrency: fromCurrency,
                  toCurrency: toCurrency,
                  rate: parsed,
                );
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text(AppStrings.saveLabel),
            ),
          ],
        );
      },
    );

    controller.dispose();
    if (confirmed == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Updated $fromCurrency -> $toCurrency rate')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text('Exchange Rates')),
      body: BlocBuilder<CurrencyCubit, CurrencyState>(
        builder: (BuildContext context, CurrencyState state) {
          final target = state.defaultCurrency;
          final currencies = CurrencyCatalog.all
              .where((CurrencyInfo c) => c.code != target)
              .toList();

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: currencies.length,
            separatorBuilder: (BuildContext context, int idx) =>
                const SizedBox(height: AppSpacing.xs),
            itemBuilder: (BuildContext context, int index) {
              final info = currencies[index];
              final key = ExchangeRateEntry.pairKey(info.code, target);
              final entry = state.exchangeRates[key];

              return Card(
                child: ListTile(
                  leading: Text(
                    info.flag,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  title: Text('${info.code} -> $target'),
                  subtitle: Text(
                    entry == null
                        ? 'Rate not set'
                        : '1 ${info.code} = ${entry.rate} $target · '
                              'Updated ${AppDateUtils.formatShortDate(entry.updatedAtUtc)}',
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _editRate(
                    context,
                    fromCurrency: info.code,
                    toCurrency: target,
                    existing: entry,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
