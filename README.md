# Expense Manager (`expens_manage`)

Offline-first personal finance & expense management app built with Flutter, ObjectBox, Cubit (`flutter_bloc`), GetIt, Freezed, and GoRouter.

## Features

- **Transactions & Transfers**: Expense, Income, and Transfer flows with an inline suffix calculator, account-before-category ordering, single-select category chips, and archived-account filtering.
- **Accounts**: Multi-currency accounts (Savings, Wallet, Credit Card, etc.) with live card preview, custom background & accent colors, credit limits, and balance tracking.
- **Dynamic Categories**: Full-screen Add/Edit Category flow with a searchable, grouped icon picker (`FontAwesomeIconResolver` / `CategoryIconPicker`), custom adaptive colors (`AppColors.adaptiveAccent`), and Expense/Income filtering.
- **Budgets & Goals**: Category or overall budgets with weekly/monthly/custom periods, alert thresholds, rollover support, and savings goals.
- **Loans & EMI**: Multi-step loan wizard supporting borrowed/lent loans, reducing-balance and flat-rate amortization schedules, custom EMI overrides, and linked payment accounts.
- **Reports & Exports**: Interactive breakdown charts (`fl_chart`), date-range & category filtering, and CSV/PDF report generation.
- **Localization & Theming**: Light/Dark theme support with centralized typography/dimension context tokens and generated localizations (`en`, `gu`, `hi`).

## Architecture & Engineering Standards

- **Feature-First Clean Architecture**: `data/`, `domain/`, and `presentation/` layers per feature under `lib/features/`.
- **State Management**: `flutter_bloc` (`Cubit`) for feature state and `ValueNotifier` + `ValueListenableBuilder` / `ListenableBuilder` for local UI state.
  - **Zero `setState()` in `lib/`**, enforced automatically by AST checks in [`tool/check_architecture_lints.dart`](tool/check_architecture_lints.dart) and [`test/core/architecture_lint_test.dart`](test/core/architecture_lint_test.dart).
- **Navigation**: Centralized `GoRouter` with `StatefulShellRoute` in [`lib/core/router/app_router.dart`](lib/core/router/app_router.dart) (no imperative `MaterialPageRoute` pushes).
- **Centralized Core**:
  - Constants & Date Format Patterns: [`lib/core/const/constant.dart`](lib/core/const/constant.dart), [`lib/core/const/date_format_constants.dart`](lib/core/const/date_format_constants.dart)
  - Date & Formatting Utilities: [`lib/core/utils/date_utils.dart`](lib/core/utils/date_utils.dart)
  - Theme, Colors, Typography & Spacing: `lib/core/theme/`
  - Localization: [`l10n.yaml`](l10n.yaml) and `lib/l10n/app_{en,gu,hi}.arb`

## Project Structure

```text
lib/
├── core/
│   ├── bootstrap/       # App initialization & seeding
│   ├── const/           # AppConstants, DateFormatConstants
│   ├── di/              # GetIt composition root
│   ├── error/           # AppException & error handling
│   ├── l10n/            # AppStrings & context.l10n extension
│   ├── router/          # Centralized GoRouter & AppRoutes
│   ├── theme/           # AppTheme, AppColors, AppTypography, AppSpacing, FontAwesomeIconResolver
│   └── utils/           # AppDateUtils, CurrencyFormatter, MoneyUtils
├── features/            # accounts, budgets, categories, dashboard, goals, import_export, loans, onboarding, recurring, reports, settings, transactions
├── l10n/                # ARB localization files & generated AppLocalizations
└── shared/widgets/      # Reusable UI components (CategoryAvatar, CategorySelector, CategoryIconPicker, FontAwesomeIconPicker, etc.)
tool/
└── check_architecture_lints.dart
```

## Configuration Files

- [`pubspec.yaml`](pubspec.yaml): Flutter SDK `^3.9.0`, `flutter: generate: true`, `font_awesome_flutter: ^11.0.0`, `objectbox`, `flutter_bloc`, `go_router`, `freezed`, and `analyzer: 14.5.0`.
- [`analysis_options.yaml`](analysis_options.yaml): Strict lint rules (`flutter_lints` + `always_declare_return_types`, `directives_ordering`, `prefer_single_quotes`, `require_trailing_commas`, etc.) with exclusions for generated `*.g.dart`, `*.freezed.dart`, `objectbox.g.dart`, and `lib/l10n/app_localizations*.dart`.
- [`l10n.yaml`](l10n.yaml): Configures ARB directory (`lib/l10n`) and generated `app_localizations.dart`.

## Getting Started & Verification

Use [FVM](https://fvm.app/) to run commands with the pinned Flutter SDK:

```sh
# 1. Install dependencies & generate localizations
fvm flutter pub get
fvm flutter gen-l10n

# 2. Generate ObjectBox & Freezed code
fvm dart run build_runner build --delete-conflicting-outputs

# 3. Format, analyze, and run architecture lints
fvm dart format lib test tool
fvm flutter analyze
fvm dart run tool/check_architecture_lints.dart

# 4. Run tests
fvm flutter test
```
