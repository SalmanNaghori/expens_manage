import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';

/// Centralized OS permission abstraction for Android and iOS.
abstract interface class PermissionService {
  /// Checks the current OS status of [type] without triggering a prompt.
  Future<AppPermissionStatus> checkStatus(PermissionType type);

  /// Requests OS permission for [type] and returns the resulting status.
  Future<AppPermissionStatus> request(PermissionType type);

  /// Opens the platform's notification/application settings screen.
  Future<bool> openAppSettings();
}
