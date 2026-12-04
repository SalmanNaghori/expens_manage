import 'package:expens_manage/core/notifications/notification_service.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/theme/app_theme.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:expens_manage/features/notifications/presentation/controller/notification_cubit.dart';
import 'package:expens_manage/features/notifications/presentation/controller/notification_state.dart';
import 'package:expens_manage/features/permissions/data/repositories/permission_preferences_repository.dart';
import 'package:expens_manage/features/permissions/domain/entities/app_permission.dart';
import 'package:expens_manage/features/permissions/domain/services/permission_service.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_cubit.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/notification_permission_banner.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/permission_explanation_bottom_sheet.dart';
import 'package:expens_manage/features/permissions/presentation/widgets/permission_settings_bottom_sheet.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _FakePermissionService implements PermissionService {
  AppPermissionStatus status = AppPermissionStatus.notRequested;
  AppPermissionStatus requestResult = AppPermissionStatus.granted;
  bool openedSettings = false;

  @override
  Future<AppPermissionStatus> checkStatus(PermissionType type) async => status;

  @override
  Future<bool> openAppSettings() async {
    openedSettings = true;
    return true;
  }

  @override
  Future<AppPermissionStatus> request(PermissionType type) async {
    status = requestResult;
    return status;
  }
}

class _SpyNotificationService implements NotificationService {
  final List<String> scheduledEmiLoanUids = <String>[];
  int cancelAllCalls = 0;

  @override
  Future<void> cancelAllReminders() async {
    cancelAllCalls++;
    scheduledEmiLoanUids.clear();
  }

  @override
  Future<void> cancelReminder(String entityUid) async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<void> scheduleEmiReminder({
    required String loanUid,
    required String loanName,
    required DateTime dueDateUtc,
  }) async {
    scheduledEmiLoanUids.add(loanUid);
  }

  @override
  Future<void> scheduleRecurringReminder({
    required String ruleUid,
    required String title,
    required DateTime nextRunUtc,
  }) async {}

  @override
  Future<void> showBudgetAlert({
    required String budgetUid,
    required String budgetName,
    required int usedPercent,
  }) async {}
}

class _FakeLoanRepo implements LoanRepository {
  _FakeLoanRepo(this.loans);
  final List<Loan> loans;

  @override
  Future<void> delete(String uid) async {}

  @override
  Future<List<Loan>> getAll() async => loans;

  @override
  Future<Loan?> getByUid(String uid) async => null;

  @override
  Future<Loan> save(Loan loan) async => loan;
}

class _FakeLoanPaymentRepo implements LoanPaymentRepository {
  _FakeLoanPaymentRepo(this.payments);
  final List<LoanPayment> payments;

  @override
  Future<void> delete(String uid) async {}

  @override
  Future<List<LoanPayment>> getByLoanUid(String loanUid) async =>
      payments.where((LoanPayment p) => p.loanUid == loanUid).toList();

  @override
  Future<LoanPayment?> getByUid(String uid) async => null;

  @override
  Future<LoanPayment> save(LoanPayment payment) async => payment;
}

void main() {
  test(
    'PermissionCubit enforces first-launch intro, 24h cooldown, denied/permanentlyDenied, and Settings return',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final service = _FakePermissionService();
      final cubit = PermissionCubit(
        permissionService: service,
        preferencesRepository: PermissionPreferencesRepository(prefs),
        talker: Talker(),
      );

      // Fresh launch -> intro should show.
      expect(await cubit.shouldShowFirstLaunchIntro(), isTrue);

      // User taps "Not Now" -> intro marked shown, 24h cooldown active.
      final t0 = DateTime.now().toUtc();
      await cubit.recordNotNowOrDismiss(nowUtc: t0);
      expect(await cubit.shouldShowFirstLaunchIntro(), isFalse);
      expect(cubit.state.canShowReminderBanner, isFalse);

      // Within 24h -> banner stays hidden.
      await cubit.refreshStatus(nowUtc: t0.add(const Duration(hours: 12)));
      expect(cubit.state.canShowReminderBanner, isFalse);

      // After 24h -> banner becomes eligible.
      await cubit.refreshStatus(nowUtc: t0.add(const Duration(hours: 25)));
      expect(cubit.state.canShowReminderBanner, isTrue);

      // User denies permanently -> banner hides and isNotificationBlocked is true.
      service.requestResult = AppPermissionStatus.permanentlyDenied;
      await cubit.requestNotifications(
        nowUtc: t0.add(const Duration(hours: 26)),
      );
      expect(cubit.state.isNotificationBlocked, isTrue);
      expect(cubit.state.canShowReminderBanner, isFalse);

      // User opens Settings, enables OS permission, and resumes app.
      await cubit.openSettings();
      expect(service.openedSettings, isTrue);
      service.status = AppPermissionStatus.granted;
      await cubit.refreshStatus();
      expect(cubit.state.isNotificationGranted, isTrue);
      expect(cubit.state.justGrantedFromSettings, isTrue);
      expect(cubit.state.canShowReminderBanner, isFalse);

      await cubit.close();
    },
  );

  test(
    'NotificationCubit reconciles real EMI schedules, cancels when disabled, and isolates per profile',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final permService = _FakePermissionService()
        ..status = AppPermissionStatus.granted;
      final permCubit = PermissionCubit(
        permissionService: permService,
        preferencesRepository: PermissionPreferencesRepository(prefs),
        talker: Talker(),
      );
      await permCubit.refreshStatus();

      final scope = ProfileScope()..activeProfileUid = 'profile-a';
      final notifRepo = NotificationRepositoryImpl(
        preferences: prefs,
        profileScope: scope,
      );
      final notifService = _SpyNotificationService();

      final futureDue = DateTime.now().toUtc().add(const Duration(days: 10));
      final pastDue = DateTime.now().toUtc().subtract(const Duration(days: 2));
      final now = DateTime.now().toUtc();

      final loanActive = Loan(
        uid: 'loan-1',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'Bike EMI',
        direction: LoanDirection.borrowed,
        principalMinor: 500000,
        interestRateBps: 900,
        tenureMonths: 12,
        emiMinor: 43000,
        startDateUtc: now,
        linkedAccountUid: 'acc-1',
        status: LoanStatus.active,
        profileUid: 'profile-a',
      );
      final paymentFuture = LoanPayment(
        uid: 'pay-1',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        loanUid: 'loan-1',
        installmentNumber: 1,
        dueDateUtc: futureDue,
        totalMinor: 43000,
        principalMinor: 40000,
        interestMinor: 3000,
        isPaid: false,
      );
      final paymentPast = LoanPayment(
        uid: 'pay-past',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        loanUid: 'loan-2',
        installmentNumber: 1,
        dueDateUtc: pastDue,
        totalMinor: 43000,
        principalMinor: 40000,
        interestMinor: 3000,
        isPaid: false,
      );

      final notifCubit = NotificationCubit(
        notificationRepository: notifRepo,
        notificationService: notifService,
        permissionCubit: permCubit,
        getLoansWithSummary: GetLoansWithSummaryUseCase(
          loanRepository: _FakeLoanRepo(<Loan>[loanActive]),
          loanPaymentRepository: _FakeLoanPaymentRepo(<LoanPayment>[
            paymentFuture,
            paymentPast,
          ]),
        ),
        talker: Talker(),
      );

      await notifCubit.reconcile();
      final loaded = notifCubit.state as NotificationLoaded;
      expect(loaded.scheduledCount, 1);
      expect(notifService.scheduledEmiLoanUids, <String>['loan-1']);

      // Disabling master in profile-a cancels schedules, while profile-b remains enabled.
      await notifCubit.updatePreferences(
        loaded.preferences.copyWith(masterEnabled: false),
      );
      expect(notifService.scheduledEmiLoanUids, isEmpty);
      expect(
        (notifCubit.state as NotificationLoaded).preferences.masterEnabled,
        isFalse,
      );

      scope.activeProfileUid = 'profile-b';
      await notifCubit.reconcile();
      expect(
        (notifCubit.state as NotificationLoaded).preferences.masterEnabled,
        isTrue,
      );

      await notifCubit.close();
      await permCubit.close();
    },
  );

  testWidgets(
    'NotificationPermissionBanner and permission sheets render cleanly in light/dark themes',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PermissionPreferencesRepository.introShownKey: true,
      });
      final prefs = await SharedPreferences.getInstance();
      final service = _FakePermissionService()
        ..status = AppPermissionStatus.denied;
      final cubit = PermissionCubit(
        permissionService: service,
        preferencesRepository: PermissionPreferencesRepository(prefs),
        talker: Talker(),
      );
      await cubit.refreshStatus();

      for (final theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
        await tester.pumpWidget(
          BlocProvider<PermissionCubit>.value(
            value: cubit,
            child: MaterialApp(
              key: ValueKey<Brightness>(theme.brightness),
              theme: theme,
              home: Scaffold(
                appBar: AppBar(title: const Text('Home')),
                body: Builder(
                  builder: (BuildContext context) {
                    return Column(
                      children: <Widget>[
                        const NotificationPermissionBanner(),
                        TextButton(
                          onPressed: () =>
                              openPermissionExplanationSheet(context),
                          child: const Text('Open Intro'),
                        ),
                        TextButton(
                          onPressed: () => openPermissionSettingsSheet(context),
                          child: const Text('Open Blocked'),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Enable payment reminders'), findsOneWidget);
        expect(find.text('Enable'), findsOneWidget);

        await tester.tap(find.text('Open Blocked'));
        await tester.pumpAndSettle();
        expect(find.text('Notifications are disabled'), findsOneWidget);
        await tester.tap(find.text('Not Now'));
        await tester.pumpAndSettle();
      }

      // Dismissing banner hides it for 24 hours.
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Enable payment reminders'), findsNothing);

      await cubit.close();
    },
  );
}
