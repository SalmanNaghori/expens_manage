import 'package:expens_manage/core/bootstrap/app_initializer.dart';
import 'package:expens_manage/core/data/objectbox_store.dart';
import 'package:expens_manage/core/logging/talker_setup.dart';
import 'package:expens_manage/core/notifications/notification_service.dart';
import 'package:expens_manage/core/sync/data_refresh_notifier.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/features/accounts/data/data_sources/account_local_data_source.dart';
import 'package:expens_manage/features/accounts/data/models/account_ob.dart';
import 'package:expens_manage/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:expens_manage/features/accounts/data/services/account_seeder.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/accounts/domain/usecases/save_account_usecase.dart';
import 'package:expens_manage/features/accounts/presentation/controller/accounts_cubit.dart';
import 'package:expens_manage/features/auth/data/repositories/local_guest_auth_repository.dart';
import 'package:expens_manage/features/auth/domain/repositories/auth_repository.dart';
import 'package:expens_manage/features/backup/data/services/local_file_backup_service.dart';
import 'package:expens_manage/features/backup/domain/services/backup_service.dart';
import 'package:expens_manage/features/budgets/data/data_sources/budget_local_data_source.dart';
import 'package:expens_manage/features/budgets/data/models/budget_ob.dart';
import 'package:expens_manage/features/budgets/data/repositories/budget_repository_impl.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_usecases.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_cubit.dart';
import 'package:expens_manage/features/categories/data/data_sources/category_local_data_source.dart';
import 'package:expens_manage/features/categories/data/models/category_ob.dart';
import 'package:expens_manage/features/categories/data/repositories/category_repository_impl.dart';
import 'package:expens_manage/features/categories/data/services/category_seeder.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_cubit.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_cubit.dart';
import 'package:expens_manage/features/goals/data/data_sources/goal_local_data_source.dart';
import 'package:expens_manage/features/goals/data/models/goal_contribution_ob.dart';
import 'package:expens_manage/features/goals/data/models/goal_ob.dart';
import 'package:expens_manage/features/goals/data/repositories/goal_repository_impl.dart';
import 'package:expens_manage/features/goals/domain/repositories/goal_repository.dart';
import 'package:expens_manage/features/goals/domain/usecases/goal_usecases.dart';
import 'package:expens_manage/features/goals/presentation/controller/goals_cubit.dart';
import 'package:expens_manage/features/import_export/data/data_sources/import_export_local_data_source.dart';
import 'package:expens_manage/features/import_export/data/models/bank_profile_ob.dart';
import 'package:expens_manage/features/import_export/data/models/import_batch_ob.dart';
import 'package:expens_manage/features/import_export/data/repositories/import_export_repository_impl.dart';
import 'package:expens_manage/features/import_export/data/services/export/export_service.dart';
import 'package:expens_manage/features/import_export/data/services/import/bank_profile_mapper.dart';
import 'package:expens_manage/features/import_export/data/services/import/csv_parser.dart';
import 'package:expens_manage/features/import_export/data/services/import/pdf_parser.dart';
import 'package:expens_manage/features/import_export/data/services/import/xlsx_parser.dart';
import 'package:expens_manage/features/import_export/domain/repositories/import_export_repository.dart';
import 'package:expens_manage/features/import_export/domain/usecases/import_export_usecases.dart';
import 'package:expens_manage/features/import_export/presentation/controller/import_export_cubit.dart';
import 'package:expens_manage/features/loans/data/data_sources/loan_local_data_source.dart';
import 'package:expens_manage/features/loans/data/models/loan_ob.dart';
import 'package:expens_manage/features/loans/data/models/loan_payment_ob.dart';
import 'package:expens_manage/features/loans/data/repositories/loan_repository_impl.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:expens_manage/features/notifications/domain/repositories/notification_repository.dart';
import 'package:expens_manage/features/notifications/presentation/controller/notification_cubit.dart';
import 'package:expens_manage/features/onboarding/presentation/controller/onboarding_cubit.dart';
import 'package:expens_manage/features/permissions/data/repositories/permission_preferences_repository.dart';
import 'package:expens_manage/features/permissions/data/services/platform_permission_service.dart';
import 'package:expens_manage/features/permissions/domain/services/permission_service.dart';
import 'package:expens_manage/features/permissions/presentation/controller/permission_cubit.dart';
import 'package:expens_manage/features/profiles/data/models/profile_ob.dart';
import 'package:expens_manage/features/profiles/data/repositories/profile_local_repository.dart';
import 'package:expens_manage/features/profiles/data/services/profile_migration_service.dart';
import 'package:expens_manage/features/profiles/domain/repositories/profile_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_file_service.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_report_service.dart';
import 'package:expens_manage/features/reports/domain/usecases/build_pdf_report_data_usecase.dart';
import 'package:expens_manage/features/reports/presentation/controller/pdf_export_cubit.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/settings/presentation/controller/settings_cubit.dart';
import 'package:expens_manage/features/sync/data/models/sync_queue_item_ob.dart';
import 'package:expens_manage/features/sync/data/repositories/objectbox_outbox_repository.dart';
import 'package:expens_manage/features/sync/domain/repositories/outbox_repository.dart';
import 'package:expens_manage/features/transactions/data/data_sources/transaction_local_data_source.dart';
import 'package:expens_manage/features/transactions/data/models/transaction_ob.dart';
import 'package:expens_manage/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:expens_manage/features/transactions/domain/usecases/delete_and_bulk_transaction_usecases.dart';
import 'package:expens_manage/features/transactions/domain/usecases/save_transaction_usecase.dart';
import 'package:expens_manage/features/transactions/presentation/controller/transactions_cubit.dart';
import 'package:expens_manage/features/trash/data/services/trash_service.dart';
import 'package:expens_manage/features/trash/presentation/controller/trash_cubit.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Global service locator instance.
///
/// Only composition roots (bootstrap, route wrappers) may resolve from [sl].
final GetIt sl = GetIt.instance;

/// Registers all core services, data sources, repositories, and seeders.
Future<void> configureDependencies({Talker? talker}) async {
  if (sl.isRegistered<Talker>()) {
    return;
  }

  final activeTalker = talker ?? TalkerSetup.createTalker();
  sl.registerSingleton<Talker>(activeTalker);

  final preferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(preferences);

  sl.registerLazySingleton<DeviceIdProvider>(
    () => SharedPreferencesDeviceIdProvider(sl<SharedPreferences>()),
  );

  final objectBoxStore = await ObjectBoxStore.create();
  sl.registerSingleton<ObjectBoxStore>(objectBoxStore);

  final store = objectBoxStore.store;

  sl.registerSingleton<ProfileScope>(ProfileScope());

  // Outbox
  sl.registerLazySingleton<OutboxRepository>(
    () => ObjectBoxOutboxRepository(store.box<SyncQueueItemOb>()),
  );

  // Local data sources
  sl.registerLazySingleton<AccountLocalDataSource>(
    () => ObjectBoxAccountLocalDataSource(store.box<AccountOb>()),
  );
  sl.registerLazySingleton<TransactionLocalDataSource>(
    () => ObjectBoxTransactionLocalDataSource(store.box<TransactionOb>()),
  );
  sl.registerLazySingleton<CategoryLocalDataSource>(
    () => ObjectBoxCategoryLocalDataSource(store.box<CategoryOb>()),
  );
  sl.registerLazySingleton<LoanLocalDataSource>(
    () => ObjectBoxLoanLocalDataSource(
      loanBox: store.box<LoanOb>(),
      paymentBox: store.box<LoanPaymentOb>(),
    ),
  );
  sl.registerLazySingleton<BudgetLocalDataSource>(
    () => ObjectBoxBudgetLocalDataSource(store.box<BudgetOb>()),
  );
  sl.registerLazySingleton<GoalLocalDataSource>(
    () => ObjectBoxGoalLocalDataSource(store.box<GoalOb>()),
  );
  sl.registerLazySingleton<GoalContributionLocalDataSource>(
    () => ObjectBoxGoalContributionLocalDataSource(
      store.box<GoalContributionOb>(),
    ),
  );
  sl.registerLazySingleton<ImportExportLocalDataSource>(
    () => ObjectBoxImportExportLocalDataSource(
      batchBox: store.box<ImportBatchOb>(),
      profileBox: store.box<BankProfileOb>(),
    ),
  );

  // Repositories (registered behind abstract interfaces)
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileLocalRepository(
      box: store.box<ProfileOb>(),
      outboxRepository: sl<OutboxRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<AccountRepository>(
    () => AccountRepositoryImpl(
      localDataSource: sl<AccountLocalDataSource>(),
      profileScope: sl<ProfileScope>(),
      outboxRepository: sl<OutboxRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(
      localDataSource: sl<TransactionLocalDataSource>(),
      profileScope: sl<ProfileScope>(),
      outboxRepository: sl<OutboxRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(
      localDataSource: sl<CategoryLocalDataSource>(),
      profileScope: sl<ProfileScope>(),
      outboxRepository: sl<OutboxRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<LoanRepository>(
    () => LoanRepositoryImpl(
      localDataSource: sl<LoanLocalDataSource>(),
      profileScope: sl<ProfileScope>(),
      outboxRepository: sl<OutboxRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<LoanPaymentRepository>(
    () => LoanPaymentRepositoryImpl(
      localDataSource: sl<LoanLocalDataSource>(),
      outboxRepository: sl<OutboxRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<BudgetRepository>(
    () => BudgetRepositoryImpl(
      localDataSource: sl<BudgetLocalDataSource>(),
      profileScope: sl<ProfileScope>(),
      outboxRepository: sl<OutboxRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<GoalRepository>(
    () => GoalRepositoryImpl(
      localDataSource: sl<GoalLocalDataSource>(),
      profileScope: sl<ProfileScope>(),
      outboxRepository: sl<OutboxRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<GoalContributionRepository>(
    () => GoalContributionRepositoryImpl(
      localDataSource: sl<GoalContributionLocalDataSource>(),
      profileScope: sl<ProfileScope>(),
      outboxRepository: sl<OutboxRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<ImportBatchRepository>(
    () => ImportBatchRepositoryImpl(
      localDataSource: sl<ImportExportLocalDataSource>(),
      outboxRepository: sl<OutboxRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<BankProfileRepository>(
    () => BankProfileRepositoryImpl(
      localDataSource: sl<ImportExportLocalDataSource>(),
      outboxRepository: sl<OutboxRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );

  // Auth & Backup (v1 local implementations behind interfaces)
  sl.registerLazySingleton<AuthRepository>(
    () => const LocalGuestAuthRepository(),
  );
  sl.registerLazySingleton<BackupService>(
    () => LocalFileBackupService(
      accountRepository: sl<AccountRepository>(),
      transactionRepository: sl<TransactionRepository>(),
      categoryRepository: sl<CategoryRepository>(),
      loanRepository: sl<LoanRepository>(),
      loanPaymentRepository: sl<LoanPaymentRepository>(),
      budgetRepository: sl<BudgetRepository>(),
      bankProfileRepository: sl<BankProfileRepository>(),
      goalRepository: sl<GoalRepository>(),
      contributionRepository: sl<GoalContributionRepository>(),
      profileRepository: sl<ProfileRepository>(),
      profileScope: sl<ProfileScope>(),
      preferences: sl<SharedPreferences>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerLazySingleton<ProfileMigrationService>(
    () => ProfileMigrationService(
      store: store,
      profileRepository: sl<ProfileRepository>(),
      profileScope: sl<ProfileScope>(),
      preferences: sl<SharedPreferences>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<TrashService>(
    () => TrashService(
      store: store,
      accountRepository: sl<AccountRepository>(),
      transactionRepository: sl<TransactionRepository>(),
      loanRepository: sl<LoanRepository>(),
      budgetRepository: sl<BudgetRepository>(),
      categoryRepository: sl<CategoryRepository>(),
    ),
  );

  // Seeders
  sl.registerLazySingleton<AccountSeeder>(
    () => AccountSeeder(
      accountRepository: sl<AccountRepository>(),
      preferences: sl<SharedPreferences>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerLazySingleton<CategorySeeder>(
    () => CategorySeeder(
      categoryRepository: sl<CategoryRepository>(),
      preferences: sl<SharedPreferences>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
      talker: sl<Talker>(),
    ),
  );

  // Notifications & Permissions
  sl.registerLazySingleton<FlutterLocalNotificationsPlugin>(
    FlutterLocalNotificationsPlugin.new,
  );
  sl.registerLazySingleton<NotificationService>(
    () => FlutterLocalNotificationsService(
      plugin: sl<FlutterLocalNotificationsPlugin>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(
      preferences: sl<SharedPreferences>(),
      profileScope: sl<ProfileScope>(),
    ),
  );
  sl.registerLazySingleton<PermissionPreferencesRepository>(
    () => PermissionPreferencesRepository(sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<PermissionService>(
    () => PlatformPermissionService(
      notificationsPlugin: sl<FlutterLocalNotificationsPlugin>(),
      preferences: sl<SharedPreferences>(),
      talker: sl<Talker>(),
    ),
  );

  // Use cases
  sl.registerLazySingleton<GetAccountsWithBalancesUseCase>(
    () => GetAccountsWithBalancesUseCase(
      accountRepository: sl<AccountRepository>(),
      transactionRepository: sl<TransactionRepository>(),
    ),
  );
  sl.registerLazySingleton<SaveAccountUseCase>(
    () => SaveAccountUseCase(
      accountRepository: sl<AccountRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<ArchiveAccountUseCase>(
    () => ArchiveAccountUseCase(sl<AccountRepository>()),
  );
  sl.registerLazySingleton<SaveTransactionUseCase>(
    () => SaveTransactionUseCase(
      transactionRepository: sl<TransactionRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<DeleteTransactionUseCase>(
    () => DeleteTransactionUseCase(sl<TransactionRepository>()),
  );
  sl.registerLazySingleton<RestoreTransactionUseCase>(
    () => RestoreTransactionUseCase(sl<TransactionRepository>()),
  );
  sl.registerLazySingleton<BulkTransactionsUseCase>(
    () => BulkTransactionsUseCase(sl<TransactionRepository>()),
  );
  sl.registerLazySingleton<CommitImportBatchUseCase>(
    () => CommitImportBatchUseCase(
      transactionRepository: sl<TransactionRepository>(),
      importBatchRepository: sl<ImportBatchRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<UndoImportBatchUseCase>(
    () => UndoImportBatchUseCase(
      transactionRepository: sl<TransactionRepository>(),
      importBatchRepository: sl<ImportBatchRepository>(),
    ),
  );
  sl.registerLazySingleton<GetLoansWithSummaryUseCase>(
    () => GetLoansWithSummaryUseCase(
      loanRepository: sl<LoanRepository>(),
      loanPaymentRepository: sl<LoanPaymentRepository>(),
    ),
  );
  sl.registerLazySingleton<CreateLoanUseCase>(
    () => CreateLoanUseCase(
      loanRepository: sl<LoanRepository>(),
      loanPaymentRepository: sl<LoanPaymentRepository>(),
      transactionRepository: sl<TransactionRepository>(),
      categoryRepository: sl<CategoryRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
      notificationService: sl<NotificationService>(),
    ),
  );
  sl.registerLazySingleton<UpdateLoanUseCase>(
    () => UpdateLoanUseCase(
      loanRepository: sl<LoanRepository>(),
      loanPaymentRepository: sl<LoanPaymentRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
      notificationService: sl<NotificationService>(),
    ),
  );
  sl.registerLazySingleton<MarkEmiPaidUseCase>(
    () => MarkEmiPaidUseCase(
      loanRepository: sl<LoanRepository>(),
      loanPaymentRepository: sl<LoanPaymentRepository>(),
      transactionRepository: sl<TransactionRepository>(),
      categoryRepository: sl<CategoryRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
      notificationService: sl<NotificationService>(),
    ),
  );
  sl.registerLazySingleton<UnmarkEmiPaidUseCase>(
    () => UnmarkEmiPaidUseCase(
      loanRepository: sl<LoanRepository>(),
      loanPaymentRepository: sl<LoanPaymentRepository>(),
      transactionRepository: sl<TransactionRepository>(),
      notificationService: sl<NotificationService>(),
    ),
  );
  sl.registerLazySingleton<CleanPreLoanTransactionsUseCase>(
    () => CleanPreLoanTransactionsUseCase(
      loanRepository: sl<LoanRepository>(),
      loanPaymentRepository: sl<LoanPaymentRepository>(),
      transactionRepository: sl<TransactionRepository>(),
    ),
  );
  sl.registerLazySingleton<GetBudgetsWithProgressUseCase>(
    () => GetBudgetsWithProgressUseCase(
      budgetRepository: sl<BudgetRepository>(),
      transactionRepository: sl<TransactionRepository>(),
      notificationService: sl<NotificationService>(),
    ),
  );
  sl.registerLazySingleton<SaveBudgetUseCase>(
    () => SaveBudgetUseCase(
      budgetRepository: sl<BudgetRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<GetGoalsWithProgressUseCase>(
    () => GetGoalsWithProgressUseCase(
      goalRepository: sl<GoalRepository>(),
      contributionRepository: sl<GoalContributionRepository>(),
    ),
  );
  sl.registerLazySingleton<SaveGoalUseCase>(
    () => SaveGoalUseCase(
      goalRepository: sl<GoalRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerLazySingleton<AddGoalContributionUseCase>(
    () => AddGoalContributionUseCase(
      goalRepository: sl<GoalRepository>(),
      contributionRepository: sl<GoalContributionRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );

  // Import / Export services
  sl.registerLazySingleton<StatementCsvParser>(
    () => const StatementCsvParser(),
  );
  sl.registerLazySingleton<StatementXlsxParser>(
    () => const StatementXlsxParser(),
  );
  sl.registerLazySingleton<StatementPdfParser>(
    () => const StatementPdfParser(),
  );
  sl.registerLazySingleton<BankProfileMapper>(() => const BankProfileMapper());
  sl.registerLazySingleton<ExportService>(() => const ExportService());

  // Cubits
  sl.registerFactory<AccountsCubit>(
    () => AccountsCubit(
      getAccountsWithBalances: sl<GetAccountsWithBalancesUseCase>(),
      saveAccount: sl<SaveAccountUseCase>(),
      archiveAccount: sl<ArchiveAccountUseCase>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerFactory<CategoriesCubit>(
    () => CategoriesCubit(
      categoryRepository: sl<CategoryRepository>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerFactory<TransactionsCubit>(
    () => TransactionsCubit(
      transactionRepository: sl<TransactionRepository>(),
      accountRepository: sl<AccountRepository>(),
      categoryRepository: sl<CategoryRepository>(),
      saveTransaction: sl<SaveTransactionUseCase>(),
      deleteTransaction: sl<DeleteTransactionUseCase>(),
      restoreTransaction: sl<RestoreTransactionUseCase>(),
      bulkTransactions: sl<BulkTransactionsUseCase>(),
      refreshNotifier: sl<DataRefreshNotifier>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerFactory<ImportExportCubit>(
    () => ImportExportCubit(
      accountRepository: sl<AccountRepository>(),
      categoryRepository: sl<CategoryRepository>(),
      transactionRepository: sl<TransactionRepository>(),
      loanRepository: sl<LoanRepository>(),
      budgetRepository: sl<BudgetRepository>(),
      bankProfileRepository: sl<BankProfileRepository>(),
      csvParser: sl<StatementCsvParser>(),
      xlsxParser: sl<StatementXlsxParser>(),
      pdfParser: sl<StatementPdfParser>(),
      mapper: sl<BankProfileMapper>(),
      commitImportBatch: sl<CommitImportBatchUseCase>(),
      undoImportBatch: sl<UndoImportBatchUseCase>(),
      exportService: sl<ExportService>(),
      backupService: sl<BackupService>(),
      currencyCubit: sl<CurrencyCubit>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerFactory<LoansCubit>(
    () => LoansCubit(
      getLoansWithSummary: sl<GetLoansWithSummaryUseCase>(),
      createLoan: sl<CreateLoanUseCase>(),
      updateLoan: sl<UpdateLoanUseCase>(),
      markEmiPaid: sl<MarkEmiPaidUseCase>(),
      unmarkEmiPaid: sl<UnmarkEmiPaidUseCase>(),
      loanRepository: sl<LoanRepository>(),
      accountRepository: sl<AccountRepository>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerFactory<GoalsCubit>(
    () => GoalsCubit(
      getGoalsWithProgress: sl<GetGoalsWithProgressUseCase>(),
      saveGoal: sl<SaveGoalUseCase>(),
      addContribution: sl<AddGoalContributionUseCase>(),
      goalRepository: sl<GoalRepository>(),
      accountRepository: sl<AccountRepository>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerFactory<BudgetsCubit>(
    () => BudgetsCubit(
      getBudgetsWithProgress: sl<GetBudgetsWithProgressUseCase>(),
      saveBudget: sl<SaveBudgetUseCase>(),
      budgetRepository: sl<BudgetRepository>(),
      categoryRepository: sl<CategoryRepository>(),
      refreshNotifier: sl<DataRefreshNotifier>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerLazySingleton<PdfReportService>(PdfReportService.new);
  sl.registerLazySingleton<PdfFileService>(PdfFileService.new);
  sl.registerLazySingleton<BuildPdfReportDataUseCase>(
    () => BuildPdfReportDataUseCase(
      transactionRepository: sl<TransactionRepository>(),
      getAccountsWithBalances: sl<GetAccountsWithBalancesUseCase>(),
      categoryRepository: sl<CategoryRepository>(),
      budgetRepository: sl<BudgetRepository>(),
      getLoansWithSummary: sl<GetLoansWithSummaryUseCase>(),
      currencyCubit: sl<CurrencyCubit>(),
    ),
  );
  sl.registerFactory<PdfExportCubit>(
    () => PdfExportCubit(
      buildReportData: sl<BuildPdfReportDataUseCase>(),
      pdfReportService: sl<PdfReportService>(),
      pdfFileService: sl<PdfFileService>(),
      accountRepository: sl<AccountRepository>(),
      categoryRepository: sl<CategoryRepository>(),
      activeProfileCubit: sl<ActiveProfileCubit>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerFactory<ReportsCubit>(
    () => ReportsCubit(
      transactionRepository: sl<TransactionRepository>(),
      getAccountsWithBalances: sl<GetAccountsWithBalancesUseCase>(),
      categoryRepository: sl<CategoryRepository>(),
      getLoansWithSummary: sl<GetLoansWithSummaryUseCase>(),
      budgetRepository: sl<BudgetRepository>(),
      exportService: sl<ExportService>(),
      currencyCubit: sl<CurrencyCubit>(),
      refreshNotifier: sl<DataRefreshNotifier>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerFactory<DashboardCubit>(
    () => DashboardCubit(
      getAccountsWithBalances: sl<GetAccountsWithBalancesUseCase>(),
      transactionRepository: sl<TransactionRepository>(),
      categoryRepository: sl<CategoryRepository>(),
      getBudgetsWithProgress: sl<GetBudgetsWithProgressUseCase>(),
      getLoansWithSummary: sl<GetLoansWithSummaryUseCase>(),
      getGoalsWithProgress: sl<GetGoalsWithProgressUseCase>(),
      refreshNotifier: sl<DataRefreshNotifier>(),
      preferences: sl<SharedPreferences>(),
      currencyCubit: sl<CurrencyCubit>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerLazySingleton<SettingsCubit>(
    () => SettingsCubit(
      preferences: sl<SharedPreferences>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerLazySingleton<CurrencyCubit>(
    () => CurrencyCubit(
      preferences: sl<SharedPreferences>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerLazySingleton<ActiveProfileCubit>(
    () => ActiveProfileCubit(
      profileRepository: sl<ProfileRepository>(),
      preferences: sl<SharedPreferences>(),
      profileScope: sl<ProfileScope>(),
      deviceIdProvider: sl<DeviceIdProvider>(),
    ),
  );
  sl.registerFactory<TrashCubit>(
    () => TrashCubit(trashService: sl<TrashService>()),
  );
  sl.registerLazySingleton<DataRefreshNotifier>(() {
    final notifier = DataRefreshNotifier();
    DataRefreshNotifier.global = notifier;
    return notifier;
  });
  sl.registerLazySingleton<PermissionCubit>(
    () => PermissionCubit(
      permissionService: sl<PermissionService>(),
      preferencesRepository: sl<PermissionPreferencesRepository>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerLazySingleton<NotificationCubit>(
    () => NotificationCubit(
      notificationRepository: sl<NotificationRepository>(),
      notificationService: sl<NotificationService>(),
      permissionCubit: sl<PermissionCubit>(),
      getLoansWithSummary: sl<GetLoansWithSummaryUseCase>(),
      refreshNotifier: sl<DataRefreshNotifier>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerFactory<OnboardingCubit>(
    () => OnboardingCubit(
      preferences: sl<SharedPreferences>(),
      profileRepository: sl<ProfileRepository>(),
      activeProfileCubit: sl<ActiveProfileCubit>(),
      accountRepository: sl<AccountRepository>(),
      currencyCubit: sl<CurrencyCubit>(),
      settingsCubit: sl<SettingsCubit>(),
      talker: sl<Talker>(),
    ),
  );
  sl.registerLazySingleton<AppInitializer>(
    () => AppInitializer(
      preferences: sl<SharedPreferences>(),
      profileMigrationService: sl<ProfileMigrationService>(),
      activeProfileCubit: sl<ActiveProfileCubit>(),
      accountSeeder: sl<AccountSeeder>(),
      categorySeeder: sl<CategorySeeder>(),
      notificationService: sl<NotificationService>(),
      permissionCubit: sl<PermissionCubit>(),
      cleanPreLoanTransactions: sl<CleanPreLoanTransactionsUseCase>(),
      talker: sl<Talker>(),
    ),
  );
}
