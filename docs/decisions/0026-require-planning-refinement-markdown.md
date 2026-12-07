# Require Planning And Refinement Markdown Deliverables

## Status

Accepted

## Date

2026-12-07

## Context

The user requires `planning` and `refining` to generate Markdown files containing their results. The previous chat-only, read-only instructions conflict with this requirement.

## Decision

Require each invoked phase to save its result, read it back, verify links, and provide its actual path in conversation before reporting completion. Follow user destinations and target documentation conventions; otherwise use `docs/plans/<task-slug>/planning.md` and `docs/plans/<task-slug>/refining.md`. Refinement links its saved plan when available. Save interim results as drafts with unanswered questions, and report blocked writes as incomplete deliverables.

Allow only phase Markdown outputs and necessary directories during planning and refinement. Follow target branch and documentation rules, preserve user content, and keep application code, tests, dependencies, configuration, and instruction files outside these phases' write scope. Retain focused questions, explicit decisions, security and reliability protections, and publication authorization boundaries.

Update both manifests to version 0.2.1. This supersedes the output and write-boundary decisions in [decision 0025](0025-use-planning-refining-implementing-workflow.md). Saved results support handoffs; equivalent agreed context can still support direct invocation without requiring earlier commands. An invoked planning/refining phase always owes its own Markdown output.

## Consequences

Results become durable and reviewable. Planning and refinement now modify documentation, so their Git status is expected to change only for deliverables, with branch operations governed by target instructions. Markdown writes are task results and do not add required consumer setup files or authorize implementation or publication.

## Follow-Up

Verify actual file generation and write boundaries in supported clients after refreshing installed caches. Keep live execution claims separate from structural checks.

## Validation

TDD does not apply to this instruction-only change. Focused PowerShell checks cover aligned manifest versions, exact skill names, shared-reference links, Markdown output requirements, and conflicting stale instructions. `git diff --check` covers tracked whitespace. Live-client execution is unverified; no user installation was modified.
