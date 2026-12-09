import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_typography.dart';
import 'package:expens_manage/core/theme/font_awesome_icon_resolver.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/font_awesome_icon_picker.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen Icon Picker page for searching and selecting Font Awesome icons.
class IconPickerScreen extends StatefulWidget {
  /// Creates an [IconPickerScreen].
  const IconPickerScreen({super.key, required this.initialIconId});

  /// Currently selected icon identifier e.g. 'solid:utensils'.
  final String initialIconId;

  @override
  State<IconPickerScreen> createState() => _IconPickerScreenState();
}

class _IconPickerScreenState extends State<IconPickerScreen> {
  late final ValueNotifier<String> _selectedIconNotifier;

  @override
  void initState() {
    super.initState();
    _selectedIconNotifier = ValueNotifier<String>(widget.initialIconId);
  }

  @override
  void dispose() {
    _selectedIconNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return ValueListenableBuilder<String>(
      valueListenable: _selectedIconNotifier,
      builder: (BuildContext context, String selectedIconId, _) {
        return AppScaffold(
          appBar: AppBar(
            title: Text(l10n.selectIconTitle),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  context.pop(selectedIconId);
                },
                child: Text(l10n.doneLabel),
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              // Selected Icon Preview Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: FontAwesomeIconResolver.buildFaIcon(
                          selectedIconId,
                          size: 22,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.selectedIconLabel,
                              style: context.fontRegular12,
                            ),
                            const SizedBox(height: 2),
                            Text(selectedIconId, style: context.fontSemiBold14),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          context.pop(selectedIconId);
                        },
                        child: Text(l10n.selectLabel),
                      ),
                    ],
                  ),
                ),
              ),

              // Reusable FontAwesomeIconPicker
              Expanded(
                child: FontAwesomeIconPicker(
                  selectedIconId: selectedIconId,
                  onIconSelected: (String iconId) {
                    _selectedIconNotifier.value = iconId;
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
