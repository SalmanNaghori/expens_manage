# ADR-0002: State Management with flutter_bloc (Cubit)

- **Status:** Accepted
- **Date:** 2026-12-02
- **Decision owner:** Project owner
- **Classification:** PROJECT-SPECIFIC

## Context

Each feature screen needs predictable, testable state transitions for async local DB operations, form submissions, and multi-step flows (such as statement import).

## Problem

Which state management paradigm should be used across all features?

## Decision

Use `flutter_bloc` (**Cubit**) as the single feature-level state paradigm, with `equatable` state classes following `initial` / `loading` / `success` / `error` states (no boolean flag soup). Test with `bloc_test` and `mocktail`.

## Alternatives considered

| Alternative | Why not |
|-------------|---------|
| Riverpod | Team chose `flutter_bloc` (Cubit) + `get_it` for explicit separation between DI and state holders. |
| Full `Bloc` (events) | Cubits reduce boilerplate while keeping `BlocObserver` (`talker_bloc_logger`) and `bloc_test` support. |

## Consequences

- Positive: Uniform, simple state holders; `TalkerBlocObserver` logs transitions centrally; strong `bloc_test` ergonomics.
- Negative / costs: Must guard `emit` after `await` with `isClosed` checks (`STATE-5`).
- Rules this creates or changes: `docs/project/flutter/project-rules.md` PR-C1..C3, PR-H1.

## Migration

None (greenfield).

## Review trigger

Revisit if complex event concurrency (debounce/throttle/restartable transformers) requires migrating specific Cubits to `Bloc`.
