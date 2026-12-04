# Project-Specific Rules

Filled at greenfield kickoff. Only unresolved choices needed for the requested task are blocking; preserve unknown evidence explicitly.

These rules may override universal RECOMMENDED/OPTIONAL items. They never override a universal MUST/MUST NOT without `checklists/exception-request.md` + an ADR.

## A. Structure

- PR-A1. Orientation: **Feature First** (L3 Clean Architecture). Recorded in [ADR-0001](../../adr/0001-feature-first-structure.md).
- PR-A2. New code placement: see the Feature First table below.
- PR-A3. New directories: `snake_case`.
- PR-A4. Brownfield map (Strangler only): n/a.
- PR-A5. One orientation per feature. Never split a feature across trees. Never bulk-move.
- PR-A6. Check paths and regexes for guardrail checks (`guardrails/README.md` → Check variables). Feature First paths are planned below; package-specific symbols (`$LOOKUP`, `$ROOT_ALLOW`, `$STORAGE`, `$LOGGER`) will be finalized once `lib/` implementations exist:

```sh
# Planned Feature First paths (PR-A6)
export UI="lib/features/*/presentation/screens lib/features/*/presentation/widgets lib/shared/widgets"
export STATE="lib/features/*/presentation/controller"
export PRES="$UI $STATE"
export DATA="lib/features/*/data"
export DOMAIN="lib/features/*/domain"
export REPO_IF="lib/features/*/domain/repositories"
export CORE="lib/core"
export DI="lib/core/di"
export TOKENS="lib/core/theme"
export STRINGS="lib/core/l10n"

# Stack-specific regexes (to be confirmed against real implementations; HTTP is N/A in v1)
export LOOKUP='sl<|GetIt\.I'
export ROOT_ALLOW='BlocProvider\(|create:'
export GATEWAY='N/A'
export STORAGE='Store|Box<|SharedPreferences|FlutterSecureStorage'
export LOGGER='Talker|talker'
```

### PR-A2 Feature First

| Artifact | Path |
|----------|------|
| Screen | `lib/features/<feature>/presentation/screens/<feature>_screen.dart` |
| Widgets | `lib/features/<feature>/presentation/widgets/` |
| Controller (Cubit) | `lib/features/<feature>/presentation/controller/` |
| Entities | `lib/features/<feature>/domain/entities/` |
| Use cases | `lib/features/<feature>/domain/usecases/` |
| Repository interface | `lib/features/<feature>/domain/repositories/<feature>_repository.dart` |
| Models / mappers | `lib/features/<feature>/data/models/` |
| Data sources | `lib/features/<feature>/data/data_sources/` |
| Repository impl | `lib/features/<feature>/data/repositories/` |
| Shared widget | `lib/shared/widgets/` |
| Tests | `test/features/<feature>/{data,domain,presentation}/...` |

## B. Dependency injection

- PR-B1. Container / approach: `get_it` ([ADR-0003](../../adr/0003-dependency-injection-get-it.md)).
- PR-B2. Resolution only at composition roots (bootstrap, route/provider wrappers). Never inside widgets' business paths, repositories, or state-holder bodies.

## C. State management

- PR-C1. Single feature-level paradigm: `flutter_bloc` (Cubit) ([ADR-0002](../../adr/0002-state-management-flutter-bloc.md)). No second paradigm.
- PR-C2. Async shape: Equatable sealed/status states (`initial` / `loading` / `success` / `error`) — no `isLoading`/`isSuccess`/`hasError` flag soup.
- PR-C3. Side effects (nav, toast, dialog, blocking loader) only in listeners / UI edge — not in state holders.

## D. Networking and data

- PR-D1. Single HTTP gateway abstraction: **N/A in v1** (offline-first; abstract `RemoteDataSource` interfaces only in v1).
- PR-D2. Repositories return plain `Future<T>` and throw typed `AppException` subclasses (`ParseException`, `DuplicateException`, `StorageException`, `ValidationException`, `NotFoundException`; no `Either`/`dartz`) ([ADR-0006](../../adr/0006-error-handling-app-exception-and-manual-mappers.md)).
- PR-D3. Models: manual `toJson`/`fromJson` + entity <-> domain mappers ([ADR-0006](../../adr/0006-error-handling-app-exception-and-manual-mappers.md)).

## E. Routing

- PR-E1. Typed routes only: `go_router` ([ADR-0004](../../adr/0004-routing-go-router.md)). No string route names for screens.

## F. UI

- PR-F1. Design tokens only (colors, spacing, typography). Token class names: `_TBD_` (defined when `lib/core/theme/` is created). No raw `Colors.*` / magic font sizes in features.
- PR-F2. User-facing strings: `_TBD_` (ND-5: `gen-l10n` `.arb` vs constants class). Supported locales: `_TBD_`. RTL: `_TBD_`.
- PR-F3. Every async screen: loading / error / empty / no-internet (or offline-empty where applicable).
- PR-F4. Supported platforms and form factors: Android + iOS (phone). Themes: light / dark / system (Material 3, Android dynamic color with seed-color fallback). Orientation lock: none.
- PR-F5. Accessibility target: WCAG 2.2 AA (A11Y-*) unless an ADR says otherwise.

## G. Security

- PR-G1. Public client configuration via `dart-define-from-file` → typed config. Never commit credentials.
- PR-G2. Tokens not in URLs or logs. Session storage behind one abstraction (`flutter_secure_storage` when auth tokens are introduced in v2). Never log amounts, narrations, account numbers, or file contents in release builds.

## H. Testing

- PR-H1. Every new state holder + repository ships tests with `bloc_test` + `mocktail`.
- PR-H2. Critical journeys with integration tests (TEST-20): quick-add transaction & balance update, statement import & undo, loan EMI payment, backup/restore round trip.

## J. Persistence and offline

- PR-J1. Structured storage: `objectbox`; key-value settings: `shared_preferences`; secure storage (v2 auth tokens): `flutter_secure_storage` ([ADR-0005](../../adr/0005-persistence-objectbox-and-outbox.md)).
- PR-J2. Offline support level: **read + write outbox** (`SyncQueueItem` outbox; local-first).

## K. Observability

- PR-K1. Logger: `talker_flutter` + `talker_bloc_logger` ([ADR-0007](../../adr/0007-observability-talker.md)). Crash reporter / analytics: none in v1. Consent required: no.

## L. Configuration, CI and release

- PR-L1. Flavors / environments: `dev`, `prod` via `dart-define-from-file`.
- PR-L2. Toolchain pin: FVM (`.fvmrc`, latest stable Flutter).
- PR-L3. CI/CD provider and release tooling: `_TBD_` (ND-15).
- PR-L4. Branching model: `trunk-based`.
- PR-L5. Lint set: `flutter_lints` + `rules/flutter.rules` FL-3 extras.

## I. Open decisions

| ID | Decision | Status | Outcome |
|----|----------|--------|---------|
| ND-0 | Orientation | Decided | Feature First ([ADR-0001](../../adr/0001-feature-first-structure.md)) |
| ND-1 | State paradigm | Decided | `flutter_bloc` (Cubit) ([ADR-0002](../../adr/0002-state-management-flutter-bloc.md)) |
| ND-2 | DI | Decided | `get_it` ([ADR-0003](../../adr/0003-dependency-injection-get-it.md)) |
| ND-3 | Routing | Decided | `go_router` ([ADR-0004](../../adr/0004-routing-go-router.md)) |
| ND-4 | HTTP client | Decided (v1) | N/A in v1 (offline-first; abstract `RemoteDataSource` only) |
| ND-5 | Localization / string source | `_TBD_` | Ask before first UI strings are created (`gen-l10n` `.arb` vs constants class, locales, RTL) |
| ND-6 | Storage | Decided | `objectbox` + `shared_preferences` (+ `flutter_secure_storage` for v2 tokens) ([ADR-0005](../../adr/0005-persistence-objectbox-and-outbox.md)) |
| ND-7 | Serializer | Decided | Manual `toJson`/`fromJson` + entity mappers ([ADR-0006](../../adr/0006-error-handling-app-exception-and-manual-mappers.md)) |
| ND-8 | Result / failure type | Decided | Plain `Future<T>` throwing typed `AppException` subclasses ([ADR-0006](../../adr/0006-error-handling-app-exception-and-manual-mappers.md)) |
| ND-9 | Test stack | Decided | `bloc_test` + `mocktail` |
| ND-10 | Config / flavors | Decided | `dart-define-from-file` (`dev`, `prod`) |
| ND-11 | Logging / crash / analytics | Decided | `talker_flutter` + `talker_bloc_logger`; no crash/analytics in v1 ([ADR-0007](../../adr/0007-observability-talker.md)) |
| ND-12 | Lint set | Decided | `flutter_lints` + `rules/flutter.rules` FL-3 extras |
| ND-13 | Toolchain pin | Decided | FVM (`.fvmrc`, latest stable) |
| ND-14 | Branching | Decided | `trunk-based` |
| ND-15 | CI/CD | `_TBD_` | Ask before configuring CI/CD |
| ND-16 | Platforms, form factors, themes | Decided | Android + iOS (phone); Material 3 light/dark/system; no orientation lock |
