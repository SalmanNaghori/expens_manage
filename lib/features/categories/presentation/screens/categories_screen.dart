import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_cubit.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_state.dart';
import 'package:expens_manage/features/categories/presentation/screens/category_form_screen.dart';
import 'package:expens_manage/features/transactions/domain/usecases/transaction_filter.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Category management screen with search, Income/Expense toggle, and CRUD.
class CategoriesScreen extends StatefulWidget {
  /// Creates a [CategoriesScreen].
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ValueNotifier<CategoryType> _selectedTypeNotifier =
      ValueNotifier<CategoryType>(CategoryType.expense);
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _searchQueryNotifier = ValueNotifier<String>('');

  @override
  void dispose() {
    _selectedTypeNotifier.dispose();
    _searchController.dispose();
    _searchQueryNotifier.dispose();
    super.dispose();
  }

  Future<void> _openEditor({Category? existing}) async {
    final saved = await context.push<Category>(
      AppRoutes.categoryForm,
      extra: CategoryFormArgs(
        existing: existing,
        initialType: existing?.type ?? _selectedTypeNotifier.value,
      ),
    );
    if (saved != null && mounted) {
      _selectedTypeNotifier.value = saved.type;
    }
  }

  Future<void> _confirmDelete(Category category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Category'),
          content: Text('Move "${category.name}" to deleted categories?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppStrings.cancelLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(AppStrings.deleteLabel),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      await context.read<CategoriesCubit>().deleteCategory(category.uid);
    }
  }

  void _openTransactionsForCategory(Category category) {
    HapticFeedback.selectionClick();
    context.read<TransactionsCubit>().updateFilter(
      TransactionFilter(categoryUid: category.uid),
    );
    context.go(AppRoutes.transactions);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      appBar: AppBar(
        title: const Text(AppStrings.categoriesTitle),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.addCategory,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _openEditor(),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: ValueListenableBuilder<String>(
              valueListenable: _searchQueryNotifier,
              builder: (BuildContext context, String searchQuery, _) {
                return ValueListenableBuilder<CategoryType>(
                  valueListenable: _selectedTypeNotifier,
                  builder:
                      (BuildContext context, CategoryType selectedType, _) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Search categories',
                                fillColor: scheme.surfaceContainerLow,
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear_rounded),
                                        onPressed: () {
                                          _searchController.clear();
                                          _searchQueryNotifier.value = '';
                                        },
                                      )
                                    : null,
                                isDense: true,
                              ),
                              onChanged: (String value) {
                                _searchQueryNotifier.value = value
                                    .trim()
                                    .toLowerCase();
                              },
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SegmentedButton<CategoryType>(
                              segments: const <ButtonSegment<CategoryType>>[
                                ButtonSegment<CategoryType>(
                                  value: CategoryType.expense,
                                  label: Text(AppStrings.expenseLabel),
                                ),
                                ButtonSegment<CategoryType>(
                                  value: CategoryType.income,
                                  label: Text(AppStrings.incomeLabel),
                                ),
                              ],
                              selected: <CategoryType>{selectedType},
                              onSelectionChanged:
                                  (Set<CategoryType> selection) {
                                    HapticFeedback.selectionClick();
                                    _selectedTypeNotifier.value =
                                        selection.first;
                                  },
                            ),
                          ],
                        );
                      },
                );
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<CategoriesCubit, CategoriesState>(
              builder: (BuildContext context, CategoriesState state) {
                return switch (state) {
                  CategoriesInitial() || CategoriesLoading() => const Center(
                    child: LinearProgressIndicator(),
                  ),
                  CategoriesError(:final message) => Center(
                    child: Text(message),
                  ),
                  CategoriesSuccess(:final categories) =>
                    ValueListenableBuilder<CategoryType>(
                      valueListenable: _selectedTypeNotifier,
                      builder: (BuildContext context, CategoryType selectedType, _) {
                        return ValueListenableBuilder<String>(
                          valueListenable: _searchQueryNotifier,
                          builder: (BuildContext context, String searchQuery, _) {
                            final filtered = categories.where((Category c) {
                              if (c.type != selectedType) {
                                return false;
                              }
                              if (searchQuery.isEmpty) {
                                return true;
                              }
                              return c.name.toLowerCase().contains(
                                    searchQuery,
                                  ) ||
                                  c.keywords.any(
                                    (String k) =>
                                        k.toLowerCase().contains(searchQuery),
                                  );
                            }).toList();

                            if (filtered.isEmpty) {
                              return Center(
                                child: Text(
                                  AppStrings.noCategoriesTitle,
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              );
                            }

                            return ListView.separated(
                              padding: EdgeInsets.fromLTRB(
                                AppSpacing.md,
                                0,
                                AppSpacing.md,
                                AppSpacing.shellBottomClearance(context),
                              ),
                              itemCount: filtered.length,
                              separatorBuilder:
                                  (BuildContext context, int index) =>
                                      const SizedBox(height: AppSpacing.xs),
                              itemBuilder: (BuildContext context, int index) {
                                final cat = filtered[index];
                                return Material(
                                  color: scheme.surfaceContainerLow,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusLg,
                                    ),
                                    side: BorderSide(
                                      color: scheme.outlineVariant,
                                    ),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusLg,
                                    ),
                                    onTap: () =>
                                        _openTransactionsForCategory(cat),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: AppSpacing.sm,
                                      ),
                                      child: Row(
                                        children: <Widget>[
                                          CategoryAvatar(
                                            iconName: cat.iconName,
                                            colorValue: cat.colorValue,
                                            size: AppDimens.avatarMd,
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  cat.name,
                                                  style: textTheme.titleSmall,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                if (cat.keywords.isNotEmpty)
                                                  Text(
                                                    cat.keywords.join(', '),
                                                    style: textTheme.bodySmall
                                                        ?.copyWith(
                                                          color: scheme
                                                              .onSurfaceVariant,
                                                        ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: context.l10n.editLabel,
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              size: AppDimens.iconMd,
                                            ),
                                            onPressed: () =>
                                                _openEditor(existing: cat),
                                          ),
                                          IconButton(
                                            tooltip: AppStrings.deleteLabel,
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: AppDimens.iconMd,
                                            ),
                                            onPressed: () =>
                                                _confirmDelete(cat),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
