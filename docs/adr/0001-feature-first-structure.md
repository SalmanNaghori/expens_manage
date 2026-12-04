# ADR-0001: Feature First Structure (L3 Clean Architecture)

- **Status:** Accepted
- **Date:** 2026-12-02
- **Decision owner:** Project owner
- **Classification:** PROJECT-SPECIFIC

## Context

`expens_manage` is a greenfield, offline-first personal finance app with multiple distinct domains (accounts, transactions, loans, budgets, import/export, reports, dashboard, settings). We need a folder structure that keeps each feature cohesive and scales cleanly at L3 Clean Architecture.

## Problem

Which folder orientation should organize the Flutter codebase?

## Decision

Adopt **Feature First** orientation at **L3 Clean Architecture**:

- **Feature First:** `lib/features/<name>/presentation/{screens,widgets,controller}`, `data/{models,data_sources,repositories}`, `domain/{entities,repositories,usecases}` + `lib/core/` + `lib/shared/`.
- Presentation depends on `domain/` only; `domain/` has no Flutter or persistence imports; `data/` implements `domain/` contracts.
- Recorded in `docs/project/flutter/README.md` and `docs/project/flutter/project-rules.md` PR-A1 / PR-A2.

## Alternatives considered

| Alternative | Why not |
|-------------|---------|
| Layer First (`lib/layers/...`) | Scatters a single feature across top-level layer directories; harder to navigate as feature count grows. |

## Consequences

- Positive: High cohesion per feature; clear inward dependency boundaries; easy to add or extract features.
- Negative / costs: Cross-feature interactions (e.g., loans creating linked transactions) must go through domain contracts or shared core/domain abstractions.
- Rules this creates or changes: `docs/project/flutter/project-rules.md` PR-A1, PR-A2, PR-A6; `.agents/skills/flutter-workflow/references/guardrails/architecture.md` (`ARCH-*`).

## Migration

None (greenfield).

## Review trigger

Revisit if feature boundaries become overly coupled or if a shared domain core outgrows `lib/core/`.
