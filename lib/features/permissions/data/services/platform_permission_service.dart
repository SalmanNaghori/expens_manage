import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';
import 'package:expens_manage/features/permissions/domain/services/permission_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Platform-aware [PermissionService] using Android 13+ runtime APIs via
/// [MethodChannel] and iOS `UNUserNotificationCenter` via
/// [FlutterLocalNotificationsPlugin].
class PlatformPermissionService implements PermissionService {
  /// Creates a [PlatformPermissionService].
  PlatformPermissionService({
    required FlutterLocalNotificationsPlugin notificationsPlugin,
    required SharedPreferences preferences,
    required Talker talker,
  }) : _notificationsPlugin = notificationsPlugin,
       _preferences = preferences,
       _talker = talker;

  static const MethodChannel _channel = MethodChannel(
    'com.expensmanage.expens_manage/permissions',
  );
  static const String _requestedOnceKey =
      'expens_manage_notif_requested_once_v1';

  final FlutterLocalNotificationsPlugin _notificationsPlugin;
  final SharedPreferences _preferences;
  final Talker _talker;

  @override
  Future<AppPermissionStatus> checkStatus(PermissionType type) async {
    if (type != PermissionType.notifications) {
      return AppPermissionStatus.granted;
    }

    if (kIsWeb) {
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
    if (type != PermissionType.notifications) {
      return AppPermissionStatus.granted;
    }

    await _preferences.setBool(_requestedOnceKey, true);

    if (kIsWeb) {
      return AppPermissionStatus.granted;
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final raw = await _channel.invokeMethod<String>(
          'requestNotificationPermission',
        );
        return switch (raw) {
          'granted' => AppPermissionStatus.granted,
          'denied' => AppPermissionStatus.denied,
          'permanentlyDenied' => AppPermissionStatus.permanentlyDenied,
          _ => await _checkAndroidNotificationStatus(),
        };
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
    if (kIsWeb) {
      return false;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        return await _channel.invokeMethod<bool>('openAppSettings') ?? false;
      } catch (error, stack) {
        _talker.handle(error, stack, 'PermissionService.openAppSettings');
        return false;
      }
    }
    return false;
  }

  Future<AppPermissionStatus> _checkAndroidNotificationStatus() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'checkNotificationStatus',
      );
      if (result == null) {
        return AppPermissionStatus.granted;
      }
      final granted = result['granted'] as bool? ?? false;
      if (granted) {
        return AppPermissionStatus.granted;
      }
      final sdkInt = result['sdkInt'] as int? ?? 33;
      if (sdkInt < 33) {
        // Pre-Android 13 notifications are enabled unless toggled off in Settings.
        return AppPermissionStatus.permanentlyDenied;
      }
      final shouldShowRationale =
          result['shouldShowRationale'] as bool? ?? false;
      final requestedOnce = _preferences.getBool(_requestedOnceKey) ?? false;
      if (!requestedOnce && !shouldShowRationale) {
        return AppPermissionStatus.notRequested;
      }
      return shouldShowRationale
          ? AppPermissionStatus.denied
          : AppPermissionStatus.permanentlyDenied;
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
