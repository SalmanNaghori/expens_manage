import 'dart:convert';

import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/theme/app_theme.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/accounts/domain/repositories/account_repository.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/budgets/domain/entities/budget.dart';
import 'package:expens_manage/features/budgets/domain/repositories/budget_repository.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/profiles/domain/entities/profile.dart';
import 'package:expens_manage/features/profiles/domain/repositories/profile_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_file_service.dart';
import 'package:expens_manage/features/reports/data/services/pdf/pdf_report_service.dart';
import 'package:expens_manage/features/reports/domain/entities/pdf_report_config.dart';
import 'package:expens_manage/features/reports/domain/usecases/build_pdf_report_data_usecase.dart';
import 'package:expens_manage/features/reports/presentation/controller/pdf_export_cubit.dart';
import 'package:expens_manage/features/reports/presentation/screens/pdf_report_export_screen.dart';
import 'package:expens_manage/features/settings/presentation/controller/currency_cubit.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:expens_manage/features/tags/domain/repositories/tag_repository.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _FakeAccountRepo implements AccountRepository {
  _FakeAccountRepo(this.items);
  final List<Account> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Account>> getAll({bool includeArchived = false}) async => items;
  @override
  Future<Account?> getByUid(String uid) async => null;
  @override
  Future<Account> save(Account account) async => account;
}

class _FakeTxRepo implements TransactionRepository {
  _FakeTxRepo(this.items);
  final List<TransactionEntry> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<TransactionEntry>> getAll() async => items;
  @override
  Future<TransactionEntry?> getByUid(String uid) async => null;
  @override
  Future<TransactionEntry> save(TransactionEntry tx) async => tx;
}

class _FakeCatRepo implements CategoryRepository {
  _FakeCatRepo(this.items);
  final List<Category> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Category>> getAll() async => items;
  @override
  Future<Category?> getByUid(String uid) async => null;
  @override
  Future<Category> save(Category category) async => category;
}

class _FakeTagRepo implements TagRepository {
  _FakeTagRepo(this.items);
  final List<Tag> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Tag>> getAll() async => items;
  @override
  Future<Tag?> getByUid(String uid) async => null;
  @override
  Future<Tag> save(Tag tag) async => tag;
}

class _FakeBudgetRepo implements BudgetRepository {
  _FakeBudgetRepo(this.items);
  final List<Budget> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Budget>> getAll() async => items;
  @override
  Future<Budget?> getByUid(String uid) async => null;
  @override
  Future<Budget> save(Budget budget) async => budget;
}

class _FakeLoanRepo implements LoanRepository {
  _FakeLoanRepo(this.items);
  final List<Loan> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Loan>> getAll() async => items;
  @override
  Future<Loan?> getByUid(String uid) async => null;
  @override
  Future<Loan> save(Loan loan) async => loan;
}

class _FakeLoanPaymentRepo implements LoanPaymentRepository {
  _FakeLoanPaymentRepo(this.items);
  final List<LoanPayment> items;
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<LoanPayment>> getByLoanUid(String loanUid) async =>
      items.where((LoanPayment p) => p.loanUid == loanUid).toList();
  @override
  Future<LoanPayment?> getByUid(String uid) async => null;
  @override
  Future<LoanPayment> save(LoanPayment payment) async => payment;
}

class _FakeProfileRepo implements ProfileRepository {
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<List<Profile>> getAll({bool includeDeleted = false}) async =>
      const <Profile>[];
  @override
  Future<Profile?> getByUid(String uid) async => null;
  @override
  Future<Profile> save(Profile profile) async => profile;
}

class _FakeDeviceIdProvider implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => 'test-device';
}

void main() {
  test(
    'BuildPdfReportDataUseCase & PdfReportService generate valid multi-page PDFs across all report types',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final talker = Talker();
      final currencyCubit = CurrencyCubit(preferences: prefs, talker: talker);

      final now = DateTime.utc(2026, 5, 15);
      final accCash = Account(
        uid: 'acc-cash',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'Cash Wallet',
        bankName: 'Wallet',
        type: AccountType.cash,
        currency: 'INR',
        openingBalanceMinor: 100000,
        colorValue: 0xFF4A9B74,
      );
      final accBank = Account(
        uid: 'acc-bank',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'HDFC Savings',
        bankName: 'HDFC',
        type: AccountType.savings,
        currency: 'INR',
        openingBalanceMinor: 200000,
        colorValue: 0xFF456A91,
      );

      final catSalary = Category(
        uid: 'cat-sal',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'Salary',
        type: CategoryType.income,
        iconName: 'payments',
        colorValue: 0xFF23865B,
      );
      final catFood = Category(
        uid: 'cat-food',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'Food & Dining Out With Friends',
        type: CategoryType.expense,
        iconName: 'restaurant',
        colorValue: 0xFFC66F5C,
      );

      final tagOffice = Tag(
        uid: 'tag-off',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'Office',
        colorValue: 0xFFC77C69,
      );

      // Include prior-month tx (for opening balance), current-month income,
      // transfer, and 120 expenses (to force multi-page table continuation).
      final txs = <TransactionEntry>[
        TransactionEntry(
          uid: 'tx-prior',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'd1',
          accountUid: 'acc-bank',
          categoryUid: 'cat-sal',
          type: TransactionType.income,
          amountMinor: 50000,
          payee: 'April Bonus',
          dateUtc: DateTime.utc(2026, 4, 20),
        ),
        TransactionEntry(
          uid: 'tx-inc',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'd1',
          accountUid: 'acc-bank',
          categoryUid: 'cat-sal',
          type: TransactionType.income,
          amountMinor: 500000,
          payee: 'Monthly Salary',
          dateUtc: DateTime.utc(2026, 5, 1),
          tagUids: const <String>['tag-off'],
        ),
        TransactionEntry(
          uid: 'tx-xfer',
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.synced,
          version: 1,
          deviceId: 'd1',
          accountUid: 'acc-bank',
          toAccountUid: 'acc-cash',
          categoryUid: '',
          type: TransactionType.transfer,
          amountMinor: 40000,
          payee: 'ATM Withdrawal',
          dateUtc: DateTime.utc(2026, 5, 2),
        ),
        for (var i = 0; i < 120; i++)
          TransactionEntry(
            uid: 'tx-exp-$i',
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.synced,
            version: 1,
            deviceId: 'd1',
            accountUid: 'acc-cash',
            categoryUid: 'cat-food',
            type: TransactionType.expense,
            amountMinor: 1000,
            payee: 'Merchant #$i Long Description For Table Wrap',
            dateUtc: DateTime.utc(2026, 5, 3 + (i % 25)),
            tagUids: const <String>['tag-off'],
          ),
      ];

      final budget = Budget(
        uid: 'b1',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'Food Budget',
        categoryUid: 'cat-food',
        limitMinor: 100000,
        period: BudgetPeriod.monthly,
        startDateUtc: DateTime.utc(2026, 5, 1),
        alertThresholdPercent: 80,
      );

      final loan = Loan(
        uid: 'l1',
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'd1',
        name: 'Car Loan',
        direction: LoanDirection.borrowed,
        principalMinor: 500000,
        interestRateBps: 850,
        tenureMonths: 12,
        emiMinor: 43600,
        startDateUtc: now,
        linkedAccountUid: 'acc-bank',
        status: LoanStatus.active,
      );

      final txRepo = _FakeTxRepo(txs);
      final accRepo = _FakeAccountRepo(<Account>[accCash, accBank]);
      final useCase = BuildPdfReportDataUseCase(
        transactionRepository: txRepo,
        getAccountsWithBalances: GetAccountsWithBalancesUseCase(
          accountRepository: accRepo,
          transactionRepository: txRepo,
        ),
        categoryRepository: _FakeCatRepo(<Category>[catSalary, catFood]),
        tagRepository: _FakeTagRepo(<Tag>[tagOffice]),
        budgetRepository: _FakeBudgetRepo(<Budget>[budget]),
        getLoansWithSummary: GetLoansWithSummaryUseCase(
          loanRepository: _FakeLoanRepo(<Loan>[loan]),
          loanPaymentRepository: _FakeLoanPaymentRepo(const <LoanPayment>[]),
        ),
        currencyCubit: currencyCubit,
      );

      const pdfService = PdfReportService();
      const fileService = PdfFileService();

      for (final reportType in PdfReportType.values) {
        final cfg = PdfReportConfig(
          reportType: reportType,
          startDateUtc: DateTime.utc(2026, 5, 1),
          endDateUtc: DateTime.utc(2026, 5, 31),
          profileName: 'Personal',
          accountUid: reportType == PdfReportType.accountStatement
              ? 'acc-cash'
              : null,
        );
        final data = await useCase(cfg);

        if (reportType == PdfReportType.monthlyFinancial) {
          // Opening = 100000 + 200000 + 50000 (April bonus) = 350000
          expect(data.openingBalanceMinor, 350000);
          expect(data.totalIncomeMinor, 500000);
          expect(data.totalExpenseMinor, 120000);
          expect(data.netSavingsMinor, 380000);
          expect(data.closingBalanceMinor, 730000);
        }
        if (reportType == PdfReportType.accountStatement) {
          // Cash received 40000 transfer in, spent 120000 -> closing = 100000 + 40000 - 120000 = 20000
          expect(data.transfersInMinor, 40000);
          expect(data.totalExpenseMinor, 120000);
          expect(data.closingBalanceMinor, 20000);
        }

        final bytes = await pdfService.generate(data);
        expect(bytes.length, greaterThan(500));
        expect(utf8.decode(bytes.take(4).toList()), '%PDF');
        expect(
          fileService.buildFilename(cfg),
          startsWith('${reportType.fileSlug}_20260501_to_20260531_'),
        );
      }

      await currencyCubit.close();
    },
  );

  testWidgets(
    'PdfReportExportScreen handles empty data gracefully in light and dark themes',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final talker = Talker();
      final currencyCubit = CurrencyCubit(preferences: prefs, talker: talker);
      final scope = ProfileScope();
      final activeProfileCubit = ActiveProfileCubit(
        profileRepository: _FakeProfileRepo(),
        preferences: prefs,
        profileScope: scope,
        deviceIdProvider: _FakeDeviceIdProvider(),
      );

      final txRepo = _FakeTxRepo(const <TransactionEntry>[]);
      final accRepo = _FakeAccountRepo(const <Account>[]);
      final catRepo = _FakeCatRepo(const <Category>[]);
      final tagRepo = _FakeTagRepo(const <Tag>[]);

      final cubit = PdfExportCubit(
        buildReportData: BuildPdfReportDataUseCase(
          transactionRepository: txRepo,
          getAccountsWithBalances: GetAccountsWithBalancesUseCase(
            accountRepository: accRepo,
            transactionRepository: txRepo,
          ),
          categoryRepository: catRepo,
          tagRepository: tagRepo,
          budgetRepository: _FakeBudgetRepo(const <Budget>[]),
          getLoansWithSummary: GetLoansWithSummaryUseCase(
            loanRepository: _FakeLoanRepo(const <Loan>[]),
            loanPaymentRepository: _FakeLoanPaymentRepo(const <LoanPayment>[]),
          ),
          currencyCubit: currencyCubit,
        ),
        pdfReportService: const PdfReportService(),
        pdfFileService: const PdfFileService(),
        accountRepository: accRepo,
        categoryRepository: catRepo,
        tagRepository: tagRepo,
        activeProfileCubit: activeProfileCubit,
        talker: talker,
      );
      await cubit.loadOptions();

      await tester.pumpWidget(
        BlocProvider<PdfExportCubit>.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            home: const PdfReportExportScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PDF Report Studio'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Preview & Export PDF'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Preview & Export PDF'), findsOneWidget);
      await tester.tap(find.text('Preview & Export PDF'));
      await tester.pumpAndSettle();

      expect(find.text('No data for this selection'), findsOneWidget);

      await cubit.close();
      await activeProfileCubit.close();
      await currencyCubit.close();
    },
  );
}
