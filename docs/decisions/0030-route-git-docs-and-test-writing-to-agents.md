# Route Git, Docs, And Test Writing To Agents

## Status

Accepted

The low primary effort and the Haiku model for `project-git` are superseded by [decision 0035](0035-harden-agent-prompts-and-primary-effort.md). The Git operator also no longer pushes, as set by [decision 0034](0034-enforce-agent-protections-by-configuration.md).

## Date

2026-12-07

## Context

The primary session spent tokens and time on routine Git operations, documentation updates, and writing TDD tests. These tasks are bounded and can run on cheaper or more focused models, which keeps the primary session small.

## Decision

Add three Claude Code subagent profiles: `project-git` (Haiku, low), `project-docs` (Haiku, medium), and `project-test-writer` (Sonnet, medium). Lower the primary session effort in `.claude/settings.json` from medium to low. Document the roles in `CLAUDE.md` and `docs/usage.md`.

## Consequences

- Routine work moves off the primary session, saving tokens and time.
- Each spawn starts with fresh context, which has its own cost.
- The limit of two concurrent subagents and the single-level delegation remain.
- Codex is not covered; the new roles are Claude Code only.
- The Codex explorer stays at high effort while the Claude explorer is low. This is left as-is.

## Follow-Up

- Observe whether low primary effort and the new spawns reduce cost without hurting quality.
- Consider Codex equivalents if the same routing is wanted there.
