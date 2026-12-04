import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provides a stable per-installation device identifier for sync metadata.
abstract interface class DeviceIdProvider {
  /// Returns the persisted device identifier, generating one on first access.
  Future<String> getDeviceId();
}

/// [DeviceIdProvider] backed by [SharedPreferences].
final class SharedPreferencesDeviceIdProvider implements DeviceIdProvider {
  /// Creates a [SharedPreferencesDeviceIdProvider].
  SharedPreferencesDeviceIdProvider(this._preferences);

  static const String _deviceIdKey = 'expens_manage_device_id';

  final SharedPreferences _preferences;

  @override
  Future<String> getDeviceId() async {
    final existing = _preferences.getString(_deviceIdKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final generated = UuidUtils.generateV4();
    await _preferences.setString(_deviceIdKey, generated);
    return generated;
  }
}
