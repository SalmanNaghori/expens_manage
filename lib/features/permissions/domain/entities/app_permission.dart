/// Permissions supported by the application.
enum PermissionType {
  /// Local notification permission (Android 13+ POST_NOTIFICATIONS, iOS UNUserNotificationCenter).
  notifications,
}

/// Operating-system permission state normalized across Android and iOS.
enum AppPermissionStatus {
  /// Permission has not been requested yet from the user.
  notRequested,

  /// Permission is granted by the user.
  granted,

  /// Permission was denied, but another OS prompt is still permitted.
  denied,

  /// Permission is permanently denied or blocked; user must enable in Settings.
  permanentlyDenied,

  /// Permission is restricted by parental/enterprise policy (iOS).
  restricted,
}
