import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/data_refresh_notifier.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/import_export/data/services/export/export_service.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/reports/domain/usecases/reports_calculator.dart';
import 'package:expens_manage/features/reports/presentation/controller/reports_state.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Manages financial reports, date-range/account filters, and PDF/XLSX export.
class ReportsCubit extends Cubit<ReportsState> {
  /// Creates a [ReportsCubit].
  ReportsCubit({
    required TransactionRepository transactionRepository,
    required GetAccountsWithBalancesUseCase getAccountsWithBalances,
    required CategoryRepository categoryRepository,
    required GetLoansWithSummaryUseCase getLoansWithSummary,
    required BudgetRepository budgetRepository,
    required ExportService exportService,
    required CurrencyCubit currencyCubit,
    DataRefreshNotifier? refreshNotifier,
    required Talker talker,
  }) : _transactionRepository = transactionRepository,
       _getAccountsWithBalances = getAccountsWithBalances,
       _categoryRepository = categoryRepository,
       _getLoansWithSummary = getLoansWithSummary,
       _budgetRepository = budgetRepository,
       _exportService = exportService,
       _currencyCubit = currencyCubit,
       _talker = talker,
       super(const ReportsInitial()) {
    _refreshSub = refreshNotifier?.stream.listen((_) {
      if (!isClosed) {
        load();
      }
    });
  }

  final TransactionRepository _transactionRepository;
  final GetAccountsWithBalancesUseCase _getAccountsWithBalances;
  final CategoryRepository _categoryRepository;
  final GetLoansWithSummaryUseCase _getLoansWithSummary;
  final BudgetRepository _budgetRepository;
  final ExportService _exportService;
  final CurrencyCubit _currencyCubit;
  final Talker _talker;
  StreamSubscription<void>? _refreshSub;

  @override
  Future<void> close() async {
    await _refreshSub?.cancel();
    return super.close();
  }

  late DateTime _startDateUtc = _defaultStart();
  late DateTime _endDateUtc = AppDateUtils.nowUtc();
  String? _accountUid;
  Set<String> _categoryUids = const <String>{};

  static DateTime _defaultStart() {
    final now = AppDateUtils.nowUtc();
    return DateTime.utc(now.year, now.month - 5, 1);
  }

  /// Loads and aggregates all report metrics.
  Future<void> load({
    DateTime? startDateUtc,
    DateTime? endDateUtc,
    String? accountUid,
    bool clearAccount = false,
    Set<String>? categoryUids,
    bool clearCategories = false,
  }) async {
    if (startDateUtc != null) {
      _startDateUtc = startDateUtc;
    }
    if (endDateUtc != null) {
      _endDateUtc = endDateUtc;
    }
    if (clearAccount) {
      _accountUid = null;
    } else if (accountUid != null) {
      _accountUid = accountUid;
    }
    if (clearCategories) {
      _categoryUids = const <String>{};
    } else if (categoryUids != null) {
      _categoryUids = Set<String>.unmodifiable(categoryUids);
    }

    emit(const ReportsLoading());
    try {
      final transactions = await _transactionRepository.getAll();
      final accountsWithBalances = await _getAccountsWithBalances();
      final categories = await _categoryRepository.getAll();
      final loansWithSummary = await _getLoansWithSummary();
      final budgets = await _budgetRepository.getAll();
      if (isClosed) {
        return;
      }

      final currencyState = _currencyCubit.state;
      final snapshot = ReportsCalculator.build(
        transactions: transactions,
        accountsWithBalances: accountsWithBalances,
        categories: categories,
        loansWithSummary: loansWithSummary,
        budgets: budgets,
        startDateUtc: _startDateUtc,
        endDateUtc: _endDateUtc,
        accountUid: _accountUid,
        categoryUids: _categoryUids,
        targetCurrency: currencyState.defaultCurrency,
        exchangeRates: currencyState.exchangeRates,
      );

      final span = _endDateUtc.difference(_startDateUtc);
      final prevEnd = _startDateUtc.subtract(const Duration(days: 1));
      final prevStart = prevEnd.subtract(span);
      final previousSnapshot = ReportsCalculator.build(
        transactions: transactions,
        accountsWithBalances: accountsWithBalances,
        categories: categories,
        loansWithSummary: loansWithSummary,
        budgets: budgets,
        startDateUtc: prevStart,
        endDateUtc: prevEnd,
        accountUid: _accountUid,
        categoryUids: _categoryUids,
        targetCurrency: currencyState.defaultCurrency,
        exchangeRates: currencyState.exchangeRates,
      );

      _talker.info(
        'Loaded reports txCount=${snapshot.filteredTransactions.length}',
      );
      emit(
        ReportsSuccess(
          snapshot: snapshot,
          previousSnapshot: previousSnapshot,
          allAccounts: accountsWithBalances.map((e) => e.account).toList(),
          categories: categories,
          startDateUtc: _startDateUtc,
          endDateUtc: _endDateUtc,
          selectedAccountUid: _accountUid,
          selectedCategoryUids: _categoryUids,
        ),
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'ReportsCubit.load');
      if (!isClosed) {
        emit(ReportsError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'ReportsCubit.load');
      if (!isClosed) {
        emit(const ReportsError('Unable to load reports.'));
      }
    }
  }

  /// Exports the currently filtered report to `pdf` or `xlsx` and returns the
  /// temporary file path.
  Future<String?> exportReport(String format) async {
    final current = state;
    if (current is! ReportsSuccess) {
      return null;
    }

    try {
      final accountsByUid = <String, Account>{
        for (final a in current.allAccounts) a.uid: a,
      };
      final categoriesByUid = <String, Category>{
        for (final c in current.categories) c.uid: c,
      };

      final Uint8List bytes;
      if (format == 'xlsx') {
        bytes = await _exportService.exportMultiSheetXlsx(
          transactions: current.snapshot.filteredTransactions,
          accounts: current.allAccounts,
          loans: current.snapshot.loansWithSummary.map((e) => e.loan).toList(),
          budgets: current.snapshot.budgetProgress
              .map((e) => e.budget)
              .toList(),
          categoriesByUid: categoriesByUid,
        );
      } else {
        bytes = await _exportService.exportTransactionsPdf(
          transactions: current.snapshot.filteredTransactions,
          accountsByUid: accountsByUid,
          categoriesByUid: categoriesByUid,
          title: 'Expense Manager Report',
        );
      }

      final dir = await getTemporaryDirectory();
      final ts = AppDateUtils.nowUtc().millisecondsSinceEpoch;
      final file = File(
        '${dir.path}${Platform.pathSeparator}expens_manage_report_$ts.$format',
      );
      await file.writeAsBytes(bytes);
      _talker.info('Exported report format=$format');
      return file.path;
    } catch (error, stack) {
      _talker.handle(error, stack, 'ReportsCubit.exportReport');
      return null;
    }
  }
}
