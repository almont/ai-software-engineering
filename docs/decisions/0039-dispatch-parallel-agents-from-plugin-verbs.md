# Dispatch Parallel Agents From Plugin Verbs

## Status

Accepted

## Date

2026-12-07

## Context

The `planning`, `refining`, and `implementing` verbs did no delegation, and the shared reference allowed it only on request. The `project-*` profiles that pin model and effort live in this repository's `.claude/agents/` and do not ship with the plugin; the validator also allows only `.claude-plugin/`, `skills/`, `references/`, and `LICENSE` inside `plugins/almont/`. This repository caps subagents at two, but an installed plugin carries no such settings.

## Decision

- Add a "Parallel Delegation" section to `plugins/almont/references/engineering.md`: with two or more independent, bounded parts, dispatch independent subagents in parallel; trivial lookups stay inline; no fixed cap beyond the client's limits and the target's own policy; no nested delegation; one agent per edited file at a time.
- Specify model and effort with a task table in that reference (`haiku`/`low` for lookup and known checks, `haiku`/`medium` for docs, `sonnet`/`medium` for tests, edits, and scoped review, `opus`/`high` for complex or high-risk review), passed explicitly on each subagent call. No profiles are added to the plugin.
- Keep questions, decisions, integration, final validation, and publication with the primary agent. Subagents in `planning` and `refining` are read-only.
- Each skill gets a short `Delegate Independent Work` section. The validator requires these phrases and the table, with ten new test cases (45 to 55).
- Bump the plugin to `0.4.0`. This repository's cap of two and its governance files are unchanged.

## Consequences

- Independent work runs concurrently, so latency drops and token spend rises with parallelism.
- The table duplicates decision 0032 on purpose, since the plugin must be self-contained; the two can drift and the validator does not compare them.
- Validation checks phrase presence, not meaning or live behavior.
- A target with a lower concurrency cap overrides "no cap".

## Follow-Up

- Confirm in a live Claude Code session that subagent calls apply `model` and `effort`, that dispatch is parallel, and that `planning` and `refining` subagents stay read-only.
- Revisit the table if the model tiers in decision 0032 change.
