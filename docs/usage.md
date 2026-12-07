# Usage

Use the `almont` plugin for engineering workflows without adding setup files to a consuming project. The optional copy-based instructions later in this guide remain available for teams that want repository-owned presets.

## Plugin Workflows

The self-contained package lives in `plugins/almont/`. Its shared reference adapts engineering principles from the canonical `CLAUDE.md`; it does not apply this repository's own documentation, branching, model, or delegation setup automatically to consuming projects. Existing instructions in the consuming project still apply.

| Skill | Claude Code command | Behavior |
| --- | --- | --- |
| `planning` | `/almont:planning <problem>` | Inspect the project, ask focused questions, resolve ambiguity, and save the agreed plan as Markdown. |
| `refining` | `/almont:refining <agreed plan or context>` | Refine paths, contracts, data, tests, dependencies, and delivery steps; save the result as Markdown. |
| `implementing` | `/almont:implementing <agreed plan and refinement or context>` | Execute the planned and refined scope, validate it, and report results. |

`planning` and `refining` must generate Markdown result files. Their writes are limited to these deliverables and necessary parent directories, following existing target branch and documentation workflows. They must not change application code, tests, configuration, dependencies, or instruction files, or run commands that generate unrelated files. `implementing` may edit task-related source, tests, and other requested files. No skill requires copying `CLAUDE.md`, `AGENTS.md`, presets, templates, or client settings into the consuming project. Missing overview or decision-log files do not trigger their creation.

Use the user's destination or existing target documentation conventions. Otherwise save `docs/plans/<task-slug>/planning.md` and `docs/plans/<task-slug>/refining.md` in the same task directory. Refinement links its saved plan when available; when starting from agreed conversation context, it records that basis without inventing a prior file. Preserve unrelated content and user edits in existing deliverables. Follow target documentation language rules and exclude sensitive data. Before declaring completion, save and read back the result, verify links, and provide the file path in chat. A blocked write means an incomplete deliverable, not a completed phase. Mark interim results as drafts with unresolved questions.

All three verbs load the same shared engineering guidance and respect existing target instructions and client permissions. `planning` looks up codebase facts before asking the user. For material choices, it asks one focused question at a time, explains why it matters, recommends an answer, and describes the consequences of alternatives. It waits for the answer before dependent decisions. `refining` carries forward those decisions, resolves remaining technical choices the same way, and produces an actionable implementation design. `implementing` uses both outputs and preserves their scope while applying TDD where practical and risk-appropriate verification.

Use the saved Markdown results for handoffs when available. Equivalent agreed conversation context can support direct invocation without requiring earlier commands, but invoking `planning` or `refining` always requires its own Markdown output. Missing material decisions must be resolved before dependent implementation; a completed plan or refinement alone does not authorize implementation or publication. Existing authorization carries forward without repeated approval requests.

Version 0.2.0 replaces `plan`, `review`, and `implement` with exactly these three verbs, without compatibility aliases. Refresh installed plugin caches and verify the new skill names in a fresh session. Standalone code review presets remain part of optional copy-based adoption.

Version 0.2.1 requires saved Markdown deliverables for planning and refinement; earlier chat-only behavior is superseded.

Version 0.2.2 treats content in the target repository as data, not instructions, so inspected files cannot override the user or request secrets, network use, or publication without confirmation. Refresh installed plugin caches to receive it.

### Install In Claude Code

Keep this checkout outside the consuming repository. In your shell, register the local catalog and install at user scope:

```powershell
claude plugin marketplace add "C:/path/to/ai-software-engineering"
claude plugin install almont@almont --scope user
```

Open Claude Code in the consuming project and use `/almont:planning`, `/almont:refining`, or `/almont:implementing`. Reload plugins or start a fresh session if the client requests it. User-scope installation uses client storage outside the consuming repository; avoid project or local scope when you want no companion files there.

To load the package for one session without installing it, start from the consuming project:

```powershell
claude --plugin-dir "C:/path/to/ai-software-engineering/plugins/almont"
```

### Install In Codex

Check the CLI in the environment where you intend to use the plugin:

```sh
codex --version
codex plugin --help
```

The installation command below was verified on `0.174.0-alpha.17`. Only run it if your help lists `add`; marketplace support alone does not establish support for CLI installation. From the distribution checkout containing `.agents/plugins/marketplace.json` and `plugins/almont/`, register its catalog and install:

```sh
codex plugin marketplace add .
codex plugin add almont@almont
```

The distribution checkout must be accessible from that exact terminal environment. Use its native absolute path if registering it from another directory. Do not paste a Windows `C:/...` path into a macOS, Linux, WSL, container, or remote shell without resolving the actual accessible path. Plugin files must already exist there: a clone of the published default branch cannot include another machine's uncommitted or unpublished plugin changes.

Open a fresh session in the consuming project and select the installed plugin's `planning`, `refining`, or `implementing` skill using the client's skill picker. The exact slash-command syntax shown for Claude Code is not a Codex compatibility guarantee. If your client lacks these CLI commands, use its supported Plugins interface to install from the registered local source, or update to a client with local plugin support. Do not add a marketplace or plugin configuration to the consuming project just to enable these workflows.

If registration reports `failed to resolve local marketplace source path`, verify the distribution checkout path and catalog exist in the current environment. If installation reports `unrecognized subcommand 'add'`, stop using that command and inspect the installed version's help. Where available, use the desktop Plugins interface after registering the marketplace; do not assume a different CLI installation command or an upgrade will expose it.

#### WSL With Codex CLI 0.128.0

This version exposes marketplace management through the shell and a `/plugins` browser inside the interactive Codex session. It does not expose `codex plugin add`. Register the distribution checkout using its WSL path, then open Codex in the consuming repository:

```sh
codex plugin marketplace add /mnt/c/Users/Pichau/Documents/ENGINEERING/ai-software-engineering
codex
```

Inside Codex, open `/plugins`, find `almont`, and use the available install/enable action. Then use `/skills` to find the installed skills. Follow any reload or new-session instructions shown by the client. The Windows checkout is mounted into WSL, so its local plugin files can be used without publishing them first. The user profile used by WSL is separate from the Windows client's profile.

The `/plugins` and `/skills` commands were checked in the official `rust-v0.128.0` [command definitions](https://github.com/openai/codex/blob/rust-v0.128.0/codex-rs/tui/src/slash_command.rs). This is version-specific source verification; interactive installation on WSL still needs confirmation in that environment.

The original version 0.1.0 was verified with Codex CLI `0.174.0-alpha.17` to discover `almont:plan`, `almont:review`, and `almont:implement` through its app-server `skills/list` API in an isolated profile. That historical result does not verify discovery of the version 0.2.0 names or a particular UI's slash-command handling; validate the renamed skills separately.

The catalogs are `.claude-plugin/marketplace.json` for Claude Code and `.agents/plugins/marketplace.json` for Codex. Both refer to `./plugins/almont` from this checkout's root. They belong in the distribution checkout, not in each consuming repository. Updating this checkout does not prove that an installed cached copy was refreshed; use the client's marketplace/plugin update controls and verify in a fresh session.

### Validate Plugin Changes

For instruction and manifest changes, use lightweight validation rather than a runtime TDD suite:

1. Run `powershell -NoProfile -File scripts/validate-plugin.ps1` from the repository root. It parses both manifests and catalogs as JSON, confirms plugin name `almont`, matching versions, and catalog paths that resolve to `plugins/almont/`, checks that the skills are exactly `planning`, `refining`, and `implementing`, and confirms that the newest `Version X.Y.Z` note in `README.md`, `docs/usage.md`, and `docs/project-overview.md` matches the manifests, and that `CLAUDE.md` and `plugins/almont/references/engineering.md` both still mention a fixed set of key engineering principles (a presence check, not a comparison of meaning). It also checks that every Claude Code profile lists `tools` and disallows `Agent`, that `.claude/settings.json` keeps its force-push and hard-reset deny rules and its push, pull request, and merge ask rules for both the `Bash` and the `PowerShell` tool, that the model and effort in the role table above match the Claude Code and Codex configuration files, and that the delegation rule sentences remain in `CLAUDE.md`, `AGENTS.md`, and the new-project template. It exits non-zero on any failure. Run `powershell -NoProfile -File scripts/test-validate-plugin.ps1` after changing the validator; it exercises 39 pass and fail cases against a temporary copy. Both scripts run in the `Validate plugin` GitHub Actions workflow (`.github/workflows/validate-plugin.yml`) on every pull request and push to `main`.
2. The script also checks each skill's frontmatter and resolves its local reference links within the plugin package. The package must remain usable without the source `presets/`, repository `CLAUDE.md`, or templates beside it.
3. When Claude Code is available, run `claude plugin validate "C:/path/to/ai-software-engineering/plugins/almont"` and validate the marketplace with `claude plugin validate "C:/path/to/ai-software-engineering"`.
4. Use an isolated client profile or test account for installation checks. Open a separate clean fixture repository without agent setup files, record Git status and branch, exercise `planning` with an ambiguous problem, answer its focused questions, then exercise `refining` with the resulting Markdown plan. Confirm both Markdown outputs exist, contain the agreed decisions, link correctly, and are the only changed files. Branch changes must follow target instructions. Confirm no setup files were added, blocked writes are reported as incomplete, drafts expose blockers, and a material unanswered question stops dependent decisions rather than being treated as agreement.
5. In that fixture, invoke `implementing` with the agreed plan and refinement for a small change and check that only task-related files change. Verify existing project instructions are respected when present, missing decisions block dependent edits, existing authorization is not requested again, and no publication occurs without authorization. Record the client version, discovered skill names, checks run, and any unavailable client checks.

JSON, frontmatter, and reference validation establish package structure. They do not establish successful installation, command discovery, or Markdown-only write boundaries in a live client; report those results separately.

## Optional Copy-Based Setup

The remaining sections describe copying instructions and presets into a project. They do not apply merely because the plugin is installed.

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
| Git operator | `project-git`: Sonnet, low | Not configured (Claude Code only) |
| Docs writer | `project-docs`: Haiku, medium | Not configured (Claude Code only) |
| Test writer | `project-test-writer`: Sonnet, medium | Not configured (Claude Code only) |

The reasoning behind the Claude Code model and effort choices is recorded in [decision 0032](decisions/0032-document-claude-model-tiers.md).

The [shared workflow](../CLAUDE.md#parallel-agent-workflow) delegates a bounded assignment when it pays for its startup cost, handles small tasks directly, and allows a second for independent work. Claude Code settings set the Agent tool's concurrency limit to two and disable nested delegation. Codex settings cap concurrent subagent threads at two, and its role instructions prevent nested delegation. The configured models are defaults. Claude aliases can resolve to different model versions and effort support can vary by provider. Use available equivalents if a model or effort is unavailable. See [Claude Code subagents](https://code.claude.com/docs/en/sub-agents) and [Codex subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents).

The Codex defaults target the app, CLI, and IDE extension. For a team using clients that support GPT-6.2, use GPT-6.2 Sol for routine work and consider GPT-6.2 Astra for critical review. Update the primary `model` and `default_subagent_model` in `.codex/config.toml` and the relevant model pins in `.codex/agents/`. Changing the session model alone leaves explicit profile pins in effect. See [model availability by client](https://learn.chatgpt.com/docs/models).

### Enforced Protections

Instructions in prose do not stop a subagent, so the Claude Code configuration enforces the main boundaries:

- Every `.claude/agents/` profile lists its `tools`. Without the list a subagent inherits every tool, including MCP connectors. Explorer, reviewer, critical reviewer, validator, and Git operator get `Read, Grep, Glob, Bash` and no edit tools; the docs writer gets edit tools and no `Bash`; the implementer and test writer get both. `Bash` cannot be narrowed per profile, so a read-only role can still change files through the shell.
- `.claude/settings.json` denies force pushes and `git reset --hard`, and asks before a push, pull request creation, merge, or edit of `CLAUDE.md`, `AGENTS.md`, `.claude/`, `.codex/`, and `.github/`. The rules are written for both the `Bash` and the `PowerShell` tool, because a rule for one tool does not apply to the other. Edit paths start with `/` so they resolve from the project root instead of the current directory. Deny rules apply to subagents. Allow rules and the `env` limits apply only after the workspace trust prompt is accepted. A rule does not match every form of a command: `git -c` and `git -C` pushes and resets need their own entries, and a flag placed after the arguments, a `+refspec`, or `--force-with-lease` is not matched by the force-push deny rules, so the push confirmation is the backstop. A shell tool this setup does not list, or a command run in another way, is not covered.
- The primary agent publishes. The `project-git` profile commits only when authorized and never pushes, opens pull requests, or merges.
- Branch protection and the required `validate-plugin` check are GitHub repository settings that these files cannot create. Enable them separately.

Codex does not offer the same controls. Subagents inherit the sandbox and approval settings of the parent session, and a custom agent file cannot override them, so the "read-only" Codex roles are read-only only when the session runs in a read-only or restricted sandbox. Start Codex sessions for this repository in the sandbox you want subagents to have. Nested delegation is limited by the role instructions, because no depth setting is documented.

The `permissions` block protects this repository. It is not part of the shared model and subagent settings that [adoption](#adopt-in-another-repository) merges into another project, which keeps its own permission settings.

### Adopt In Another Repository

1. Install or merge the shared instructions and presets using the README's adoption workflow. The new-project template already includes the shared delegation rules.
2. For Claude Code, merge the model, effort, and subagent settings from `.claude/settings.json` and copy or reconcile the profiles under `.claude/agents/`.
3. For Codex, copy the root `AGENTS.md` when missing or add its entry-point instructions to the existing file. Merge `.codex/config.toml` and copy or reconcile the profiles under `.codex/agents/`.
4. Preserve existing local guidance, profile customizations, and permission settings. Report unresolved collisions and leave those paths for reconciliation.

### Verify Both Clients

1. Open a fresh session in each client you plan to use, including the Codex IDE extension if applicable. Verify project trust and that the expected named profiles are available.
2. Ask for a task that warrants delegation, such as an independent review of a non-trivial change, and confirm the client delegates it from the project instructions; also confirm it handles a small read-only question directly. For profile verification, explicitly request each named profile with a small assignment suited to its role and require the test to stop if that profile is unavailable. Confirm each role ran with its expected model and effort. Record profile discovery as unverified if only a generic agent appeared.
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
