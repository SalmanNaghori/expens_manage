import 'package:expens_manage/core/basic_import.dart';
import 'package:material_ui/material_ui.dart';

/// Side-by-side Date and Time selector cards matching reference design.
class TransactionDateTimeSelector extends StatelessWidget {
  /// Creates [TransactionDateTimeSelector].
  const TransactionDateTimeSelector({
    super.key,
    required this.dateUtc,
    required this.onPickDate,
    required this.onPickTime,
  });

  final DateTime dateUtc;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final surfaces = context.surfaces;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        // Date Box
        Expanded(
          child: Material(
            color: surfaces.containerHigh,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(24),
              right: Radius.circular(6),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPickDate,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: surfaces.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.dateLabel,
                          style: textTheme.bodySmall?.copyWith(
                            color: surfaces.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppDateUtils.formatCompactSlashDate(dateUtc),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 2),

        // Time Box
        Expanded(
          child: Material(
            color: surfaces.containerHigh,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(6),
              right: Radius.circular(24),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPickTime,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.access_time_rounded,
                          size: 13,
                          color: surfaces.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.timeLabel,
                          style: textTheme.bodySmall?.copyWith(
                            color: surfaces.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppDateUtils.formatTimeOnly(dateUtc),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
