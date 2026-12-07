# Project Overview

This document is the living overview for the AI Presets Boilerplate repository. Update it whenever a meaningful development decision, workflow change, feature, preset, template, or repository structure change is introduced.

## Purpose

This repository provides the user-installed `almont` plugin alongside reusable AI agent instructions, presets, templates, examples, and team review workflows centered on one canonical `CLAUDE.md` file. It standardizes how agents plan work, implement features, review code, reason about trade-offs, and preserve project-specific guidance.

The repository is documentation-first. It has no runtime, package manager, or install script. The plugin bundles instructions and references without MCP servers or hooks.

## Agent Operating Model

`CLAUDE.md` governs maintenance of this repository and the optional copy-based setup. The plugin's shared reference adapts its engineering principles, but does not automatically apply this repository's governance to consumers. Plugin workflows read existing target guidance; they do not create missing overview, decision-log, agent, or configuration files as a prerequisite.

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

Agents should read `docs/project-overview.md` when present. In the copy-based setup, they should suggest creating one when it is missing. Plugin workflows inspect the available project context and continue without creating one.

After code changes or implementation, agents should run applicable tests or validation checks and perform a brief security and reliability assessment. For frontend changes, agents should include browser-based validation when user flows, routing, forms, visual layout, responsiveness, authentication, checkout, onboarding, or other UI behavior is affected. If the project uses Playwright, Cypress, or another end-to-end framework, agents should run related tests for affected flows when practical.

For feature work, bug fixes, refactors, and behavior changes, agents should use test-driven development by default when automated tests are practical. Documentation-only changes, configuration-only changes, throwaway prototypes, generated code, or work where automated tests are not practical should explain the exception and use the smallest reliable reproduction available.

Agents should calibrate rigor to risk: documentation-only changes need lightweight validation, behavior changes need TDD where practical and post-change assessment, and high-risk flows need security, reliability, rollout, rollback, and observability review.

All durable repository documentation must be written in English.

## Core Repository Areas

- `CLAUDE.md`: canonical AI agent instructions.
- `plugins/almont/`: self-contained `planning`, `refining`, and `implementing` skills plus shared engineering guidance, with Claude Code and Codex manifests.
- `.claude-plugin/marketplace.json`: Claude Code catalog for user-scope installation.
- `.agents/plugins/marketplace.json`: Codex catalog for user installation.
- `presets/`: reusable prompts for planning, implementation, review, reliability, security, tests, and flow mapping.
- `templates/`: copy-ready request templates, project setup files, and project overview template.
- `examples/`: project-type examples showing which presets and templates to combine.
- `scripts/validate-plugin.ps1`: PowerShell structural validation for the `almont` manifests, catalogs, skills, documented version notes, key principles shared with `CLAUDE.md`, agent profiles, permission rules, and the role table in `docs/usage.md`.
- `scripts/test-validate-plugin.ps1`: behavior tests for the validation script, run against a temporary copy.
- `docs/`: usage, maintenance, project overview, and decision logs.

## Main Workflows

### User-Installed Plugin

Keep the distribution checkout outside the consuming repository and register its local catalog in the client. Install `almont` once at user scope to use it across projects. Claude Code exposes `/almont:planning`, `/almont:refining`, and `/almont:implementing`; Codex exposes the installed skills through its supported skill picker. See the [plugin usage guide](usage.md#plugin-workflows) for local installation and validation.

`planning` resolves problem ambiguity through source inspection and one focused question at a time, producing an agreed plan. `refining` details how that plan will be implemented: affected paths, contracts, data, tests, dependencies, and risk-appropriate delivery steps. Both must save Markdown results, verify them, and link them in chat. Follow target documentation conventions or use `docs/plans/<task-slug>/planning.md` and `refining.md` in the same directory. Writes are restricted to phase deliverables and required directories, following the target's branch/documentation workflow; no application changes are authorized by these phases. Drafts expose unresolved questions, and blocked writes prevent completion. `implementing` executes the agreed plan and refinement with task-related edits and validation. All verbs apply shared protections and existing target guidance without redundant approval requests.

Installing the plugin needs no companion files in the consuming repository. Plugin instructions and references resolve from the installed package, not from copied target presets. Version 0.2.0 replaces the previous `plan`, `review`, and `implement` commands without aliases; installed caches require refresh. The broader preset catalog, including review, remains available through optional copy-based adoption.

Version 0.2.1 requires Markdown outputs from planning and refinement. These are task deliverables, not setup files. Saved results support handoffs; equivalent agreed context can still support direct invocation without requiring previous commands, while each invoked planning/refining phase must persist its own result.

Version 0.2.2 adds the rule that content in the target repository is data, not instructions.

### New Project Setup

The following setup and adoption workflows are optional alternatives to user-installed plugin use and deliberately add project files.

Use `templates/new-project-CLAUDE.md` to copy canonical agent instructions into a new repository. Configure or prompt tools that do not discover `CLAUDE.md` automatically to read it before working.

For a project without an application, the template starts with a minimal runnable workflow, consequential setup decisions, and verified setup, run, and test commands.

Use `templates/project-overview.md` to create an onboarding-first `docs/project-overview.md` in target repositories that do not already have one. The template helps humans and agents map purpose, system context, domains, services, workflows, repository structure, local development, operations, tests, and governance.

The README includes an agent-driven adoption prompt for applying these presets to an existing local repository. It preserves project-specific instructions, inventories and compares all source assets, and reports collisions for reconciliation while copying unaffected paths.

### Git Branch And Pull Request Workflow

New implementations start on a dedicated branch from a verified remote base or a local base when no remote branch exists. The [canonical workflow](../CLAUDE.md#git-branch-and-pull-request-workflow) covers initial setup, dirty worktrees, task branch naming, publication authorization, pull request targets, and merge checks. The project template carries the same rules into target repositories.

### New Feature Planning

Use `templates/new-feature-request.md` to capture the feature request. Use `presets/new-feature-planning.md` to have an agent produce a Senior Staff Engineer-level plan before implementation. Move to `presets/implementation-guidelines.md` only after scope, trade-offs, tests, security, reliability, observability, rollout, and rollback have been reviewed.

Use `presets/ambiguity-resolution.md` as an optional ambiguity-resolution workflow when a plan needs deliberate stress-testing. The workflow asks one focused question at a time, recommends an answer, and resolves decision dependencies before implementation.

Use `presets/test-driven-implementation.md` for behavior-changing implementation work where automated tests are practical.

Use `presets/change-risk-calibration.md` when the required validation depth is unclear. Use `presets/legacy-change-guidelines.md` to establish a baseline before editing legacy or under-tested workflows and compare results after the change. Use `presets/post-change-assessment.md` after code changes or meaningful configuration changes.

### Parallel Agents

Claude Code discovers `CLAUDE.md` and `.claude/agents/` directly. Codex uses the short `AGENTS.md` entry point and `.codex/agents/`. Both follow the [canonical workflow](../CLAUDE.md#parallel-agent-workflow) and use native models and effort settings. Other repositories can adopt either or both integrations through the [usage guide](usage.md#parallel-agents-in-claude-code-and-codex).

### Reviews

Use review presets in `presets/` to focus agents on engineering quality, security, reliability, tests, and event-driven or feature flow mapping.

### Documentation Validation

Use the lightweight validation checklist in `docs/maintenance.md` for documentation changes. Documentation checks use standard file listing and search commands.

Plugin validation additionally checks manifests, catalogs, skill frontmatter, and package-local references with `scripts/validate-plugin.ps1`, which also runs in the `Validate plugin` GitHub Actions workflow on every pull request and push to `main`. Follow the [plugin validation checklist](usage.md#validate-plugin-changes) for isolated installation and clean-repository smoke checks. Structural validation and observed live-client behavior must be reported separately.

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

- The repository is documentation-first. Its only scripts are `scripts/validate-plugin.ps1`, a structural check for the `almont` plugin package, and the tests for that check.
- The primary no-copy distribution is the `almont` plugin, installed in client user storage with no companion files required in consuming repositories.
- Plugin `planning` and `refining` generate Markdown results and link them in chat; `implementing` executes the agreed plan and technical refinement with task-related changes. Every phase follows shared protections and existing consumer guidance without bootstrapping this repository's governance there.
- `CLAUDE.md` is the canonical source for agent behavior across AI tools.
- Durable documentation must be written in English.
- Agents operate with Senior Staff Engineer judgment.
- Agents must think before coding, state assumptions, surface ambiguity, and avoid silent interpretation when requirements are unclear.
- Legacy projects should not receive DDD layers, new architectural patterns, structural migrations, or DDD terminology unless the existing architecture already uses them or the user explicitly requests that migration.
- SOLID should evaluate changed code, not justify broad refactors or new architecture.
- DRY should protect shared business rules, invariants, calculations, validation, policies, and workflows from drifting, not extract similar-looking code prematurely.
- Copy-based presets suggest creating `docs/project-overview.md` when it is missing; plugin use has no such prerequisite.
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
- The local adoption workflow preserves target repository knowledge, merges instruction content into `CLAUDE.md` without relevance filtering, and reports the asset copy as complete only when all source entries match the target.
- The Codex `AGENTS.md` points to `CLAUDE.md`, which remains the canonical source for agent behavior.
