import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_cubit.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_state.dart';
import 'package:expens_manage/features/transactions/domain/usecases/transaction_filter.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _categoryIconOptions = <String>[
  'category',
  'restaurant',
  'shopping_cart',
  'directions_car',
  'receipt_long',
  'shopping_bag',
  'medical_services',
  'movie',
  'flight',
  'school',
  'payments',
  'work',
  'trending_up',
  'card_giftcard',
];

/// Opens a warm-tonal modal bottom sheet to create or edit a [Category].
///
/// Returns the saved [Category] when created or updated, or `null` if cancelled.
Future<Category?> openCategoryFormSheet(
  BuildContext context, {
  Category? existing,
  CategoryType initialType = CategoryType.expense,
}) async {
  final cubit = context.read<CategoriesCubit>();
  final palette = AppChartPalette.of(context);
  final nameController = TextEditingController(text: existing?.name ?? '');
  final keywordsController = TextEditingController(
    text: existing?.keywords.join(', ') ?? '',
  );
  var type = existing?.type ?? initialType;
  var parentUid = existing?.parentUid;
  var iconName = existing?.iconName ?? 'category';
  var colorValue = existing?.colorValue ?? palette.first.toARGB32();
  String? validationError;

  final allCategories = switch (cubit.state) {
    CategoriesSuccess(:final categories) => categories,
    _ => const <Category>[],
  };

  final result = await showModalBottomSheet<Category?>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      final scheme = Theme.of(sheetContext).colorScheme;
      final textTheme = Theme.of(sheetContext).textTheme;
      return StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setModalState) {
          final parentOptions = allCategories
              .where(
                (Category c) =>
                    c.type == type &&
                    c.parentUid == null &&
                    c.uid != existing?.uid,
              )
              .toList();
          final effectiveParent =
              parentOptions.any((Category c) => c.uid == parentUid)
              ? parentUid
              : null;

          return AppSheetContainer(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      CategoryAvatar(
                        iconName: iconName,
                        colorValue: colorValue,
                        size: AppDimens.avatarMd,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        existing == null
                            ? AppStrings.addCategory
                            : AppStrings.editCategory,
                        style: textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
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
                    selected: <CategoryType>{type},
                    onSelectionChanged: (Set<CategoryType> selection) {
                      HapticFeedback.selectionClick();
                      setModalState(() {
                        type = selection.first;
                        parentUid = null;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: nameController,
                    autofocus: existing == null,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: AppStrings.categoryNameLabel,
                      errorText: validationError,
                    ),
                    onChanged: (_) {
                      if (validationError != null) {
                        setModalState(() => validationError = null);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Icon',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: _categoryIconOptions.map((String option) {
                      final isSelected = option == iconName;
                      return InkWell(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setModalState(() => iconName = option);
                        },
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Color(colorValue).withValues(alpha: 0.16)
                                : scheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                            border: Border.all(
                              color: isSelected
                                  ? Color(colorValue)
                                  : scheme.outlineVariant,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Icon(
                            CategoryAvatar.resolveIcon(option),
                            size: AppDimens.iconMd,
                            color: isSelected
                                ? Color(colorValue)
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Color',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: palette.map((Color swatch) {
                      final swatchValue = swatch.toARGB32();
                      final isSelected = swatchValue == colorValue;
                      return InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setModalState(() => colorValue = swatchValue);
                        },
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: swatch,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(
                                    color: scheme.onSurface,
                                    width: 2.5,
                                  )
                                : null,
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: scheme.surface,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  if (parentOptions.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<String?>(
                      initialValue: effectiveParent,
                      decoration: const InputDecoration(
                        labelText: 'Parent Category (optional)',
                      ),
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('None (Top-level)'),
                        ),
                        ...parentOptions.map(
                          (Category c) => DropdownMenuItem<String?>(
                            value: c.uid,
                            child: Text(c.name),
                          ),
                        ),
                      ],
                      onChanged: (String? val) =>
                          setModalState(() => parentUid = val),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: keywordsController,
                    decoration: const InputDecoration(
                      labelText: AppStrings.keywordsLabel,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: const Text(AppStrings.cancelLabel),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: FilledButton(
                          onPressed: () async {
                            final trimmed = nameController.text.trim();
                            if (trimmed.isEmpty) {
                              setModalState(
                                () => validationError =
                                    'Category name is required.',
                              );
                              return;
                            }
                            final keywords = keywordsController.text
                                .split(',')
                                .map((String e) => e.trim())
                                .where((String e) => e.isNotEmpty)
                                .toList();
                            final ok = await cubit.saveCategory(
                              existing: existing,
                              name: trimmed,
                              type: type,
                              parentUid: effectiveParent,
                              iconName: iconName,
                              colorValue: colorValue,
                              keywords: keywords,
                            );
                            if (!ok || !sheetContext.mounted) {
                              return;
                            }
                            await HapticFeedback.lightImpact();
                            if (!sheetContext.mounted) {
                              return;
                            }
                            Category? saved;
                            final nextState = cubit.state;
                            if (nextState is CategoriesSuccess) {
                              for (final c in nextState.categories) {
                                if (existing != null && c.uid == existing.uid) {
                                  saved = c;
                                  break;
                                }
                                if (c.name == trimmed && c.type == type) {
                                  saved = c;
                                }
                              }
                            }
                            Navigator.of(sheetContext).pop(saved);
                          },
                          child: const Text(AppStrings.saveLabel),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
        },
      );
    },
  );

  nameController.dispose();
  keywordsController.dispose();
  return result;
}

/// Category management screen with search, Income/Expense toggle, and CRUD.
class CategoriesScreen extends StatefulWidget {
  /// Creates a [CategoriesScreen].
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  CategoryType _selectedType = CategoryType.expense;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor({Category? existing}) async {
    final saved = await openCategoryFormSheet(
      context,
      existing: existing,
      initialType: existing?.type ?? _selectedType,
    );
    if (saved != null && mounted) {
      setState(() => _selectedType = saved.type);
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
      appBar: AppBar(title: const Text(AppStrings.categoriesTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add_rounded),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search categories',
                    fillColor: scheme.surfaceContainerLow,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    isDense: true,
                  ),
                  onChanged: (String value) {
                    setState(() => _searchQuery = value.trim().toLowerCase());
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
                  selected: <CategoryType>{_selectedType},
                  onSelectionChanged: (Set<CategoryType> selection) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedType = selection.first);
                  },
                ),
              ],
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
                  CategoriesSuccess(:final categories) => () {
                    final filtered = categories.where((Category c) {
                      if (c.type != _selectedType) {
                        return false;
                      }
                      if (_searchQuery.isEmpty) {
                        return true;
                      }
                      return c.name.toLowerCase().contains(_searchQuery) ||
                          c.keywords.any(
                            (String k) =>
                                k.toLowerCase().contains(_searchQuery),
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
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.bottomBarClearance,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (BuildContext context, int index) {
                        final cat = filtered[index];
                        final isSub =
                            cat.parentUid != null && cat.parentUid!.isNotEmpty;
                        return Padding(
                          padding: EdgeInsets.only(
                            left: isSub ? AppSpacing.lg : 0,
                          ),
                          child: Material(
                            color: scheme.surfaceContainerLow,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusLg,
                              ),
                              side: BorderSide(color: scheme.outlineVariant),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusLg,
                              ),
                              onTap: () => _openTransactionsForCategory(cat),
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
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (cat.keywords.isNotEmpty)
                                            Text(
                                              cat.keywords.join(', '),
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    color:
                                                        scheme.onSurfaceVariant,
                                                  ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: AppStrings.editCategory,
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
                                      onPressed: () => _confirmDelete(cat),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }(),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
