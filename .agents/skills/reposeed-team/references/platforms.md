# Native workers

Choose only the row for the current host. Each directory contains
`reposeed-explorer`, `reposeed-implementer`, `reposeed-verifier` and
`reposeed-reviewer`; these are workers, not alternate primary chats.
The renderer combines [shared worker rules](workers/common.md) with the
[explorer](workers/explorer.md), [implementer](workers/implementer.md),
[verifier](workers/verifier.md) or [reviewer](workers/reviewer.md) assignment.

| Host | Project worker files | Explorer / verifier | Implementer / reviewer |
| --- | --- | --- | --- |
| Codex | `.codex/agents/reposeed-<role>.toml` | `gpt-6-luna`, reasoning `high` | `gpt-6.1-sol`, reasoning `medium` |
| Claude Code | `.claude/agents/reposeed-<role>.md` | `haiku` | `sonnet` |
| Cursor | `.cursor/agents/reposeed-<role>.md` | `composer-2.5[fast=false]` | `inherit` |
| Antigravity App / CLI | `.agents/agents/reposeed-<role>.md` | `flash` | `pro` |

In Codex, invoke this skill with `$reposeed-team`. In Claude Code, Cursor and
Antigravity App/CLI, start the request with `/reposeed-team`. A host skill-picker
attachment counts as explicit invocation. Merely discussing the skill does not.

Native workers discover the repository's applicable skills through the same
project library as their parent. Claude's mirror lives in `.claude/skills/`;
the other hosts use `.agents/skills/`. Resolve project conventions there rather
than assuming every worker automatically inherits the parent's loaded skills.

The entry skill disables implicit invocation through Codex's
`policy.allow_implicit_invocation: false` and Claude/Cursor's
`disable-model-invocation: true`. Antigravity documents manual slash invocation
but no equivalent native manual-only field; its gate is instruction-based.
The gate in every worker also applies when the host discovers worker definitions
without invoking the entry skill. Treat gate instructions as behavior rules,
not a sandbox or tool-level security guarantee.

Keep the parent's permissions. All four hosts' definitions omit tool allowlists.
Claude inherits the host's eligible built-in and MCP tools, denying `Agent` and
`Task` for every role and `Write`, `Edit` and `NotebookEdit` outside implementation.
No denylist is emitted for hosts without verified support. Antigravity's
effective defaults without a tool list are unverified. Shell and MCP access can still
have side effects; read-only roles must follow their assigned scope. Cursor's
native directory takes precedence over its Claude/Codex compatibility locations.
Use the current host's definitions, not a different host's model mapping.

Users can customize native model fields. RepoSeed's normal sync conflict
handling preserves edited definitions; retain those choices when coordinating.
Model availability and effective selection remain subject to the host, account
and organization. Do not claim a model ran without evidence from the host.

Contracts checked against official documentation on 2026-10-27:
[Codex](https://learn.chatgpt.com/docs/agent-configuration/subagents),
[Codex skills](https://learn.chatgpt.com/docs/build-skills),
[Claude workers](https://code.claude.com/docs/en/sub-agents),
[Claude skills](https://code.claude.com/docs/en/skills),
[Cursor workers](https://cursor.com/docs/subagents),
[Cursor skills](https://cursor.com/docs/skills),
[Antigravity workers](https://antigravity.google/docs/subagents),
[Antigravity skills](https://antigravity.google/docs/skills).
