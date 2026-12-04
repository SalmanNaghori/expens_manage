import 'dart:convert';

import 'package:expens_manage/features/notifications/domain/entities/notification_preferences.dart';
import 'package:expens_manage/features/notifications/domain/repositories/notification_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [SharedPreferences]-backed [NotificationRepository] scoped per active profile.
class NotificationRepositoryImpl implements NotificationRepository {
  /// Creates a [NotificationRepositoryImpl].
  const NotificationRepositoryImpl({
    required SharedPreferences preferences,
    required ProfileScope profileScope,
  }) : _preferences = preferences,
       _profileScope = profileScope;

  static const String _keyPrefix = 'expens_manage_notif_prefs_v1_';

  final SharedPreferences _preferences;
  final ProfileScope _profileScope;

  String get _storageKey {
    final profileUid = _profileScope.activeProfileUid ?? 'default';
    return '$_keyPrefix$profileUid';
  }

  @override
  Future<NotificationPreferences> getPreferences() async {
    final profileUid = _profileScope.activeProfileUid ?? '';
    final raw = _preferences.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return NotificationPreferences(profileUid: profileUid);
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return NotificationPreferences.fromJson(
        decoded,
      ).copyWith(profileUid: profileUid);
    } catch (_) {
      return NotificationPreferences(profileUid: profileUid);
    }
  }

  @override
  Future<void> savePreferences(NotificationPreferences preferences) async {
    final scoped = preferences.copyWith(
      profileUid: _profileScope.activeProfileUid ?? preferences.profileUid,
    );
    await _preferences.setString(_storageKey, jsonEncode(scoped.toJson()));
  }
}
