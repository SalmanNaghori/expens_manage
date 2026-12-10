import 'package:expens_manage/core/basic_import.dart';
import 'package:material_ui/material_ui.dart';

/// Quick date selector chips (Calendar picker, Today, Yesterday).
class TxDateSelectorRow extends StatelessWidget {
  /// Creates a [TxDateSelectorRow].
  const TxDateSelectorRow({
    super.key,
    required this.dateUtc,
    required this.onPickDate,
    required this.onSelectQuickDate,
  });

  final DateTime dateUtc;
  final VoidCallback onPickDate;
  final ValueChanged<DateTime> onSelectQuickDate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = AppDateUtils.nowUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final selectedDay = DateTime.utc(dateUtc.year, dateUtc.month, dateUtc.day);
    final isToday = selectedDay == today;
    final isYesterday = selectedDay == yesterday;

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: <Widget>[
        ActionChip(
          avatar: const Icon(
            Icons.calendar_today_rounded,
            size: AppSpacing.iconSm,
          ),
          label: Text(AppDateUtils.formatShortDate(dateUtc)),
          onPressed: onPickDate,
        ),
        ChoiceChip(
          label: Text(l10n.todayLabel),
          selected: isToday,
          onSelected: (_) => onSelectQuickDate(today),
        ),
        ChoiceChip(
          label: Text(l10n.yesterdayLabel),
          selected: isYesterday,
          onSelected: (_) => onSelectQuickDate(yesterday),
        ),
      ],
    );
  }
}
