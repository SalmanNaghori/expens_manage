import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/backup/domain/services/backup_service.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/goals/domain/entities/goal.dart';
import 'package:expens_manage/features/goals/domain/entities/goal_contribution.dart';
import 'package:expens_manage/features/goals/domain/repositories/goal_repository.dart';
import 'package:expens_manage/features/import_export/data/services/xlsx_codec.dart';
import 'package:expens_manage/features/import_export/domain/entities/bank_profile.dart';
import 'package:expens_manage/features/import_export/domain/repositories/import_export_repository.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/profiles/domain/entities/profile.dart';
import 'package:expens_manage/features/profiles/domain/repositories/profile_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Local file-system implementation of [BackupService] supporting JSON, XLSX, and ZIP
/// full round-trip backup and restore with `schemaVersion`.
class LocalFileBackupService implements BackupService {
  /// Creates a [LocalFileBackupService].
  const LocalFileBackupService({
    required AccountRepository accountRepository,
    required TransactionRepository transactionRepository,
    required CategoryRepository categoryRepository,
    required LoanRepository loanRepository,
    LoanPaymentRepository? loanPaymentRepository,
    required BudgetRepository budgetRepository,
    required BankProfileRepository bankProfileRepository,
    GoalRepository? goalRepository,
    GoalContributionRepository? contributionRepository,
    ProfileRepository? profileRepository,
    ProfileScope? profileScope,
    SharedPreferences? preferences,
    required Talker talker,
  }) : _accountRepository = accountRepository,
       _transactionRepository = transactionRepository,
       _categoryRepository = categoryRepository,
       _loanRepository = loanRepository,
       _loanPaymentRepository = loanPaymentRepository,
       _budgetRepository = budgetRepository,
       _bankProfileRepository = bankProfileRepository,
       _goalRepository = goalRepository,
       _contributionRepository = contributionRepository,
       _profileRepository = profileRepository,
       _profileScope = profileScope,
       _preferences = preferences,
       _talker = talker;

  final AccountRepository _accountRepository;
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;
  final LoanRepository _loanRepository;
  final LoanPaymentRepository? _loanPaymentRepository;
  final BudgetRepository _budgetRepository;
  final BankProfileRepository _bankProfileRepository;
  final GoalRepository? _goalRepository;
  final GoalContributionRepository? _contributionRepository;
  final ProfileRepository? _profileRepository;
  final ProfileScope? _profileScope;
  final SharedPreferences? _preferences;
  final Talker _talker;

  @override
  Future<String> buildBackupJsonString({String defaultCurrency = 'USD'}) async {
    final accounts = await _accountRepository.getAll(includeArchived: true);
    final transactions = await _transactionRepository.getAll();
    final categories = await _categoryRepository.getAll();
    final loans = await _loanRepository.getAll();
    final loanPayments = <LoanPayment>[];
    if (_loanPaymentRepository != null) {
      for (final l in loans) {
        loanPayments.addAll(await _loanPaymentRepository.getByLoanUid(l.uid));
      }
    }
    final budgets = await _budgetRepository.getAll();
    final bankProfiles = await _bankProfileRepository.getAll();
    final goals = _goalRepository == null
        ? const <Goal>[]
        : await _goalRepository.getAll();
    final contributions = <GoalContribution>[];
    if (_contributionRepository != null) {
      for (final g in goals) {
        contributions.addAll(await _contributionRepository.getByGoalUid(g.uid));
      }
    }
    final profiles = _profileRepository == null
        ? const <Profile>[]
        : await _profileRepository.getAll();

    final payload = <String, Object?>{
      'schemaVersion': BackupService.currentSchemaVersion,
      'defaultCurrency': defaultCurrency,
      'exportedAtUtc': AppDateUtils.toIsoUtcString(AppDateUtils.nowUtc()),
      'profiles': profiles.map((Profile e) => e.toJson()).toList(),
      'accounts': accounts.map((Account e) => e.toJson()).toList(),
      'transactions': transactions
          .map((TransactionEntry e) => e.toJson())
          .toList(),
      'categories': categories.map((Category e) => e.toJson()).toList(),
      'loans': loans.map((Loan e) => e.toJson()).toList(),
      'loanPayments': loanPayments.map((LoanPayment e) => e.toJson()).toList(),
      'budgets': budgets.map((Budget e) => e.toJson()).toList(),
      'goals': goals.map((Goal e) => e.toJson()).toList(),
      'goalContributions': contributions
          .map((GoalContribution e) => e.toJson())
          .toList(),
      'bankProfiles': bankProfiles.map((BankProfile e) => e.toJson()).toList(),
    };
    return jsonEncode(payload);
  }

  @override
  Future<Uint8List> buildBackupXlsxBytes({
    String defaultCurrency = 'USD',
  }) async {
    final jsonString = await buildBackupJsonString(
      defaultCurrency: defaultCurrency,
    );
    final metaRows = <List<String>>[
      <String>['schemaVersion', BackupService.currentSchemaVersion.toString()],
      <String>[
        'exportedAtUtc',
        AppDateUtils.toIsoUtcString(AppDateUtils.nowUtc()),
      ],
    ];

    final payloadRows = <List<String>>[];
    const chunkSize = 16000;
    for (var i = 0; i < jsonString.length; i += chunkSize) {
      final end = (i + chunkSize < jsonString.length)
          ? i + chunkSize
          : jsonString.length;
      payloadRows.add(<String>[jsonString.substring(i, end)]);
    }

    return XlsxCodec.encodeSheets(<String, List<List<String>>>{
      'Metadata': metaRows,
      'BackupPayload': payloadRows,
    });
  }

  @override
  Future<Uint8List> buildBackupZipBytes({
    String defaultCurrency = 'USD',
  }) async {
    final jsonString = await buildBackupJsonString(
      defaultCurrency: defaultCurrency,
    );
    final jsonBytes = utf8.encode(jsonString);
    final sha256Checksum = sha256.convert(jsonBytes).toString();

    final archive = Archive();
    final manifestContent = jsonEncode(<String, Object?>{
      'manifestVersion': 1,
      'backupSchemaVersion': BackupService.currentSchemaVersion,
      'appVersion': '1.0.0+1',
      'exportedAtUtc': AppDateUtils.toIsoUtcString(AppDateUtils.nowUtc()),
      'defaultCurrency': defaultCurrency,
      'sha256Checksum': sha256Checksum,
    });

    archive.addFile(
      ArchiveFile(
        'manifest.json',
        manifestContent.length,
        utf8.encode(manifestContent),
      ),
    );
    archive.addFile(
      ArchiveFile('data/database_backup.json', jsonBytes.length, jsonBytes),
    );

    final zipEncoder = ZipEncoder();
    final zipBytes = zipEncoder.encode(archive);
    return Uint8List.fromList(zipBytes);
  }

  @override
  Future<String> exportBackupJson({String defaultCurrency = 'USD'}) async {
    try {
      final jsonString = await buildBackupJsonString(
        defaultCurrency: defaultCurrency,
      );
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = AppDateUtils.nowUtc().millisecondsSinceEpoch;
      final file = File(
        '${dir.path}${Platform.pathSeparator}expens_manage_backup_$timestamp.json',
      );
      await file.writeAsString(jsonString);
      _talker.info('Exported JSON backup');
      return file.path;
    } catch (error) {
      throw StorageException('Failed to export JSON backup.', cause: error);
    }
  }

  @override
  Future<String> exportBackupXlsx({String defaultCurrency = 'USD'}) async {
    try {
      final bytes = await buildBackupXlsxBytes(
        defaultCurrency: defaultCurrency,
      );
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = AppDateUtils.nowUtc().millisecondsSinceEpoch;
      final file = File(
        '${dir.path}${Platform.pathSeparator}expens_manage_backup_$timestamp.xlsx',
      );
      await file.writeAsBytes(bytes);
      _talker.info('Exported XLSX backup');
      return file.path;
    } catch (error) {
      throw StorageException('Failed to export XLSX backup.', cause: error);
    }
  }

  @override
  Future<String> exportBackupZip({String defaultCurrency = 'USD'}) async {
    try {
      final bytes = await buildBackupZipBytes(defaultCurrency: defaultCurrency);
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = AppDateUtils.nowUtc().millisecondsSinceEpoch;
      final file = File(
        '${dir.path}${Platform.pathSeparator}finance_backup_$timestamp.zip',
      );
      await file.writeAsBytes(bytes);
      _talker.info('Exported ZIP archive backup');
      return file.path;
    } catch (error) {
      throw StorageException('Failed to export ZIP backup.', cause: error);
    }
  }

  @override
  Future<void> restoreBackupJson(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw const NotFoundException('Backup file does not exist.');
      }
      final raw = await file.readAsString();
      await restoreBackupFromJsonString(raw);
    } on AppException {
      rethrow;
    } catch (error) {
      throw StorageException('Failed to restore backup.', cause: error);
    }
  }

  @override
  Future<void> restoreBackupFromJsonString(
    String jsonContent, {
    String fallbackCurrency = 'USD',
  }) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonContent);
    } catch (error) {
      throw ParseException('Invalid backup JSON.', cause: error);
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ParseException('Invalid backup JSON root.');
    }

    final version = decoded['schemaVersion'];
    if (version is! int || version < 1) {
      throw const ParseException('Missing or invalid backup schemaVersion.');
    }

    final backupCurrency =
        (decoded['defaultCurrency'] as String?) ?? fallbackCurrency;
    final fallbackProfileUid = _profileScope?.activeProfileUid ?? '';

    if (_preferences != null && backupCurrency.isNotEmpty) {
      await _preferences.setString(
        'expens_manage_default_currency',
        backupCurrency,
      );
    }

    final profilesRaw = _listOfMaps(decoded['profiles']);
    final accountsRaw = _listOfMaps(decoded['accounts']);
    final categoriesRaw = _listOfMaps(decoded['categories']);
    final transactionsRaw = _listOfMaps(decoded['transactions']);
    final loansRaw = _listOfMaps(decoded['loans']);
    final loanPaymentsRaw = _listOfMaps(decoded['loanPayments']);
    final budgetsRaw = _listOfMaps(decoded['budgets']);
    final goalsRaw = _listOfMaps(decoded['goals']);
    final contributionsRaw = _listOfMaps(
      decoded['goalContributions'] ?? decoded['contributions'],
    );
    final bankProfilesRaw = _listOfMaps(decoded['bankProfiles']);

    if (_profileRepository != null) {
      for (final map in profilesRaw) {
        await _profileRepository.save(_profileFromJson(map));
      }
    }
    for (final map in accountsRaw) {
      await _accountRepository.save(
        _accountFromJson(
          map,
          fallbackCurrency: backupCurrency,
          fallbackProfileUid: fallbackProfileUid,
        ),
      );
    }
    for (final map in categoriesRaw) {
      await _categoryRepository.save(
        _categoryFromJson(map, fallbackProfileUid: fallbackProfileUid),
      );
    }
    for (final map in transactionsRaw) {
      await _transactionRepository.save(
        _transactionFromJson(map, fallbackProfileUid: fallbackProfileUid),
      );
    }
    for (final map in loansRaw) {
      await _loanRepository.save(
        _loanFromJson(map, fallbackProfileUid: fallbackProfileUid),
      );
    }
    if (_loanPaymentRepository != null) {
      for (final map in loanPaymentsRaw) {
        await _loanPaymentRepository.save(_loanPaymentFromJson(map));
      }
    }
    for (final map in budgetsRaw) {
      await _budgetRepository.save(
        _budgetFromJson(map, fallbackProfileUid: fallbackProfileUid),
      );
    }
    if (_goalRepository != null) {
      for (final map in goalsRaw) {
        await _goalRepository.save(Goal.fromJson(map));
      }
    }
    if (_contributionRepository != null) {
      for (final map in contributionsRaw) {
        await _contributionRepository.save(GoalContribution.fromJson(map));
      }
    }
    for (final map in bankProfilesRaw) {
      await _bankProfileRepository.save(_bankProfileFromJson(map));
    }

    _talker.info(
      'Restored backup schemaVersion=$version '
      'accounts=${accountsRaw.length} '
      'categories=${categoriesRaw.length} '
      'transactions=${transactionsRaw.length}',
    );
  }

  @override
  Future<void> restoreBackupFromXlsxBytes(
    Uint8List bytes, {
    String fallbackCurrency = 'USD',
  }) async {
    final rows = XlsxCodec.decodeSheet(bytes, 'BackupPayload');
    if (rows.isEmpty) {
      throw const ParseException('Missing BackupPayload sheet in XLSX backup.');
    }

    final buffer = StringBuffer();
    for (final row in rows) {
      if (row.isNotEmpty) {
        buffer.write(row.first);
      }
    }
    await restoreBackupFromJsonString(
      buffer.toString(),
      fallbackCurrency: fallbackCurrency,
    );
  }

  @override
  Future<void> restoreBackupZip(
    String filePath, {
    String fallbackCurrency = 'USD',
  }) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw const NotFoundException('Backup ZIP file does not exist.');
      }
      final bytes = await file.readAsBytes();
      final Archive archive;
      try {
        archive = ZipDecoder().decodeBytes(bytes);
      } catch (e) {
        throw ParseException('Failed to decode ZIP archive.', cause: e);
      }

      ArchiveFile? manifestFile;
      ArchiveFile? jsonFile;
      for (final f in archive) {
        // Path traversal safety check
        if (f.name.contains('..') || f.name.startsWith('/')) {
          throw const ParseException(
            'Path traversal detected in backup ZIP file entry.',
          );
        }
        if (f.name == 'manifest.json') {
          manifestFile = f;
        } else if (f.name == 'data/database_backup.json' ||
            (f.name.endsWith('.json') && f.name != 'manifest.json')) {
          jsonFile = f;
        }
      }

      if (jsonFile == null) {
        throw const ParseException(
          'Missing database backup JSON inside ZIP archive.',
        );
      }

      final jsonBytes = jsonFile.content as List<int>;
      if (manifestFile != null) {
        final manifestRaw = utf8.decode(manifestFile.content as List<int>);
        final manifest = jsonDecode(manifestRaw) as Map<String, dynamic>;
        final expectedChecksum = manifest['sha256Checksum'] as String?;
        if (expectedChecksum != null) {
          final actualChecksum = sha256.convert(jsonBytes).toString();
          if (actualChecksum != expectedChecksum) {
            throw const ParseException(
              'Backup archive SHA-256 checksum mismatch.',
            );
          }
        }
      }

      final rawJson = utf8.decode(jsonBytes);
      await restoreBackupFromJsonString(
        rawJson,
        fallbackCurrency: fallbackCurrency,
      );
    } on AppException catch (e) {
      _talker.warning('AppException in restoreBackupZip: $e');
      rethrow;
    } catch (error, stack) {
      _talker.error(
        'StorageException in restoreBackupZip: $error',
        error,
        stack,
      );
      throw StorageException('Failed to restore ZIP backup.', cause: error);
    }
  }

  List<Map<String, dynamic>> _listOfMaps(Object? value) {
    if (value is! List<dynamic>) {
      return const <Map<String, dynamic>>[];
    }
    return value.whereType<Map<String, dynamic>>().toList();
  }

  DateTime _parseUtc(Object? raw, {DateTime? fallback}) {
    if (raw is String) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) {
        return parsed.toUtc();
      }
    }
    return fallback ?? AppDateUtils.nowUtc();
  }

  DateTime? _parseNullableUtc(Object? raw) {
    if (raw is String) {
      return DateTime.tryParse(raw)?.toUtc();
    }
    return null;
  }

  Profile _profileFromJson(Map<String, dynamic> m) {
    return Profile(
      uid: m['uid'] as String,
      userId: m['userId'] as String?,
      createdAt: _parseUtc(m['createdAt']),
      updatedAt: _parseUtc(m['updatedAt']),
      deletedAt: _parseNullableUtc(m['deletedAt']),
      syncStatus: SyncStatus.fromString((m['syncStatus'] as String?) ?? ''),
      version: (m['version'] as int?) ?? 1,
      deviceId: (m['deviceId'] as String?) ?? 'restored',
      name: (m['name'] as String?) ?? 'Personal',
      type: ProfileType.fromString((m['type'] as String?) ?? ''),
      mainCurrency: (m['mainCurrency'] as String?) ?? 'USD',
      colorValue: (m['colorValue'] as int?) ?? 0xFF0F766E,
    );
  }

  Account _accountFromJson(
    Map<String, dynamic> m, {
    required String fallbackCurrency,
    String fallbackProfileUid = '',
  }) {
    return Account(
      uid: m['uid'] as String,
      userId: m['userId'] as String?,
      createdAt: _parseUtc(m['createdAt']),
      updatedAt: _parseUtc(m['updatedAt']),
      deletedAt: _parseNullableUtc(m['deletedAt']),
      syncStatus: SyncStatus.fromString((m['syncStatus'] as String?) ?? ''),
      version: (m['version'] as int?) ?? 1,
      deviceId: (m['deviceId'] as String?) ?? 'restored',
      profileUid: (m['profileUid'] as String?) ?? fallbackProfileUid,
      name: (m['name'] as String?) ?? '',
      bankName: (m['bankName'] as String?) ?? '',
      type: AccountType.fromString((m['type'] as String?) ?? ''),
      currency: (m['currency'] as String?) ?? fallbackCurrency,
      openingBalanceMinor: (m['openingBalanceMinor'] as int?) ?? 0,
      colorValue: (m['colorValue'] as int?) ?? 0xFF0F766E,
      isArchived: (m['isArchived'] as bool?) ?? false,
    );
  }

  Category _categoryFromJson(
    Map<String, dynamic> m, {
    String fallbackProfileUid = '',
  }) {
    final keywords =
        (m['keywords'] as List<dynamic>?)
            ?.map((dynamic e) => e.toString())
            .toList() ??
        const <String>[];
    return Category(
      uid: m['uid'] as String,
      userId: m['userId'] as String?,
      createdAt: _parseUtc(m['createdAt']),
      updatedAt: _parseUtc(m['updatedAt']),
      deletedAt: _parseNullableUtc(m['deletedAt']),
      syncStatus: SyncStatus.fromString((m['syncStatus'] as String?) ?? ''),
      version: (m['version'] as int?) ?? 1,
      deviceId: (m['deviceId'] as String?) ?? 'restored',
      profileUid: (m['profileUid'] as String?) ?? fallbackProfileUid,
      parentUid: m['parentUid'] as String?,
      name: (m['name'] as String?) ?? '',
      type: CategoryType.fromString((m['type'] as String?) ?? ''),
      iconName: (m['iconName'] as String?) ?? 'category',
      colorValue: (m['colorValue'] as int?) ?? 0xFF0F766E,
      isDefault: (m['isDefault'] as bool?) ?? false,
      keywords: keywords,
    );
  }

  TransactionEntry _transactionFromJson(
    Map<String, dynamic> m, {
    String fallbackProfileUid = '',
  }) {
    return TransactionEntry(
      uid: m['uid'] as String,
      userId: m['userId'] as String?,
      createdAt: _parseUtc(m['createdAt']),
      updatedAt: _parseUtc(m['updatedAt']),
      deletedAt: _parseNullableUtc(m['deletedAt']),
      syncStatus: SyncStatus.fromString((m['syncStatus'] as String?) ?? ''),
      version: (m['version'] as int?) ?? 1,
      deviceId: (m['deviceId'] as String?) ?? 'restored',
      profileUid: (m['profileUid'] as String?) ?? fallbackProfileUid,
      accountUid: (m['accountUid'] as String?) ?? '',
      toAccountUid: m['toAccountUid'] as String?,
      categoryUid: (m['categoryUid'] as String?) ?? '',
      type: TransactionType.fromString((m['type'] as String?) ?? ''),
      amountMinor: (m['amountMinor'] as int?) ?? 0,
      payee: (m['payee'] as String?) ?? '',
      note: (m['note'] as String?) ?? '',
      dateUtc: _parseUtc(m['dateUtc']),
      dedupeHash: m['dedupeHash'] as String?,
      importBatchUid: m['importBatchUid'] as String?,
      transferPairUid: m['transferPairUid'] as String?,
    );
  }

  Loan _loanFromJson(Map<String, dynamic> m, {String fallbackProfileUid = ''}) {
    return Loan(
      uid: m['uid'] as String,
      userId: m['userId'] as String?,
      createdAt: _parseUtc(m['createdAt']),
      updatedAt: _parseUtc(m['updatedAt']),
      deletedAt: _parseNullableUtc(m['deletedAt']),
      syncStatus: SyncStatus.fromString((m['syncStatus'] as String?) ?? ''),
      version: (m['version'] as int?) ?? 1,
      deviceId: (m['deviceId'] as String?) ?? 'restored',
      profileUid: (m['profileUid'] as String?) ?? fallbackProfileUid,
      name: (m['name'] as String?) ?? '',
      direction: LoanDirection.fromString((m['direction'] as String?) ?? ''),
      principalMinor: (m['principalMinor'] as int?) ?? 0,
      interestRateBps: (m['interestRateBps'] as int?) ?? 0,
      tenureMonths: (m['tenureMonths'] as int?) ?? 1,
      emiMinor: (m['emiMinor'] as int?) ?? 0,
      startDateUtc: _parseUtc(m['startDateUtc']),
      linkedAccountUid: (m['linkedAccountUid'] as String?) ?? '',
      status: LoanStatus.fromString((m['status'] as String?) ?? ''),
    );
  }

  LoanPayment _loanPaymentFromJson(Map<String, dynamic> m) {
    return LoanPayment(
      uid: m['uid'] as String,
      userId: m['userId'] as String?,
      createdAt: _parseUtc(m['createdAt']),
      updatedAt: _parseUtc(m['updatedAt']),
      deletedAt: _parseNullableUtc(m['deletedAt']),
      syncStatus: SyncStatus.fromString((m['syncStatus'] as String?) ?? ''),
      version: (m['version'] as int?) ?? 1,
      deviceId: (m['deviceId'] as String?) ?? 'restored',
      loanUid: (m['loanUid'] as String?) ?? '',
      installmentNumber: (m['installmentNumber'] as int?) ?? 1,
      dueDateUtc: _parseUtc(m['dueDateUtc']),
      paidDateUtc: _parseNullableUtc(m['paidDateUtc']),
      totalMinor: (m['totalMinor'] as int?) ?? 0,
      principalMinor: (m['principalMinor'] as int?) ?? 0,
      interestMinor: (m['interestMinor'] as int?) ?? 0,
      linkedTransactionUid: m['linkedTransactionUid'] as String?,
      isPaid: (m['isPaid'] as bool?) ?? false,
    );
  }

  Budget _budgetFromJson(
    Map<String, dynamic> m, {
    String fallbackProfileUid = '',
  }) {
    return Budget(
      uid: m['uid'] as String,
      userId: m['userId'] as String?,
      createdAt: _parseUtc(m['createdAt']),
      updatedAt: _parseUtc(m['updatedAt']),
      deletedAt: _parseNullableUtc(m['deletedAt']),
      syncStatus: SyncStatus.fromString((m['syncStatus'] as String?) ?? ''),
      version: (m['version'] as int?) ?? 1,
      deviceId: (m['deviceId'] as String?) ?? 'restored',
      profileUid: (m['profileUid'] as String?) ?? fallbackProfileUid,
      name: (m['name'] as String?) ?? '',
      categoryUid: m['categoryUid'] as String?,
      limitMinor: (m['limitMinor'] as int?) ?? 0,
      period: BudgetPeriod.fromString((m['period'] as String?) ?? ''),
      startDateUtc: _parseUtc(m['startDateUtc']),
      endDateUtc: _parseNullableUtc(m['endDateUtc']),
      alertThresholdPercent: (m['alertThresholdPercent'] as int?) ?? 80,
      rolloverEnabled: (m['rolloverEnabled'] as bool?) ?? false,
    );
  }

  BankProfile _bankProfileFromJson(Map<String, dynamic> m) {
    return BankProfile(
      uid: m['uid'] as String,
      userId: m['userId'] as String?,
      createdAt: _parseUtc(m['createdAt']),
      updatedAt: _parseUtc(m['updatedAt']),
      deletedAt: _parseNullableUtc(m['deletedAt']),
      syncStatus: SyncStatus.fromString((m['syncStatus'] as String?) ?? ''),
      version: (m['version'] as int?) ?? 1,
      deviceId: (m['deviceId'] as String?) ?? 'restored',
      name: (m['name'] as String?) ?? '',
      dateColumn: (m['dateColumn'] as int?) ?? 0,
      narrationColumn: (m['narrationColumn'] as int?) ?? 1,
      debitColumn: m['debitColumn'] as int?,
      creditColumn: m['creditColumn'] as int?,
      amountColumn: m['amountColumn'] as int?,
      balanceColumn: m['balanceColumn'] as int?,
      dateFormat: (m['dateFormat'] as String?) ?? 'dd/MM/yyyy',
      skipHeaderRows: (m['skipHeaderRows'] as int?) ?? 1,
      delimiter: (m['delimiter'] as String?) ?? ',',
    );
  }
}
