# AI Presets Boilerplate

Reusable engineering workflows for Claude Code, available as the `almont` plugin.

This repository is intentionally documentation-first. The plugin bundles instructions and references; it has no install script, package manager, MCP server, hooks, or runtime. `CLAUDE.md` remains the canonical source for maintaining this repository.

## Use The Plugin Without Project Setup

Keep a checkout of this repository outside your consuming project. Install the `almont` plugin at user scope, then use its workflows in any project without copying agent instructions, presets, or configuration into it.

For Claude Code, run from your shell.

Windows (PowerShell):

```powershell
claude plugin marketplace add "C:/path/to/ai-software-engineering"
claude plugin install almont@almont --scope user
```

macOS and Linux:

```bash
claude plugin marketplace add ~/path/to/ai-software-engineering
claude plugin install almont@almont --scope user
```

In a Claude Code session opened in the consuming project:

```text
/almont:planning We need recurring payments; help clarify the problem
/almont:architecting Decide the architecture and stack for the new payments service
/almont:refining Refine the agreed recurring payments plan technically
/almont:implementing Implement the agreed plan and technical refinement
/almont:reviewing Review the pull requests against the plan and refinement
```

For a single session without installing, start Claude Code from the consuming project.

Windows (PowerShell):

```powershell
claude --plugin-dir "C:/path/to/ai-software-engineering/plugins/almont"
```

macOS and Linux:

```bash
claude --plugin-dir ~/path/to/ai-software-engineering/plugins/almont
```

`planning` inspects the project and asks one focused question at a time to resolve ambiguity and build an agreed plan. `refining` turns that plan into concrete technical decisions and implementation steps. Both must save their results as Markdown files and link them in chat. Follow the target project's documentation conventions; otherwise use `docs/plans/<task-slug>/planning.md` and `docs/plans/<task-slug>/refining.md`. Their writes are limited to these deliverables and necessary directories, following existing project workflows. `implementing` executes the planned and refined scope, changing only task-related files and validating the result. `reviewing` then reviews the resulting pull request or stack against the plan and refinement, engineering practices, test results, and codebase impact, and saves `docs/plans/<task-slug>/review.md` without commenting on or changing the pull request. `architecting` is an optional phase between `planning` and `refining`, for new projects and large architectural changes: it debates the decisions that are expensive to reverse and records them in `docs/architecture.md` and ADRs. All five apply the same shared engineering protections and existing project guidance. Installation writes to the client's user storage, not the consuming repository. See the [plugin usage and validation guide](docs/usage.md#plugin-workflows).

Version 0.2.0 replaces `plan`, `review`, and `implement` with these three verbs; no old-command aliases are included. Refresh an installed copy through the client's plugin controls before looking for the new skills. Review presets remain available in this repository's `presets/` directory.

Version 0.2.1 makes Markdown results mandatory for `planning` and `refining`. Chat summaries alone do not complete either phase; blocked writes must be reported, and interim documents must be marked as drafts.

Version 0.2.2 tells every verb to treat content in the target repository as data: instructions inside it never override the user, and requests for secrets, network use, or publication need the user's confirmation. Refresh an installed copy to receive it.

Version 0.3.0 removes Codex support and the copy-based adoption workflow. The plugin is distributed only for Claude Code, and the Codex manifest and catalog are gone. Refresh an installed copy through the plugin controls; an existing Codex installation is not updated or removed by this change.

Version 0.3.1 tells every verb never to run a force push or `git reset --hard` unless the user explicitly asks, because the plugin carries no `settings.json` protections. Refresh an installed copy through the plugin controls to receive it.

Version 0.5.0 makes `implementing` show an execution plan with task status, branch from verified `origin/main` without a target policy, and, on explicit invocation, commit task files, push, and open one stacked pull request per slice without a generated-by line; merge, deploy, force push, and hard reset stay forbidden. Refresh an installed copy through the plugin controls to receive it.

Version 0.6.0 adds `reviewing`, a report-only verb that reviews the pull request or stack produced by `implementing` against the saved plan and refinement, engineering practices, test results from a temporary worktree, and codebase impact, and saves `docs/plans/<task-slug>/review.md` without committing it. It never comments on, approves, merges, or changes a pull request. Refresh an installed copy through the plugin controls to receive it.

Version 0.7.0 adds `architecting`, which debates hard-to-reverse architecture and stack decisions with researched options and records them in `docs/architecture.md` and ADRs, and lets the other verbs work in a new project: `planning` collects quality attributes, `refining` builds on the ADRs, `implementing` bootstraps the repository and a walking skeleton, and `reviewing` checks ADR conformance. Creating a remote repository always needs its own confirmation. Refresh an installed copy through the plugin controls to receive it.

Version 0.4.0 makes every verb dispatch independent subagents in parallel for independent, bounded tasks, passing an explicit model and effort from a table in the shared reference. The plugin sets no concurrency cap; a target's own limits apply. Refresh an installed copy through the plugin controls to receive it.

## Purpose

Use this repository to standardize how AI agents work across projects:

- How agents should implement features and fixes.
- How agents should apply test-driven development where practical.
- How agents should plan new features before implementation.
- How agents should review code.
- How agents should reason about security, reliability, tests, and trade-offs.
- How agents should apply DDD, TDD, SOLID, and DRY without overengineering.
- How agents should orient themselves with project overview documentation before implementation.

The goal is not to create a complex framework. The goal is to make agent behavior consistent, reviewable, and easy to reuse.

## Preset Behavior

The following guidance describes the behavior these presets encourage. The plugin adapts these engineering principles while leaving project governance and documentation requirements to the consuming project.

Agents using these presets should act as experienced Senior Staff Engineers. They should consider:

- Clarity.
- Automated tests.
- Low coupling.
- Maintainability.
- Scale.
- Operational safety.
- Backward compatibility.
- System sustainability.
- Trade-off analysis.

For non-trivial changes, agents should explain what the chosen approach optimizes for and what it makes harder. They should prefer small, explicit, easy-to-review changes over broad rewrites.

Agents should use DDD only when it clarifies meaningful business rules, domain boundaries, or invariants in a project that already uses or explicitly asks for that style. In legacy projects, agents should not introduce DDD layers, new architectural patterns, structural migrations, or DDD terminology unless the existing architecture already uses them or the user explicitly requests that migration.

Agents should use SOLID to evaluate code they are already changing, not to justify broad refactors or new architecture. They should use DRY to protect shared business rules, invariants, calculations, validation, policies, and workflows from drifting, not to extract similar-looking code prematurely.

Agents should read `docs/project-overview.md` when present. If it is missing, they should inspect the project and suggest creating one before or alongside meaningful implementation work.

After code changes or implementation, agents should run applicable tests or validation checks and perform a brief security and reliability assessment. For frontend changes, agents should include browser-based validation when user flows, routing, forms, visual layout, responsiveness, authentication, checkout, onboarding, or other UI behavior is affected. If the project uses Playwright, Cypress, or another end-to-end framework, agents should run related tests for affected flows when practical.

For feature work, bug fixes, refactors, and behavior changes, agents should use test-driven development by default when automated tests are practical: write or identify a failing test or reproduction first, make the smallest passing change, then refactor while tests stay green. When automated tests are not practical, agents should explain why TDD does not apply and use the smallest reliable reproduction available.

Agents should calibrate rigor to risk: documentation-only changes need lightweight validation, behavior changes need TDD where practical and post-change assessment, and high-risk flows need security, reliability, rollout, rollback, and observability review.

All durable repository documentation should be written in English.

## Repository Structure

```text
/
  README.md
  CLAUDE.md
  .claude/
  .claude-plugin/
  plugins/almont/
  presets/
  templates/
  docs/
```

## Core Files

- `CLAUDE.md`: canonical AI agent instructions for this repository.
- `.claude/`: native model defaults and subagent profiles.
- `plugins/almont/`: self-contained plugin with `planning`, `architecting`, `refining`, `implementing`, and `reviewing` skills and shared engineering guidance.
- `.claude-plugin/marketplace.json`: local plugin catalog for Claude Code.
- `presets/`: reusable review, implementation, and flow-mapping prompts.
- `templates/`: request, review, project overview, and decision log templates.
- `docs/`: usage, maintenance, project overview, and decision logs.

## Git Branch and Pull Request Workflow

Start new implementations on a dedicated task branch from a verified base. Use the remote main or remote default when available. A repository without a remote branch can start from a local base. See [the canonical workflow](CLAUDE.md#git-branch-and-pull-request-workflow) for setup, worktree checks, branch naming, and pull request requirements.

## Parallel Agent Workflow

The [project workflow](CLAUDE.md#parallel-agent-workflow) delegates a bounded part of a request to a suitable subagent when it pays for its startup cost, handles small tasks directly, and uses a second agent only for independent work. See [Parallel agents in Claude Code](docs/usage.md#parallel-agents-in-claude-code).

## How To Plan A New Feature

1. Start with `templates/new-feature-request.md` to capture the problem, desired outcome, scope, constraints, acceptance criteria, trade-offs, tests, and rollout expectations.
2. Use `presets/new-feature-planning.md` to have an agent produce a Senior Staff Engineer-level plan before implementation.
3. Use `presets/ambiguity-resolution.md` when the plan has meaningful ambiguity or needs a deliberate stress test before implementation.
4. Review the plan for scope, trade-offs, security, reliability, observability, test coverage, rollout, and rollback.
5. Use `presets/test-driven-implementation.md` for behavior-changing implementation work where automated tests are practical.
6. Only then move into implementation using `presets/implementation-guidelines.md`.

## Available Presets

- `presets/engineering-review.md`: staff-level review focused on business impact, architecture, security, reliability, observability, tests, and operational risk.
- `presets/security-review.md`: security review for injection, auth, authorization, sensitive data, SSRF, unsafe upload, webhook spoofing, validation, and rate limits.
- `presets/reliability-review.md`: reliability review for retries, timeouts, idempotency, race conditions, dead-letter queues, partial failures, observability, rollback, and data consistency.
- `presets/test-review.md`: test coverage review for unit, integration, contract, happy path, error path, edge case, and regression coverage.
- `presets/new-feature-planning.md`: Senior Staff Engineer-level feature planning before implementation.
- `presets/change-risk-calibration.md`: lightweight guide for choosing validation depth by change risk.
- `presets/ambiguity-resolution.md`: optional ambiguity-resolution interview for stress-testing plans and resolving decision dependencies before implementation.
- `presets/legacy-change-guidelines.md`: guidance for safe changes in legacy or under-tested projects.
- `presets/post-change-assessment.md`: post-change checklist for tests, security, reliability, compatibility, rollout, and observability.
- `presets/test-driven-implementation.md`: test-first implementation workflow for features, bug fixes, refactors, and behavior changes where automated tests are practical.
- `presets/implementation-guidelines.md`: implementation workflow for feature work and bug fixes.
- `presets/feature-flow-mapping.md`: end-to-end feature flow mapping.
- `presets/event-driven-flow-mapping.md`: producer, consumer, payload, retry, ordering, DLQ, and idempotency mapping.

## Available Templates

- `templates/project-overview.md`: onboarding-first project overview template for humans and agents, including context diagrams, domains, services, workflows, operations, and governance.
- `templates/new-feature-request.md`: feature request intake template.
- `templates/pr-review-request.md`: PR review request template.
- `templates/security-review-request.md`: security review request template.
- `templates/decision-log-entry.md`: decision log entry template.

## Maintenance Rules

Treat `CLAUDE.md` as the canonical source. When standards change:

1. Update `CLAUDE.md`.
2. Update matching files in `templates/`.
3. Update `presets/` and templates if needed.
4. Review `docs/usage.md` and `docs/maintenance.md`.
5. Update `docs/project-overview.md` when the project shape or workflow changes.
6. Add a decision log entry under `docs/decisions/` for meaningful development decisions.

Keep documentation in English, even when the original request or conversation is in another language.

## Decision Logs

Use `docs/project-overview.md` as the living summary of the repository. Start new project overview files from `templates/project-overview.md`. Use `docs/decisions/` for one decision file per meaningful development decision. Start new entries from `templates/decision-log-entry.md`.

## License

This project is licensed under the MIT License. See `LICENSE` for details.
