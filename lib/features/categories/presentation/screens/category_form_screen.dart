import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_typography.dart';
import 'package:expens_manage/core/theme/font_awesome_icon_resolver.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_cubit.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_state.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/category_avatar.dart';
import 'package:expens_manage/shared/widgets/color_picker_widget.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Arguments passed when navigating to [CategoryFormScreen].
class CategoryFormArgs {
  /// Creates [CategoryFormArgs].
  const CategoryFormArgs({
    this.existing,
    this.initialType = CategoryType.expense,
  });

  /// Category being edited, or `null` when creating a new category.
  final Category? existing;

  /// Initial category type when creating a new category.
  final CategoryType initialType;
}

class _CategoryFormStateData {
  const _CategoryFormStateData({
    required this.type,
    required this.iconName,
    required this.colorValue,
    this.validationError,
    this.submitting = false,
  });

  final CategoryType type;
  final String iconName;
  final int colorValue;
  final String? validationError;
  final bool submitting;

  _CategoryFormStateData copyWith({
    CategoryType? type,
    String? iconName,
    int? colorValue,
    String? validationError,
    bool clearError = false,
    bool? submitting,
  }) {
    return _CategoryFormStateData(
      type: type ?? this.type,
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      validationError: clearError
          ? null
          : (validationError ?? this.validationError),
      submitting: submitting ?? this.submitting,
    );
  }
}

/// Full-screen Add / Edit Category form (flat categories, no parent/child).
class CategoryFormScreen extends StatefulWidget {
  /// Creates a [CategoryFormScreen].
  const CategoryFormScreen({
    super.key,
    this.existing,
    this.initialType = CategoryType.expense,
  });

  /// Existing category to edit, or `null` to create a new category.
  final Category? existing;

  /// Initial category type when creating a new category.
  final CategoryType initialType;

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _keywordsController;
  late final ValueNotifier<_CategoryFormStateData> _formNotifier;
  bool _initializedPalette = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _keywordsController = TextEditingController(
      text: existing?.keywords.join(', ') ?? '',
    );
    _formNotifier = ValueNotifier<_CategoryFormStateData>(
      _CategoryFormStateData(
        type: existing?.type ?? widget.initialType,
        iconName: existing?.iconName ?? 'solid:tag',
        colorValue:
            existing?.colorValue ?? AppChartPalette.light.first.toARGB32(),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedPalette && widget.existing == null) {
      _initializedPalette = true;
      final palette = AppChartPalette.of(context);
      _formNotifier.value = _formNotifier.value.copyWith(
        colorValue: palette.first.toARGB32(),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _keywordsController.dispose();
    _formNotifier.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final trimmed = _nameController.text.trim();
    if (trimmed.isEmpty) {
      _formNotifier.value = _formNotifier.value.copyWith(
        validationError: 'Category name is required.',
      );
      return;
    }

    final form = _formNotifier.value;
    if (form.submitting) return;
    _formNotifier.value = form.copyWith(submitting: true, clearError: true);

    final keywords = _keywordsController.text
        .split(',')
        .map((String e) => e.trim())
        .where((String e) => e.isNotEmpty)
        .toList();

    final cubit = context.read<CategoriesCubit>();
    final ok = await cubit.saveCategory(
      existing: widget.existing,
      name: trimmed,
      type: form.type,
      parentUid: null,
      iconName: form.iconName,
      colorValue: form.colorValue,
      keywords: keywords,
    );

    if (!mounted) return;
    if (!ok) {
      _formNotifier.value = _formNotifier.value.copyWith(submitting: false);
      return;
    }

    await HapticFeedback.lightImpact();
    if (!mounted) return;

    Category? saved;
    final nextState = cubit.state;
    if (nextState is CategoriesSuccess) {
      for (final c in nextState.categories) {
        if (widget.existing != null && c.uid == widget.existing!.uid) {
          saved = c;
          break;
        }
        if (c.name == trimmed && c.type == form.type) {
          saved = c;
        }
      }
    }
    Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return ValueListenableBuilder<_CategoryFormStateData>(
      valueListenable: _formNotifier,
      builder: (BuildContext context, _CategoryFormStateData form, _) {
        final categoryColor = AppColors.adaptiveAccent(
          AppColors.resolveColor(form.colorValue, fallback: scheme.primary),
          brightness,
        );

        return AppScaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: AppStrings.cancelLabel,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
            title: Row(
              children: <Widget>[
                CategoryAvatar(
                  iconName: form.iconName,
                  colorValue: form.colorValue,
                  size: AppDimens.avatarMd,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  widget.existing == null
                      ? AppStrings.addCategory
                      : AppStrings.editCategory,
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: form.submitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text(AppStrings.cancelLabel),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: form.submitting ? null : _submit,
                      child: Text(
                        form.submitting ? 'Saving...' : AppStrings.saveLabel,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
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
                  selected: <CategoryType>{form.type},
                  onSelectionChanged: (Set<CategoryType> selection) {
                    HapticFeedback.selectionClick();
                    _formNotifier.value = form.copyWith(type: selection.first);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: <Widget>[
                      CategoryAvatar(
                        iconName: form.iconName,
                        colorValue: form.colorValue,
                        size: AppDimens.avatarLg,
                      ),
                      const SizedBox(width: AppSpacing.ms),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _nameController.text.trim().isEmpty
                                  ? 'Category Preview'
                                  : _nameController.text.trim(),
                              style: context.fontSemiBold16,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              form.type == CategoryType.income
                                  ? AppStrings.incomeLabel
                                  : AppStrings.expenseLabel,
                              style: context.fontRegular12.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TextField(
                        controller: _nameController,
                        autofocus: widget.existing == null,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: AppStrings.categoryNameLabel,
                          errorText: form.validationError,
                        ),
                        onChanged: (_) {
                          _formNotifier.value = _formNotifier.value.copyWith(
                            clearError: form.validationError != null,
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _keywordsController,
                        decoration: const InputDecoration(
                          labelText: AppStrings.keywordsLabel,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: FontAwesomeIconResolver.buildFaIcon(
                            form.iconName,
                            size: 20,
                            color: categoryColor,
                          ),
                        ),
                        title: Text('Icon', style: context.fontSemiBold14),
                        subtitle: Text(
                          form.iconName,
                          style: context.fontRegular12.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () async {
                          final chosen = await context.push<String>(
                            AppRoutes.iconPicker,
                            extra: form.iconName,
                          );
                          if (chosen != null && mounted) {
                            _formNotifier.value = form.copyWith(
                              iconName: chosen,
                            );
                          }
                        },
                      ),
                      const Divider(
                        height: 1,
                        indent: AppSpacing.md,
                        endIndent: AppSpacing.md,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Color',
                              style: context.fontMedium12.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            ColorPickerWidget(
                              selectedColorValue: form.colorValue,
                              onColorSelected: (int val) {
                                _formNotifier.value = form.copyWith(
                                  colorValue: val,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
