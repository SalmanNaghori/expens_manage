import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_typography.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_state.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class _LanguageOption {
  const _LanguageOption({
    required this.code,
    required this.nativeName,
    required this.englishName,
  });

  final String code;
  final String nativeName;
  final String englishName;
}

/// Full-screen Language Selection Screen.
class LanguageScreen extends StatelessWidget {
  /// Creates a [LanguageScreen].
  const LanguageScreen({super.key});

  static const List<_LanguageOption> _options = <_LanguageOption>[
    _LanguageOption(
      code: 'system',
      nativeName: 'System Default',
      englishName: 'Follow device settings',
    ),
    _LanguageOption(code: 'en', nativeName: 'English', englishName: 'English'),
    _LanguageOption(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
    _LanguageOption(code: 'gu', nativeName: 'ગુજરાતી', englishName: 'Gujarati'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.languageTitle)),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (BuildContext context, SettingsState state) {
          final currentCode = state.localeCode;

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: _options.length,
            separatorBuilder: (BuildContext _, int index) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              final option = _options[index];
              final isSelected = option.code == currentCode;

              return AppCard(
                padding: EdgeInsets.zero,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  onTap: () async {
                    await HapticFeedback.selectionClick();
                    if (context.mounted) {
                      await context.read<SettingsCubit>().setLocaleCode(
                        option.code,
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerLow,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            option.code == 'system'
                                ? 'A'
                                : option.code.toUpperCase(),
                            style: context.fontSemiBold14.copyWith(
                              color: isSelected
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                option.nativeName,
                                style: context.fontSemiBold16,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                option.englishName,
                                style: context.fontRegular12.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle_rounded,
                            color: scheme.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
