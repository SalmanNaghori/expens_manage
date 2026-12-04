# Project profile (active)

This folder is the **only** project-specific brain the agent should load by default.

| Mode | What to do |
|------|------------|
| **Greenfield** (new / clean app) | Run [`../../../.agents/skills/flutter-workflow/references/checklists/greenfield-kickoff.md`](../../../.agents/skills/flutter-workflow/references/checklists/greenfield-kickoff.md) section 1. Ask **orientation first**. Fill the stub files below. Write ADRs. Do **not** load `profiles/reference/`. Do not create `lib/` files until orientation is answered. |
| **Existing app** | Run the audit in `sop/architecture.md`, detect the tree, then kickoff section 2 (**Stay** vs **Strangler**). Do not bulk-migrate. Do not copy class names from `profiles/reference/` unless using it only as an audit-shape example. |

## Required files

| File | Status |
|------|--------|
| `README.md` (this file) | Filled at greenfield kickoff |
| `project-rules.md` | Filled at greenfield kickoff (`_TBD_` remains for undecided ND-5 / ND-15) |
| `architecture-map.md` | Orientation recorded; implementation symbols deferred until code exists |
| `audit-report.md` | Optional on day 1; required once code exists |
| `dependency-inventory.md` | Pending `pubspec.yaml` creation |
| `remediation-backlog.md` | Empty until audit finds debt |
| `features.md` | Empty until the first feature is planned/scaffolded (DOC-7) |

Root living docs (outside `.agents/skills/flutter-workflow/references/`, from `../../../.agents/skills/flutter-workflow/assets/templates`): `CHANGELOG.md`, `CONTRIBUTING.md`. Every change maintains them (DOC-1, DOC-2, DOC-6).

## This project

- **App name / package:** `expens_manage` (Expense Manager)
- **Architecture level:** L3 (Clean Architecture)
- **Orientation:** Feature First — `lib/features/<name>/presentation/{screens,widgets,controller}`, `data/{models,data_sources,repositories}`, `domain/{entities,repositories,usecases}` + `lib/core/` + `lib/shared/`. Recorded in [ADR-0001](../../adr/0001-feature-first-structure.md).
- **Legacy root (brownfield):** n/a
- **New-feature root (Strangler only):** n/a
- **State:** `flutter_bloc` (Cubit) — [ADR-0002](../../adr/0002-state-management-flutter-bloc.md)
- **DI:** `get_it` — [ADR-0003](../../adr/0003-dependency-injection-get-it.md)
- **Routing:** `go_router` — [ADR-0004](../../adr/0004-routing-go-router.md)
- **HTTP:** N/A in v1 (offline-first; abstract `RemoteDataSource` interfaces only in v1)
- **Storage:** `objectbox` (structured local DB) + `shared_preferences` (settings) + `flutter_secure_storage` (when v2 auth tokens are added); offline: read + write outbox (`SyncQueueItem`) — [ADR-0005](../../adr/0005-persistence-objectbox-and-outbox.md)
- **Serializer / result type:** Manual `toJson`/`fromJson` + entity mappers; plain `Future<T>` throwing typed `AppException` subclasses (no `Either`) — [ADR-0006](../../adr/0006-error-handling-app-exception-and-manual-mappers.md)
- **Strings / locales:** `_TBD_` (ND-5: `gen-l10n` `.arb` vs constants class, supported locales, RTL)
- **Test stack:** `bloc_test` + `mocktail`
- **Logging / crash / analytics:** `talker_flutter` + `talker_bloc_logger`; crash reporter & analytics: none in v1 (consent required: no) — [ADR-0007](../../adr/0007-observability-talker.md)
- **Flavors / toolchain pin / CI:** `dart-define-from-file` (`dev`, `prod`); FVM (`.fvmrc`, latest stable); CI: `_TBD_` (ND-15)
- **Platforms / form factors / themes:** Android + iOS (phone); Material 3 light / dark / system (Android dynamic color with seed-color fallback); orientation lock: none
