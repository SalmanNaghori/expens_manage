import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/accounts/data/models/account_ob.dart';
import 'package:expens_manage/features/budgets/data/models/budget_ob.dart';
import 'package:expens_manage/features/categories/data/models/category_ob.dart';
import 'package:expens_manage/features/goals/data/models/goal_contribution_ob.dart';
import 'package:expens_manage/features/goals/data/models/goal_ob.dart';
import 'package:expens_manage/features/loans/data/models/loan_ob.dart';
import 'package:expens_manage/features/profiles/domain/entities/profile.dart';
import 'package:expens_manage/features/profiles/domain/repositories/profile_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/recurring/data/models/recurring_rule_ob.dart';
import 'package:expens_manage/features/recurring/data/models/transaction_template_ob.dart';
import 'package:expens_manage/features/transactions/data/models/tag_ob.dart';
import 'package:expens_manage/features/transactions/data/models/transaction_ob.dart';
import 'package:expens_manage/objectbox.g.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Idempotent ObjectBox migration that ensures a default `"Personal"` [Profile]
/// exists and assigns any legacy records (`profileUid == ''`) to it.
class ProfileMigrationService {
  /// Creates a [ProfileMigrationService].
  const ProfileMigrationService({
    required Store store,
    required ProfileRepository profileRepository,
    required ProfileScope profileScope,
    required SharedPreferences preferences,
    required DeviceIdProvider deviceIdProvider,
  }) : _store = store,
       _profileRepository = profileRepository,
       _profileScope = profileScope,
       _preferences = preferences,
       _deviceIdProvider = deviceIdProvider;

  final Store _store;
  final ProfileRepository _profileRepository;
  final ProfileScope _profileScope;
  final SharedPreferences _preferences;
  final DeviceIdProvider _deviceIdProvider;

  /// Ensures at least one [Profile] exists and migrates legacy records.
  Future<Profile> migrateIfNeeded() async {
    var profiles = await _profileRepository.getAll();
    Profile personal;
    if (profiles.isEmpty) {
      final now = AppDateUtils.nowUtc();
      final deviceId = await _deviceIdProvider.getDeviceId();
      final currency =
          _preferences.getString('expens_manage_default_currency') ??
          _preferences.getString('default_currency') ??
          'INR';
      personal = await _profileRepository.save(
        Profile(
          uid: UuidUtils.generateV4(),
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
          version: 1,
          deviceId: deviceId,
          name: 'Personal',
          type: ProfileType.personal,
          mainCurrency: currency,
          colorValue: AppColors.seed.toARGB32(),
        ),
      );
      profiles = <Profile>[personal];
    } else {
      personal = profiles.firstWhere(
        (Profile p) => p.type == ProfileType.personal,
        orElse: () => profiles.first,
      );
    }

    final defaultUid = personal.uid;
    _store.runInTransaction(TxMode.write, () {
      _migrateBox<AccountOb>(
        _store.box<AccountOb>(),
        (AccountOb ob) => ob.profileUid.isEmpty,
        (AccountOb ob) => ob.profileUid = defaultUid,
      );
      _migrateBox<TransactionOb>(
        _store.box<TransactionOb>(),
        (TransactionOb ob) => ob.profileUid.isEmpty,
        (TransactionOb ob) => ob.profileUid = defaultUid,
      );
      _migrateBox<CategoryOb>(
        _store.box<CategoryOb>(),
        (CategoryOb ob) => ob.profileUid.isEmpty,
        (CategoryOb ob) => ob.profileUid = defaultUid,
      );
      _migrateBox<LoanOb>(
        _store.box<LoanOb>(),
        (LoanOb ob) => ob.profileUid.isEmpty,
        (LoanOb ob) => ob.profileUid = defaultUid,
      );
      _migrateBox<BudgetOb>(
        _store.box<BudgetOb>(),
        (BudgetOb ob) => ob.profileUid.isEmpty,
        (BudgetOb ob) => ob.profileUid = defaultUid,
      );
      _migrateBox<TagOb>(
        _store.box<TagOb>(),
        (TagOb ob) => ob.profileUid.isEmpty,
        (TagOb ob) => ob.profileUid = defaultUid,
      );
      _migrateBox<GoalOb>(
        _store.box<GoalOb>(),
        (GoalOb ob) => ob.profileUid.isEmpty,
        (GoalOb ob) => ob.profileUid = defaultUid,
      );
      _migrateBox<GoalContributionOb>(
        _store.box<GoalContributionOb>(),
        (GoalContributionOb ob) => ob.profileUid.isEmpty,
        (GoalContributionOb ob) => ob.profileUid = defaultUid,
      );
      _migrateBox<RecurringRuleOb>(
        _store.box<RecurringRuleOb>(),
        (RecurringRuleOb ob) => ob.profileUid.isEmpty,
        (RecurringRuleOb ob) => ob.profileUid = defaultUid,
      );
      _migrateBox<TransactionTemplateOb>(
        _store.box<TransactionTemplateOb>(),
        (TransactionTemplateOb ob) => ob.profileUid.isEmpty,
        (TransactionTemplateOb ob) => ob.profileUid = defaultUid,
      );
    });

    final savedActive = _preferences.getString('active_profile_uid');
    final active = profiles.firstWhere(
      (Profile p) => p.uid == savedActive,
      orElse: () => personal,
    );
    _profileScope.activeProfileUid = active.uid;
    await _preferences.setString('active_profile_uid', active.uid);
    return active;
  }

  void _migrateBox<T>(
    Box<T> box,
    bool Function(T item) needsMigration,
    void Function(T item) apply,
  ) {
    final all = box.getAll();
    final updated = <T>[];
    for (final item in all) {
      if (needsMigration(item)) {
        apply(item);
        updated.add(item);
      }
    }
    if (updated.isNotEmpty) {
      box.putMany(updated);
    }
  }
}
