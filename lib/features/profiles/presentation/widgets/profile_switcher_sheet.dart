import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/profiles/domain/entities/profile.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet for switching between Personal / Business profiles or creating
/// a new profile.
class ProfileSwitcherSheet extends StatelessWidget {
  /// Creates a [ProfileSwitcherSheet].
  const ProfileSwitcherSheet({super.key});

  /// Opens the profile switcher bottom sheet.
  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const ProfileSwitcherSheet(),
    );
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final nameController = TextEditingController();
    var selectedType = ProfileType.business;
    final cubit = context.read<ActiveProfileCubit>();
    final defaultCurrency = context.read<CurrencyCubit>().state.defaultCurrency;

    final created = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder:
              (
                BuildContext ctx,
                void Function(void Function()) setDialogState,
              ) {
                return AlertDialog(
                  title: const Text('New Profile'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Profile Name (e.g. Business)',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.ms),
                      SegmentedButton<ProfileType>(
                        segments: const <ButtonSegment<ProfileType>>[
                          ButtonSegment<ProfileType>(
                            value: ProfileType.personal,
                            label: Text('Personal'),
                          ),
                          ButtonSegment<ProfileType>(
                            value: ProfileType.business,
                            label: Text('Business'),
                          ),
                        ],
                        selected: <ProfileType>{selectedType},
                        onSelectionChanged: (Set<ProfileType> s) {
                          setDialogState(() => selectedType = s.first);
                        },
                      ),
                    ],
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () async {
                        if (nameController.text.trim().isEmpty) {
                          return;
                        }
                        await cubit.createProfile(
                          name: nameController.text,
                          type: selectedType,
                          mainCurrency: defaultCurrency,
                        );
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop(true);
                        }
                      },
                      child: const Text('Create'),
                    ),
                  ],
                );
              },
        );
      },
    );
    nameController.dispose();
    if (created == true && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActiveProfileCubit, ActiveProfileState>(
      builder: (BuildContext context, ActiveProfileState state) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Switch Profile',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.ms),
                ...state.profiles.map((Profile profile) {
                  final isActive = profile.uid == state.activeProfile?.uid;
                  return ListTile(
                    leading: CircleAvatar(
                      radius: AppDimens.avatarSm,
                      backgroundColor: Color(
                        profile.colorValue,
                      ).withValues(alpha: 0.16),
                      child: Icon(
                        profile.type == ProfileType.business
                            ? Icons.business_center_rounded
                            : Icons.person_rounded,
                        size: AppDimens.iconAccount,
                        color: Color(profile.colorValue),
                      ),
                    ),
                    title: Text(profile.name),
                    subtitle: Text(
                      '${profile.type.name.toUpperCase()} · ${profile.mainCurrency}',
                    ),
                    trailing: isActive
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () async {
                      await context.read<ActiveProfileCubit>().selectProfile(
                        profile.uid,
                      );
                      if (context.mounted) {
                        Navigator.of(context).pop(true);
                      }
                    },
                  );
                }),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.tonalIcon(
                  onPressed: () => _showCreateDialog(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Create Profile'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
