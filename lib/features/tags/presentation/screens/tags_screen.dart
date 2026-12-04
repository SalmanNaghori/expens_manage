import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:expens_manage/features/tags/presentation/controller/tags_cubit.dart';
import 'package:expens_manage/features/tags/presentation/controller/tags_state.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_state.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the modal bottom sheet to create or edit a custom [Tag].
Future<Tag?> openTagFormSheet(BuildContext context, {Tag? existing}) async {
  final cubit = context.read<TagsCubit>();
  return showModalBottomSheet<Tag>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetCtx) {
      return BlocProvider<TagsCubit>.value(
        value: cubit,
        child: _TagFormSheet(existing: existing),
      );
    },
  );
}

/// Custom Tags management screen with search, grid/list toggle, usage counts,
/// create/edit bottom sheet, and safe soft-delete.
class TagsScreen extends StatefulWidget {
  /// Creates a [TagsScreen].
  const TagsScreen({super.key});

  @override
  State<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends State<TagsScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isGrid = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<TagsCubit, TagsState>(
      builder: (BuildContext context, TagsState state) {
        return AppScaffold(
          appBar: AppBar(
            title: const Text('Custom Tags'),
            actions: <Widget>[
              IconButton(
                tooltip: _isGrid ? 'List view' : 'Grid view',
                icon: Icon(
                  _isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded,
                ),
                onPressed: () => setState(() => _isGrid = !_isGrid),
              ),
              if (state is TagsSuccess)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: IconButton.filledTonal(
                    tooltip: 'Add tag',
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () => openTagFormSheet(context),
                  ),
                ),
            ],
          ),
          body: switch (state) {
            TagsInitial() || TagsLoading() => const ShimmerLoader(itemCount: 4),
            TagsError(:final message) => EmptyState(
              icon: Icons.label_outline_rounded,
              title: 'Could not load tags',
              subtitle: message,
              actionLabel: AppStrings.retryLabel,
              onAction: () => context.read<TagsCubit>().load(),
            ),
            TagsSuccess(:final tags, :final usageCounts) => Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search tags...',
                      fillColor: scheme.surfaceContainerLow,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                context.read<TagsCubit>().setSearchQuery('');
                              },
                            )
                          : null,
                      isDense: true,
                    ),
                    onChanged: (String v) =>
                        context.read<TagsCubit>().setSearchQuery(v),
                  ),
                ),
                Expanded(
                  child: tags.isEmpty
                      ? EmptyState(
                          icon: Icons.label_outline_rounded,
                          title: 'No custom tags yet',
                          subtitle:
                              'Create tags like Office, Travel, or Tax Deductible to organize transactions.',
                          actionLabel: 'Create tag',
                          onAction: () => openTagFormSheet(context),
                        )
                      : state.filteredTags.isEmpty
                      ? const EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No matching tags',
                          subtitle: 'Try a different search keyword.',
                        )
                      : _isGrid
                      ? GridView.builder(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: AppSpacing.sm,
                                crossAxisSpacing: AppSpacing.sm,
                                childAspectRatio: 1.75,
                              ),
                          itemCount: state.filteredTags.length,
                          itemBuilder: (BuildContext ctx, int i) {
                            final tag = state.filteredTags[i];
                            final count = usageCounts[tag.uid] ?? 0;
                            return _TagTile(
                              tag: tag,
                              usageCount: count,
                              scheme: scheme,
                              textTheme: textTheme,
                              onTap: () => _openTagFilter(ctx, tag),
                              onEdit: () =>
                                  openTagFormSheet(ctx, existing: tag),
                              onDelete: () => _confirmDelete(ctx, tag),
                            );
                          },
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount: state.filteredTags.length,
                          separatorBuilder: (BuildContext ctx, int idx) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (BuildContext ctx, int i) {
                            final tag = state.filteredTags[i];
                            final count = usageCounts[tag.uid] ?? 0;
                            return _TagTile(
                              tag: tag,
                              usageCount: count,
                              scheme: scheme,
                              textTheme: textTheme,
                              onTap: () => _openTagFilter(ctx, tag),
                              onEdit: () =>
                                  openTagFormSheet(ctx, existing: tag),
                              onDelete: () => _confirmDelete(ctx, tag),
                            );
                          },
                        ),
                ),
              ],
            ),
          },
        );
      },
    );
  }

  void _openTagFilter(BuildContext context, Tag tag) {
    final txCubit = context.read<TransactionsCubit?>();
    if (txCubit != null) {
      final current = txCubit.state;
      if (current is TransactionsSuccess) {
        txCubit.updateFilter(current.filter.copyWith(tagUid: tag.uid));
      }
    }
    context.go(AppRoutes.transactions);
  }

  Future<void> _confirmDelete(BuildContext context, Tag tag) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogCtx) {
        return AlertDialog(
          title: const Text('Delete tag?'),
          content: Text(
            'Delete "${tag.name}"? Historical transactions will keep their financial data.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text(AppStrings.cancelLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: const Text(AppStrings.deleteLabel),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await context.read<TagsCubit>().deleteTag(tag.uid);
    }
  }
}

class _TagTile extends StatelessWidget {
  const _TagTile({
    required this.tag,
    required this.usageCount,
    required this.scheme,
    required this.textTheme,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Tag tag;
  final int usageCount;
  final ColorScheme scheme;
  final TextTheme textTheme;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final color = Color(tag.colorValue);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.ms),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: AppDimens.avatarMd,
            height: AppDimens.avatarMd,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.label_rounded,
              size: AppDimens.iconSm,
              color: color,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  tag.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                Text(
                  '$usageCount transaction${usageCount == 1 ? '' : 's'}',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (String action) {
              if (action == 'edit') {
                onEdit();
              } else if (action == 'delete') {
                onDelete();
              }
            },
            itemBuilder: (BuildContext ctx) => const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
              PopupMenuItem<String>(
                value: 'delete',
                child: Text(AppStrings.deleteLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TagFormSheet extends StatefulWidget {
  const _TagFormSheet({this.existing});

  final Tag? existing;

  @override
  State<_TagFormSheet> createState() => _TagFormSheetState();
}

class _TagFormSheetState extends State<_TagFormSheet> {
  late final TextEditingController _nameController;
  late int _colorValue;
  String? _errorText;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _colorValue =
        widget.existing?.colorValue ?? AppChartPalette.light.first.toARGB32();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => _errorText = 'Tag name is required.');
      return;
    }
    setState(() {
      _errorText = null;
      _submitting = true;
    });
    final saved = await context.read<TagsCubit>().saveTag(
      existing: widget.existing,
      name: _nameController.text,
      colorValue: _colorValue,
    );
    if (!mounted) {
      return;
    }
    if (saved != null) {
      await HapticFeedback.lightImpact();
      if (mounted) {
        Navigator.of(context).pop(saved);
      }
    } else {
      setState(() {
        _submitting = false;
        _errorText = 'Could not save tag.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppChartPalette.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sheetBottomPadding(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            widget.existing == null ? 'New Custom Tag' : 'Edit Tag',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Tag Name (e.g. Office, Travel)',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: palette.map((Color c) {
              final selected = _colorValue == c.toARGB32();
              return GestureDetector(
                onTap: () => setState(() => _colorValue = c.toARGB32()),
                child: CircleAvatar(
                  radius: AppDimens.r12,
                  backgroundColor: c,
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: AppDimens.iconXs,
                          color: AppColors.onHero,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
          if (_errorText != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              _errorText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: Text(_submitting ? 'Saving...' : AppStrings.saveLabel),
          ),
        ],
      ),
    );
  }
}
