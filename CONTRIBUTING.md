# Contributing

This app is governed by [`.agents/skills/flutter-workflow/references/`](.agents/skills/flutter-workflow/references/agent.md). This page is the short, practical version for people joining the project.

These conventions cover the Flutter application. If other stacks are added,
keep their setup and contribution conventions in their own sections; Flutter
commands and checklists do not become requirements for unrelated changes.

## 1. Setup

| Step | Command / action |
|------|------------------|
| Flutter version | `.fvmrc` (latest stable) → `fvm install && fvm use` |
| Dependencies | `fvm flutter pub get` |
| Config | copy `config/<env>.json.example` → `config/<env>.json`, fill local values (never commit them) |
| Code generation | `fvm dart run build_runner build --delete-conflicting-outputs` |
| Localization | `_TBD_` (pending ND-5 decision) |
| Run | `fvm flutter run --flavor dev --dart-define-from-file=config/dev.json` |

Always run Flutter/Dart through the pinned version (CI-2).

## 2. Where things go

- Architecture and placement: `docs/project/flutter/project-rules.md` §A (`Feature First`, L3 Clean Architecture).
- What the app does: `docs/project/flutter/features.md`.
- Before building a feature: `.agents/skills/flutter-workflow/references/checklists/new-feature.md`.

## 3. Branches and commits

- Branches: `trunk-based` (`feat/<short-name>`, `fix/<short-name>`, `chore/<short-name>` from `main`).
- Commits: Conventional Commits (`feat(accounts): ...`) — `.agents/skills/flutter-workflow/references/sop/git-and-pr.md`.

## 4. Pull requests

1. Fill the PR template (it carries the Definition of Done).
2. Run locally: `fvm dart format .`, `fvm flutter analyze`, `fvm flutter test`.
3. Update living docs in the same PR: `CHANGELOG.md` `[Unreleased]`, `docs/project/flutter/features.md`, ADR if architectural.
4. CI must be green (CI/CD provider pending ND-15).

## 5. Changing the rules

- New architectural choice or package: write an ADR (`docs/adr/TEMPLATE.md`).
- Need to break a guardrail: `.agents/skills/flutter-workflow/references/checklists/exception-request.md`.
- Proposing a change to `.agents/skills/flutter-workflow/references/` itself: PR with an entry in `.agents/skills/flutter-workflow/references/CHANGELOG.md`.

## 6. Releases

`.agents/skills/flutter-workflow/references/checklists/release.md` — owned by the project owner.
