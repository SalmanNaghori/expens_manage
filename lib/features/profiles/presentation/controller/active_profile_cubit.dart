import 'package:equatable/equatable.dart';
import 'package:expens_manage/core/sync/data_refresh_notifier.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/profiles/domain/entities/profile.dart';
import 'package:expens_manage/features/profiles/domain/repositories/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared mutable holder for the currently active profile UID so local
/// repositories can scope queries without circular Cubit dependencies.
class ProfileScope {
  /// Currently selected `Profile.uid`, or `null` when unscoped.
  String? activeProfileUid;
}

/// State for [ActiveProfileCubit].
class ActiveProfileState extends Equatable {
  /// Creates an [ActiveProfileState].
  const ActiveProfileState({
    this.profiles = const <Profile>[],
    this.activeProfile,
  });

  /// All available active profiles.
  final List<Profile> profiles;

  /// Currently active profile.
  final Profile? activeProfile;

  @override
  List<Object?> get props => <Object?>[profiles, activeProfile];
}

/// Manages the active financial [Profile] / book and persists selection in
/// [SharedPreferences].
class ActiveProfileCubit extends Cubit<ActiveProfileState> {
  /// Creates an [ActiveProfileCubit].
  ActiveProfileCubit({
    required ProfileRepository profileRepository,
    required SharedPreferences preferences,
    required ProfileScope profileScope,
    required DeviceIdProvider deviceIdProvider,
  }) : _profileRepository = profileRepository,
       _preferences = preferences,
       _profileScope = profileScope,
       _deviceIdProvider = deviceIdProvider,
       super(const ActiveProfileState());

  static const String _activeProfileKey = 'active_profile_uid';

  final ProfileRepository _profileRepository;
  final SharedPreferences _preferences;
  final ProfileScope _profileScope;
  final DeviceIdProvider _deviceIdProvider;

  /// Loads profiles and restores the persisted active profile.
  Future<void> load() async {
    final profiles = await _profileRepository.getAll();
    if (profiles.isEmpty) {
      return;
    }
    final savedUid = _preferences.getString(_activeProfileKey);
    final active = profiles.firstWhere(
      (Profile p) => p.uid == savedUid,
      orElse: () => profiles.first,
    );
    _profileScope.activeProfileUid = active.uid;
    await _preferences.setString(_activeProfileKey, active.uid);
    emit(ActiveProfileState(profiles: profiles, activeProfile: active));
  }

  /// Switches the active profile to [profileUid].
  Future<void> selectProfile(String profileUid) async {
    final profiles = state.profiles.isNotEmpty
        ? state.profiles
        : await _profileRepository.getAll();
    final match = profiles.cast<Profile?>().firstWhere(
      (Profile? p) => p?.uid == profileUid,
      orElse: () => null,
    );
    if (match == null) {
      return;
    }
    _profileScope.activeProfileUid = match.uid;
    await _preferences.setString(_activeProfileKey, match.uid);
    emit(ActiveProfileState(profiles: profiles, activeProfile: match));
    DataRefreshNotifier.global?.notify();
  }

  /// Creates and activates a new [Profile].
  Future<Profile> createProfile({
    required String name,
    required ProfileType type,
    required String mainCurrency,
    int? colorValue,
  }) async {
    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();
    final created = await _profileRepository.save(
      Profile(
        uid: UuidUtils.generateV4(),
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
        version: 1,
        deviceId: deviceId,
        name: name.trim(),
        type: type,
        mainCurrency: mainCurrency.trim().toUpperCase(),
        colorValue: colorValue ?? AppColors.seed.toARGB32(),
      ),
    );
    final updatedList = await _profileRepository.getAll();
    _profileScope.activeProfileUid = created.uid;
    await _preferences.setString(_activeProfileKey, created.uid);
    emit(ActiveProfileState(profiles: updatedList, activeProfile: created));
    return created;
  }
}
