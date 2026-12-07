import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/usecases/transaction_filter.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet for configuring transaction search and filter options.
class TransactionFilterSheet extends StatefulWidget {
  const TransactionFilterSheet({super.key});

  /// Displays the sheet inside [context].
  static Future<void> show(BuildContext context) {
    final cubit = context.read<TransactionsCubit>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return BlocProvider<TransactionsCubit>.value(
          value: cubit,
          child: const TransactionFilterSheet(),
        );
      },
    );
  }

  @override
  State<TransactionFilterSheet> createState() => _TransactionFilterSheetState();
}

class _TransactionFilterSheetState extends State<TransactionFilterSheet> {
  late DateRangePreset _datePreset;
  DateTime? _customStartDateUtc;
  DateTime? _customEndDateUtc;
  TransactionType? _typeFilter;
  late Set<String> _accountUids;
  late Set<String> _categoryUids;
  late final TextEditingController _minAmountController;
  late final TextEditingController _maxAmountController;
  late TransactionSortOption _sortOption;

  @override
  void initState() {
    super.initState();
    final state = context.read<TransactionsCubit>().state;
    if (state is TransactionsSuccess) {
      final f = state.filter;
      _datePreset = f.datePreset;
      _customStartDateUtc = f.startDateUtc;
      _customEndDateUtc = f.endDateUtc;
      _typeFilter = f.type;
      _accountUids = Set<String>.from(f.accountUids);
      _categoryUids = Set<String>.from(f.categoryUids);
      _minAmountController = TextEditingController(
        text: f.minAmountMinor != null ? MoneyUtils.toDecimalString(f.minAmountMinor!) : '',
      );
      _maxAmountController = TextEditingController(
        text: f.maxAmountMinor != null ? MoneyUtils.toDecimalString(f.maxAmountMinor!) : '',
      );
      _sortOption = f.sortOption;
    } else {
      _datePreset = DateRangePreset.all;
      _typeFilter = null;
      _accountUids = <String>{};
      _categoryUids = <String>{};
      _minAmountController = TextEditingController();
      _maxAmountController = TextEditingController();
      _sortOption = TransactionSortOption.newestFirst;
    }
  }

  @override
  void dispose() {
    _minAmountController.dispose();
    _maxAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _customStartDateUtc = DateTime.utc(picked.start.year, picked.start.month, picked.start.day);
        _customEndDateUtc = DateTime.utc(picked.end.year, picked.end.month, picked.end.day, 23, 59, 59);
        _datePreset = DateRangePreset.custom;
      });
    }
  }

  void _reset() {
    HapticFeedback.lightImpact();
    setState(() {
      _datePreset = DateRangePreset.all;
      _customStartDateUtc = null;
      _customEndDateUtc = null;
      _typeFilter = null;
      _accountUids = <String>{};
      _categoryUids = <String>{};
      _minAmountController.clear();
      _maxAmountController.clear();
      _sortOption = TransactionSortOption.newestFirst;
    });
  }

  void _submit() {
    HapticFeedback.lightImpact();
    int? minMinor;
    if (_minAmountController.text.trim().isNotEmpty) {
      try {
        minMinor = MoneyUtils.parseToMinorUnits(_minAmountController.text);
      } catch (_) {}
    }
    int? maxMinor;
    if (_maxAmountController.text.trim().isNotEmpty) {
      try {
        maxMinor = MoneyUtils.parseToMinorUnits(_maxAmountController.text);
      } catch (_) {}
    }

    final currentState = context.read<TransactionsCubit>().state;
    final currentQuery = currentState is TransactionsSuccess ? currentState.filter.searchQuery : '';

    final updated = TransactionFilter(
      searchQuery: currentQuery,
      datePreset: _datePreset,
      startDateUtc: _customStartDateUtc,
      endDateUtc: _customEndDateUtc,
      type: _typeFilter,
      accountUids: _accountUids,
      categoryUids: _categoryUids,
      minAmountMinor: minMinor,
      maxAmountMinor: maxMinor,
      sortOption: _sortOption,
    );

    context.read<TransactionsCubit>().updateFilter(updated);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final state = context.watch<TransactionsCubit>().state;

    final accounts = state is TransactionsSuccess ? state.accounts : <Account>[];
    final categories = state is TransactionsSuccess ? state.categories : <Category>[];

    return AppBottomSheet(
      title: 'Transaction Filters',
      bottomActions: Row(
        children: <Widget>[
          Expanded(
            child: OutlinedButton(
              onPressed: _reset,
              child: const Text('Reset'),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: FilledButton(
              onPressed: _submit,
              child: const Text('Apply Filters'),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Sort option
          Text('Sort By', style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<TransactionSortOption>(
            segments: const <ButtonSegment<TransactionSortOption>>[
              ButtonSegment<TransactionSortOption>(
                value: TransactionSortOption.newestFirst,
                label: Text('Newest'),
              ),
              ButtonSegment<TransactionSortOption>(
                value: TransactionSortOption.oldestFirst,
                label: Text('Oldest'),
              ),
              ButtonSegment<TransactionSortOption>(
                value: TransactionSortOption.highestAmount,
                label: Text('Highest'),
              ),
              ButtonSegment<TransactionSortOption>(
                value: TransactionSortOption.lowestAmount,
                label: Text('Lowest'),
              ),
            ],
            selected: <TransactionSortOption>{_sortOption},
            onSelectionChanged: (Set<TransactionSortOption> s) {
              setState(() => _sortOption = s.first);
            },
          ),
          const SizedBox(height: AppSpacing.lg),

          // Date range preset
          Text('Date Range', style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              _SelectableChip(
                label: 'All Time',
                selected: _datePreset == DateRangePreset.all,
                onSelected: (_) => setState(() => _datePreset = DateRangePreset.all),
              ),
              _SelectableChip(
                label: 'Today',
                selected: _datePreset == DateRangePreset.today,
                onSelected: (_) => setState(() => _datePreset = DateRangePreset.today),
              ),
              _SelectableChip(
                label: 'This Week',
                selected: _datePreset == DateRangePreset.thisWeek,
                onSelected: (_) => setState(() => _datePreset = DateRangePreset.thisWeek),
              ),
              _SelectableChip(
                label: 'This Month',
                selected: _datePreset == DateRangePreset.thisMonth,
                onSelected: (_) => setState(() => _datePreset = DateRangePreset.thisMonth),
              ),
              _SelectableChip(
                label: 'Last Month',
                selected: _datePreset == DateRangePreset.lastMonth,
                onSelected: (_) => setState(() => _datePreset = DateRangePreset.lastMonth),
              ),
              _SelectableChip(
                label: 'Custom',
                selected: _datePreset == DateRangePreset.custom,
                onSelected: (_) => _pickCustomRange(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Type Filter
          Text('Transaction Type', style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              ChoiceChip(
                label: const Text('All'),
                selected: _typeFilter == null,
                onSelected: (_) => setState(() => _typeFilter = null),
              ),
              ...TransactionType.values.map((TransactionType t) {
                return ChoiceChip(
                  label: Text(t.name.toUpperCase()),
                  selected: _typeFilter == t,
                  onSelected: (_) => setState(() => _typeFilter = t),
                );
              }),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Amount range fields
          Text('Amount Range', style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _minAmountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Min Amount',
                    prefixText: '₹ ',
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _maxAmountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Max Amount',
                    prefixText: '₹ ',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Accounts Filter
          Text('Accounts', style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: accounts.map((Account acc) {
              final isSelected = _accountUids.contains(acc.uid);
              return FilterChip(
                label: Text(acc.name),
                selected: isSelected,
                showCheckmark: true,
                selectedColor: scheme.primaryContainer,
                checkmarkColor: scheme.onPrimaryContainer,
                onSelected: (bool val) {
                  setState(() {
                    if (val) {
                      _accountUids.add(acc.uid);
                    } else {
                      _accountUids.remove(acc.uid);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Categories Filter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('Categories', style: textTheme.labelLarge),
              TextButton(
                onPressed: () {
                  setState(() {
                    if (_categoryUids.length == categories.length) {
                      _categoryUids.clear();
                    } else {
                      _categoryUids = categories.map((c) => c.uid).toSet();
                    }
                  });
                },
                child: Text(
                  _categoryUids.length == categories.length ? 'Clear all' : 'Select all',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: categories.map((Category cat) {
              final isSelected = _categoryUids.contains(cat.uid);
              return FilterChip(
                avatar: CategoryAvatar(
                  iconName: cat.iconName,
                  colorValue: cat.colorValue,
                  size: AppSpacing.iconSm + 4,
                ),
                label: Text(cat.name),
                selected: isSelected,
                showCheckmark: true,
                selectedColor: scheme.primaryContainer,
                checkmarkColor: scheme.onPrimaryContainer,
                onSelected: (bool val) {
                  setState(() {
                    if (val) {
                      _categoryUids.add(cat.uid);
                    } else {
                      _categoryUids.remove(cat.uid);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _SelectableChip extends StatelessWidget {
  const _SelectableChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilterChip(
      label: Text(label),
      selected: selected,
      showCheckmark: true,
      selectedColor: scheme.primaryContainer,
      checkmarkColor: scheme.onPrimaryContainer,
      labelStyle: TextStyle(
        color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      onSelected: onSelected,
    );
  }
}
