import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/notifications/notification_service.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_calculator.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';

/// Loads all budgets with their current period progress and triggers alert
/// notifications when a budget crosses its configured threshold.
class GetBudgetsWithProgressUseCase {
  /// Creates a [GetBudgetsWithProgressUseCase].
  const GetBudgetsWithProgressUseCase({
    required BudgetRepository budgetRepository,
    required TransactionRepository transactionRepository,
    required NotificationService notificationService,
  }) : _budgetRepository = budgetRepository,
       _transactionRepository = transactionRepository,
       _notificationService = notificationService;

  final BudgetRepository _budgetRepository;
  final TransactionRepository _transactionRepository;
  final NotificationService _notificationService;

  /// Evaluates all budgets as of [referenceDateUtc] (defaults to now UTC).
  Future<List<BudgetProgress>> call({DateTime? referenceDateUtc}) async {
    final now = referenceDateUtc ?? AppDateUtils.nowUtc();
    final budgets = await _budgetRepository.getAll();
    final transactions = await _transactionRepository.getAll();

    final results = <BudgetProgress>[];
    for (final budget in budgets) {
      final progress = BudgetCalculator.evaluate(
        budget: budget,
        transactions: transactions,
        referenceDateUtc: now,
      );
      if (progress.usedPercent >= budget.alertThresholdPercent) {
        await _notificationService.showBudgetAlert(
          budgetUid: budget.uid,
          budgetName: budget.name,
          usedPercent: progress.usedPercent,
        );
      }
      results.add(progress);
    }
    return results;
  }
}

/// Validates and saves a [Budget].
class SaveBudgetUseCase {
  /// Creates a [SaveBudgetUseCase].
  const SaveBudgetUseCase({
    required BudgetRepository budgetRepository,
    required DeviceIdProvider deviceIdProvider,
  }) : _budgetRepository = budgetRepository,
       _deviceIdProvider = deviceIdProvider;

  final BudgetRepository _budgetRepository;
  final DeviceIdProvider _deviceIdProvider;

  /// Creates or updates a budget.
  Future<Budget> call({
    Budget? existing,
    required String name,
    String? categoryUid,
    required int limitMinor,
    required BudgetPeriod period,
    required DateTime startDateUtc,
    DateTime? endDateUtc,
    int alertThresholdPercent = 80,
    bool rolloverEnabled = false,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationException('Budget name is required.');
    }
    if (limitMinor <= 0) {
      throw const ValidationException(
        'Budget limit must be greater than zero.',
      );
    }
    if (alertThresholdPercent < 1 || alertThresholdPercent > 100) {
      throw const ValidationException(
        'Alert threshold must be between 1% and 100%.',
      );
    }

    final now = AppDateUtils.nowUtc();
    final deviceId = await _deviceIdProvider.getDeviceId();

    final budget = existing == null
        ? Budget(
            uid: UuidUtils.generateV4(),
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: deviceId,
            name: trimmedName,
            categoryUid: categoryUid,
            limitMinor: limitMinor,
            period: period,
            startDateUtc: AppDateUtils.startOfDayUtc(startDateUtc),
            endDateUtc: endDateUtc == null
                ? null
                : AppDateUtils.endOfDayUtc(endDateUtc),
            alertThresholdPercent: alertThresholdPercent,
            rolloverEnabled: rolloverEnabled,
          )
        : existing.copyWith(
            name: trimmedName,
            categoryUid: categoryUid,
            limitMinor: limitMinor,
            period: period,
            startDateUtc: AppDateUtils.startOfDayUtc(startDateUtc),
            endDateUtc: endDateUtc == null
                ? null
                : AppDateUtils.endOfDayUtc(endDateUtc),
            alertThresholdPercent: alertThresholdPercent,
            rolloverEnabled: rolloverEnabled,
          );

    return _budgetRepository.save(budget);
  }
}
