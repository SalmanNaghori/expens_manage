import 'package:expens_manage/features/permissions/data/repositories/permission_preferences_repository.dart';
import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';
import 'package:expens_manage/features/permissions/domain/services/permission_service.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Centralized Cubit managing OS permission status, first-launch education
/// state, and the 24-hour reminder frequency rule.
class PermissionCubit extends Cubit<PermissionState> {
  /// Creates a [PermissionCubit].
  PermissionCubit({
    required PermissionService permissionService,
    required PermissionPreferencesRepository preferencesRepository,
    required Talker talker,
  }) : _permissionService = permissionService,
       _preferencesRepository = preferencesRepository,
       _talker = talker,
       super(const PermissionState());

  final PermissionService _permissionService;
  final PermissionPreferencesRepository _preferencesRepository;
  final Talker _talker;

  bool _awaitingSettingsReturn = false;

  /// Refreshes OS permission status and computes banner eligibility.
  Future<void> refreshStatus({DateTime? nowUtc}) async {
    emit(state.copyWith(isChecking: true, justGrantedFromSettings: false));
    final previous = state.notificationStatus;
    final status = await _permissionService.checkStatus(
      PermissionType.notifications,
    );
    final introShown = _preferencesRepository.hasShownIntro;
    final lastPrompt = _preferencesRepository.lastPromptAtUtc;
    final canPrompt = _preferencesRepository.canPromptNow(nowUtc: nowUtc);

    final bannerEligible =
        status != AppPermissionStatus.granted &&
        status != AppPermissionStatus.permanentlyDenied &&
        status != AppPermissionStatus.restricted &&
        canPrompt;

    final grantedFromSettings =
        _awaitingSettingsReturn &&
        previous != AppPermissionStatus.granted &&
        status == AppPermissionStatus.granted;
    _awaitingSettingsReturn = false;

    if (!isClosed) {
      emit(
        state.copyWith(
          notificationStatus: status,
          hasShownIntro: introShown,
          canShowReminderBanner: bannerEligible,
          isChecking: false,
          justGrantedFromSettings: grantedFromSettings,
          lastPromptAtUtc: lastPrompt,
        ),
      );
    }
  }

  /// Whether the first-launch permission explanation sheet should be shown.
  Future<bool> shouldShowFirstLaunchIntro() async {
    await refreshStatus();
    return !state.hasShownIntro &&
        state.notificationStatus == AppPermissionStatus.notRequested;
  }

  /// Records that the user dismissed or tapped "Not Now" and starts the 24h cooldown.
  Future<void> recordNotNowOrDismiss({DateTime? nowUtc}) async {
    await _preferencesRepository.markIntroShown();
    await _preferencesRepository.recordPromptTimestamp(nowUtc: nowUtc);
    _talker.info(
      'Notification permission prompt dismissed (24h cooldown started)',
    );
    await refreshStatus(nowUtc: nowUtc);
  }

  /// Requests OS notification permission after user consent and updates state.
  Future<AppPermissionStatus> requestNotifications({DateTime? nowUtc}) async {
    await _preferencesRepository.markIntroShown();
    await _preferencesRepository.recordPromptTimestamp(nowUtc: nowUtc);
    final status = await _permissionService.request(
      PermissionType.notifications,
    );
    _talker.info('Notification permission request result=$status');
    await refreshStatus(nowUtc: nowUtc);
    return status;
  }

  /// Opens device notification settings and flags resume-check tracking.
  Future<bool> openSettings() async {
    _awaitingSettingsReturn = true;
    return _permissionService.openAppSettings();
  }

  /// Clears the transient [PermissionState.justGrantedFromSettings] flag.
  void clearJustGrantedFlag() {
    if (state.justGrantedFromSettings && !isClosed) {
      emit(state.copyWith(justGrantedFromSettings: false));
    }
  }
}
