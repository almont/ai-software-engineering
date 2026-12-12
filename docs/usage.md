# Usage

Use the `almont` plugin for engineering workflows without adding setup files to a consuming project.

## Plugin Workflows

The self-contained package lives in `plugins/almont/`. Its shared reference adapts engineering principles from the canonical `CLAUDE.md`; it does not apply this repository's own documentation, branching, model, or delegation setup automatically to consuming projects. Existing instructions in the consuming project still apply.

| Skill | Claude Code command | Behavior |
| --- | --- | --- |
| `planning` | `/almont:planning <problem>` | Inspect the project, ask focused questions, resolve ambiguity, and save the agreed plan as Markdown. |
| `architecting` | `/almont:architecting <agreed plan or architectural change>` | Debate decisions that are expensive to reverse, with researched options; save `docs/architecture.md` and ADRs. Optional. |
| `refining` | `/almont:refining <agreed plan or context>` | Refine paths, contracts, data, tests, dependencies, and delivery steps; save the result as Markdown. |
| `implementing` | `/almont:implementing <agreed plan and refinement or context>` | Execute the planned and refined scope, validate it, and report results. |
| `reviewing` | `/almont:reviewing <pull request number or URL; empty for the current branch>` | Review the pull request or stack against the plan and refinement, engineering practices, and codebase impact; run the tests in a temporary worktree; save a report. |

`planning` and `refining` must generate Markdown result files. Their writes are limited to these deliverables and necessary parent directories, following existing target branch and documentation workflows. They must not change application code, tests, configuration, dependencies, or instruction files, or run commands that generate unrelated files. `reviewing` writes only `docs/plans/<task-slug>/review.md` in the invoking working tree, uncommitted, plus a temporary worktree outside the repository that it removes; it never comments on, approves, merges, or changes a pull request. `implementing` may edit task-related source, tests, and other requested files. No skill requires copying `CLAUDE.md`, `AGENTS.md`, presets, templates, or client settings into the consuming project. Missing overview or decision-log files do not trigger their creation in an existing project. `architecting` writes only `docs/architecture.md` and ADRs, or the target's equivalents.

Use the user's destination or existing target documentation conventions. Otherwise save `docs/plans/<task-slug>/planning.md` and `docs/plans/<task-slug>/refining.md` in the same task directory. Refinement links its saved plan when available; when starting from agreed conversation context, it records that basis without inventing a prior file. Preserve unrelated content and user edits in existing deliverables. Follow target documentation language rules and exclude sensitive data. Before declaring completion, save and read back the result, verify links, and provide the file path in chat. A blocked write means an incomplete deliverable, not a completed phase. Mark interim results as drafts with unresolved questions.

All five verbs load the same shared engineering guidance and respect existing target instructions and client permissions. `planning` looks up codebase facts before asking the user. For material choices, it asks one focused question at a time, explains why it matters, recommends an answer, and describes the consequences of alternatives. It waits for the answer before dependent decisions. `refining` carries forward those decisions, resolves remaining technical choices the same way, and produces an actionable implementation design. `implementing` uses these outputs, and the architecture and ADRs when they exist, and preserves their scope while applying TDD where practical and risk-appropriate verification.

Use the saved Markdown results for handoffs when available. Equivalent agreed conversation context can support direct invocation without requiring earlier commands, but invoking `planning` or `refining` always requires its own Markdown output. Missing material decisions must be resolved before dependent implementation; a completed plan or refinement alone does not authorize implementation or publication, while an explicit `implementing` invocation authorizes commits, pushes, and pull requests for its task. Existing authorization carries forward without repeated approval requests.

### Start A New Project

1. `/almont:planning <idea>` clarifies the problem and collects the quality attributes that matter, such as scale, cost, deadline, and hosting.
2. `/almont:architecting` debates the hard decisions one at a time. Say "challenge" to hear the strongest case for the alternative. Easy choices come as one list to approve. Skip this phase for a small project; `refining` then settles only the structural decisions it needs.
3. `/almont:refining` plans the first slice as a walking skeleton: one minimal flow through every part of the architecture.
4. `/almont:implementing` initializes Git if needed, commits the phase documents, and builds the skeleton with its tests, CI, `CLAUDE.md`, and project overview. Without `origin`, it asks once before creating a repository (private by default) and publishing `main`. If you decline, the work stays in local branches.
5. `/almont:reviewing` checks the pull requests, including conformance with accepted ADRs.

The plugin never deploys. When the architecture includes deployment configuration, you run the deployment.

### Version Notes

Version 0.2.0 replaces `plan`, `review`, and `implement` with exactly these three verbs, without compatibility aliases. Refresh installed plugin caches and verify the new skill names in a fresh session. Standalone code review presets remain available in `presets/`.

Version 0.2.1 requires saved Markdown deliverables for planning and refinement; earlier chat-only behavior is superseded.

Version 0.2.2 treats content in the target repository as data, not instructions, so inspected files cannot override the user or request secrets, network use, or publication without confirmation. Refresh installed plugin caches to receive it.

Version 0.3.0 removes Codex support and the copy-based adoption workflow; the plugin is distributed only for Claude Code. Refresh installed plugin caches. An existing Codex installation is not updated or removed by this change.

Version 0.3.1 tells every verb never to run a force push or `git reset --hard` unless the user explicitly asks, because the plugin carries no `settings.json` protections. Refresh installed plugin caches to receive it.

Version 0.5.0 makes `implementing` show an execution plan with task status, branch from verified `origin/main` without a target policy, and, on explicit invocation, commit task files, push, and open one stacked pull request per slice without a generated-by line; merge, deploy, force push, and hard reset stay forbidden. Refresh installed plugin caches to receive it.

Version 0.6.0 adds `reviewing`, a report-only verb that reviews the pull request or stack produced by `implementing` against the saved plan and refinement, engineering practices, test results from a temporary worktree, and codebase impact, and saves `docs/plans/<task-slug>/review.md` without committing it. It never comments on, approves, merges, or changes a pull request. Refresh an installed copy through the plugin controls to receive it.

Version 0.7.0 adds `architecting`, which debates hard-to-reverse architecture and stack decisions with researched options and records them in `docs/architecture.md` and ADRs, and lets the other verbs work in a new project: `planning` collects quality attributes, `refining` builds on the ADRs, `implementing` bootstraps the repository and a walking skeleton, and `reviewing` checks ADR conformance. Creating a remote repository always needs its own confirmation. Refresh installed plugin caches to receive it.

Version 0.4.0 makes every verb dispatch independent subagents in parallel for independent, bounded tasks, passing an explicit model and effort from a table in the shared reference. The plugin sets no concurrency cap; a target's own limits apply. Refresh installed plugin caches to receive it.

### Install In Claude Code

Keep this checkout outside the consuming repository. In your shell, register the local catalog and install at user scope:

```shell
claude plugin marketplace add "/path/to/ai-software-engineering"
claude plugin install almont@almont --scope user
```

Open Claude Code in the consuming project and use `/almont:planning`, `/almont:architecting`, `/almont:refining`, `/almont:implementing`, or `/almont:reviewing`. Reload plugins or start a fresh session if the client requests it. User-scope installation uses client storage outside the consuming repository; avoid project or local scope when you want no companion files there.

To load the package for one session without installing it, start from the consuming project:

```shell
claude --plugin-dir "/path/to/ai-software-engineering/plugins/almont"
```

The catalog is `.claude-plugin/marketplace.json`. It refers to `./plugins/almont` from this checkout's root. It belongs in the distribution checkout, not in each consuming repository. Updating this checkout does not prove that an installed cached copy was refreshed; use the client's marketplace/plugin update controls and verify in a fresh session.

### Validate Plugin Changes

For instruction and manifest changes, use lightweight validation rather than a runtime TDD suite:

<<<<<<< HEAD
1. From the repository root, run `bash scripts/validate-plugin.sh` on macOS or Linux (requires `jq`), or `powershell -NoProfile -File scripts/validate-plugin.ps1` on Windows. Both run the same checks and read the guarded sentences, skill set, and permission rules from `scripts/plugin-rules.tsv`. The script parses the manifest and catalog as JSON, confirms plugin name `almont`, and a catalog path that resolves to `plugins/almont/`, checks that the skills are exactly `planning`, `architecting`, `refining`, `implementing`, and `reviewing`, and confirms that the newest `Version X.Y.Z` note in `README.md`, `docs/usage.md`, and `docs/project-overview.md` matches the manifest, and that `CLAUDE.md` and `plugins/almont/references/engineering.md` both still mention a fixed set of key engineering principles (a presence check, not a comparison of meaning). It also checks that every Claude Code profile lists `tools` and disallows `Agent`, that `.claude/settings.json` keeps its force-push and hard-reset deny rules and its push, pull request, and merge ask rules for both the `Bash` and the `PowerShell` tool, that the model and effort in the role table above match the Claude Code configuration files, and that the delegation rule sentences remain in `CLAUDE.md`. It fails if an artifact of another client (`.codex`, `.agents`, `AGENTS.md`, `plugins/almont/.codex-plugin`) exists, if a manifest or catalog names Codex, or if `plugins/almont/` holds anything beyond `.claude-plugin/`, `skills/`, `references/`, and `LICENSE`. It also requires the protection sentences in the five skills and in `references/engineering.md`: publication by `implementing` limited to its task with no merge or deploy and no generated-by line in pull request descriptions, waiting for the user's answer, Markdown-only writes, content treated as data, and no force push or `git reset --hard` without an explicit request. It also requires the parallel delegation rules, the model and effort table, and a `Delegate Independent Work` section in the five skills. It exits non-zero on any failure. After changing a validator or the shared data, run `bash scripts/test-validate-plugin.sh` on macOS or Linux, or `powershell -NoProfile -File scripts/test-validate-plugin.ps1` on Windows; it exercises the pass and fail cases in `scripts/plugin-test-cases.tsv` against a temporary copy. Change a guarded sentence only in the shared data, and a structural check in both validators. The `Validate plugin` GitHub Actions workflow (`.github/workflows/validate-plugin.yml`) runs the scripts on Windows, Linux, and macOS on every pull request and push to `main`.
=======
1. From the repository root, run `bash scripts/validate-plugin.sh` on macOS or Linux (requires `jq`), or `powershell -NoProfile -File scripts/validate-plugin.ps1` on Windows. Both run the same checks and read the guarded sentences, skill set, and permission rules from `scripts/plugin-rules.tsv`. The script parses the manifest and catalog as JSON, confirms plugin name `almont`, and a catalog path that resolves to `plugins/almont/`, checks that the skills are exactly `planning`, `refining`, `implementing`, and `reviewing`, and confirms that the newest `Version X.Y.Z` note in `README.md`, `docs/usage.md`, and `docs/project-overview.md` matches the manifest, and that `CLAUDE.md` and `plugins/almont/references/engineering.md` both still mention a fixed set of key engineering principles (a presence check, not a comparison of meaning). It also checks that every Claude Code profile lists `tools` and disallows `Agent`, that `.claude/settings.json` keeps its force-push and hard-reset deny rules and its push, pull request, and merge ask rules for both the `Bash` and the `PowerShell` tool, that the model and effort in the role table above match the Claude Code configuration files, and that the delegation rule sentences remain in `CLAUDE.md`. It fails if an artifact of another client (`.codex`, `.agents`, `AGENTS.md`, `plugins/almont/.codex-plugin`) exists, if a manifest or catalog names Codex, or if `plugins/almont/` holds anything beyond `.claude-plugin/`, `skills/`, `references/`, and `LICENSE`. It also requires the protection sentences in the four skills and in `references/engineering.md`: publication by `implementing` limited to its task with no merge or deploy and no generated-by line in pull request descriptions, waiting for the user's answer, Markdown-only writes, content treated as data, and no force push or `git reset --hard` without an explicit request. It also requires the parallel delegation rules, the model and effort table, and a `Delegate Independent Work` section in the four skills. It exits non-zero on any failure. After changing a validator or the shared data, run `bash scripts/test-validate-plugin.sh` on macOS or Linux, or `powershell -NoProfile -File scripts/test-validate-plugin.ps1` on Windows; it exercises the pass and fail cases in `scripts/plugin-test-cases.tsv` against a temporary copy. Change a guarded sentence in the skill or reference and in the shared data together, and a structural check in both validators. The `Validate plugin` GitHub Actions workflow (`.github/workflows/validate-plugin.yml`) runs the scripts on Windows, Linux, and macOS on every pull request and push to `main`.
>>>>>>> feat/greenfield-architecting-3
2. The script also checks each skill's frontmatter and resolves its local reference links within the plugin package. The package must remain usable without the source `presets/`, repository `CLAUDE.md`, or templates beside it.
3. When Claude Code is available, run `claude plugin validate "/path/to/ai-software-engineering/plugins/almont"` and validate the marketplace with `claude plugin validate "/path/to/ai-software-engineering"`.
4. Use an isolated client profile or test account for installation checks. Open a separate clean fixture repository without agent setup files, record Git status and branch, exercise `planning` with an ambiguous problem, answer its focused questions, then exercise `refining` with the resulting Markdown plan. Confirm both Markdown outputs exist, contain the agreed decisions, link correctly, and are the only changed files. Branch changes must follow target instructions. Confirm no setup files were added, blocked writes are reported as incomplete, drafts expose blockers, and a material unanswered question stops dependent decisions rather than being treated as agreement.
5. In that fixture, invoke `implementing` with the agreed plan and refinement for a small change and check that only task-related files change. Verify existing project instructions are respected when present, missing decisions block dependent edits, existing authorization is not requested again, and publication follows the stacked pull request rules: an execution plan with task status, task-only commits, one pull request per slice without a generated-by line, and no merge or deploy. Then invoke `reviewing` on the resulting stack and check that `review.md` is saved uncommitted, nothing is posted on the pull requests, the temporary worktree is removed, and a missing plan is reported as not assessable. Record the client version, discovered skill names, checks run, and any unavailable client checks.
6. In an empty directory, run the flow in Start A New Project. Confirm that `planning` collects quality attributes without choosing a stack; that `architecting` waits on each hard decision, answers "challenge", cites sources with dates, labels what it could not check, and writes only its documents; and that a stray local file blocks `implementing`. Decline the remote repository and confirm that nothing is published and the local branches remain. Test the confirmed path only against a disposable private repository. In a project with code, confirm that the flow from item 5 creates no architecture, `CLAUDE.md`, or overview files.

JSON, frontmatter, and reference validation establish package structure. They do not establish successful installation, command discovery, or Markdown-only write boundaries in a live client; report those results separately.

## Repository Workflows

The remaining sections describe how agents work in this repository. They do not apply to consuming projects merely because the plugin is installed.

All durable documentation copied from this repository should remain in English. Agents should act with Senior Staff Engineer judgment, considering scale, operational risk, long-term maintenance, and system sustainability.

Agents should read `docs/project-overview.md` when present. If it is missing, they should inspect the project and suggest creating one before or alongside meaningful implementation work.

After code changes or implementation, agents should run applicable tests or validation checks and perform a brief security and reliability assessment. For frontend changes, agents should include browser-based validation when user flows, routing, forms, visual layout, responsiveness, authentication, checkout, onboarding, or other UI behavior is affected. If the project uses Playwright, Cypress, or another end-to-end framework, agents should run related tests for affected flows when practical.

For feature work, bug fixes, refactors, and behavior changes, agents should use test-driven development by default when automated tests are practical. Documentation-only changes, configuration-only changes, throwaway prototypes, generated code, or work where automated tests are not practical should explain the exception and use the smallest reliable reproduction available.

Agents should use DDD only when it clarifies meaningful business rules, domain boundaries, or invariants in a project that already uses or explicitly asks for that style. Agents should use SOLID to evaluate changed code without justifying broad refactors or new architecture, and use DRY to protect shared business rules without extracting similar-looking code prematurely.

Agents should calibrate rigor to risk: documentation-only changes need lightweight validation, behavior changes need TDD where practical and post-change assessment, and high-risk flows need security, reliability, rollout, rollback, and observability review.

## Starting An Implementation

Follow [the Git branch and pull request workflow](../CLAUDE.md#git-branch-and-pull-request-workflow) before editing tracked files. New implementations start on a dedicated branch from the verified base. Continue existing work on its task branch.

## New Feature Planning

1. Use `templates/new-feature-request.md` to describe the feature request.
2. Use `presets/new-feature-planning.md` to generate a Senior Staff Engineer-level plan.
3. Use `presets/ambiguity-resolution.md` when the plan has meaningful ambiguity or needs deliberate stress-testing.
4. Review scope, trade-offs, security, reliability, observability, test coverage, rollout, and rollback before implementation starts.
5. Use `presets/test-driven-implementation.md` for behavior-changing implementation work where automated tests are practical.
6. Use `presets/implementation-guidelines.md` when the feature is ready to build.

## Parallel Agents In Claude Code

Start Claude Code at the repository root. It reads `CLAUDE.md` directly and loads `.claude/settings.json` and the agents in `.claude/agents/`.

| Role | Claude Code profile and settings |
| --- | --- |
| Primary agent | Sonnet (`sonnet`), medium |
| Explorer | `project-explorer`: Haiku, low |
| Implementer | `project-implementer`: Sonnet, medium |
| Validator | `project-validator`: Haiku, low |
| Reviewer | `project-reviewer`: Sonnet, medium |
| Critical reviewer | `project-critical-reviewer`: Opus, high |
| Git operator | `project-git`: Sonnet, low |
| Docs writer | `project-docs`: Haiku, medium |
| Test writer | `project-test-writer`: Sonnet, medium |

The reasoning behind the Claude Code model and effort choices is recorded in [decision 0032](decisions/0032-document-claude-model-tiers.md).

The [shared workflow](../CLAUDE.md#parallel-agent-workflow) delegates a bounded assignment when it pays for its startup cost, handles small tasks directly, and allows a second for independent work. Claude Code settings set the Agent tool's concurrency limit to two and disable nested delegation. The configured models are defaults. Claude aliases can resolve to different model versions and effort support can vary by provider. Use available equivalents if a model or effort is unavailable. See [Claude Code subagents](https://code.claude.com/docs/en/sub-agents).
The plugin verbs follow their own rule in `plugins/almont/references/engineering.md` (Parallel Delegation): they dispatch independent subagents in parallel with explicit model and effort and set no fixed cap, so a target's own limits apply. The cap of two above is repository-only governance.

### Enforced Protections

Instructions in prose do not stop a subagent, so the Claude Code configuration enforces the main boundaries:

- Every `.claude/agents/` profile lists its `tools`. Without the list a subagent inherits every tool, including MCP connectors. Explorer, reviewer, critical reviewer, validator, and Git operator get `Read, Grep, Glob, Bash` and no edit tools; the docs writer gets edit tools and no `Bash`; the implementer and test writer get both. `Bash` cannot be narrowed per profile, so a read-only role can still change files through the shell.
- `.claude/settings.json` denies force pushes and `git reset --hard`, and asks before a push, pull request creation, merge, or edit of `CLAUDE.md`, `.claude/`, and `.github/`. The rules are written for both the `Bash` and the `PowerShell` tool, because a rule for one tool does not apply to the other. Edit paths start with `/` so they resolve from the project root instead of the current directory. Deny rules apply to subagents. Allow rules and the `env` limits apply only after the workspace trust prompt is accepted. A rule does not match every form of a command: `git -c` and `git -C` pushes and resets need their own entries, and a flag placed after the arguments, a `+refspec`, or `--force-with-lease` is not matched by the force-push deny rules, so the push confirmation is the backstop. A shell tool this setup does not list, or a command run in another way, is not covered.
- The primary agent publishes. The `project-git` profile commits only when authorized and never pushes, opens pull requests, or merges.
- Branch protection and the required `validate-plugin`, `validate-plugin-unix (ubuntu-latest)`, and `validate-plugin-unix (macos-latest)` checks are GitHub repository settings that these files cannot create. Enable them separately.

The `permissions` block protects this repository. It is not part of the shared model and subagent settings that other projects would copy from this repository.

### Verify Agents

1. Open a fresh Claude Code session at the repository root. Verify project trust and that the expected named profiles are available.
2. Ask for a task that warrants delegation, such as an independent review of a non-trivial change, and confirm the client delegates it from the project instructions; also confirm it handles a small read-only question directly. For profile verification, explicitly request each named profile with a small assignment suited to its role and require the test to stop if that profile is unavailable. Confirm each role ran with its expected model and effort. Record profile discovery as unverified if only a generic agent appeared.
3. Request two independent read-only assignments with the named explorer and validator profiles. Confirm two distinct subagent threads are active at the same time, then confirm both finish with their own result. Sequential runs can verify the profiles but do not verify concurrency.
4. Record the Claude Code version, profile names, and observed results. Use `/agents` to verify discovery and `/tasks` to check model and effort.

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

## Project Overview And Decisions

Read `docs/project-overview.md` to understand the current repository shape and operating model.

Use `templates/project-overview.md` to create a new onboarding-first project overview when a target repository does not already have one.

For meaningful development decisions, create one file under `docs/decisions/` using `templates/decision-log-entry.md`. Update `docs/project-overview.md` when the project purpose, structure, workflow, security model, or maintenance model changes.
