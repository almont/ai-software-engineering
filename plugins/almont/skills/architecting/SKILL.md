---
name: architecting
description: Debate and record the hard-to-reverse architecture and stack decisions of a new project or a large architectural change, with researched options and trade-offs, before technical refinement.
---

# Decide The Architecture

Read and follow [shared engineering guidance](../../references/engineering.md) throughout this workflow, including Greenfield Projects.

Read the saved planning output when available and use the agreed decisions from it, conversation, or a user-supplied document. A prior command invocation is unnecessary when equivalent context is already present. If the problem, scope, or the quality attributes that drive the choice are missing, ask a focused planning question first. Do not invent requirements.

Inspect any existing source, instructions, documentation, and Git state without changing them. This phase writes only the architecture document, its ADRs, and their necessary directories. Do not scaffold code, install dependencies, commit, or create configuration or instruction files; in a new project, `implementing` creates what is needed later.

## Frame The Decisions

1. Use the boundary test in the shared guidance to select the hard decisions to debate here. Also collect the cheap cross-cutting choices to record as conventions, and leave everything else to `refining`. Follow the shared guidance's decision order and skip areas the project does not have.
2. Show the user the list, with each decision marked as hard or easy to reverse and why. Keep it as short as the project allows.
3. In an existing project, start from its current architecture and accepted ADRs. Cover only the requested change, and include the migration path and what happens to current behavior. Do not reopen unrelated decisions.

## Research The Options

Check the current version, support status, compatibility, and maturity of candidate technologies against primary sources such as official documentation and release pages. Never recommend a technology from memory alone. Record each source and the date it was checked. If something cannot be checked, label it as unverified and say what would settle it.

## Debate And Decide

1. Handle decisions that are hard to reverse one at a time, in dependency order. Present two or three realistic options in a table whose criteria come from the agreed quality attributes. Give a recommendation, what it makes harder, and what reversing it would cost.
2. Wait for the user's answer before a decision that depends on it. If the user says "challenge", argue for the strongest alternative as its advocate would, state whether your recommendation changed, and ask again.
3. Present choices that are easy to reverse together, as a short list of recommended defaults. Ask for explicit approval of the list or for changes to it. If the user moves one of them to a debate, debate it the same way, but write an ADR only if it meets the boundary test.
4. Prefer the simplest architecture that meets the quality attributes. Say so when a requested option is more complex than the problem requires.
5. If an answer conflicts with the plan or an earlier decision, explain the conflict and resolve it before continuing.

## Delegate Independent Work

Follow Parallel Delegation in the shared guidance. Dispatch parallel read-only subagents to research candidate technologies and, in an existing project, to inspect the affected source. Keep the decisions, the questions to the user, and the files with the primary agent.

## Deliver The Architecture

Follow the target's documentation language, locations, numbering, and formats, or the user's requested destination. Otherwise use:

- `docs/architecture.md`: status, quality attributes, C4 context and container diagrams in Mermaid, conventions, and an index of the decisions. Record approved easy choices as one-line conventions.
- `docs/decisions/NNNN-<slug>.md`: one ADR per decision that meets the boundary test, with status, date, context, options, decision, consequences, and reversibility. Include the sources checked. Use the next free number after inspecting existing files.

An ADR is accepted only when the user explicitly chooses an option. Keep the architecture document marked as a draft, with its open decisions listed, until none is material. Never overwrite an accepted ADR: write a new one that supersedes it, and change only the status line of the old one. Preserve unrelated content and user edits, and exclude secrets and sensitive data.

Save the files, read them back to verify content, links, and that the diagrams match the decisions, and return a concise summary in the user's language with links. If writing is blocked, report the blocker and incomplete delivery; never claim a file was saved.

The next phase is `refining`; do not start it automatically. Writing the architecture does not authorize implementation, migration, or publication.
