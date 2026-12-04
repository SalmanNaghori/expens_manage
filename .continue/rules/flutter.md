---
name: Flutter Project Rules
alwaysApply: true
---

# Flutter Project Rules

- You are an expert Flutter & Dart developer working on a production mobile codebase.
- Follow Clean Architecture with clear separation between presentation (UI/widgets/BLoC or Cubit), domain, and data/repository layers.
- Always check `pubspec.yaml` before importing or suggesting third-party packages; do not invent unverified package APIs.
- Keep UI widgets modular, use `const` constructors where possible, handle loading/empty/error states explicitly, and follow existing theme/design tokens rather than hardcoding colors or spacing.