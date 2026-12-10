<!-- reposeed:begin -->
# Project-local agent context

## Commands

- Add this project's real install, lint, test, and build commands here.

## Flutter workflow

For Flutter work, automatically read `.agents/skills/flutter-workflow/SKILL.md`
and `.agents/skills/flutter-workflow/references/REPOSEED.md` before planning,
scaffolding, or editing code.
For requested initialization or choices blocking authorized implementation, run
greenfield kickoff (orientation first) or brownfield adoption based on real code.
Reuse confirmed answers. Reviews, diagnoses, explanations and planning alone stay
read-only; an empty profile does not authorize adoption writes. An adopted app
follows its saved profile without repeating kickoff.
Apply this workflow only to the Flutter application; other stacks retain their
own conventions. The complete pipeline lives inside the skill and its selected Claude mirror.
App-owned records live in `docs/project/flutter/` and `docs/adr/`.
Keep compatible universal skills, including clarification, planning, code review,
verification and Ponytail; share answers and evidence with the Flutter workflow.
Only commit-messages, maintain-changelog and pr-description are replaced for
Flutter because their output contracts conflict with its Git/PR and docs SOPs.

## Project knowledge

- Read `CONTEXT.md` before making domain or architecture decisions when it exists.
- Read relevant records in `docs/adr/` before changing an established design.
- Update this file when a command or repository-specific convention changes.
<!-- reposeed:end -->

## Originality rules
- Never copy source code, assets, icons, copy text, or pixel-for-pixel screens from any GPL-licensed reference app (or use the names "Paisa" / "Neko"). Build everything from scratch.
- Keep our own design, naming, architecture, and free v1 scope (no premium gates).

## UI & Code Style Rules
- **No inline functions or `_build...` widget methods in screens:** Do not write inline multi-line callbacks or `Widget _build...()` helper methods inside screens; extract UI sections into dedicated `StatelessWidget` classes in the feature's `presentation/widgets/` directory, and keep event callbacks as named private methods.
- **Common functions in `lib/core/const/constant.dart`:** Put shared/reusable helper functions used across screens in `lib/core/const/constant.dart` (accessible via `lib/core/basic_import.dart`), not inside screen files.
- **Common enums in `lib/core/utils/app_enum.dart`:** Put shared/common UI and presentation enums in `lib/core/utils/app_enum.dart` (accessible via `lib/core/basic_import.dart`), not inside screen or widget files.
- **No static strings in screens/widgets:** Never hardcode user-facing string literals in `lib/features/*/presentation/` or `lib/shared/`. Add all strings to `lib/l10n/app_en.arb` (and `app_gu.arb`, `app_hi.arb`) and use `context.l10n`. Run `python3 tool/check_static_strings.py` to check.
