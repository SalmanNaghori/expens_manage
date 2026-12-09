import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/money_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/usecases/transaction_filter.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:expens_manage/shared/widgets/app_date_picker_sheet.dart';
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
  late final ValueNotifier<_TransactionFilterData> _filterNotifier;
  late final TextEditingController _minAmountController;
  late final TextEditingController _maxAmountController;

  @override
  void initState() {
    super.initState();
    final state = context.read<TransactionsCubit>().state;
    if (state is TransactionsSuccess) {
      final f = state.filter;
      _filterNotifier = ValueNotifier<_TransactionFilterData>(
        _TransactionFilterData(
          datePreset: f.datePreset,
          customStartDateUtc: f.startDateUtc,
          customEndDateUtc: f.endDateUtc,
          typeFilter: f.type,
          accountUids: Set<String>.unmodifiable(f.accountUids),
          categoryUids: Set<String>.unmodifiable(f.categoryUids),
          sortOption: f.sortOption,
        ),
      );
      _minAmountController = TextEditingController(
        text: f.minAmountMinor != null
            ? MoneyUtils.toDecimalString(f.minAmountMinor!)
            : '',
      );
      _maxAmountController = TextEditingController(
        text: f.maxAmountMinor != null
            ? MoneyUtils.toDecimalString(f.maxAmountMinor!)
            : '',
      );
    } else {
      _filterNotifier = ValueNotifier<_TransactionFilterData>(
        const _TransactionFilterData(
          datePreset: DateRangePreset.all,
          accountUids: <String>{},
          categoryUids: <String>{},
          sortOption: TransactionSortOption.newestFirst,
        ),
      );
      _minAmountController = TextEditingController();
      _maxAmountController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _minAmountController.dispose();
    _maxAmountController.dispose();
    _filterNotifier.dispose();
    super.dispose();
  }

  Future<void> _pickCustomRange() async {
    final picked = await AppDatePickerSheet.showRange(
      context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      title: 'Filter Date Range',
    );
    if (picked != null) {
      _filterNotifier.value = _filterNotifier.value.copyWith(
        customStartDateUtc: DateTime.utc(
          picked.start.year,
          picked.start.month,
          picked.start.day,
        ),
        customEndDateUtc: DateTime.utc(
          picked.end.year,
          picked.end.month,
          picked.end.day,
          23,
          59,
          59,
        ),
        datePreset: DateRangePreset.custom,
      );
    }
  }

  void _reset() {
    HapticFeedback.lightImpact();
    _minAmountController.clear();
    _maxAmountController.clear();
    _filterNotifier.value = const _TransactionFilterData(
      datePreset: DateRangePreset.all,
      accountUids: <String>{},
      categoryUids: <String>{},
      sortOption: TransactionSortOption.newestFirst,
    );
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
    final currentQuery = currentState is TransactionsSuccess
        ? currentState.filter.searchQuery
        : '';

    final data = _filterNotifier.value;
    final updated = TransactionFilter(
      searchQuery: currentQuery,
      datePreset: data.datePreset,
      startDateUtc: data.customStartDateUtc,
      endDateUtc: data.customEndDateUtc,
      type: data.typeFilter,
      accountUids: data.accountUids,
      categoryUids: data.categoryUids,
      minAmountMinor: minMinor,
      maxAmountMinor: maxMinor,
      sortOption: data.sortOption,
    );

    context.read<TransactionsCubit>().updateFilter(updated);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final state = context.watch<TransactionsCubit>().state;

    final accounts = state is TransactionsSuccess
        ? state.accounts
        : <Account>[];
    final categories = state is TransactionsSuccess
        ? state.categories
        : <Category>[];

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
      child: ValueListenableBuilder<_TransactionFilterData>(
        valueListenable: _filterNotifier,
        builder: (context, data, _) {
          return Column(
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
                selected: <TransactionSortOption>{data.sortOption},
                onSelectionChanged: (Set<TransactionSortOption> s) {
                  _filterNotifier.value = data.copyWith(sortOption: s.first);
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
                    selected: data.datePreset == DateRangePreset.all,
                    onSelected: (_) {
                      _filterNotifier.value = data.copyWith(
                        datePreset: DateRangePreset.all,
                      );
                    },
                  ),
                  _SelectableChip(
                    label: 'Today',
                    selected: data.datePreset == DateRangePreset.today,
                    onSelected: (_) {
                      _filterNotifier.value = data.copyWith(
                        datePreset: DateRangePreset.today,
                      );
                    },
                  ),
                  _SelectableChip(
                    label: 'This Week',
                    selected: data.datePreset == DateRangePreset.thisWeek,
                    onSelected: (_) {
                      _filterNotifier.value = data.copyWith(
                        datePreset: DateRangePreset.thisWeek,
                      );
                    },
                  ),
                  _SelectableChip(
                    label: 'This Month',
                    selected: data.datePreset == DateRangePreset.thisMonth,
                    onSelected: (_) {
                      _filterNotifier.value = data.copyWith(
                        datePreset: DateRangePreset.thisMonth,
                      );
                    },
                  ),
                  _SelectableChip(
                    label: 'Last Month',
                    selected: data.datePreset == DateRangePreset.lastMonth,
                    onSelected: (_) {
                      _filterNotifier.value = data.copyWith(
                        datePreset: DateRangePreset.lastMonth,
                      );
                    },
                  ),
                  _SelectableChip(
                    label: 'Custom',
                    selected: data.datePreset == DateRangePreset.custom,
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
                    selected: data.typeFilter == null,
                    onSelected: (_) {
                      _filterNotifier.value = data.copyWith(clearType: true);
                    },
                  ),
                  ...TransactionType.values.map((TransactionType t) {
                    return ChoiceChip(
                      label: Text(t.name.toUpperCase()),
                      selected: data.typeFilter == t,
                      onSelected: (_) {
                        _filterNotifier.value = data.copyWith(typeFilter: t);
                      },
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
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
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
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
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
                  final isSelected = data.accountUids.contains(acc.uid);
                  return FilterChip(
                    label: Text(acc.name),
                    selected: isSelected,
                    showCheckmark: true,
                    selectedColor: scheme.primaryContainer,
                    checkmarkColor: scheme.onPrimaryContainer,
                    onSelected: (bool val) {
                      final next = Set<String>.from(data.accountUids);
                      if (val) {
                        next.add(acc.uid);
                      } else {
                        next.remove(acc.uid);
                      }
                      _filterNotifier.value = data.copyWith(
                        accountUids: Set<String>.unmodifiable(next),
                      );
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
                      final next = data.categoryUids.length == categories.length
                          ? <String>{}
                          : categories.map((c) => c.uid).toSet();
                      _filterNotifier.value = data.copyWith(
                        categoryUids: Set<String>.unmodifiable(next),
                      );
                    },
                    child: Text(
                      data.categoryUids.length == categories.length
                          ? 'Clear all'
                          : 'Select all',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: categories.map((Category cat) {
                  final isSelected = data.categoryUids.contains(cat.uid);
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
                      final next = Set<String>.from(data.categoryUids);
                      if (val) {
                        next.add(cat.uid);
                      } else {
                        next.remove(cat.uid);
                      }
                      _filterNotifier.value = data.copyWith(
                        categoryUids: Set<String>.unmodifiable(next),
                      );
                    },
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TransactionFilterData {
  const _TransactionFilterData({
    required this.datePreset,
    required this.accountUids,
    required this.categoryUids,
    required this.sortOption,
    this.customStartDateUtc,
    this.customEndDateUtc,
    this.typeFilter,
  });

  final DateRangePreset datePreset;
  final DateTime? customStartDateUtc;
  final DateTime? customEndDateUtc;
  final TransactionType? typeFilter;
  final Set<String> accountUids;
  final Set<String> categoryUids;
  final TransactionSortOption sortOption;

  _TransactionFilterData copyWith({
    DateRangePreset? datePreset,
    DateTime? customStartDateUtc,
    DateTime? customEndDateUtc,
    TransactionType? typeFilter,
    bool clearType = false,
    Set<String>? accountUids,
    Set<String>? categoryUids,
    TransactionSortOption? sortOption,
  }) {
    return _TransactionFilterData(
      datePreset: datePreset ?? this.datePreset,
      customStartDateUtc: customStartDateUtc ?? this.customStartDateUtc,
      customEndDateUtc: customEndDateUtc ?? this.customEndDateUtc,
      typeFilter: clearType ? null : (typeFilter ?? this.typeFilter),
      accountUids: accountUids ?? this.accountUids,
      categoryUids: categoryUids ?? this.categoryUids,
      sortOption: sortOption ?? this.sortOption,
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
