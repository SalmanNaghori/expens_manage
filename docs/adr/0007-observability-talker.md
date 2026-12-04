# ADR-0007: Observability with Talker (No Crash/Analytics in v1)

- **Status:** Accepted
- **Date:** 2026-12-02
- **Decision owner:** Project owner
- **Classification:** PROJECT-SPECIFIC

## Context

The app is offline-first in v1 and handles sensitive personal financial data (amounts, narrations, account numbers, imported files).

## Problem

How should logging, error capture, and telemetry be handled?

## Decision

- Use a single `Talker` instance registered in `get_it` with `TalkerBlocObserver` set in `main.dart`.
- Route `FlutterError.onError`, `PlatformDispatcher.instance.onError`, and `runZonedGuarded` errors into Talker.
- Expose a hidden "Debug Logs" screen in Settings using `TalkerScreen` with share support.
- **Privacy rule:** Never log amounts, narrations, account numbers, or file contents in release builds — log only IDs, counts, stages, and error types.
- No remote crash reporter or analytics SDK in v1 (consent required: no).

## Alternatives considered

| Alternative | Why not |
|-------------|---------|
| `logger` + Crashlytics/Sentry | `talker_flutter` provides built-in `BlocObserver` integration and an in-app `TalkerScreen`; v1 is strictly offline. |

## Consequences

- Positive: Unified local diagnostics without leaking financial data or requiring network consent in v1.
- Negative / costs: No automated remote crash aggregation until a remote reporter is added in a future version.
- Rules this creates or changes: `docs/project/flutter/project-rules.md` PR-G2, PR-K1.

## Migration

None (greenfield).

## Review trigger

Revisit when v2 cloud features or beta distribution require remote crash reporting and user consent flows.
