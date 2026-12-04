import 'dart:async';

import 'package:expens_manage/core/notifications/notification_service.dart';
import 'package:expens_manage/core/sync/data_refresh_notifier.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/notifications/domain/entities/notification_preferences.dart';
import 'package:expens_manage/features/notifications/domain/repositories/notification_repository.dart';
import 'package:expens_manage/features/notifications/presentation/controller/notification_state.dart';
import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_cubit.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Coordinates notification preferences, OS permission state, and
/// profile-scoped reminder scheduling/cancellation.
class NotificationCubit extends Cubit<NotificationState> {
  /// Creates a [NotificationCubit].
  NotificationCubit({
    required NotificationRepository notificationRepository,
    required NotificationService notificationService,
    required PermissionCubit permissionCubit,
    required GetLoansWithSummaryUseCase getLoansWithSummary,
    DataRefreshNotifier? refreshNotifier,
    required Talker talker,
  }) : _repository = notificationRepository,
       _notificationService = notificationService,
       _permissionCubit = permissionCubit,
       _getLoansWithSummary = getLoansWithSummary,
       _talker = talker,
       super(const NotificationLoading()) {
    _permSub = _permissionCubit.stream.listen((PermissionState permState) {
      if (!isClosed) {
        reconcile();
      }
    });
    _refreshSub = refreshNotifier?.stream.listen((_) {
      if (!isClosed) {
        reconcile();
      }
    });
  }

  final NotificationRepository _repository;
  final NotificationService _notificationService;
  final PermissionCubit _permissionCubit;
  final GetLoansWithSummaryUseCase _getLoansWithSummary;
  final Talker _talker;

  StreamSubscription<PermissionState>? _permSub;
  StreamSubscription<void>? _refreshSub;

  /// Loads preferences and reconciles scheduled notifications against real
  /// active database records.
  Future<void> reconcile() async {
    try {
      final prefs = await _repository.getPreferences();
      final permStatus = _permissionCubit.state.notificationStatus;
      var scheduledCount = 0;

      if (permStatus != AppPermissionStatus.granted || !prefs.masterEnabled) {
        await _notificationService.cancelAllReminders();
      } else {
        await _notificationService.cancelAllReminders();
        if (prefs.emiRemindersEnabled) {
          final loans = await _getLoansWithSummary();
          final now = AppDateUtils.nowUtc();
          for (final item in loans) {
            if (item.loan.isDeleted) {
              continue;
            }
            LoanPayment? nextUnpaid;
            for (final p in item.payments) {
              if (!p.isPaid && !p.isDeleted) {
                nextUnpaid = p;
                break;
              }
            }
            if (nextUnpaid != null) {
              final reminderUtc = nextUnpaid.dueDateUtc.subtract(
                Duration(days: prefs.reminderLeadDays),
              );
              if (reminderUtc.isAfter(now)) {
                await _notificationService.scheduleEmiReminder(
                  loanUid: item.loan.uid,
                  loanName: item.loan.name,
                  dueDateUtc: reminderUtc,
                );
                scheduledCount++;
              }
            }
          }
        }
      }

      if (!isClosed) {
        emit(
          NotificationLoaded(
            preferences: prefs,
            permissionStatus: permStatus,
            scheduledCount: scheduledCount,
          ),
        );
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'NotificationCubit.reconcile');
      if (!isClosed) {
        emit(const NotificationError('Unable to load notification settings.'));
      }
    }
  }

  /// Updates [NotificationPreferences] and immediately reconciles schedules.
  Future<void> updatePreferences(NotificationPreferences updated) async {
    await _repository.savePreferences(updated);
    await reconcile();
  }

  /// Refreshes OS permission state and reconciles schedules on app resume.
  Future<void> onAppResumed() async {
    await _permissionCubit.refreshStatus();
    await reconcile();
  }

  @override
  Future<void> close() async {
    await _permSub?.cancel();
    await _refreshSub?.cancel();
    return super.close();
  }
}
