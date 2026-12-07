# Use Planning, Refining, And Implementing Workflows

## Status

Accepted

The chat-only output and read-only boundaries are superseded by [decision 0026](0026-require-planning-refinement-markdown.md). Validation below describes version 0.2.0 before mandatory Markdown deliverables.

## Date

2026-12-07

## Context

The user wants three distinct phases: discuss a problem and resolve ambiguity to build a plan, refine how that plan will be implemented, and implement the planned and refined scope. The original `plan`, `review`, and `implement` verbs do not express this progression.

## Decision

Replace the plugin's three skills with exactly `planning`, `refining`, and `implementing`. Release the renamed interface as version 0.2.0 in both manifests. This supersedes the initial verb selection in [decision 0024](0024-distribute-almont-as-user-plugin.md), while preserving its instruction-only distribution and consumer boundaries.

`planning` inspects available project evidence and interviews the user one focused question at a time, with recommendations and consequences, until the problem, scope, and acceptance criteria support an agreed plan. `refining` consumes that plan and resolves technical choices into concrete paths, contracts, data changes, test strategy, and ordered delivery steps. Both remain read-only and return results in conversation. `implementing` consumes the agreed plan and technical refinement, makes task-related edits, and validates the result.

All phases load the same shared engineering protections and respect existing target instructions. Carry decisions through conversation or user-supplied artifacts without requiring saved files or redundant command invocations. Resolve missing material decisions before dependent work. Planning and refinement do not themselves authorize edits, scope expansion, or publication; honor actual user authorization throughout.

## Consequences

Problem discovery and technical design have distinct outputs, while implementation retains TDD where practical, risk-based validation, scope controls, and publication boundaries. The old names have no compatibility aliases; users must refresh installed caches and update invocations. The standalone review verb is removed; optional copy-based review presets remain available.

The package remains self-contained and creates no consumer setup files. This change updates instructions, metadata, and documentation; structural checks cannot establish live-client discovery or conversational behavior. Historical version 0.1.0 validation remains historical evidence only.

## Follow-Up

Validate the renamed skills in supported clients after refreshing an isolated installation. Exercise an ambiguous problem through all phases, confirm read-only phases preserve Git state, and verify implementation retains scope and protections. Keep observed validation separate from pending client checks.

## Validation

- PowerShell checks passed for both JSON manifests and catalogs, matching version 0.2.0, catalog source resolution, exactly three skill directories, matching frontmatter names, shared engineering links, and package-local reference boundaries.
- Documentation whitespace checks and `git diff --check` passed. Old names appear only in migration notes and explicitly historical validation.
- An independent static review found no actionable defects in the workflows, handoffs, shared protections, or documentation. Security and reliability protections remain shared by all verbs; no runtime, credentials, permissions, or publishing behavior were added.
- TDD does not apply to this instruction-only change. The bundled Python validator could not run because the installed `python.exe` alias was inaccessible; focused PowerShell checks covered package structure instead. Live-client installation, renamed-skill discovery, and conversational execution remain unverified; prior version 0.1.0 results do not cover this release.
