import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shared theme-aware tag selector chip row or wrap.
class TagSelector extends StatelessWidget {
  /// Creates a [TagSelector].
  const TagSelector({
    super.key,
    required this.tags,
    required this.selectedTagUids,
    required this.onTagToggled,
    this.onCreateTag,
    this.isWrap = false,
  });

  /// Available tags list.
  final List<Tag> tags;

  /// Currently selected tag UIDs.
  final List<String> selectedTagUids;

  /// Callback when a tag is toggled.
  final ValueChanged<String> onTagToggled;

  /// Optional callback to create a new tag inline.
  final VoidCallback? onCreateTag;

  /// When `true`, lays out in a Wrap; otherwise in a horizontal scrollable row.
  final bool isWrap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget buildChip(Tag tag) {
      final isSelected = selectedTagUids.contains(tag.uid);
      final tagColor = Color(tag.colorValue);

      return FilterChip(
        avatar: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: tagColor, shape: BoxShape.circle),
        ),
        label: Text(tag.name),
        selected: isSelected,
        onSelected: (_) {
          HapticFeedback.selectionClick();
          onTagToggled(tag.uid);
        },
      );
    }

    Widget buildNewTagChip() {
      return ActionChip(
        avatar: Icon(
          Icons.add_rounded,
          size: AppDimens.iconSm,
          color: scheme.primary,
        ),
        label: Text('New tag', style: TextStyle(color: scheme.primary)),
        onPressed: () {
          HapticFeedback.selectionClick();
          onCreateTag?.call();
        },
      );
    }

    if (isWrap) {
      return Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: <Widget>[
          ...tags.map(buildChip),
          if (onCreateTag != null) buildNewTagChip(),
        ],
      );
    }

    return SizedBox(
      height: AppDimens.chipHeight,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          ...tags.map((Tag tag) {
            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: buildChip(tag),
            );
          }),
          if (onCreateTag != null) buildNewTagChip(),
        ],
      ),
    );
  }
}
