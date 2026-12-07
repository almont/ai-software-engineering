# Route Work Through Specialized Agents

## Status

Accepted

The rule to delegate at least one part of every task is superseded by [decision 0033](0033-delegate-when-it-pays-for-itself.md). The concurrency limit, integration ownership, and shared-instruction layout remain in effect.

## Date

2026-12-06

## Context

The project needs consistent delegation and a way to match model effort to task complexity. Delegating broad or overlapping work can increase usage and create coordination problems.

## Decision

The primary agent delegates at least one bounded part of every task request. Use two concurrent subagents only for independent work. Keep integration and Git actions with the primary agent. Subagents complete their assignments directly.

Keep the workflow in `CLAUDE.md` and the new-project template. Claude Code discovers the canonical instructions directly. Use `AGENTS.md` as a short Codex entry point. This narrows decision 0011 for Codex discovery while keeping shared instructions in one place. Configure the same roles with native models and effort settings in `.claude/` and `.codex/`. Other repositories can adopt either client or both.

## Consequences

Each task gets a specialized contribution. Delegation adds model calls, and a second agent is useful when its work can run independently. The primary agent remains responsible for verification and follows the project Git workflow.

## Follow-Up

Compare elapsed time, usage, and rework on representative tasks before increasing concurrency or effort.
