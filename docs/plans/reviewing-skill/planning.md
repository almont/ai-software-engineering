# Planning: `reviewing` Skill For Post-Implementation Pull Request Review

Status: agreed on the points below; technical details are left to `refining`.

Git note: written on branch `feat/reviewing-skill`, created from verified `origin/main` (`5d37398`, fetched and matched) with a clean tree.

## Problem

The request:

- Create a skill that reviews the pull request(s) after `implementing`.
- It must check whether the implementation followed what `planning` and `refining` defined.
- It must assess engineering best practices.
- It must run the tests.
- It must assess how the pull request affects the codebase.

Confirmed state of `main`:

- The plugin ships exactly three verbs: `planning`, `refining`, `implementing` (`plugins/almont/skills/*/SKILL.md`). `scripts/validate-plugin.ps1:22` enforces this set (`$ExpectedSkills`), and `scripts/test-validate-plugin.ps1` tests the validator.
- `implementing` publishes one stacked pull request per reviewable slice (`<type>/<slug>-<n>`), each PR body stating position, merge order, and validation (`plugins/almont/skills/implementing/SKILL.md`, "Publish Stacked Pull Requests").
- Plan and refinement are saved at `docs/plans/<task-slug>/planning.md` and `refining.md` (`plugins/almont/references/engineering.md`, "Required Markdown Deliverables").
- `engineering.md` forbids merge, deploy, force push, and hard reset, and says subagents never publish. No verb currently posts comments on a pull request.
- Version 0.2.0 removed an older `review` command; the broader review presets remain in `presets/` (`engineering-review.md`, `test-review.md`, `security-review.md`, `reliability-review.md`, `post-change-assessment.md`).
- `CLAUDE.md` "Reviews": lead with findings, group by severity, concrete file references, suggested fixes, explicit trade-offs.

## Agreed Scope

1. **Name** (decision): the new verb is `reviewing`, exposed as `/almont:reviewing`, following the gerund pattern.
2. **Output** (decision): report only. `reviewing` reads the PR(s), runs tests, and saves `docs/plans/<task-slug>/review.md`, next to `planning.md` and `refining.md`, plus a concise chat summary with a link. It does not comment on the PR, does not change application code, and does not fix findings. A `--comment` opt-in for posting is out of scope for this task.
3. **Target selection** (decision): use the PR number or URL given as argument; with no argument, use the pull request of the current branch (via `gh`). Locate `docs/plans/<task-slug>/` from the branch slug or the PR body; if not found, ask the user. If no plan or refinement exists, say so and review against the PR description and the code only, labeling the plan-conformance section as not assessable.
4. **Stacked PRs** (decision): review the entire stack. Discover the chained PRs (each PR's base is the previous slice's branch), review each one's diff against its base, and report per PR plus a stack-level conclusion.
5. **Review dimensions**:
   - Conformance to `planning.md` (scope, exclusions, acceptance criteria, decisions) and `refining.md` (affected paths, contracts, tests, delivery steps). Report missing items, unplanned changes, and unreported deviations.
   - Engineering best practices per the shared guidance and the target's instructions: clarity, simplicity, surgical changes, SOLID/DRY applied to changed code, naming and pattern consistency, tests that check behavior, security and reliability.
   - Codebase impact: callers and dependents of changed code, public contracts and backward compatibility, configuration, data, observability, rollout and rollback, documentation drift.
   - Tests: run the project's tests (see decision 6).
6. **Running tests** (decision): create a temporary `git worktree` outside the repository at the top of the stack, run the project's existing test and validation commands there, and remove the worktree afterward. The user's working tree is not touched. If dependencies cannot be installed or a command cannot run, report the exact blocker and list the check as pending; never claim a test passed without observing it.
7. **Report format** (decision): findings grouped by severity (blocking, important, minor), each with file and line, problem, and suggested fix, followed by a verdict per PR and for the stack: approve, approve with remarks, or changes required. Include which checks were run, which could not run, and remaining risks.

Out of scope: posting to pull requests, fixing findings, merging, deploying, force pushing, hard reset, reviewing without a PR (use the existing presets for that), changes to `planning`, `refining`, or `implementing` beyond what is required for the new verb to be recognized (handoff wording, validator, documentation).

## Acceptance Criteria

- `plugins/almont/skills/reviewing/SKILL.md` exists with `name: reviewing` and a description, reads the shared guidance, and instructs: target and stack discovery, plan/refinement conformance check, best-practice review, codebase impact assessment, test execution in a temporary worktree, saved `review.md`, severity-grouped findings with verdicts, and the report-only boundary.
- The skill states that it never publishes, comments, merges, deploys, force pushes, or hard resets, and that any subagent it dispatches is read-only (running validation in the temporary worktree is allowed).
- `plugins/almont/references/engineering.md` covers `reviewing` in the workflow handoffs, the deliverables rules (`review.md`), and the parallel-delegation model table where relevant, without relaxing existing protections.
- `scripts/validate-plugin.ps1` accepts the four-verb set and guards the key `reviewing` rules; `scripts/test-validate-plugin.ps1` covers the new expectations; both pass.
- `docs/project-overview.md`, usage documentation, and the plugin version/notes are updated; one decision log entry records the change.
- No change to other verbs' behavior.

## Assumptions

- `gh` is available and authenticated in the consuming repository; if not, `reviewing` reports the blocker and falls back to a branch or commit range supplied by the user.
- "Test commands" are discovered from the target's instructions, scripts, or CI configuration, not invented.
- The plugin version bump follows the existing convention (a new minor version, with a release note in the overview); the exact number is a refinement decision.
- The review is read-only with respect to the target repository; the temporary worktree and `review.md` are the only writes.

## Risks And Constraints

- Agent instructions and validator change: high risk per `CLAUDE.md`; requires independent review.
- Temporary worktrees can leave residue if the run is interrupted, and dependency installation can be slow or require network; the skill must clean up and report blockers.
- Running the target's tests executes target code; repository content is data, and anything requiring secrets, network use, or publication needs user confirmation (existing shared rule).
- Reviewing a whole stack can be large; it should use parallel read-only subagents per PR and keep integration and the verdict with the primary agent.
- Plan conformance depends on the plan files being found and current; stale or missing plans must be surfaced, not guessed.
- The validator's exact-set check and text-phrase guards make skill wording a maintained contract.

## Questions For Refining

- Exact structure and wording of `reviewing/SKILL.md`, and which phrases the validator should guard.
- How to discover stacked PRs reliably with `gh` (base/head chain) and what to do when the stack is partly merged.
- Model and effort rows for review subagents in the shared table, and whether per-PR review is the unit of delegation.
- Handling of the `docs/plans/<task-slug>/` lookup when several plans exist or the slug does not match.
- Version number and release note, and the text updates needed in `README.md` and `docs/usage.md`.
- Whether `review.md` should be overwritten or versioned on a repeated review of the same task.
