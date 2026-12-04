# Architectural Decision Records

An ADR records one significant, hard-to-reverse decision: what was decided, why, what else was considered, and what it costs.

## When an ADR is required

- Choosing or replacing: state management, routing, DI, HTTP client, persistence, serialization, realtime transport, authentication flow, **project structure orientation** (Feature First, Layer First, or brownfield mixed/Strangler).
- Any approved exception to a `.agents/skills/flutter-workflow/references/guardrails/` MUST / MUST NOT.
- Any migration touching more than one layer or more than ~20 files. A whole-tree folder move is not the default upgrade path — see Stay vs Strangler in `sop/project-structure.md`.
- Adding an **architectural** dependency (one that will be imported from more than one layer).

## Rules

- Reuse an existing canonical ADR directory (such as `docs/adr/`) and link its records in this index. Do not duplicate decisions or restart existing numbering. If none exists, use this directory.
- One decision per ADR. Numbered `NNNN-kebab-title.md`.
- Status is one of `Proposed`, `Accepted`, `Deprecated`, `Superseded by NNNN`.
- **Never invent history.** If the original reasoning is not recoverable from the repository, write `Reason: Not determinable from repository evidence.` and record only what the code demonstrates.
- ADRs are immutable once Accepted; to change a decision, write a new ADR that supersedes it.
- Every project-specific override in `docs/project/flutter/project-rules.md` must cite an ADR.

## Index

| ADR | Title | Status | Role |
|-----|-------|--------|------|
| TEMPLATE | — | — | Use for every new decision |
| [0001](0001-feature-first-structure.md) | Feature First Structure (L3 Clean Architecture) | Accepted | Project structure orientation |
| [0002](0002-state-management-flutter-bloc.md) | State Management with flutter_bloc (Cubit) | Accepted | State paradigm |
| [0003](0003-dependency-injection-get-it.md) | Dependency Injection with get_it | Accepted | Dependency injection |
| [0004](0004-routing-go-router.md) | Routing with go_router | Accepted | Navigation & shell routing |
| [0005](0005-persistence-objectbox-and-outbox.md) | Offline-First Persistence with ObjectBox and Write Outbox | Accepted | Persistence & offline sync |
| [0006](0006-error-handling-app-exception-and-manual-mappers.md) | Error Handling with Typed AppException and Manual Mappers | Accepted | Error boundary & serialization |
| [0007](0007-observability-talker.md) | Observability with Talker (No Crash/Analytics in v1) | Accepted | Logging & error capture |

Example ADRs from the reference snapshot (L3 layer-first / Bloc / get_it / auto_route) live in [`../../.agents/skills/flutter-workflow/references/profiles/reference/adr`](../../.agents/skills/flutter-workflow/references/profiles/reference/adr). They are **examples only**, never active decisions, and their numbers do not collide with this folder.

Greenfield: run `checklists/greenfield-kickoff.md`, then write ADRs from `TEMPLATE.md` after filling `docs/project/flutter/README.md`. Do not copy the reference examples unless this app chose the same stack **and** you rewrite them for this app.
