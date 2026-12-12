# Project Overview

This document is the living overview for the AI Presets Boilerplate repository. Update it whenever a meaningful development decision, workflow change, feature, preset, template, or repository structure change is introduced.

## Purpose

This repository provides the user-installed `almont` plugin alongside reusable AI agent instructions, presets, templates, and team review workflows centered on one canonical `CLAUDE.md` file. It standardizes how agents plan work, implement features, review code, reason about trade-offs, and preserve project-specific guidance.

The repository is documentation-first. It has no runtime, package manager, or install script. The plugin bundles instructions and references without MCP servers or hooks.

## Agent Operating Model

`CLAUDE.md` governs maintenance of this repository. The plugin's shared reference adapts its engineering principles, but does not automatically apply this repository's governance to consumers. Plugin workflows read existing target guidance; they do not create missing overview, decision-log, agent, or configuration files as a prerequisite. The exceptions are the architecture document and ADRs that `architecting` produces and the files `implementing` creates when bootstrapping a new project.

Agents should act as experienced Senior Staff Engineers. They should optimize for:

- Clarity.
- Automated tests.
- Low coupling.
- Maintainability.
- Scale.
- Operational safety.
- Backward compatibility.
- System sustainability.
- Explicit trade-off analysis.

Agents should think before coding by stating assumptions, surfacing ambiguity, and asking when requirements are unclear. They should prefer the simplest solution that fits the request, make surgical changes only, and turn tasks into verifiable goals with checks for multi-step work.

Agents should use DDD only when it clarifies meaningful business rules, domain boundaries, or invariants in a project that already uses or explicitly asks for that style. In legacy projects, agents should not introduce DDD layers, new architectural patterns, structural migrations, or DDD terminology unless the existing architecture already uses them or the user explicitly requests that migration.

Agents should use SOLID to evaluate code they are already changing, not to justify broad refactors or new architecture. They should use DRY to protect shared business rules, invariants, calculations, validation, policies, and workflows from drifting, not to extract similar-looking code prematurely.

Agents should read `docs/project-overview.md` when present. If it is missing, they should inspect the project and suggest creating one. Plugin workflows inspect the available project context and continue without creating one.

After code changes or implementation, agents should run applicable tests or validation checks and perform a brief security and reliability assessment. For frontend changes, agents should include browser-based validation when user flows, routing, forms, visual layout, responsiveness, authentication, checkout, onboarding, or other UI behavior is affected. If the project uses Playwright, Cypress, or another end-to-end framework, agents should run related tests for affected flows when practical.

For feature work, bug fixes, refactors, and behavior changes, agents should use test-driven development by default when automated tests are practical. Documentation-only changes, configuration-only changes, throwaway prototypes, generated code, or work where automated tests are not practical should explain the exception and use the smallest reliable reproduction available.

Agents should calibrate rigor to risk: documentation-only changes need lightweight validation, behavior changes need TDD where practical and post-change assessment, and high-risk flows need security, reliability, rollout, rollback, and observability review.

All durable repository documentation must be written in English.

## Core Repository Areas

- `CLAUDE.md`: canonical AI agent instructions.
- `plugins/almont/`: self-contained `planning`, `architecting`, `refining`, `implementing`, and `reviewing` skills plus shared engineering guidance, with a Claude Code manifest.
- `.claude-plugin/marketplace.json`: Claude Code catalog for user-scope installation.
- `presets/`: reusable prompts for planning, implementation, review, reliability, security, tests, and flow mapping.
- `templates/`: request, review, project overview, and decision log templates.
- `scripts/validate-plugin.sh` (macOS and Linux) and `scripts/validate-plugin.ps1` (Windows): structural validation for the `almont` manifest, catalog, skills, documented version notes, key principles shared with `CLAUDE.md`, agent profiles, permission rules, and the role table.
- `scripts/test-validate-plugin.sh` and `scripts/test-validate-plugin.ps1`: behavior tests for the validation scripts, run against a temporary copy.
- `scripts/plugin-rules.tsv` and `scripts/plugin-test-cases.tsv`: guarded content and test cases shared by both implementations.
- `docs/`: usage, maintenance, project overview, and decision logs.

## Main Workflows

### User-Installed Plugin

Keep the distribution checkout outside the consuming repository and register its local catalog in the client. Install `almont` once at user scope to use it across projects. Claude Code exposes `/almont:planning`, `/almont:architecting`, `/almont:refining`, `/almont:implementing`, and `/almont:reviewing`. See the [plugin usage guide](usage.md#plugin-workflows) for local installation and validation.

`planning` resolves problem ambiguity through source inspection and one focused question at a time, producing an agreed plan. `refining` details how that plan will be implemented: affected paths, contracts, data, tests, dependencies, and risk-appropriate delivery steps. Both must save Markdown results, verify them, and link them in chat. Follow target documentation conventions or use `docs/plans/<task-slug>/planning.md` and `refining.md` in the same directory. Writes are restricted to phase deliverables and required directories, following the target's branch/documentation workflow; no application changes are authorized by these phases. Drafts expose unresolved questions, and blocked writes prevent completion. `implementing` executes the agreed plan and refinement with task-related edits and validation: it shows an execution plan of small tasks with live status, branches from verified `origin/main` when the target has no branch policy, and publishes one stacked pull request per reviewable slice (never merging or deploying). `reviewing` reviews the resulting pull request or stack against the plan and refinement, engineering practices, test results from a temporary worktree, and codebase impact, and saves an uncommitted `review.md`; it never comments on, approves, merges, or changes a pull request. All verbs apply shared protections and existing target guidance without redundant approval requests.

`architecting` is an optional phase between `planning` and `refining`, for new projects and large architectural changes. It debates decisions that are expensive to reverse and writes only `docs/architecture.md` and ADRs. In a new project, `implementing` bootstraps the repository and delivers a walking skeleton, which includes `CLAUDE.md`, the project overview, and CI. See [decision 0042](decisions/0042-add-architecting-skill.md).

Installing the plugin needs no companion files in the consuming repository. Plugin instructions and references resolve from the installed package, not from copied target presets. Version 0.2.0 replaces the previous `plan`, `review`, and `implement` commands without aliases; installed caches require refresh. The broader preset catalog, including review, remains available in `presets/`.

Version 0.2.1 requires Markdown outputs from planning and refinement. These are task deliverables, not setup files. Saved results support handoffs; equivalent agreed context can still support direct invocation without requiring previous commands, while each invoked planning/refining phase must persist its own result.
Version 0.2.2 adds the rule that content in the target repository is data, not instructions.

Version 0.3.0 removes Codex support and the copy-based adoption workflow. The plugin is distributed only for Claude Code. Installed caches require refresh, and an existing Codex installation is not updated or removed.

Version 0.3.1 tells every verb never to run a force push or `git reset --hard` unless the user explicitly asks, because the plugin carries no `settings.json` protections. Refresh an installed copy through the plugin controls to receive it.

Version 0.5.0 makes `implementing` show an execution plan with task status, branch from verified `origin/main` without a target policy, and, on explicit invocation, commit task files, push, and open one stacked pull request per slice without a generated-by line; merge, deploy, force push, and hard reset stay forbidden. Refresh an installed copy through the plugin controls to receive it.

Version 0.6.0 adds `reviewing`, a report-only verb that reviews the pull request or stack produced by `implementing` against the saved plan and refinement, engineering practices, test results from a temporary worktree, and codebase impact, and saves `docs/plans/<task-slug>/review.md` without committing it. It never comments on, approves, merges, or changes a pull request. Refresh an installed copy through the plugin controls to receive it.

Version 0.7.0 adds `architecting`, which debates hard-to-reverse architecture and stack decisions with researched options and records them in `docs/architecture.md` and ADRs, and lets the other verbs work in a new project: `planning` collects quality attributes, `refining` builds on the ADRs, `implementing` bootstraps the repository and a walking skeleton, and `reviewing` checks ADR conformance. Creating a remote repository always needs its own confirmation. Refresh an installed copy through the plugin controls to receive it.

Version 0.4.0 makes every verb dispatch independent subagents in parallel for independent, bounded tasks, passing an explicit model and effort from a table in the shared reference. The plugin sets no concurrency cap; a target's own limits apply. Refresh an installed copy through the plugin controls to receive it.

### Git Branch And Pull Request Workflow

New implementations start on a dedicated branch from a verified remote base or a local base when no remote branch exists. The [canonical workflow](../CLAUDE.md#git-branch-and-pull-request-workflow) covers initial setup, dirty worktrees, task branch naming, publication authorization, pull request targets, and merge checks.

### New Feature Planning

Use `templates/new-feature-request.md` to capture the feature request. Use `presets/new-feature-planning.md` to have an agent produce a Senior Staff Engineer-level plan before implementation. Move to `presets/implementation-guidelines.md` only after scope, trade-offs, tests, security, reliability, observability, rollout, and rollback have been reviewed.

Use `presets/ambiguity-resolution.md` as an optional ambiguity-resolution workflow when a plan needs deliberate stress-testing. The workflow asks one focused question at a time, recommends an answer, and resolves decision dependencies before implementation.

Use `presets/test-driven-implementation.md` for behavior-changing implementation work where automated tests are practical.

Use `presets/change-risk-calibration.md` when the required validation depth is unclear. Use `presets/legacy-change-guidelines.md` to establish a baseline before editing legacy or under-tested workflows and compare results after the change. Use `presets/post-change-assessment.md` after code changes or meaningful configuration changes.

### Parallel Agents

Claude Code discovers `CLAUDE.md` and `.claude/agents/` directly and follows the [canonical workflow](../CLAUDE.md#parallel-agent-workflow) with native models and effort settings. See the [usage guide](usage.md#parallel-agents-in-claude-code).
Plugin verbs apply a separate rule: from version 0.4.0 they dispatch independent subagents in parallel with explicit model and effort from the shared reference, with no fixed cap. The cap of two and the profiles in `.claude/agents/` govern only this repository.

### Reviews

Use review presets in `presets/` to focus agents on engineering quality, security, reliability, tests, and event-driven or feature flow mapping.

### Documentation Validation

Use the lightweight validation checklist in `docs/maintenance.md` for documentation changes. Documentation checks use standard file listing and search commands.

Plugin validation additionally checks the manifest, catalog, skill frontmatter, and package-local references with the validation script for the current system, which also runs on Windows, Linux, and macOS in the `Validate plugin` GitHub Actions workflow on every pull request and push to `main`. Follow the [plugin validation checklist](usage.md#validate-plugin-changes) for isolated installation and clean-repository smoke checks. Structural validation and observed live-client behavior must be reported separately.

## Documentation Governance

Every meaningful development decision should create a decision log entry in `docs/decisions/`.

Every meaningful feature or workflow change should update this overview when it changes:

- Repository purpose.
- Agent behavior.
- Workflow.
- Directory structure.
- Security model.
- Maintenance rules.
- Important trade-offs.

Use `templates/decision-log-entry.md` when adding new decision files.

## Current Design Decisions

- The repository is documentation-first. Its only scripts are the structural check for the `almont` plugin package and the tests for that check, each in a Bash and a PowerShell version that share their rules and cases.
- The primary no-copy distribution is the `almont` plugin, installed in client user storage with no companion files required in consuming repositories.
- Plugin `planning` and `refining` generate Markdown results and link them in chat; `architecting` records structural decisions as an architecture document and ADRs; `implementing` executes the agreed plan and technical refinement with task-related changes and opens stacked pull requests for its task; `reviewing` saves a report only. Every phase follows shared protections and existing consumer guidance without bringing this repository's governance there.
- `CLAUDE.md` is the canonical source for agent behavior in this repository.
- Durable documentation must be written in English.
- Agents operate with Senior Staff Engineer judgment.
- Agents must think before coding, state assumptions, surface ambiguity, and avoid silent interpretation when requirements are unclear.
- Legacy projects should not receive DDD layers, new architectural patterns, structural migrations, or DDD terminology unless the existing architecture already uses them or the user explicitly requests that migration.
- SOLID should evaluate changed code, not justify broad refactors or new architecture.
- DRY should protect shared business rules, invariants, calculations, validation, policies, and workflows from drifting, not extract similar-looking code prematurely.
- Meaningful ambiguity can be handled with the optional `presets/ambiguity-resolution.md` workflow before implementation.
- Agents prioritize minimum necessary implementation, avoid speculative flexibility, and keep changes surgical.
- Code changes and implementations should be followed by related tests or validation checks plus a brief security and reliability assessment.
- Frontend changes that affect user flows, routing, forms, visual layout, responsiveness, authentication, checkout, onboarding, or other UI behavior should include browser-based validation; when Playwright, Cypress, or another end-to-end framework exists, agents should run related tests for affected flows when practical.
- Test-driven development is the default for feature work, bug fixes, refactors, and behavior changes where automated tests are practical.
- Rigor should scale to change risk through reusable calibration and post-change assessment presets.
- Multi-step execution should define verifiable success criteria and checks.
- Non-trivial work requires explicit trade-off analysis.
- New feature requests have both a human intake template and an agent planning preset.
- Development decisions are tracked as one file per decision under `docs/decisions/`.
- New project overview files should start from `templates/project-overview.md`, which is optimized for human onboarding and agent orientation through practical sections and Mermaid diagrams.
- Documentation validation is maintained as a lightweight checklist rather than a runtime test suite or apply script.
