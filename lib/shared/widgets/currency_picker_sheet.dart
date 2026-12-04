import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_catalog.dart';
import 'package:material_ui/material_ui.dart';

/// Searchable bottom sheet for selecting an ISO-4217 currency.
class CurrencyPickerSheet extends StatefulWidget {
  /// Creates a [CurrencyPickerSheet].
  const CurrencyPickerSheet({super.key, required this.selectedCode});

  /// Currently selected currency code.
  final String selectedCode;

  /// Shows the picker sheet and returns the selected currency code, or `null`.
  static Future<String?> show(
    BuildContext context, {
    required String selectedCode,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          builder: (BuildContext ctx, ScrollController scrollController) {
            return CurrencyPickerSheet(selectedCode: selectedCode);
          },
        );
      },
    );
  }

  @override
  State<CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<CurrencyPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? CurrencyCatalog.all
        : CurrencyCatalog.all.where((CurrencyInfo c) {
            return c.code.toLowerCase().contains(q) ||
                c.name.toLowerCase().contains(q) ||
                c.symbol.toLowerCase().contains(q);
          }).toList();

    final selectedUpper = widget.selectedCode.trim().toUpperCase();

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Select Currency',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search code, name, or symbol...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              isDense: true,
            ),
            onChanged: (String val) => setState(() => _query = val),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (BuildContext context, int index) {
                final info = filtered[index];
                final isSelected = info.code == selectedUpper;
                return ListTile(
                  leading: Text(
                    info.flag,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  title: Text('${info.code} (${info.symbol})'),
                  subtitle: Text(info.name),
                  trailing: isSelected
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(info.code),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
