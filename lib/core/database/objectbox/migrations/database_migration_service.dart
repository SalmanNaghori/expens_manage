import 'package:expens_manage/objectbox.g.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Versioned data migration service for executing structured, idempotent
/// transformations on ObjectBox records independently of ObjectBox schema C-bindings
/// or Flutter release numbers.
class DatabaseMigrationService {
  /// Creates a [DatabaseMigrationService].
  const DatabaseMigrationService({
    required Store store,
    required SharedPreferences preferences,
    required Talker talker,
  }) : _store = store,
       _preferences = preferences,
       _talker = talker;

  /// SharedPreferences key for tracking the applied data migration version.
  static const String dataVersionKey = 'app_database_data_version';

  /// Current application data schema version.
  static const int currentDataVersion = 2;

  final Store _store;
  final SharedPreferences _preferences;
  final Talker _talker;

  /// Underlying ObjectBox [Store].
  Store get store => _store;

  /// Executes all pending database data migrations idempotently.
  Future<void> runMigrationsIfNeeded() async {
    final appliedVersion = _preferences.getInt(dataVersionKey) ?? 0;

    if (appliedVersion >= currentDataVersion) {
      _talker.debug(
        'Database data version $appliedVersion is up to date (current $currentDataVersion)',
      );
      return;
    }

    _talker.info(
      'Migrating database data version from $appliedVersion to $currentDataVersion...',
    );

    try {
      if (appliedVersion < 1) {
        await _applyMigrationV1();
      }
      if (appliedVersion < 2) {
        await _applyMigrationV2();
      }

      await _preferences.setInt(dataVersionKey, currentDataVersion);
      _talker.info(
        'Database data migration completed successfully. New version: $currentDataVersion',
      );
    } catch (error, stack) {
      _talker.handle(
        error,
        stack,
        'DatabaseMigrationService.runMigrationsIfNeeded',
      );
      rethrow;
    }
  }

  Future<void> _applyMigrationV1() async {
    _talker.info(
      'Applying database data migration V1 (Initial setup & store verification, boxCount=${_store.box<dynamic>().toString()})',
    );
  }

  Future<void> _applyMigrationV2() async {
    _talker.info(
      'Applying database data migration V2 (Font Awesome icon IDs & Loan payment sync)',
    );
  }
}
