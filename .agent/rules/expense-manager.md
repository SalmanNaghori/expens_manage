# Expense Manager: Project Rules (always follow)

## STACK
Flutter (stable channel, 3.35+), Dart 3.9+, Material 3.
State: flutter_bloc (Cubit). DI: get_it. Routing: go_router.
Local DB: ObjectBox. Settings: shared_preferences.
Other: equatable, intl, uuid, path_provider, file_picker, share_plus, excel,
csv, pdfrx (PDF text extraction), pdf + printing (PDF export), fl_chart,
flutter_local_notifications, talker_flutter + talker_bloc_logger (logging),
flutter_animate, animations, google_fonts, local_auth (app lock),
image_picker (receipts), home_widget (widgets, later).
Dev: build_runner, objectbox_generator, bloc_test, mocktail.
- Do NOT use Syncfusion, dartz or Either.
- Add packages with `flutter pub add` (no pinned versions). Stable releases
  only, never preview/beta/dev (for example objectbox 6.0.0-preview).
- After adding packages run `flutter pub outdated` and report blockers.

## ARCHITECTURE (Clean Architecture)
lib/core (di, error, utils, constants, logging, theme, router)
lib/data (datasources/local ObjectBox, datasources/remote abstract only,
          models, repositories impl, services/import, services/export, sync)
lib/domain (entities, repositories abstract, usecases one per action)
lib/presentation (dashboard, accounts, transactions, plan [budgets + loans],
          goals, people, reports, import_export, settings; each has cubit,
          pages, widgets)
- Presentation depends on domain only. Domain has no Flutter/ObjectBox imports.

## ERROR HANDLING (no Either)
- Repositories and use cases return plain values (Future<T>).
- Failures throw typed AppException subclasses (ParseException,
  DuplicateException, StorageException, ValidationException, NotFoundException).
- Cubits try/catch, log with talker, emit error state with a friendly message.
- Every Cubit has initial / loading / success / error states (Equatable).

## LOGGING
- One Talker in GetIt, TalkerBlocObserver in main, global error capture.
- Hidden Debug Logs screen in Settings (TalkerScreen, share).
- Never log amounts, narrations, account numbers, SMS text or file contents in
  release builds. Log IDs, counts, stages, error types only.

## DATA RULES (offline-first, cloud-ready)
- UI reads only from ObjectBox, never network.
- EVERY entity has: uid (UUID v4, @Unique), userId?, profileUid (where
  applicable), createdAt, updatedAt, deletedAt (soft delete), syncStatus,
  version, deviceId.
- Relations use uid (String), never ObjectBox int id.
- Money = integer minor units, never double. Dates in UTC.
- Soft delete only. Every write: save local -> enqueue SyncQueueItem (outbox).
- Conflict policy (v2): last-write-wins on updatedAt + version check.
- RemoteDataSource abstract only. AuthRepository LocalGuest. BackupService
  LocalFileBackup now, Drive later. All behind interfaces in GetIt.
- Backups/exports carry schemaVersion; old backups must still restore;
  exports must re-import (round trip).
- dedupeHash = hash(accountId + date + amount + normalizedNarration).
- Parse/export heavy files in an isolate.
- Currency: one CurrencyFormatter util (intl), decimals per currency; default
  currency in settings; per-account currency; manual exchange rates, no
  network calls.
- Profiles (books): personal/business, each with own accounts/budgets/main
  currency; all queries filter by the active profile.
- Recycle bin: deleted items are restorable for 30 days; tombstones stay for sync.

## PDF IMPORT
pdfrx text with positions -> group rows by Y -> split columns by X gaps ->
BankProfile mapper. Text PDFs only; scanned PDFs show "unsupported".

## UI / UX RULES
- Design tokens only: core/theme (AppColors ThemeExtension, AppTheme light and
  dark, AppTextStyles, AppDurations, AppSpacing). No hardcoded Colors.* or raw
  TextStyle in screens.
- Localization only: never hardcode static user-facing strings in screens or
  widgets (`Text('...')`, `labelText: '...'`, `hintText: '...'`, `tooltip: '...'`,
  etc.). Define all visible strings in `lib/l10n/app_en.arb` (and `app_gu.arb` /
  `app_hi.arb`) and access them via `context.l10n`. Verify with
  `python3 tool/check_static_strings.py`.
- Keep widget trees clean: do not write inline multi-line functions or
  `Widget _build...()` helper methods inside screens. Extract UI sections into
  dedicated `StatelessWidget` classes under the feature's `presentation/widgets/`
  directory, and keep event callbacks as named private methods.
- Put shared/common helper functions (used across screens) in
  `lib/core/const/constant.dart` (re-exported via `lib/core/basic_import.dart`),
  not inside individual screen files.
- Put shared/common UI and presentation enums in `lib/core/utils/app_enum.dart`
  (re-exported via `lib/core/basic_import.dart`), not inside screen or widget files.
- Material 3, seed 0xFF0F766E, Plus Jakarta Sans, rounded 20 cards, dynamic
  color on Android, accent picker, AMOLED black option, predictive back.
- Floating pill bottom bar (custom AppBottomBar): Home, Activity, [center Add],
  Reports, Plan. Hide it on sheets and detail routes. Scroll views get 96
  bottom padding.
- Animations 200-400 ms, respect MediaQuery.disableAnimations. Empty states
  with action, skeleton loaders, swipe actions with undo, haptics on save.
- All charts use the shared ChartCard + style rules (dashed horizontal grid,
  gradient areas, custom tooltips, compact currency labels).

## ORIGINALITY
Reference apps (for example Paisa/Neko) are feature inspiration only. No copied
code, assets, copy text, scheme names or branding. Everything is written from
scratch.

## QUALITY
- Full compilable code per file. No placeholders or TODO stubs.
- After each step: `dart run build_runner build --delete-conflicting-outputs`,
  `flutter analyze`, run tests, until clean.
- Unit tests for parsing, dedupe, amortization, budgets, balances, migrations.
- Show screenshots (light + dark) for any UI step and pass its checklist.
- Targeted changes only. Do not rewrite working files.
- If a rule conflicts with a request, follow the rule and tell me.
