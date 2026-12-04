import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Abstraction for scheduling local EMI, recurring, and budget notifications.
abstract interface class NotificationService {
  /// Initializes the underlying notification plugin and timezone data.
  Future<void> initialize();

  /// Schedules an EMI due-date reminder for [loanUid].
  Future<void> scheduleEmiReminder({
    required String loanUid,
    required String loanName,
    required DateTime dueDateUtc,
  });

  /// Schedules a recurring payment reminder for [ruleUid].
  Future<void> scheduleRecurringReminder({
    required String ruleUid,
    required String title,
    required DateTime nextRunUtc,
  });

  /// Shows an immediate budget threshold alert notification.
  Future<void> showBudgetAlert({
    required String budgetUid,
    required String budgetName,
    required int usedPercent,
  });

  /// Cancels any pending notification for [entityUid].
  Future<void> cancelReminder(String entityUid);

  /// Cancels all scheduled notifications.
  Future<void> cancelAllReminders();
}

/// `flutter_local_notifications`-backed [NotificationService].
class FlutterLocalNotificationsService implements NotificationService {
  /// Creates a [FlutterLocalNotificationsService].
  FlutterLocalNotificationsService({
    required FlutterLocalNotificationsPlugin plugin,
    required Talker talker,
  }) : _plugin = plugin,
       _talker = talker;

  final FlutterLocalNotificationsPlugin _plugin;
  final Talker _talker;
  bool _initialized = false;

  static int stableId(String key) => key.hashCode & 0x7FFFFFFF;

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    try {
      tz_data.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (error, stack) {
      _talker.handle(error, stack, 'NotificationService.initialize');
    }
  }

  @override
  Future<void> scheduleEmiReminder({
    required String loanUid,
    required String loanName,
    required DateTime dueDateUtc,
  }) async {
    try {
      await initialize();
      final scheduled = tz.TZDateTime.from(dueDateUtc.toLocal(), tz.local);
      if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) {
        return;
      }
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'emi_reminders',
          'EMI Reminders',
          channelDescription: 'Reminders for upcoming loan and EMI due dates.',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.zonedSchedule(
        id: stableId('emi:$loanUid'),
        title: 'Upcoming EMI Due',
        body: 'EMI reminder for $loanName',
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (error, stack) {
      _talker.handle(error, stack, 'NotificationService.scheduleEmiReminder');
    }
  }

  @override
  Future<void> scheduleRecurringReminder({
    required String ruleUid,
    required String title,
    required DateTime nextRunUtc,
  }) async {
    try {
      await initialize();
      final scheduled = tz.TZDateTime.from(nextRunUtc.toLocal(), tz.local);
      if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) {
        return;
      }
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'recurring_reminders',
          'Recurring Payments',
          channelDescription: 'Reminders for scheduled recurring payments.',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.zonedSchedule(
        id: stableId('rec:$ruleUid'),
        title: 'Recurring Payment Due',
        body: 'Upcoming recurring payment: $title',
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (error, stack) {
      _talker.handle(
        error,
        stack,
        'NotificationService.scheduleRecurringReminder',
      );
    }
  }

  @override
  Future<void> showBudgetAlert({
    required String budgetUid,
    required String budgetName,
    required int usedPercent,
  }) async {
    try {
      await initialize();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'budget_alerts',
          'Budget Alerts',
          channelDescription: 'Alerts when spending nears or exceeds a budget.',
          importance: Importance.high,
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.show(
        id: stableId('budget:$budgetUid'),
        title: 'Budget Alert',
        body: '$budgetName reached $usedPercent% of limit',
        notificationDetails: details,
      );
    } catch (error, stack) {
      _talker.handle(error, stack, 'NotificationService.showBudgetAlert');
    }
  }

  @override
  Future<void> cancelReminder(String entityUid) async {
    try {
      await initialize();
      await _plugin.cancel(id: stableId(entityUid));
      await _plugin.cancel(id: stableId('emi:$entityUid'));
      await _plugin.cancel(id: stableId('rec:$entityUid'));
      await _plugin.cancel(id: stableId('budget:$entityUid'));
    } catch (error, stack) {
      _talker.handle(error, stack, 'NotificationService.cancelReminder');
    }
  }

  @override
  Future<void> cancelAllReminders() async {
    try {
      await initialize();
      await _plugin.cancelAll();
    } catch (error, stack) {
      _talker.handle(error, stack, 'NotificationService.cancelAllReminders');
    }
  }
}
