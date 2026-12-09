import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_cubit.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_state.dart';
import 'package:expens_manage/shared/widgets/app_bottom_sheet.dart';
import 'package:expens_manage/shared/widgets/app_date_picker_sheet.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

class _ReportFilterData {
  const _ReportFilterData({
    required this.preset,
    required this.startUtc,
    required this.endUtc,
    this.selectedAccountUid,
    required this.selectedCategoryUids,
  });

  final ReportDateRangePreset preset;
  final DateTime startUtc;
  final DateTime endUtc;
  final String? selectedAccountUid;
  final Set<String> selectedCategoryUids;

  _ReportFilterData copyWith({
    ReportDateRangePreset? preset,
    DateTime? startUtc,
    DateTime? endUtc,
    String? selectedAccountUid,
    bool clearAccountUid = false,
    Set<String>? selectedCategoryUids,
  }) {
    return _ReportFilterData(
      preset: preset ?? this.preset,
      startUtc: startUtc ?? this.startUtc,
      endUtc: endUtc ?? this.endUtc,
      selectedAccountUid: clearAccountUid
          ? null
          : (selectedAccountUid ?? this.selectedAccountUid),
      selectedCategoryUids: selectedCategoryUids ?? this.selectedCategoryUids,
    );
  }
}

class _ReportFilterSheetState extends State<ReportFilterSheet> {
  late final ValueNotifier<_ReportFilterData> _filterNotifier;

  @override
  void initState() {
    super.initState();
    final state = context.read<ReportsCubit>().state;
    if (state is ReportsSuccess) {
      _filterNotifier = ValueNotifier<_ReportFilterData>(
        _ReportFilterData(
          preset: _determinePreset(state.startDateUtc, state.endDateUtc),
          startUtc: state.startDateUtc,
          endUtc: state.endDateUtc,
          selectedAccountUid: state.selectedAccountUid,
          selectedCategoryUids: Set<String>.from(state.selectedCategoryUids),
        ),
      );
    } else {
      final now = AppDateUtils.nowUtc();
      _filterNotifier = ValueNotifier<_ReportFilterData>(
        _ReportFilterData(
          preset: ReportDateRangePreset.last6Months,
          startUtc: DateTime.utc(now.year, now.month - 5, 1),
          endUtc: now,
          selectedCategoryUids: <String>{},
        ),
      );
    }
  }

  @override
  void dispose() {
    _filterNotifier.dispose();
    super.dispose();
  }

  ReportDateRangePreset _determinePreset(DateTime start, DateTime end) {
    final now = AppDateUtils.nowUtc();
    final thisMonthStart = DateTime.utc(now.year, now.month, 1);
    if (start.year == thisMonthStart.year &&
        start.month == thisMonthStart.month) {
      return ReportDateRangePreset.thisMonth;
    }
    final lastMonthStart = DateTime.utc(now.year, now.month - 1, 1);
    final lastMonthEnd = DateTime.utc(now.year, now.month, 0);
    if (start.year == lastMonthStart.year &&
        start.month == lastMonthStart.month &&
        end.day == lastMonthEnd.day) {
      return ReportDateRangePreset.lastMonth;
    }
    final threeMonthsAgo = DateTime.utc(now.year, now.month - 2, 1);
    if (start.year == threeMonthsAgo.year &&
        start.month == threeMonthsAgo.month) {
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
    DateTime start;
    DateTime end;
    switch (preset) {
      case ReportDateRangePreset.thisMonth:
        start = DateTime.utc(now.year, now.month, 1);
        end = now;
        break;
      case ReportDateRangePreset.lastMonth:
        start = DateTime.utc(now.year, now.month - 1, 1);
        end = DateTime.utc(now.year, now.month, 0, 23, 59, 59);
        break;
      case ReportDateRangePreset.last3Months:
        start = DateTime.utc(now.year, now.month - 2, 1);
        end = now;
        break;
      case ReportDateRangePreset.last6Months:
        start = DateTime.utc(now.year, now.month - 5, 1);
        end = now;
        break;
      case ReportDateRangePreset.thisYear:
        start = DateTime.utc(now.year, 1, 1);
        end = now;
        break;
      case ReportDateRangePreset.lastYear:
        start = DateTime.utc(now.year - 1, 1, 1);
        end = DateTime.utc(now.year - 1, 12, 31, 23, 59, 59);
        break;
      case ReportDateRangePreset.allTime:
        start = DateTime.utc(2000, 1, 1);
        end = now;
        break;
      case ReportDateRangePreset.custom:
        _pickCustomDateRange();
        return;
    }
    _filterNotifier.value = _filterNotifier.value.copyWith(
      preset: preset,
      startUtc: start,
      endUtc: end,
    );
  }

  Future<void> _pickCustomDateRange() async {
    final current = _filterNotifier.value;
    final picked = await AppDatePickerSheet.showRange(
      context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialRange: DateTimeRange(
        start: current.startUtc.toLocal(),
        end: current.endUtc.toLocal(),
      ),
      title: 'Filter Date Range',
    );
    if (picked != null) {
      _filterNotifier.value = current.copyWith(
        startUtc: DateTime.utc(
          picked.start.year,
          picked.start.month,
          picked.start.day,
        ),
        endUtc: DateTime.utc(
          picked.end.year,
          picked.end.month,
          picked.end.day,
          23,
          59,
          59,
        ),
        preset: ReportDateRangePreset.custom,
      );
    }
  }

  void _reset() {
    HapticFeedback.lightImpact();
    final now = AppDateUtils.nowUtc();
    _filterNotifier.value = _ReportFilterData(
      preset: ReportDateRangePreset.last6Months,
      startUtc: DateTime.utc(now.year, now.month - 5, 1),
      endUtc: now,
      selectedCategoryUids: <String>{},
    );
  }

  void _submit() {
    HapticFeedback.lightImpact();
    final filter = _filterNotifier.value;
    context.read<ReportsCubit>().load(
      startDateUtc: filter.startUtc,
      endDateUtc: filter.endUtc,
      accountUid: filter.selectedAccountUid,
      clearAccount: filter.selectedAccountUid == null,
      categoryUids: filter.selectedCategoryUids,
      clearCategories: filter.selectedCategoryUids.isEmpty,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final state = context.watch<ReportsCubit>().state;

    final accounts = state is ReportsSuccess ? state.allAccounts : <Account>[];
    final categories = state is ReportsSuccess
        ? state.categories
        : <Category>[];
    final locale = Localizations.maybeLocaleOf(context)?.languageCode;

    return ValueListenableBuilder<_ReportFilterData>(
      valueListenable: _filterNotifier,
      builder: (BuildContext context, _ReportFilterData filter, _) {
        final dateRangeLabel =
            '${AppDateUtils.formatShortDate(filter.startUtc, locale: locale)} – ${AppDateUtils.formatShortDate(filter.endUtc, locale: locale)}';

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
                    selected: filter.preset == ReportDateRangePreset.thisMonth,
                    onSelected: (_) =>
                        _applyPreset(ReportDateRangePreset.thisMonth),
                  ),
                  _FilterChipItem(
                    label: 'Last Month',
                    selected: filter.preset == ReportDateRangePreset.lastMonth,
                    onSelected: (_) =>
                        _applyPreset(ReportDateRangePreset.lastMonth),
                  ),
                  _FilterChipItem(
                    label: 'Last 3 Months',
                    selected:
                        filter.preset == ReportDateRangePreset.last3Months,
                    onSelected: (_) =>
                        _applyPreset(ReportDateRangePreset.last3Months),
                  ),
                  _FilterChipItem(
                    label: 'Last 6 Months',
                    selected:
                        filter.preset == ReportDateRangePreset.last6Months,
                    onSelected: (_) =>
                        _applyPreset(ReportDateRangePreset.last6Months),
                  ),
                  _FilterChipItem(
                    label: 'This Year',
                    selected: filter.preset == ReportDateRangePreset.thisYear,
                    onSelected: (_) =>
                        _applyPreset(ReportDateRangePreset.thisYear),
                  ),
                  _FilterChipItem(
                    label: 'Custom Range',
                    selected: filter.preset == ReportDateRangePreset.custom,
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
                    selected: filter.selectedAccountUid == null,
                    onSelected: (_) => _filterNotifier.value = filter.copyWith(
                      clearAccountUid: true,
                    ),
                  ),
                  ...accounts.map((Account acc) {
                    final isSelected = filter.selectedAccountUid == acc.uid;
                    return _FilterChipItem(
                      label: acc.name,
                      selected: isSelected,
                      onSelected: (_) =>
                          _filterNotifier.value = filter.copyWith(
                            selectedAccountUid: isSelected ? null : acc.uid,
                            clearAccountUid: isSelected,
                          ),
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
                      final next =
                          filter.selectedCategoryUids.length ==
                              categories.length
                          ? <String>{}
                          : categories.map((Category c) => c.uid).toSet();
                      _filterNotifier.value = filter.copyWith(
                        selectedCategoryUids: next,
                      );
                    },
                    child: Text(
                      filter.selectedCategoryUids.length == categories.length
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
                  final isSelected = filter.selectedCategoryUids.contains(
                    cat.uid,
                  );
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
                      final next = Set<String>.from(
                        filter.selectedCategoryUids,
                      );
                      if (val) {
                        next.add(cat.uid);
                      } else {
                        next.remove(cat.uid);
                      }
                      _filterNotifier.value = filter.copyWith(
                        selectedCategoryUids: next,
                      );
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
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
