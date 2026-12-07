import 'package:expens_manage/core/bootstrap/app_initializer.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/theme/app_theme.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/features/accounts/data/services/account_seeder.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/categories/data/services/category_seeder.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/onboarding/presentation/controller/onboarding_cubit.dart';
import 'package:expens_manage/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:expens_manage/features/profiles/data/services/profile_migration_service.dart';
import 'package:expens_manage/features/profiles/domain/entities/profile.dart';
import 'package:expens_manage/features/profiles/domain/repositories/profile_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _FakeDeviceIdProvider implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => 'test-device';
}

class _FakeProfileRepo implements ProfileRepository {
  final List<Profile> items = <Profile>[];

  @override
  Future<void> delete(String uid) async {}

  @override
  Future<List<Profile>> getAll({bool includeDeleted = false}) async =>
      List<Profile>.unmodifiable(items);

  @override
  Future<Profile?> getByUid(String uid) async => null;

  @override
  Future<Profile> save(Profile profile) async {
    final idx = items.indexWhere((Profile p) => p.uid == profile.uid);
    if (idx >= 0) {
      items[idx] = profile;
    } else {
      items.add(profile);
    }
    return profile;
  }
}

class _FakeAccountRepo implements AccountRepository {
  final List<Account> items = <Account>[];

  @override
  Future<void> delete(String uid) async {}

  @override
  Future<List<Account>> getAll({bool includeArchived = false}) async =>
      List<Account>.unmodifiable(items);

  @override
  Future<Account?> getByUid(String uid) async => null;

  @override
  Future<Account> save(Account account) async {
    final idx = items.indexWhere((Account a) => a.uid == account.uid);
    if (idx >= 0) {
      items[idx] = account;
    } else {
      items.add(account);
    }
    return account;
  }
}

class _FakeCategoryRepo implements CategoryRepository {
  final List<Category> items = <Category>[];

  @override
  Future<void> delete(String uid) async {}

  @override
  Future<List<Category>> getAll() async => List<Category>.unmodifiable(items);

  @override
  Future<Category?> getByUid(String uid) async => null;

  @override
  Future<Category> save(Category category) async {
    items.add(category);
    return category;
  }
}

class _FakeMigrationService implements ProfileMigrationService {
  _FakeMigrationService(this.repo, this.scope, this.prefs);
  final _FakeProfileRepo repo;
  final ProfileScope scope;
  final SharedPreferences prefs;

  @override
  Future<Profile> migrateIfNeeded() async {
    if (repo.items.isEmpty) {
      final now = DateTime.now().toUtc();
      final p = Profile(
        uid: 'p-personal',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'test-device',
        name: 'Personal',
        type: ProfileType.personal,
        mainCurrency:
            prefs.getString(CurrencyCubit.defaultCurrencyKey) ?? 'INR',
        colorValue: 0xFF287A5B,
      );
      await repo.save(p);
    }
    scope.activeProfileUid = repo.items.first.uid;
    return repo.items.first;
  }
}

void main() {
  test(
    'Fresh install requires onboarding, persists completion, and upgrade skips onboarding without overwriting data',
    () async {
      // 1. Fresh install
      SharedPreferences.setMockInitialValues(<String, Object>{});
      var prefs = await SharedPreferences.getInstance();
      final talker = Talker();
      final scope = ProfileScope();
      final profileRepo = _FakeProfileRepo();
      final accountRepo = _FakeAccountRepo();
      final categoryRepo = _FakeCategoryRepo();
      final activeProfileCubit = ActiveProfileCubit(
        profileRepository: profileRepo,
        preferences: prefs,
        profileScope: scope,
        deviceIdProvider: _FakeDeviceIdProvider(),
      );

      final initializer = AppInitializer(
        preferences: prefs,
        profileMigrationService: _FakeMigrationService(
          profileRepo,
          scope,
          prefs,
        ),
        activeProfileCubit: activeProfileCubit,
        accountSeeder: AccountSeeder(
          accountRepository: accountRepo,
          preferences: prefs,
          deviceIdProvider: _FakeDeviceIdProvider(),
          talker: talker,
        ),
        categorySeeder: CategorySeeder(
          categoryRepository: categoryRepo,
          preferences: prefs,
          deviceIdProvider: _FakeDeviceIdProvider(),
          talker: talker,
        ),
        talker: talker,
      );

      await initializer.initialize();
      expect(initializer.needsOnboarding, isTrue);

      final currencyCubit = CurrencyCubit(preferences: prefs, talker: talker);
      final settingsCubit = SettingsCubit(preferences: prefs, talker: talker);
      final onboardingCubit = OnboardingCubit(
        preferences: prefs,
        profileRepository: profileRepo,
        activeProfileCubit: activeProfileCubit,
        accountRepository: accountRepo,
        currencyCubit: currencyCubit,
        settingsCubit: settingsCubit,
        talker: talker,
      );

      // Validation: empty account name is rejected.
      onboardingCubit.updateAccountName('   ');
      expect(await onboardingCubit.completeOnboarding(), isFalse);
      expect(onboardingCubit.state.accountNameError, isNotNull);

      // Complete onboarding with custom name, currency, income, and account name.
      onboardingCubit
        ..updateName('Salman')
        ..updateCurrency('USD')
        ..updateMonthlyIncome('5000')
        ..updateAccountName('My Wallet');

      expect(await onboardingCubit.completeOnboarding(), isTrue);
      expect(initializer.needsOnboarding, isFalse);
      expect(prefs.getString(AppStrings.profileNamePrefsKey), 'Salman');
      expect(prefs.getInt(AppInitializer.monthlyIncomeMinorKey), 500000);
      expect(currencyCubit.state.defaultCurrency, 'USD');
      expect(profileRepo.items.first.name, 'Salman');
      expect(accountRepo.items.first.name, 'My Wallet');
      expect(accountRepo.items.first.currency, 'USD');

      // Re-initialize (hot restart / full restart) -> still false, data preserved.
      await initializer.initialize();
      expect(initializer.needsOnboarding, isFalse);
      expect(accountRepo.items.length, 1);
      expect(accountRepo.items.first.name, 'My Wallet');

      await onboardingCubit.close();
      await currencyCubit.close();
      await settingsCubit.close();
      await activeProfileCubit.close();

      // 2. Existing installation / upgrade from older version (no onboardingCompletedKey yet)
      SharedPreferences.setMockInitialValues(<String, Object>{
        AppInitializer.initializedKey: true,
        CurrencyCubit.defaultCurrencyKey: 'EUR',
      });
      prefs = await SharedPreferences.getInstance();
      final upgradeProfileRepo = _FakeProfileRepo();
      final upgradeActiveCubit = ActiveProfileCubit(
        profileRepository: upgradeProfileRepo,
        preferences: prefs,
        profileScope: ProfileScope(),
        deviceIdProvider: _FakeDeviceIdProvider(),
      );
      final upgradeInitializer = AppInitializer(
        preferences: prefs,
        profileMigrationService: _FakeMigrationService(
          upgradeProfileRepo,
          ProfileScope(),
          prefs,
        ),
        activeProfileCubit: upgradeActiveCubit,
        accountSeeder: AccountSeeder(
          accountRepository: _FakeAccountRepo(),
          preferences: prefs,
          deviceIdProvider: _FakeDeviceIdProvider(),
          talker: talker,
        ),
        categorySeeder: CategorySeeder(
          categoryRepository: _FakeCategoryRepo(),
          preferences: prefs,
          deviceIdProvider: _FakeDeviceIdProvider(),
          talker: talker,
        ),
        talker: talker,
      );

      await upgradeInitializer.initialize();
      expect(upgradeInitializer.needsOnboarding, isFalse);
      expect(prefs.getString(CurrencyCubit.defaultCurrencyKey), 'EUR');
      await upgradeActiveCubit.close();
    },
  );

  testWidgets(
    'OnboardingScreen walks Welcome -> Essential Setup -> Home in light/dark themes',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final talker = Talker();
      final scope = ProfileScope();
      final profileRepo = _FakeProfileRepo();
      final accountRepo = _FakeAccountRepo();
      final activeProfileCubit = ActiveProfileCubit(
        profileRepository: profileRepo,
        preferences: prefs,
        profileScope: scope,
        deviceIdProvider: _FakeDeviceIdProvider(),
      );
      final currencyCubit = CurrencyCubit(preferences: prefs, talker: talker);
      final settingsCubit = SettingsCubit(preferences: prefs, talker: talker);

      final onboardingCubit = OnboardingCubit(
        preferences: prefs,
        profileRepository: profileRepo,
        activeProfileCubit: activeProfileCubit,
        accountRepository: accountRepo,
        currencyCubit: currencyCubit,
        settingsCubit: settingsCubit,
        talker: talker,
      );

      final router = GoRouter(
        initialLocation: '/onboarding',
        routes: <RouteBase>[
          GoRoute(
            path: '/onboarding',
            builder: (BuildContext context, GoRouterState state) {
              return BlocProvider<OnboardingCubit>.value(
                value: onboardingCubit,
                child: const OnboardingScreen(),
              );
            },
          ),
          GoRoute(
            path: '/home',
            builder: (BuildContext context, GoRouterState state) {
              return const Scaffold(body: Text('Home Destination'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome to Expense Manager'), findsOneWidget);
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('Quick Setup'), findsOneWidget);
      expect(find.text('Which currency do you use?'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Continue to Home'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Continue to Home'));
      await tester.pumpAndSettle();

      expect(find.text('Home Destination'), findsOneWidget);
      expect(prefs.getBool(AppInitializer.onboardingCompletedKey), isTrue);

      await onboardingCubit.close();
      await currencyCubit.close();
      await settingsCubit.close();
      await activeProfileCubit.close();
    },
  );
}
