import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';
import 'package:expens_manage/features/permissions/domain/services/permission_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Dart-level [PermissionService] backed by [FlutterLocalNotificationsPlugin]
/// (`AndroidFlutterLocalNotificationsPlugin` and
/// `IOSFlutterLocalNotificationsPlugin`) with persistent prompt-state tracking.
class PlatformPermissionService implements PermissionService {
  /// Creates a [PlatformPermissionService].
  PlatformPermissionService({
    required FlutterLocalNotificationsPlugin notificationsPlugin,
    required SharedPreferences preferences,
    required Talker talker,
  }) : _notificationsPlugin = notificationsPlugin,
       _preferences = preferences,
       _talker = talker;

  static const String _requestedOnceKey =
      'expens_manage_notif_requested_once_v1';
  static const String _deniedCountKey = 'expens_manage_notif_denied_count_v1';

  final FlutterLocalNotificationsPlugin _notificationsPlugin;
  final SharedPreferences _preferences;
  final Talker _talker;

  @override
  Future<AppPermissionStatus> checkStatus(PermissionType type) async {
    if (type != PermissionType.notifications || kIsWeb) {
      return AppPermissionStatus.granted;
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return _checkAndroidNotificationStatus();
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return _checkIosNotificationStatus();
    }

    return AppPermissionStatus.granted;
  }

  @override
  Future<AppPermissionStatus> request(PermissionType type) async {
    if (type != PermissionType.notifications || kIsWeb) {
      return AppPermissionStatus.granted;
    }

    await _preferences.setBool(_requestedOnceKey, true);

    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final android = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted = await android?.requestNotificationsPermission();
        if (granted == true) {
          await _preferences.setInt(_deniedCountKey, 0);
          return AppPermissionStatus.granted;
        }
        final deniedCount = (_preferences.getInt(_deniedCountKey) ?? 0) + 1;
        await _preferences.setInt(_deniedCountKey, deniedCount);
        // On Android 13+, two consecutive denials permanently block the OS dialog.
        return deniedCount >= 2
            ? AppPermissionStatus.permanentlyDenied
            : AppPermissionStatus.denied;
      } on MissingPluginException {
        return AppPermissionStatus.granted;
      } catch (error, stack) {
        _talker.handle(error, stack, 'PermissionService.request(android)');
        return AppPermissionStatus.denied;
      }
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        final ios = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final granted =
            await ios?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
        return granted
            ? AppPermissionStatus.granted
            : AppPermissionStatus.permanentlyDenied;
      } catch (error, stack) {
        _talker.handle(error, stack, 'PermissionService.request(ios)');
        return AppPermissionStatus.denied;
      }
    }

    return AppPermissionStatus.granted;
  }

  @override
  Future<bool> openAppSettings() async {
    // Kept Dart-only; returns false when no native/settings plugin is wired.
    return false;
  }

  Future<AppPermissionStatus> _checkAndroidNotificationStatus() async {
    try {
      final android = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final enabled = await android?.areNotificationsEnabled();
      if (enabled == true) {
        return AppPermissionStatus.granted;
      }
      final requestedOnce = _preferences.getBool(_requestedOnceKey) ?? false;
      if (!requestedOnce) {
        return AppPermissionStatus.notRequested;
      }
      final deniedCount = _preferences.getInt(_deniedCountKey) ?? 0;
      return deniedCount >= 2
          ? AppPermissionStatus.permanentlyDenied
          : AppPermissionStatus.denied;
    } on MissingPluginException {
      return AppPermissionStatus.granted;
    } catch (error, stack) {
      _talker.handle(error, stack, 'PermissionService.checkAndroid');
      return AppPermissionStatus.notRequested;
    }
  }

  Future<AppPermissionStatus> _checkIosNotificationStatus() async {
    try {
      final ios = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final options = await ios?.checkPermissions();
      if (options == null) {
        return AppPermissionStatus.notRequested;
      }
      if (options.isEnabled) {
        return AppPermissionStatus.granted;
      }
      final requestedOnce = _preferences.getBool(_requestedOnceKey) ?? false;
      return requestedOnce
          ? AppPermissionStatus.permanentlyDenied
          : AppPermissionStatus.notRequested;
    } catch (error, stack) {
      _talker.handle(error, stack, 'PermissionService.checkIos');
      return AppPermissionStatus.notRequested;
    }
  }
}
