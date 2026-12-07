# Delegate When It Pays For Itself

## Status

Accepted

## Date

2026-12-07

## Context

[Decision 0020](0020-route-work-through-specialized-agents.md) required the primary agent to delegate at least one bounded part of every request that required work, including read-only questions. Its follow-up asked to compare elapsed time, usage, and rework on representative tasks before increasing concurrency or effort; that comparison was not recorded.

Observations from one working session, not a controlled measurement:

- Each subagent started with no context and consumed roughly 45,000 to 50,000 tokens, even for short assignments.
- Delegation paid off for independent verification: a validator found a real default-path bug in a new script, and reviewers found a hard-coded version in a test and a term check that a different sentence could satisfy.
- Delegation added only cost for state checks the primary agent could answer with one command, such as the branch or working tree status.

## Decision

Replace "delegate at least one part of every request" with "delegate a bounded part when it pays for its startup cost". Delegate for:

- independent review or verification of a non-trivial or risky change,
- searches that fan out across many files,
- long or noisy validation,
- work that fits a cheaper profile, such as Git, documentation, or test writing in Claude Code.

Handle small read-only questions, low-risk single-file edits, and facts or Git state found with a few targeted commands directly. High-risk changes, such as authentication, authorization, money movement, migrations, or infrastructure, always get an independent review, so a one-file change does not bypass it. Keep everything else from decision 0020: at most two active subagents, a second only for independent work, one agent per edited file at a time, integration, validation, branch changes, and publication owned by the primary agent, and a notice to the user when needed delegation is unavailable.

Update `CLAUDE.md`, `AGENTS.md`, `templates/new-project-CLAUDE.md`, `README.md`, and `docs/usage.md`, including the client verification step that asked for delegation of a read-only check.

## Consequences

Small tasks cost fewer tokens and less time, and the instructions no longer reward delegation done for its own sake. The primary agent now decides when delegation is warranted, so it can undervalue risk and skip an independent check. The named cases and the rule that high-risk changes always get an independent review are meant to limit that, but "low-risk" and "non-trivial" remain judgments. A second perspective on every task is no longer guaranteed. The evidence above is anecdotal and from a single session.

## Follow-Up

- Record usage and rework on representative tasks, as decision 0020 asked, and revisit the list of cases to delegate.
- Watch for risky changes merged without an independent review and tighten the rule if they appear.
