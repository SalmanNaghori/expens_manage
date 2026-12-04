# ADR-0005: Offline-First Persistence with ObjectBox and Write Outbox

- **Status:** Accepted
- **Date:** 2026-12-02
- **Decision owner:** Project owner
- **Classification:** PROJECT-SPECIFIC

## Context

Expense Manager is offline-first in v1 (UI reads only from local storage, never from network) and must be cloud-ready for v2 sync without rewriting domain or UI layers.

## Problem

Which local persistence stack and offline sync pattern should be used?

## Decision

Use `objectbox` (stable releases only; never preview/beta/dev) for structured entity storage, `shared_preferences` for non-sensitive app settings, and `flutter_secure_storage` when auth tokens are introduced in v2:

- Every persisted entity carries sync metadata (`uid` UUID v4 `@Unique`, `userId`, `createdAt` UTC, `updatedAt` UTC, `deletedAt`, `syncStatus`, `version`, `deviceId`).
- All relations use `uid` (`String`), never ObjectBox `int` IDs.
- Money is stored as integer minor units (never `double`); dates are stored in UTC.
- Soft delete only. Every write saves locally and enqueues a `SyncQueueItem` in the outbox (written in v1, consumed in v2).

## Alternatives considered

| Alternative | Why not |
|-------------|---------|
| `drift` / SQLite | Team chose `objectbox` for fast local object queries and reactive streams. |
| `hive_ce` / `isar` | `objectbox` selected for typed queries and stable support. |

## Consequences

- Positive: Fast offline reads/writes; clean v2 sync readiness via outbox queue and `uid` relations.
- Negative / costs: Requires `build_runner` + `objectbox_generator` codegen; generated files must not be hand-edited.
- Rules this creates or changes: `docs/project/flutter/project-rules.md` PR-J1, PR-J2.

## Migration

None (greenfield).

## Review trigger

Revisit before v2 cloud sync implementation to validate conflict resolution (`updatedAt` last-write-wins + `version` check) against the backend contract.
