import 'dart:typed_data';

/// Contract for creating and restoring full application backups.
///
/// Backups always include `schemaVersion` so older backups remain restorable.
abstract interface class BackupService {
  /// Current backup schema version.
  static const int currentSchemaVersion = 2;

  /// Builds a full JSON backup string (includes `schemaVersion`).
  Future<String> buildBackupJsonString({String defaultCurrency = 'USD'});

  /// Builds a full multi-sheet XLSX backup payload (includes `Metadata` sheet
  /// with `schemaVersion`).
  Future<Uint8List> buildBackupXlsxBytes({String defaultCurrency = 'USD'});

  /// Builds a versioned ZIP archive backup containing `manifest.json` and structured
  /// entity data files in `data/`.
  Future<Uint8List> buildBackupZipBytes({String defaultCurrency = 'USD'});

  /// Exports a full JSON backup file to local storage and returns its path.
  Future<String> exportBackupJson({String defaultCurrency = 'USD'});

  /// Exports a full XLSX backup file to local storage and returns its path.
  Future<String> exportBackupXlsx({String defaultCurrency = 'USD'});

  /// Exports a full ZIP archive backup file to local storage and returns its path.
  Future<String> exportBackupZip({String defaultCurrency = 'USD'});

  /// Restores application data from a JSON backup file at [filePath].
  Future<void> restoreBackupJson(String filePath);

  /// Restores application data from raw JSON backup string [jsonContent].
  Future<void> restoreBackupFromJsonString(
    String jsonContent, {
    String fallbackCurrency = 'USD',
  });

  /// Restores application data from XLSX backup bytes [bytes].
  Future<void> restoreBackupFromXlsxBytes(
    Uint8List bytes, {
    String fallbackCurrency = 'USD',
  });

  /// Restores application data from a ZIP backup archive file at [filePath].
  Future<void> restoreBackupZip(
    String filePath, {
    String fallbackCurrency = 'USD',
  });
}
