# Feature catalogue

What the app does, one row per user-facing feature. Kept current in the **same PR** as the code (DOC-2). Long form: `sop/living-docs.md`.

Status values: `observed` (source evidence only; runtime/release unverified) · `planned` · `in-progress` · `live` · `flagged` (behind a feature flag) · `deprecated` · `retired`.

## Features

| Feature | Description (user view) | Status | Owner | Tree / folder | Route(s) | State holder | Repository | Flag (REL-6) | Critical journey (TEST-20) | Permissions / push (PLAT-*) | Since |
|---------|-------------------------|--------|-------|---------------|----------|--------------|------------|--------------|----------------------------|-----------------------------|-------|
| Accounts | Manage bank, cash, credit, and wallet accounts with live balances and archiving | `in-progress` | Project owner | `lib/features/accounts/` | `/more/accounts` | `AccountsCubit` | `AccountRepository` | none | Quick-add & balance update | none | Unreleased |
| Categories | Manage income and expense categories with auto-categorization keywords | `in-progress` | Project owner | `lib/features/categories/` | `/more/categories` | `CategoriesCubit` | `CategoryRepository` | none | none | none | Unreleased |
| Transactions | Grouped transaction list, search/filters, swipe edit/delete with undo, bulk actions, and quick-add calculator sheet | `in-progress` | Project owner | `lib/features/transactions/` | `/transactions` | `TransactionsCubit` | `TransactionRepository` | none | Quick-add & balance update | none | Unreleased |
| Import & Export | 5-step CSV/XLSX/PDF statement import with BankProfile mapping, dedupe, undo batch, filtered exports, and JSON/XLSX backup/restore | `in-progress` | Project owner | `lib/features/import_export/` | `/more/import-export` | `ImportExportCubit` | `ImportBatchRepository`, `BankProfileRepository` | none | Statement import & undo; Backup/restore round trip | none | Unreleased |
| Loans | Borrowed/lent loans with reducing-balance amortization schedule, EMI payment -> linked transaction, and local EMI reminders | `in-progress` | Project owner | `lib/features/loans/` | `/more/loans`, `/more/loans/:uid` | `LoansCubit` | `LoanRepository`, `LoanPaymentRepository` | none | Loan EMI payment | Local notifications | Unreleased |
| Budgets | Monthly/weekly/custom category and overall budgets with green/amber/red progress, rollover, threshold alerts, and drill-down | `in-progress` | Project owner | `lib/features/budgets/` | `/budgets` | `BudgetsCubit` | `BudgetRepository` | none | none | Local notifications | Unreleased |
| Reports | Income/expense trend, category pie, net worth, loans, budget vs actual, top payees, cash-flow with PDF/XLSX export | `in-progress` | Project owner | `lib/features/reports/` | `/reports` | `ReportsCubit` | `TransactionRepository`, `AccountRepository`, `LoanRepository`, `BudgetRepository` | none | none | none | Unreleased |
| Dashboard | Home overview with hide/show balance, monthly mini chart, account carousel, budget rings, upcoming EMIs, and recent transactions | `in-progress` | Project owner | `lib/features/dashboard/` | `/home` | `DashboardCubit` | `AccountRepository`, `TransactionRepository`, `BudgetRepository`, `LoanRepository` | none | Quick-add & balance update | none | Unreleased |
| Settings & Debug Logs | Theme mode, default currency, data links, and hidden 7-tap TalkerScreen Debug Logs | `in-progress` | Project owner | `lib/features/settings/` | `/more/settings`, `/more/debug-logs` | `SettingsCubit` | `SharedPreferences` | none | none | none | Unreleased |

## Retired

| Feature | Removed in | Replaced by / notes |
|---------|------------|---------------------|
