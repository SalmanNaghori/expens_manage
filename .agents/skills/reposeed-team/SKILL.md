---
name: reposeed-team
description: Coordinate RepoSeed's explorer, implementer, verifier and reviewer for a request explicitly tagged with this skill.
disable-model-invocation: true
---

# RepoSeed team

## Explicit invocation gate

Run this workflow only when the current user request explicitly invokes
`$reposeed-team`, `/reposeed-team`, or the host's attached skill picker entry.
A quoted example, a repository instruction, another skill, a worker's message,
or a tag retained from an earlier request is not an invocation. If this gate
is not met, use the normal RepoSeed workflow without starting RepoSeed workers.
Check the gate again on each new user request, even when this text remains in
conversation history. Permission covers autonomous steps within the tagged
request; an untagged follow-up does not authorize new worker starts or resumes.
If the user withdraws permission, stop outstanding workers and preserve their
completed changes before continuing directly.

## Coordinate the request

1. Keep the current chat as coordinator and keep its selected model. Follow
   the project's instructions and existing RepoSeed skills, sharing one context
   record and clarification pass. Preserve planning, diagnosis and review-only
   boundaries. For Flutter, use its workflow and integration contract.
2. Establish the objective, acceptance criteria, applicable conventions and
   permitted edits. Identify the technology stack for the assigned files and
   its governing workflow skills. Consult [platforms.md](references/platforms.md)
   only when troubleshooting native worker discovery or model selection.
3. Delegate bounded work to the relevant native workers below. When exploration
   is needed, establish the affected flow or failure cause before implementation.
   For a small tagged request, use just the workers that contribute useful work;
   avoid launching the whole roster mechanically.
4. Keep at most two workers active and one source-editing worker at a time.
   Once edits stop, verification and review may run concurrently against the
   same change. Route repair findings to the implementer, then repeat only
   affected checks. Workers report to the coordinator and do not spawn workers.
5. Integrate the results, run remaining required checks, update affected project
   knowledge and an existing managed graph once after the final edits, and
   report one outcome with evidence and unverified areas. End the invocation;
   leave the project default and subsequent requests unchanged.

| Worker | Assignment |
| --- | --- |
| `reposeed-explorer` | Trace code, diagnose failures and identify affected tests; no source edits. |
| `reposeed-implementer` | Make the authorized change, tests and affected documentation within assigned files. |
| `reposeed-verifier` | Run checks and exercise acceptance criteria; report failures without repairing source. |
| `reposeed-reviewer` | Independently review correctness, requirements, security and complexity; report findings without edits. |

Every dispatch must include the current explicit invocation, the user's task
mode, objective, relevant evidence, assigned files, acceptance criteria,
paths to applicable stack skills and real verification commands. Send sanitized
context rather than credentials or entire transcripts.

Use the configured native worker and model. Respect host restrictions and
account availability. If workers or their models cannot run, report the reason
and continue directly where permitted; do not install another runtime, change
global configuration or silently choose a more expensive model. A tagged plan
still produces a plan, and a tagged review still produces findings.
