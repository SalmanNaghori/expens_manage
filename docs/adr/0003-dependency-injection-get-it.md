# ADR-0003: Dependency Injection with get_it

- **Status:** Accepted
- **Date:** 2026-12-02
- **Decision owner:** Project owner
- **Classification:** PROJECT-SPECIFIC

## Context

The app uses Clean Architecture with interfaces in `domain/` and implementations in `data/`, plus cross-cutting services (ObjectBox store, Talker logger, local guest auth, local file backup) that will later swap to cloud implementations in v2.

## Problem

How should dependencies be wired and resolved?

## Decision

Use `get_it` as the DI container, configured in `lib/core/di/`. Register repositories, data sources, and services behind abstract interfaces so v2 cloud implementations are a DI swap only. Resolve `get_it` only at composition roots (bootstrap, route/provider wrappers).

## Alternatives considered

| Alternative | Why not |
|-------------|---------|
| Riverpod overrides | Not using Riverpod for state management. |
| Constructor-only wiring | Tedious across 8+ features and deep Clean Architecture layers. |

## Consequences

- Positive: Decoupled interfaces; clean swap between v1 local stubs and v2 cloud implementations.
- Negative / costs: Runtime registration errors if a dependency is missing; must enforce composition-root-only resolution (`DI-2`).
- Rules this creates or changes: `docs/project/flutter/project-rules.md` PR-B1, PR-B2.

## Migration

None (greenfield).

## Review trigger

Revisit if compile-time DI verification (`injectable`) becomes desirable as the registration graph grows.
