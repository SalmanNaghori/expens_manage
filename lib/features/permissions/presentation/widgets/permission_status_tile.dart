import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';
import 'package:material_ui/material_ui.dart';

/// Displays current OS permission status with an action button when blocked
/// or not yet granted.
class PermissionStatusTile extends StatelessWidget {
  /// Creates a [PermissionStatusTile].
  const PermissionStatusTile({
    super.key,
    required this.status,
    required this.onEnable,
    required this.onOpenSettings,
  });

  final AppPermissionStatus status;
  final VoidCallback onEnable;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final granted = status == AppPermissionStatus.granted;
    final blocked =
        status == AppPermissionStatus.permanentlyDenied ||
        status == AppPermissionStatus.restricted;

    return ListTile(
      leading: Icon(
        granted
            ? Icons.notifications_active_outlined
            : Icons.notifications_off_outlined,
        color: granted ? appColors.income : appColors.expense,
      ),
      title: const Text('OS Notification Permission'),
      subtitle: Text(
        granted
            ? 'Granted — device notifications are enabled'
            : blocked
            ? 'Blocked in device settings. Open Settings to enable.'
            : 'Disabled — tap Enable to allow payment & budget alerts',
      ),
      trailing: granted
          ? Icon(Icons.check_circle_rounded, color: appColors.income)
          : TextButton(
              onPressed: blocked ? onOpenSettings : onEnable,
              child: Text(blocked ? 'Open Settings' : 'Enable'),
            ),
    );
  }
}

/// Reusable toggle tile for individual notification categories.
class NotificationPreferenceTile extends StatelessWidget {
  /// Creates a [NotificationPreferenceTile].
  const NotificationPreferenceTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: enabled ? onChanged : null,
    );
  }
}
