# ADR-0004: Routing with go_router

- **Status:** Accepted
- **Date:** 2026-12-02
- **Decision owner:** Project owner
- **Classification:** PROJECT-SPECIFIC

## Context

The app has a 5-tab `NavigationBar` shell (Home, Transactions, Reports, Budgets, More) plus nested routes (Accounts, Loans, Import/Export, Settings, Debug Logs) and requires predictive back support.

## Problem

Which routing package should manage app navigation?

## Decision

Use `go_router` configured in `lib/core/router/`, with typed route definitions and a stateful shell route for the 5-tab `NavigationBar`. Avoid `Navigator.push` / `MaterialPageRoute` and hardcoded route strings in features.

## Alternatives considered

| Alternative | Why not |
|-------------|---------|
| `auto_route` | Team selected `go_router`. |
| Imperative `Navigator` | Poor support for multi-tab shell state preservation and typed deep links. |

## Consequences

- Positive: Declarative shell navigation with preserved tab state and standard Flutter/Android predictive back support.
- Negative / costs: Route parameters and extras must be kept typed and validated at route boundaries.
- Rules this creates or changes: `docs/project/flutter/project-rules.md` PR-E1; `guardrails/routing.md` (`ROUTE-*`).

## Migration

None (greenfield).

## Review trigger

Revisit if nested modal/tab flows require a different router capability.
