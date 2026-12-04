# Platform support

The initializer uses the open Agent Skills format: a skill directory containing
`SKILL.md` with `name` and `description` frontmatter, plus optional scripts,
references, assets, and product metadata.

## Portable layout

`.agents/skills/<skill-name>/SKILL.md` is the canonical project library because
it is discovered by Codex, Cursor, and Antigravity. Claude Code currently uses
`.claude/skills/<skill-name>/SKILL.md`, so the initializer creates a managed
mirror when Claude is selected.

Repository-wide behavior lives in `AGENTS.md`. Claude receives the same baseline
through a small `CLAUDE.md` bridge that imports `AGENTS.md` and
`AGENTS.local.md`. Project-specific commands and selected profile pointers stay
in `AGENTS.local.md` so the shared baseline remains reusable.

The `node-mongodb`, `node-postgres`, and `react` profiles use this same layout:
each skill's relative references and interface metadata are copied completely
to both libraries. Profile descriptions and the root guidance scope each rule
set to its matching application.

Verify skill discovery with the adapter tests before releasing platform changes.
Review added external skills like dependencies: inspect instructions and scripts,
pin a revision, confirm the license, and keep one owner per workflow.

## Explicit team skill

`reposeed-team` is invoked as `$reposeed-team` in Codex or `/reposeed-team` in
Claude Code, Cursor and Antigravity App/CLI. Its Codex metadata disables implicit
invocation; its frontmatter disables model invocation in Claude and Cursor.
Antigravity's manual-only gate relies on the skill and shared instructions.
An old tag in conversation history does not activate a new request.

Selected platforms receive four guarded `reposeed-*` worker definitions under
`.codex/agents/` (TOML), `.claude/agents/`, `.cursor/agents/` or `.agents/agents/`
(Markdown). The skill's `references/platforms.md` records models and host limits.
Untagged requests retain the normal workflow. Native configuration files and
other agents are left alone; worker edits use the existing sync conflict policy.
