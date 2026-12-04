# Dependency Inventory — `pubspec.yaml`

Legend — Arch: A = architectural, F = feature-specific, U = utility. Use: W = wrapped, D = direct. Verdict: KEEP / REVIEW / REMOVE / LEGACY.

| Package | Version | Purpose | Category | Where used | Arch | Use | Verdict |
|---------|---------|---------|----------|------------|------|-----|---------|
| `flutter_bloc` | `^9.1.1` | State management (Cubit) | State | `core/logging`, features | A | D | KEEP |
| `get_it` | `^9.3.0` | Dependency injection | DI | `core/di` | A | D | KEEP |
| `go_router` | `^17.5.0` | Declarative shell routing | Routing | `core/router` | A | D | KEEP |
| `objectbox` | `^6.0.0-rc.1` | Local structured DB (note: RC pulled by `build_runner ^2.16.2` / `meta ^1.18.0`) | Persistence | `core/data`, `features/*/data` | A | W | REVIEW |
| `objectbox_flutter_libs` | `^6.0.0-rc.1` | ObjectBox native libs | Persistence | Runtime | A | D | REVIEW |
| `shared_preferences` | `^2.5.6` | Key-value settings & flags | Persistence | `core/utils`, `categories` | U | W | KEEP |
| `equatable` | `^2.1.0` | Value equality for entities/states | Core | `core/sync`, `features/*/domain` | U | D | KEEP |
| `intl` | `^0.20.3` | Currency and date formatting | Core | `core/utils` | U | W | KEEP |
| `uuid` | `^4.6.0` | UUID v4 generation | Core | `core/utils` | U | W | KEEP |
| `crypto` | `^3.0.8` | SHA-256 `dedupeHash` | Core | `core/utils` | U | W | KEEP |
| `path_provider` | `^2.1.6` | App documents directory | Storage | `core/data`, `backup` | U | D | KEEP |
| `talker_flutter` | `^5.3.0` | Logging & global error capture | Observability | `core/logging`, `core/di` | A | W | KEEP |
| `talker_bloc_logger` | `^5.3.0` | BLoC/Cubit observer logging | Observability | `core/logging` | A | D | KEEP |
| `material_ui` | `^1.1.0` | Material 3 UI library (Flutter 3.50+) | UI | `core/theme`, `core/router`, `presentation` | U | D | KEEP |
| `file_picker` | `^13.3.3` | File picking (Step 3) | Import/Export | Planned | F | D | KEEP |
| `share_plus` | `^13.3.1` | Share sheet (Step 3) | Import/Export | Planned | F | D | KEEP |
| `archive` | `^4.7.1` | ZIP archive for pure-Dart XLSX codec | Import/Export | `import_export`, `backup` | U | W | KEEP |
| `xml` | `^7.1.0` | XML parser/builder for pure-Dart XLSX codec | Import/Export | `import_export`, `backup` | U | W | KEEP |
| `csv` | `^8.0.0` | CSV import/export (Step 3) | Import/Export | `import_export` | F | W | KEEP |
| `pdfrx` | `^2.6.5` | PDF text extraction (Step 3) | Import/Export | `import_export` | F | W | KEEP |
| `pdf` | `^3.13.1` | PDF report generation (Step 3) | Import/Export | `import_export` | F | W | KEEP |
| `printing` | `^5.14.3` | PDF print/share (Step 3) | Import/Export | Planned | F | D | KEEP |
| `fl_chart` | `^1.2.0` | Charts (Step 6) | Reports | Planned | F | D | KEEP |
| `flutter_local_notifications` | `^22.3.3` | EMI & budget reminders (Step 4–5) | Notifications | Planned | F | W | KEEP |
| `build_runner` | `^2.16.2` | Codegen runner (dev) | Tooling | Dev | U | D | KEEP |
| `objectbox_generator` | `^6.0.0-rc.1` | ObjectBox codegen (dev) | Tooling | Dev | A | D | REVIEW |
| `bloc_test` | `^10.0.0` | Cubit testing (dev) | Testing | `test/` | U | D | KEEP |
| `mocktail` | `^1.0.5` | Test mocking (dev) | Testing | `test/` | U | D | KEEP |
