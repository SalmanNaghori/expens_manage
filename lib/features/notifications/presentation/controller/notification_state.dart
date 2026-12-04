import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/notifications/domain/entities/notification_preferences.dart';
import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';

/// Base state for [NotificationCubit].
sealed class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial/loading state.
final class NotificationLoading extends NotificationState {
  const NotificationLoading();
}

/// Loaded state containing OS permission status, profile preferences, and
/// count of currently scheduled reminders.
final class NotificationLoaded extends NotificationState {
  const NotificationLoaded({
    required this.preferences,
    required this.permissionStatus,
    this.scheduledCount = 0,
  });

  final NotificationPreferences preferences;
  final AppPermissionStatus permissionStatus;
  final int scheduledCount;

  bool get isPermissionGranted =>
      permissionStatus == AppPermissionStatus.granted;

  bool get isEffectivelyEnabled =>
      isPermissionGranted && preferences.masterEnabled;

  NotificationLoaded copyWith({
    NotificationPreferences? preferences,
    AppPermissionStatus? permissionStatus,
    int? scheduledCount,
  }) {
    return NotificationLoaded(
      preferences: preferences ?? this.preferences,
      permissionStatus: permissionStatus ?? this.permissionStatus,
      scheduledCount: scheduledCount ?? this.scheduledCount,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    preferences,
    permissionStatus,
    scheduledCount,
  ];
}

/// Error state.
final class NotificationError extends NotificationState {
  const NotificationError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
