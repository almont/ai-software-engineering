---
name: refining
description: Refine an agreed software plan into a source-grounded Markdown implementation design, resolving technical decisions, contracts, tests, dependencies, and delivery risks before coding.
---

# Refine The Technical Implementation

Read and follow [shared engineering guidance](../../references/engineering.md) throughout this workflow.

Read the saved planning output when available and use the agreed decisions from it, conversation, or a user-supplied document. A prior command invocation is unnecessary when equivalent context is already present. If the problem, scope, or acceptance criteria are missing or materially ambiguous, ask a focused planning question before making dependent technical decisions. Do not invent a plan or expand its scope.

Inspect source, existing instructions, documentation, tests, and Git state without changing application code, tests, configuration, or unrelated documentation. The required Markdown refinement is this phase's output: follow the shared output rules and the target's Git/documentation workflow before writing it. Create or update only that output and its necessary directories. Do not install dependencies or run tests/builds that write to the target. Propose any needed execution and distinguish it from checks actually performed.

## Ground The Approach In The Project

1. Reconcile the agreed plan with current code, architecture, interfaces, dependencies, and test conventions. Identify concrete paths and relevant callers or consumers; distinguish verified impact from inferred impact.
2. Recommend the smallest implementation that satisfies the plan. Explain meaningful alternatives and trade-offs without introducing new layers, dependencies, or architectural migrations unnecessarily.
3. Detail relevant behavior, interfaces and contracts, data changes or migrations, validation, error paths, and integration boundaries. Address security, authorization, reliability, compatibility, and observability in proportion to risk. For legacy or under-tested flows, define a baseline or characterization strategy.
4. Resolve technical decisions in dependency order. Explore questions answerable from source first; for remaining decisions, ask one focused question at a time with why it matters, a recommended answer, and the consequences of alternatives. Wait for the user's answer before finalizing dependent choices; do not treat silence or recommendations as decisions.
5. Break the approach into ordered implementation steps tied to acceptance criteria, expected files, dependencies, and verification. Identify the smallest failing behavior test or reproduction where practical, related checks and frontend validation, and rollout/rollback needs where relevant. Do not claim proposed commands or tests have run.

## Build On The Architecture

When the project has an architecture document or ADRs, follow the accepted ADRs and the agreed parts of the architecture, and treat open decisions in a draft as unresolved. In a new project they replace source as the basis for this phase, and the first slice is the walking skeleton defined under Greenfield Projects in the shared guidance.

- Do not reopen an accepted ADR. If the refinement shows that one is wrong, stop the dependent work, explain the conflict, and return the decision to the user. Record a change through `architecting`, not here.
- If a decision that meets the boundary test is missing, recommend `architecting` for that decision only.
- If a new project has no architecture, say that `architecting` was skipped. If the user continues without it, resolve only the structural decisions this work cannot proceed without and record them in the refinement.

## Delegate Independent Work

Follow Parallel Delegation in the shared guidance. Dispatch parallel read-only subagents for independent investigation of affected paths, callers or consumers, contracts, and test conventions. Keep the technical decisions, the questions to the user, and the refinement file with the primary agent.

## Deliver The Refinement

Generate a Markdown file containing the result of this phase; a chat response alone does not complete `refining`. Follow the target's documentation language and path conventions or the user's requested destination. Otherwise use `docs/plans/<task-slug>/refining.md` in the same task folder as the plan. Link the planning Markdown file when it exists; if the plan was supplied only as conversation context, identify that source honestly instead of inventing a file link. Preserve unrelated files and existing user content under the shared output rules.

Include the plan being refined, source-backed implementation approach and affected paths, relevant contracts and data changes, decisions and trade-offs, ordered steps and checks, risk controls, and remaining assumptions or blockers. Keep detail proportional to the task. Save the file, read it back to verify the result, and return a concise summary in the user's language with a link to the actual Markdown file. If writing is blocked, report the blocker and incomplete delivery; never claim the file was saved.

If a technical choice changes the agreed behavior or scope, return that decision to the user before treating it as settled. If the user requests an interim result, save it as a draft with unresolved blockers clearly identified. Do not call the refinement agreed or ready while material decisions remain unanswered. The next phase is `implementing`; do not start coding automatically. Writing the refinement does not authorize implementation or publication.
