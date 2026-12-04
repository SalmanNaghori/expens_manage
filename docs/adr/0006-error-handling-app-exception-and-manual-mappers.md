# ADR-0006: Error Handling with Typed AppException and Manual Mappers

- **Status:** Accepted
- **Date:** 2026-12-02
- **Decision owner:** Project owner
- **Classification:** PROJECT-SPECIFIC

## Context

The project rules prohibit `dartz` / `Either` and keep serialization simple without `freezed` or `json_serializable` codegen beyond ObjectBox.

## Problem

What failure boundary type and model serialization approach should repositories and data models use?

## Decision

- Repositories and use cases return plain `Future<T>` and throw typed `AppException` subclasses (`ParseException`, `DuplicateException`, `StorageException`, `ValidationException`, `NotFoundException`). Cubits catch `AppException` (and unexpected errors), log via Talker, and emit user-friendly error states.
- Domain entities and ObjectBox/JSON backup models use manual `toJson`/`fromJson` and explicit entity <-> domain mappers in `data/models/`.

## Alternatives considered

| Alternative | Why not |
|-------------|---------|
| `Either<Failure, T>` (`dartz` / `fpdart`) | Explicitly excluded by project rules. |
| `freezed` + `json_serializable` | Excluded to minimize codegen overhead alongside `objectbox_generator`. |

## Consequences

- Positive: Straightforward async/await control flow; zero `Either` boilerplate; minimal codegen.
- Negative / costs: Callers must remember to catch `AppException` in Cubits; manual `toJson`/`fromJson` requires unit test coverage for backup round-trips.
- Rules this creates or changes: `docs/project/flutter/project-rules.md` PR-D2, PR-D3.

## Migration

None (greenfield).

## Review trigger

Revisit if model count or API payload complexity in v2 justifies `json_serializable`.
