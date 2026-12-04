# Changelog

This file records meaningful changes to the project for humans and agents.

## [Unreleased]

### Added
- Step 1 foundation: Material 3 light/dark theme, 5-tab `go_router` `NavigationBar` shell (Home, Transactions, Reports, Budgets, More), Talker logging + global error capture, `GetIt` DI container, ObjectBox + domain models and repositories for all 9 entities (`Account`, `TransactionEntry`, `Category`, `Loan`, `LoanPayment`, `Budget`, `ImportBatch`, `BankProfile`, `SyncQueueItem`), `BaseLocalRepository` with outbox enqueue & soft delete, `LocalGuestAuthRepository`, `LocalFileBackupService`, and `CategorySeeder`.
- Step 2 Accounts & Transactions: `AccountsScreen`, `AccountFormSheet`, reusable `AccountCarousel`, `CategoriesScreen`, `TransactionsScreen` (grouped by date with daily net totals, search & filter chips, swipe edit/delete with undo, multi-select bulk edit/delete), `QuickAddTransactionSheet` with calculator keypad, paired transfer creation, and balance calculation use cases.
- Step 3 Import & Export: `StatementCsvParser`, `StatementXlsxParser`, `StatementPdfParser` (with Y-coordinate row grouping & X-gap column splitting), `BankProfileMapper`, `ExportService` (multi-sheet XLSX, CSV, PDF), `LocalFileBackupService` (JSON + XLSX full round-trip backup/restore with `schemaVersion`), and 5-step `ImportExportScreen` with undo batch support.
- Step 4 Loans: `AmortizationCalculator` (reducing balance, zero interest, prepayment), `CreateLoanUseCase`, `MarkEmiPaidUseCase` (linked transaction + auto-close), `FlutterLocalNotificationsService` EMI reminders, `LoansCubit`, `LoansScreen`, and `LoanDetailScreen`.
- Step 5 Budgets: `BudgetCalculator` (monthly/weekly/custom period boundaries, rollover, green/amber/red health states), threshold alert notifications, `BudgetsCubit`, and `BudgetsScreen` with transaction drill-down.
- Step 6 Reports & Dashboard: `ReportsCalculator`, `ReportsCubit`, `ReportsScreen` (5 analytical tabs with `fl_chart` charts and PDF/XLSX export), `DashboardCubit`, and `DashboardScreen` (hide/show balance, mini chart, `AccountCarousel`, budget rings, upcoming EMIs, last 5 transactions, quick-add FAB).
- Step 7 Polish: `SettingsCubit`, `SettingsScreen` (theme mode, default currency, hidden 7-tap `TalkerScreen` Debug Logs), Android predictive back transitions, and 10k-transaction performance benchmark test.
