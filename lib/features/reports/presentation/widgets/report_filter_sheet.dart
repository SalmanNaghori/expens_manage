import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_cubit.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_state.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

enum ReportDateRangePreset {
  thisMonth,
  lastMonth,
  last3Months,
  last6Months,
  thisYear,
  lastYear,
  allTime,
  custom,
}

/// Modal bottom sheet for configuring Reports filters (date range, account, and categories).
class ReportFilterSheet extends StatefulWidget {
  const ReportFilterSheet({super.key});

  /// Displays the sheet inside [context].
  static Future<void> show(BuildContext context) {
    final cubit = context.read<ReportsCubit>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return BlocProvider<ReportsCubit>.value(
          value: cubit,
          child: const ReportFilterSheet(),
        );
      },
    );
  }

  @override
  State<ReportFilterSheet> createState() => _ReportFilterSheetState();
}

class _ReportFilterSheetState extends State<ReportFilterSheet> {
  late ReportDateRangePreset _preset;
  late DateTime _startUtc;
  late DateTime _endUtc;
  String? _selectedAccountUid;
  late Set<String> _selectedCategoryUids;

  @override
  void initState() {
    super.initState();
    final state = context.read<ReportsCubit>().state;
    if (state is ReportsSuccess) {
      _startUtc = state.startDateUtc;
      _endUtc = state.endDateUtc;
      _selectedAccountUid = state.selectedAccountUid;
      _selectedCategoryUids = Set<String>.from(state.selectedCategoryUids);
      _preset = _determinePreset(_startUtc, _endUtc);
    } else {
      final now = AppDateUtils.nowUtc();
      _startUtc = DateTime.utc(now.year, now.month - 5, 1);
      _endUtc = now;
      _selectedCategoryUids = <String>{};
      _preset = ReportDateRangePreset.last6Months;
    }
  }

  ReportDateRangePreset _determinePreset(DateTime start, DateTime end) {
    final now = AppDateUtils.nowUtc();
    final thisMonthStart = DateTime.utc(now.year, now.month, 1);
    if (start.year == thisMonthStart.year && start.month == thisMonthStart.month) {
      return ReportDateRangePreset.thisMonth;
    }
    final lastMonthStart = DateTime.utc(now.year, now.month - 1, 1);
    final lastMonthEnd = DateTime.utc(now.year, now.month, 0);
    if (start.year == lastMonthStart.year && start.month == lastMonthStart.month && end.day == lastMonthEnd.day) {
      return ReportDateRangePreset.lastMonth;
    }
    final threeMonthsAgo = DateTime.utc(now.year, now.month - 2, 1);
    if (start.year == threeMonthsAgo.year && start.month == threeMonthsAgo.month) {
      return ReportDateRangePreset.last3Months;
    }
    final sixMonthsAgo = DateTime.utc(now.year, now.month - 5, 1);
    if (start.year == sixMonthsAgo.year && start.month == sixMonthsAgo.month) {
      return ReportDateRangePreset.last6Months;
    }
    if (start.year == now.year && start.month == 1 && start.day == 1) {
      return ReportDateRangePreset.thisYear;
    }
    return ReportDateRangePreset.custom;
  }

  void _applyPreset(ReportDateRangePreset preset) {
    final now = AppDateUtils.nowUtc();
    switch (preset) {
      case ReportDateRangePreset.thisMonth:
        _startUtc = DateTime.utc(now.year, now.month, 1);
        _endUtc = now;
        break;
      case ReportDateRangePreset.lastMonth:
        _startUtc = DateTime.utc(now.year, now.month - 1, 1);
        _endUtc = DateTime.utc(now.year, now.month, 0, 23, 59, 59);
        break;
      case ReportDateRangePreset.last3Months:
        _startUtc = DateTime.utc(now.year, now.month - 2, 1);
        _endUtc = now;
        break;
      case ReportDateRangePreset.last6Months:
        _startUtc = DateTime.utc(now.year, now.month - 5, 1);
        _endUtc = now;
        break;
      case ReportDateRangePreset.thisYear:
        _startUtc = DateTime.utc(now.year, 1, 1);
        _endUtc = now;
        break;
      case ReportDateRangePreset.lastYear:
        _startUtc = DateTime.utc(now.year - 1, 1, 1);
        _endUtc = DateTime.utc(now.year - 1, 12, 31, 23, 59, 59);
        break;
      case ReportDateRangePreset.allTime:
        _startUtc = DateTime.utc(2000, 1, 1);
        _endUtc = now;
        break;
      case ReportDateRangePreset.custom:
        _pickCustomDateRange();
        return;
    }
    setState(() => _preset = preset);
  }

  Future<void> _pickCustomDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(start: _startUtc.toLocal(), end: _endUtc.toLocal()),
    );
    if (picked != null) {
      setState(() {
        _startUtc = DateTime.utc(picked.start.year, picked.start.month, picked.start.day);
        _endUtc = DateTime.utc(picked.end.year, picked.end.month, picked.end.day, 23, 59, 59);
        _preset = ReportDateRangePreset.custom;
      });
    }
  }

  void _reset() {
    HapticFeedback.lightImpact();
    final now = AppDateUtils.nowUtc();
    setState(() {
      _preset = ReportDateRangePreset.last6Months;
      _startUtc = DateTime.utc(now.year, now.month - 5, 1);
      _endUtc = now;
      _selectedAccountUid = null;
      _selectedCategoryUids = <String>{};
    });
  }

  void _submit() {
    HapticFeedback.lightImpact();
    context.read<ReportsCubit>().load(
      startDateUtc: _startUtc,
      endDateUtc: _endUtc,
      accountUid: _selectedAccountUid,
      clearAccount: _selectedAccountUid == null,
      categoryUids: _selectedCategoryUids,
      clearCategories: _selectedCategoryUids.isEmpty,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final state = context.watch<ReportsCubit>().state;

    final accounts = state is ReportsSuccess ? state.allAccounts : <Account>[];
    final categories = state is ReportsSuccess ? state.categories : <Category>[];

    final dateRangeFormat = DateFormat('dd MMM yyyy');
    final dateRangeLabel = '${dateRangeFormat.format(_startUtc.toLocal())} – ${dateRangeFormat.format(_endUtc.toLocal())}';

    return AppBottomSheet(
      title: 'Report Filters',
      subtitle: dateRangeLabel,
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
          Text('Date Range', style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              _FilterChipItem(
                label: 'This Month',
                selected: _preset == ReportDateRangePreset.thisMonth,
                onSelected: (_) => _applyPreset(ReportDateRangePreset.thisMonth),
              ),
              _FilterChipItem(
                label: 'Last Month',
                selected: _preset == ReportDateRangePreset.lastMonth,
                onSelected: (_) => _applyPreset(ReportDateRangePreset.lastMonth),
              ),
              _FilterChipItem(
                label: 'Last 3 Months',
                selected: _preset == ReportDateRangePreset.last3Months,
                onSelected: (_) => _applyPreset(ReportDateRangePreset.last3Months),
              ),
              _FilterChipItem(
                label: 'Last 6 Months',
                selected: _preset == ReportDateRangePreset.last6Months,
                onSelected: (_) => _applyPreset(ReportDateRangePreset.last6Months),
              ),
              _FilterChipItem(
                label: 'This Year',
                selected: _preset == ReportDateRangePreset.thisYear,
                onSelected: (_) => _applyPreset(ReportDateRangePreset.thisYear),
              ),
              _FilterChipItem(
                label: 'Custom Range',
                selected: _preset == ReportDateRangePreset.custom,
                onSelected: (_) => _pickCustomDateRange(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          Text('Account', style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              _FilterChipItem(
                label: 'All Accounts',
                selected: _selectedAccountUid == null,
                onSelected: (_) => setState(() => _selectedAccountUid = null),
              ),
              ...accounts.map((Account acc) {
                final isSelected = _selectedAccountUid == acc.uid;
                return _FilterChipItem(
                  label: acc.name,
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedAccountUid = isSelected ? null : acc.uid),
                );
              }),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('Categories', style: textTheme.labelLarge),
              TextButton(
                onPressed: () {
                  setState(() {
                    if (_selectedCategoryUids.length == categories.length) {
                      _selectedCategoryUids.clear();
                    } else {
                      _selectedCategoryUids = categories.map((c) => c.uid).toSet();
                    }
                  });
                },
                child: Text(
                  _selectedCategoryUids.length == categories.length ? 'Clear all' : 'Select all',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: categories.map((Category cat) {
              final isSelected = _selectedCategoryUids.contains(cat.uid);
              return FilterChip(
                showCheckmark: true,
                avatar: CategoryAvatar(
                  iconName: cat.iconName,
                  colorValue: cat.colorValue,
                  size: AppSpacing.iconSm + 4,
                ),
                label: Text(cat.name),
                selected: isSelected,
                selectedColor: scheme.primaryContainer,
                checkmarkColor: scheme.onPrimaryContainer,
                onSelected: (bool val) {
                  setState(() {
                    if (val) {
                      _selectedCategoryUids.add(cat.uid);
                    } else {
                      _selectedCategoryUids.remove(cat.uid);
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

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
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
