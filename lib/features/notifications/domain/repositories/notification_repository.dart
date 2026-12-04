import 'package:expens_manage/features/notifications/domain/entities/notification_preferences.dart';

/// Persists profile-scoped [NotificationPreferences].
abstract interface class NotificationRepository {
  /// Loads preferences for the active profile.
  Future<NotificationPreferences> getPreferences();

  /// Saves [preferences] for the active profile.
  Future<void> savePreferences(NotificationPreferences preferences);
}
