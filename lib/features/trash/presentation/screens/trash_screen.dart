import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/trash/domain/entities/trash_item.dart';
import 'package:expens_manage/features/trash/presentation/controller/trash_cubit.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Settings -> Recycle bin listing soft-deleted items within the 30-day
/// restore window, grouped by entity type.
class TrashScreen extends StatelessWidget {
  /// Creates a [TrashScreen].
  const TrashScreen({super.key});

  Future<void> _confirmDeleteForever(
    BuildContext context,
    TrashItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete forever?'),
          content: Text(
            'Permanently remove "${item.title}" from this device? This cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete forever'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await context.read<TrashCubit>().deleteForever(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return AppScaffold(
      appBar: AppBar(title: const Text('Recycle Bin')),
      body: BlocBuilder<TrashCubit, TrashState>(
        builder: (BuildContext context, TrashState state) {
          return switch (state) {
            TrashLoading() => const ShimmerLoader(
              itemCount: 5,
              showHeroCard: false,
            ),
            TrashLoaded(:final items) when items.isEmpty => const EmptyState(
              icon: Icons.delete_outline_rounded,
              title: 'Recycle bin is empty',
              subtitle:
                  'Deleted accounts, transactions, loans, and budgets stay recoverable here for 30 days.',
            ),
            TrashLoaded(:final grouped) => ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              children: grouped.entries.expand((
                MapEntry<TrashEntityType, List<TrashItem>> entry,
              ) {
                return <Widget>[
                  SectionHeader(title: entry.key.groupLabel),
                  ...entry.value.map((TrashItem item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.ms,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    item.title,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${item.subtitle} · ${item.daysRemaining}d left',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Restore',
                              icon: Icon(
                                Icons.restore_rounded,
                                color: appColors.income,
                              ),
                              onPressed: () =>
                                  context.read<TrashCubit>().restore(item),
                            ),
                            IconButton(
                              tooltip: 'Delete forever',
                              icon: Icon(
                                Icons.delete_forever_rounded,
                                color: appColors.expense,
                              ),
                              onPressed: () =>
                                  _confirmDeleteForever(context, item),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ];
              }).toList(),
            ),
          };
        },
      ),
    );
  }
}
