import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_catalog.dart';
import 'package:expens_manage/core/utils/currency_converter.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_state.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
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
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return BlocProvider<CurrencyCubit>.value(
          value: cubit,
          child: _EditExchangeRateSheet(
            fromCurrency: fromCurrency,
            toCurrency: toCurrency,
            existing: existing,
          ),
        );
      },
    );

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

class _EditExchangeRateSheet extends StatefulWidget {
  const _EditExchangeRateSheet({
    required this.fromCurrency,
    required this.toCurrency,
    this.existing,
  });

  final String fromCurrency;
  final String toCurrency;
  final ExchangeRateEntry? existing;

  @override
  State<_EditExchangeRateSheet> createState() => _EditExchangeRateSheetState();
}

class _EditExchangeRateSheetState extends State<_EditExchangeRateSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.existing == null ? '' : widget.existing!.rate.toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<CurrencyCubit>();

    return AppBottomSheet(
      title: '1 ${widget.fromCurrency} = ? ${widget.toCurrency}',
      subtitle:
          'Set exchange rate for ${widget.toCurrency} per 1 ${widget.fromCurrency}',
      bottomActions: Row(
        children: <Widget>[
          if (widget.existing != null) ...<Widget>[
            OutlinedButton(
              onPressed: () async {
                await cubit.removeExchangeRate(
                  fromCurrency: widget.fromCurrency,
                  toCurrency: widget.toCurrency,
                );
                if (context.mounted) {
                  Navigator.of(context).pop(true);
                }
              },
              child: const Text('Clear'),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: FilledButton(
              onPressed: () async {
                final parsed = double.tryParse(_controller.text.trim());
                if (parsed == null || parsed <= 0) {
                  return;
                }
                await cubit.setExchangeRate(
                  fromCurrency: widget.fromCurrency,
                  toCurrency: widget.toCurrency,
                  rate: parsed,
                );
                if (context.mounted) {
                  Navigator.of(context).pop(true);
                }
              },
              child: Text(l10n.saveLabel),
            ),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText:
                  'Rate (${widget.toCurrency} per 1 ${widget.fromCurrency})',
            ),
          ),
        ],
      ),
    );
  }
}
