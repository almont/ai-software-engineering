# Planning: Task Breakdown, Status Tracking, And Stacked Pull Requests In `implementing`

Status: agreed on the points below; technical details are left to `refining`.

Git note: written on branch `feat/implementing-stacked-prs`, created from verified `origin/main` (`8467228`, fetched and matched) with a clean tree.

## Problem

The request:

- `implementing` must break work into small tasks, show the execution plan, and keep updating implementation status.
- `implementing` must end with a summary and the pull request.
- `implementing` always follows the Git branch workflow starting from `main`.
- Pull request descriptions must not contain the `🤖 Generated with Claude Code` line.
- Pull requests must be small and reviewable to limit breakage; stacking pull requests is allowed.

Confirmed state of `main`:

- `plugins/almont/skills/implementing/SKILL.md` asks for a brief statement of steps but has no visible task list or status updates.
- The same file says: "If there is no target branch policy, use the current working branch without inventing one" and "Do not commit, push, open a pull request, merge, or deploy unless authorized."
- `plugins/almont/references/engineering.md` (line 14) says plugin installation does not authorize commits, pushes, pull requests, merges, deployments, or messages. Line 29 forbids subagents from committing, pushing, or opening pull requests.
- The `🤖 Generated with [Claude Code]` line comes from the client's attribution reminder, not from repository content. The repository `CLAUDE.md` states that user instructions about attribution lines take precedence over that reminder.
- `scripts/validate-plugin.ps1` and `scripts/test-validate-plugin.ps1` validate plugin structure and rules.

## Agreed Scope

1. **Execution plan with status.** Before editing, `implementing` breaks the work into small, verifiable tasks, shows them as an execution plan, and updates each task's status (pending, in progress, done, blocked) as work progresses.
2. **Invocation authorizes publication** (decision). Invoking `implementing` authorizes commits, pushes, and opening pull requests for the task. Merge, deploy, force push, and hard reset remain forbidden. Subagents still never commit, push, or open pull requests; the primary agent does.
3. **Branch workflow** (decision). Follow the target project's branch policy when one exists. Otherwise create `<type>/<slug>` from verified, freshly fetched `origin/main`; if `main` is absent, use the verified remote default and tell the user. Never switch branches over local changes.
4. **Stacked pull requests** (decision). The execution plan groups tasks into reviewable slices. Each slice gets its own branch and pull request, stacked on the previous slice's branch (its base). A small change uses a single pull request.
5. **Final summary and pull requests.** `implementing` ends with the existing summary plus the links to the opened pull request(s), in stack order.
6. **No attribution line in PR bodies.** Pull request descriptions omit the `🤖 Generated with Claude Code` line.

Out of scope: `planning` and `refining` behavior, merge automation, CI changes, commit `Co-Authored-By` trailers.

## Acceptance Criteria

- `implementing/SKILL.md` instructs: task breakdown, visible execution plan, status updates per task, branch from target policy or `origin/main`, slice-based stacked PRs, final summary with PR links, and no attribution line in PR descriptions.
- `engineering.md` reconciles line 14 with the new rule: `implementing` invocation authorizes commit, push, and PR only; other phases unchanged.
- Merge and deploy remain unauthorized everywhere.
- `scripts/validate-plugin.ps1` and its tests still pass; any new guarded rule is covered by a test if the validator checks skill text.
- `docs/project-overview.md` and a decision log entry record the change.

## Assumptions

- "Status updates" are shown in chat and in the client's task list when one exists; no new file is written.
- The `Co-Authored-By` trailer on commits stays; only the PR description line is removed.
- Each stacked PR targets the previous slice's branch; the first targets the base branch.

## Risks And Constraints

- Auto-publication is outward-facing: pushing to a wrong remote or branch is hard to undo. Mitigation: verify branch, base, and clean tree before each push; never force push.
- Stacked PRs need rebasing when a lower PR changes; merge order must be stated in each PR body.
- Changing agent instructions is high risk per `CLAUDE.md`: requires independent review.
- The client's attribution reminder may still push the line; the skill must state the omission explicitly.

## Questions For Refining

- Exact wording and placement in `SKILL.md` vs `engineering.md`.
- Whether `validate-plugin.ps1` should guard the "no merge/deploy" rule after relaxing PR authorization.
- PR body template: summary, validation done/pending, stack position and merge order.
- How to slice: size heuristic (files, lines, or independently testable behavior).

## Proposed Verification

- `pwsh scripts/test-validate-plugin.ps1` and `pwsh scripts/validate-plugin.ps1`.
- Independent review of the instruction changes.
