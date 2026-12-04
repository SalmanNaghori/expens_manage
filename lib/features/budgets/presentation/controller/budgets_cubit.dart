import 'dart:async';

import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/data_refresh_notifier.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/budgets/domain/usecases/budget_usecases.dart';
import 'package:expens_manage/features/budgets/presentation/controller/budgets_state.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Manages budgets, progress calculation, and alert triggers.
class BudgetsCubit extends Cubit<BudgetsState> {
  /// Creates a [BudgetsCubit].
  BudgetsCubit({
    required GetBudgetsWithProgressUseCase getBudgetsWithProgress,
    required SaveBudgetUseCase saveBudget,
    required BudgetRepository budgetRepository,
    required CategoryRepository categoryRepository,
    DataRefreshNotifier? refreshNotifier,
    required Talker talker,
  }) : _getBudgetsWithProgress = getBudgetsWithProgress,
       _saveBudget = saveBudget,
       _budgetRepository = budgetRepository,
       _categoryRepository = categoryRepository,
       _talker = talker,
       super(const BudgetsInitial()) {
    _refreshSub = refreshNotifier?.stream.listen((_) {
      if (!isClosed) {
        load();
      }
    });
  }

  final GetBudgetsWithProgressUseCase _getBudgetsWithProgress;
  final SaveBudgetUseCase _saveBudget;
  final BudgetRepository _budgetRepository;
  final CategoryRepository _categoryRepository;
  final Talker _talker;
  StreamSubscription<void>? _refreshSub;

  @override
  Future<void> close() async {
    await _refreshSub?.cancel();
    return super.close();
  }

  DateTime _selectedMonthUtc = _currentMonthUtc();

  static DateTime _currentMonthUtc() {
    final now = DateTime.now().toUtc();
    return DateTime.utc(now.year, now.month, now.day, 12);
  }

  /// Loads all budgets with period progress for [referenceDateUtc] (or the
  /// currently selected month).
  Future<void> load({DateTime? referenceDateUtc}) async {
    if (referenceDateUtc != null) {
      _selectedMonthUtc = referenceDateUtc;
    }
    emit(const BudgetsLoading());
    try {
      final budgets = await _getBudgetsWithProgress(
        referenceDateUtc: _selectedMonthUtc,
      );
      final categories = (await _categoryRepository.getAll())
          .where((Category c) => c.type == CategoryType.expense)
          .toList();
      if (isClosed) {
        return;
      }
      _talker.info('Loaded budgets count=${budgets.length}');
      emit(
        BudgetsSuccess(
          budgets: budgets,
          categories: categories,
          selectedMonthUtc: _selectedMonthUtc,
        ),
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'BudgetsCubit.load');
      if (!isClosed) {
        emit(BudgetsError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'BudgetsCubit.load');
      if (!isClosed) {
        emit(const BudgetsError('Unable to load budgets.'));
      }
    }
  }

  /// Shifts the active month by [deltaMonths] (e.g. `-1` or `+1`) and reloads.
  Future<void> changeMonth(int deltaMonths) async {
    final next = DateTime.utc(
      _selectedMonthUtc.year,
      _selectedMonthUtc.month + deltaMonths,
      15,
    );
    await load(referenceDateUtc: next);
  }

  /// Creates or updates a budget and reloads.
  Future<bool> saveBudget({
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
    try {
      final saved = await _saveBudget(
        existing: existing,
        name: name,
        categoryUid: categoryUid,
        limitMinor: limitMinor,
        period: period,
        startDateUtc: startDateUtc,
        endDateUtc: endDateUtc,
        alertThresholdPercent: alertThresholdPercent,
        rolloverEnabled: rolloverEnabled,
      );
      _talker.info('Saved budget uid=${saved.uid}');
      await load();
      return true;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'BudgetsCubit.saveBudget');
      if (!isClosed) {
        emit(BudgetsError(error.message));
      }
      return false;
    } catch (error, stack) {
      _talker.handle(error, stack, 'BudgetsCubit.saveBudget');
      if (!isClosed) {
        emit(const BudgetsError('Unable to save budget.'));
      }
      return false;
    }
  }

  /// Soft-deletes a budget by [uid].
  Future<void> deleteBudget(String uid) async {
    try {
      await _budgetRepository.delete(uid);
      _talker.info('Deleted budget uid=$uid');
      await load();
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'BudgetsCubit.deleteBudget');
      if (!isClosed) {
        emit(BudgetsError(error.message));
      }
    }
  }
}
