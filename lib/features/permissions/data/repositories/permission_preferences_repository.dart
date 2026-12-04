import 'package:shared_preferences/shared_preferences.dart';

/// Persists first-launch permission education state and the 24-hour reminder
/// cooldown timestamp.
class PermissionPreferencesRepository {
  /// Creates a [PermissionPreferencesRepository].
  const PermissionPreferencesRepository(this._preferences);

  static const String introShownKey = 'expens_manage_notif_edu_shown_v1';
  static const String lastPromptMsKey = 'expens_manage_notif_prompt_ts_v1';
  static const Duration reminderCooldown = Duration(hours: 24);

  final SharedPreferences _preferences;

  /// Whether the first-launch permission explanation sheet has already been shown.
  bool get hasShownIntro => _preferences.getBool(introShownKey) ?? false;

  /// Marks the first-launch permission explanation sheet as shown.
  Future<void> markIntroShown() => _preferences.setBool(introShownKey, true);

  /// Returns the timestamp of the last prompt/dismissal, or `null` if never.
  DateTime? get lastPromptAtUtc {
    final ms = _preferences.getInt(lastPromptMsKey);
    if (ms == null) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  /// Records the current UTC time as the latest permission prompt/dismissal.
  Future<void> recordPromptTimestamp({DateTime? nowUtc}) async {
    final ts = (nowUtc ?? DateTime.now().toUtc()).millisecondsSinceEpoch;
    await _preferences.setInt(lastPromptMsKey, ts);
  }

  /// Returns `true` if no prompt/dismissal occurred in the last 24 hours.
  bool canPromptNow({DateTime? nowUtc}) {
    final last = lastPromptAtUtc;
    if (last == null) {
      return true;
    }
    final current = nowUtc ?? DateTime.now().toUtc();
    return current.difference(last) >= reminderCooldown;
  }
}
