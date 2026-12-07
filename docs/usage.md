# Usage

This repository is a source of truth for AI agent instructions and review presets.

All durable documentation copied from this repository should remain in English. Agents should act with Senior Staff Engineer judgment, considering scale, operational risk, long-term maintenance, and system sustainability.

Agents should read `docs/project-overview.md` when present. If it is missing, they should inspect the project and suggest creating one before or alongside meaningful implementation work.

After code changes or implementation, agents should run applicable tests or validation checks and perform a brief security and reliability assessment. For frontend changes, agents should include browser-based validation when user flows, routing, forms, visual layout, responsiveness, authentication, checkout, onboarding, or other UI behavior is affected. If the project uses Playwright, Cypress, or another end-to-end framework, agents should run related tests for affected flows when practical.

For feature work, bug fixes, refactors, and behavior changes, agents should use test-driven development by default when automated tests are practical. Documentation-only changes, configuration-only changes, throwaway prototypes, generated code, or work where automated tests are not practical should explain the exception and use the smallest reliable reproduction available.

Agents should use DDD only when it clarifies meaningful business rules, domain boundaries, or invariants in a project that already uses or explicitly asks for that style. Agents should use SOLID to evaluate changed code without justifying broad refactors or new architecture, and use DRY to protect shared business rules without extracting similar-looking code prematurely.

Agents should calibrate rigor to risk: documentation-only changes need lightweight validation, behavior changes need TDD where practical and post-change assessment, and high-risk flows need security, reliability, rollout, rollback, and observability review.

## New Project Setup

1. Copy `templates/new-project-CLAUDE.md` into the target repository as `CLAUDE.md`.
2. Follow [client setup](#adopt-in-another-repository) for Claude Code, Codex, or both.
3. Copy `presets/` and `templates/` completely into the target repository, preserving every file and subdirectory.
4. Copy `templates/project-overview.md` to `docs/project-overview.md` if the target repository does not already have a project overview.
5. Build a minimal runnable workflow for the requested outcome. Record consequential setup decisions and verify the documented setup, run, and test commands.

For existing or legacy repositories, use the README's agent-driven adoption prompt. It inventories all source assets, preserves target-specific instructions and colliding paths, and requires verification of the copy before claiming it is complete. After adoption, use `presets/legacy-change-guidelines.md` to establish a validation baseline before editing legacy or under-tested workflows.

## Starting An Implementation

Follow [the Git branch and pull request workflow](../CLAUDE.md#git-branch-and-pull-request-workflow) before editing tracked files. New implementations start on a dedicated branch from the verified base. Continue existing work on its task branch.

## New Feature Planning

1. Use `templates/new-feature-request.md` to describe the feature request.
2. Use `presets/new-feature-planning.md` to generate a Senior Staff Engineer-level plan.
3. Use `presets/ambiguity-resolution.md` when the plan has meaningful ambiguity or needs deliberate stress-testing.
4. Review scope, trade-offs, security, reliability, observability, test coverage, rollout, and rollback before implementation starts.
5. Use `presets/test-driven-implementation.md` for behavior-changing implementation work where automated tests are practical.
6. Use `presets/implementation-guidelines.md` when the feature is ready to build.

## Parallel Agents In Claude Code And Codex

Start either client at the repository root. Claude Code reads `CLAUDE.md` directly and loads `.claude/settings.json` and the agents in `.claude/agents/`. Codex reads `AGENTS.md`, which directs it to the same `CLAUDE.md`, and loads `.codex/config.toml` and the agents in `.codex/agents/` in a trusted project.

| Role | Claude Code profile and settings | Codex profile and settings |
| --- | --- | --- |
| Primary agent | Sonnet (`sonnet`), medium | GPT-6.1 Sol (`gpt-6.1-sol`), medium |
| Explorer | `project-explorer`: Haiku, low | `project_explorer`: GPT-6 Luna, high |
| Implementer | `project-implementer`: Sonnet, medium | `project_implementer`: GPT-6.1 Sol, medium |
| Validator | `project-validator`: Haiku, low | `project_validator`: GPT-6.1 Sol, low |
| Reviewer | `project-reviewer`: Sonnet, medium | `project_reviewer`: GPT-6.1 Sol, medium |
| Critical reviewer | `project-critical-reviewer`: Opus, high | `project_critical_reviewer`: GPT-6.1 Sol, high |

The [shared workflow](../CLAUDE.md#parallel-agent-workflow) delegates at least one bounded assignment per task request and allows a second for independent work. Claude Code settings set the Agent tool's concurrency limit to two and disable nested delegation. Codex settings cap concurrent subagent threads at two, and its role instructions prevent nested delegation. The configured models are defaults. Claude aliases can resolve to different model versions and effort support can vary by provider. Use available equivalents if a model or effort is unavailable. See [Claude Code subagents](https://code.claude.com/docs/en/sub-agents) and [Codex subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents).

The Codex defaults target the app, CLI, and IDE extension. For a team using clients that support GPT-6.2, use GPT-6.2 Sol for routine work and consider GPT-6.2 Astra for critical review. Update the primary `model` and `default_subagent_model` in `.codex/config.toml` and the relevant model pins in `.codex/agents/`. Changing the session model alone leaves explicit profile pins in effect. See [model availability by client](https://learn.chatgpt.com/docs/models).

### Adopt In Another Repository

1. Install or merge the shared instructions and presets using the README's adoption workflow. The new-project template already includes the shared delegation rules.
2. For Claude Code, merge the model, effort, and subagent settings from `.claude/settings.json` and copy or reconcile the profiles under `.claude/agents/`.
3. For Codex, copy the root `AGENTS.md` when missing or add its entry-point instructions to the existing file. Merge `.codex/config.toml` and copy or reconcile the profiles under `.codex/agents/`.
4. Preserve existing local guidance, profile customizations, and permission settings. Report unresolved collisions and leave those paths for reconciliation.

### Verify Both Clients

1. Open a fresh session in each client you plan to use, including the Codex IDE extension if applicable. Verify project trust and that the expected named profiles are available.
2. Ask for a read-only check and confirm the client delegates it from the project instructions. For profile verification, explicitly request each named profile with a small assignment suited to its role and require the test to stop if that profile is unavailable. Confirm each role ran with its expected model and effort. Record profile discovery as unverified if only a generic agent appeared.
3. Request two independent read-only assignments with the named explorer and validator profiles. Confirm two distinct subagent threads are active at the same time, then confirm both finish with their own result. Sequential runs can verify the profiles but do not verify concurrency.
4. Record the client, version, profile names, and observed results. In Claude Code, use `/agents` to verify discovery and `/tasks` to check model and effort. In Codex, inspect the named threads with `/subagents` in the CLI or the subagent activity in the app or IDE.

### Hand Off Work Between Clients

Use the [PR review request template](../templates/pr-review-request.md) to hand off a specific commit. The author records the task scope, acceptance criteria, validation results, and open risks. The receiving client verifies the commit before reviewing and reports findings against that revision. Keep one owner for edits on the task branch. Use separate branches and worktrees for independent edits.

For a hybrid pilot, review one small Codex-authored change in Claude Code and one Claude Code-authored change in Codex. Confirm in each direction that the reviewer used the named profile, found the expected commit, and could reproduce or independently verify a recorded check. Record either result as pending when the receiving client is unavailable.

## Choosing Presets

- Use `engineering-review.md` for broad staff-level review.
- Use `change-risk-calibration.md` when the right validation depth is unclear.
- Use `new-feature-planning.md` before implementing a non-trivial feature.
- Use `ambiguity-resolution.md` when ambiguity is meaningful, the user asks for deliberate clarification, or a plan needs one-question-at-a-time stress-testing.
- Use `legacy-change-guidelines.md` when working in legacy or under-tested projects.
- Use `post-change-assessment.md` after code changes, behavior changes, or meaningful configuration changes.
- Use `test-driven-implementation.md` when implementing features, bug fixes, refactors, or behavior changes where automated tests are practical.
- Use `security-review.md` for auth, input, data exposure, uploads, dependencies, or webhook risks.
- Use `reliability-review.md` for async, queue, webhook, retry, timeout, and production failure risks.
- Use `test-review.md` before approval when test coverage is uncertain.
- Use `feature-flow-mapping.md` when onboarding to a feature or debugging an end-to-end path.
- Use `event-driven-flow-mapping.md` for queue, event, pub/sub, webhook, or async systems.

## Choosing Examples

- Use `examples/backend-service.md` for backend APIs and services.
- Use `examples/frontend-app.md` for frontend applications.

## Project Overview And Decisions

Read `docs/project-overview.md` to understand the current repository shape and operating model.

Use `templates/project-overview.md` to create a new onboarding-first project overview when a target repository does not already have one.

For meaningful development decisions, create one file under `docs/decisions/` using `templates/decision-log-entry.md`. Update `docs/project-overview.md` when the project purpose, structure, workflow, security model, or maintenance model changes.
