import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';

/// State for [PermissionCubit].
class PermissionState extends Equatable {
  /// Creates a [PermissionState].
  const PermissionState({
    this.notificationStatus = AppPermissionStatus.notRequested,
    this.hasShownIntro = false,
    this.canShowReminderBanner = false,
    this.isChecking = false,
    this.justGrantedFromSettings = false,
    this.lastPromptAtUtc,
  });

  final AppPermissionStatus notificationStatus;
  final bool hasShownIntro;
  final bool canShowReminderBanner;
  final bool isChecking;
  final bool justGrantedFromSettings;
  final DateTime? lastPromptAtUtc;

  bool get isNotificationGranted =>
      notificationStatus == AppPermissionStatus.granted;

  bool get isNotificationBlocked =>
      notificationStatus == AppPermissionStatus.permanentlyDenied ||
      notificationStatus == AppPermissionStatus.restricted;

  PermissionState copyWith({
    AppPermissionStatus? notificationStatus,
    bool? hasShownIntro,
    bool? canShowReminderBanner,
    bool? isChecking,
    bool? justGrantedFromSettings,
    DateTime? lastPromptAtUtc,
  }) {
    return PermissionState(
      notificationStatus: notificationStatus ?? this.notificationStatus,
      hasShownIntro: hasShownIntro ?? this.hasShownIntro,
      canShowReminderBanner:
          canShowReminderBanner ?? this.canShowReminderBanner,
      isChecking: isChecking ?? this.isChecking,
      justGrantedFromSettings:
          justGrantedFromSettings ?? this.justGrantedFromSettings,
      lastPromptAtUtc: lastPromptAtUtc ?? this.lastPromptAtUtc,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    notificationStatus,
    hasShownIntro,
    canShowReminderBanner,
    isChecking,
    justGrantedFromSettings,
    lastPromptAtUtc,
  ];
}
