---
name: implementing
description: Implement an agreed software plan and technical refinement with surgical changes, behavior-focused testing, and risk-appropriate validation in the target project.
---

# Implement The Plan And Refinement

Read and follow [shared engineering guidance](../../references/engineering.md) throughout this workflow.

Use the user's implementation request together with the agreed plan and technical refinement. Read the Markdown outputs produced by `planning` and `refining` when available and reconcile them with later agreed decisions. Equivalent context from the user or conversation can support direct invocation without requiring separate phase commands; this does not waive the mandatory Markdown outputs when those phases run. A plan or refinement alone is not permission to implement, expand scope, or publish. Reuse authorization already supplied by the user.

## Establish Scope

Inspect applicable target instructions, architecture, relevant code and tests, existing development commands, and Git state. Preserve existing user changes. Follow the target's branch/worktree rules and the current task branch; do not switch branches over local changes. If the current branch already belongs to this task, continue on it. Otherwise, with no target branch policy and a clean tree, fetch `main` from `origin`, verify `origin/main` matches the fetched revision, and create `<type>/<slug>` from it with `git switch --no-track -c`; if `main` is absent, use the verified remote default and tell the user. If there are local changes or no `origin`, report the blocker instead of switching, except as described in Bootstrap A New Project. Report environmental blockers before taking a dependent action.

Reconcile the agreed behavior and technical approach with the current source. Briefly state acceptance criteria, expected files, implementation steps, verification, and material trade-offs. If material planning or technical decisions are missing, contradictory, or invalidated by the code, resolve them with the user before dependent edits. Use the focused questions of planning or refining as appropriate; do not silently invent requirements or substitute an unagreed approach. Continue independent work within the agreed scope when possible.

## Bootstrap A New Project

Use this section only when the project is new, as defined under Greenfield Projects in the shared guidance.

1. If the directory is not a Git repository, initialize one with `main` as the initial branch. If it has no commits and nothing is staged, create an empty initial commit as the base; if something is staged, report it as a blocker. If Git has no author identity, report that too. Never change global Git configuration.
2. Create the first slice branch. Commit only the listed phase documents of this task (plan, refinement, architecture, and its ADRs), separately from code, after showing the list. Stop on any other local change.
3. Deliver the walking skeleton as the first slice. When the architecture or refinement calls for them, create `CLAUDE.md`, the project overview, and CI. Include only commands that ran successfully, and mark the rest as pending. Never replace an existing file.
4. If there is no `origin`, finish and validate the work locally, then ask once before publishing, stating the owner, name, and visibility (private by default) of the repository to create and that the initial `main` will be pushed. If `origin` exists without branches, ask only about pushing `main`.
5. After confirmation, create the repository with `gh repo create <owner>/<name> --private --source . --remote origin`, or the confirmed visibility. Verify `origin`, push only the base commit as `main`, and publish the slices as usual. If a push fails, report that the repository now exists, and inspect `origin` before any retry.
6. If the user declines, or `gh` or the name is unavailable, keep the local branches and report the pull requests as pending. Do not choose another owner or name.

## Plan The Execution

Break the work into small, independently verifiable tasks and group them into reviewable slices: one behavior or concern each, independently testable, with a small diff. A small change is one slice. Show the execution plan (slices, their tasks, and each task's verification) before editing, and update each task's status (pending, in progress, done, blocked) as work proceeds, using the client's task list when available and the chat otherwise.

## Delegate Independent Work

Follow Parallel Delegation in the shared guidance. Dispatch parallel subagents for independent parts: failing tests, scoped edits on disjoint files, and known validation, then independent review after integration, using the high-risk row for high-risk changes as defined in Risk And Verification. Keep integration, final validation, and any publication with the primary agent.

## Implement And Verify

1. Choose validation based on risk and the refinement. For behavior changes where practical, write or identify the smallest failing behavior test or reproduction and confirm the expected failure before editing production code.
2. Make the minimum change that satisfies the agreed plan and refinement. Follow existing patterns, preserve unrelated behavior, and leave unrelated cleanup as a follow-up.
3. Run focused tests and related checks. Refactor only with tests green. Avoid tests that merely mirror implementation details.
4. For documentation, configuration, or work where automated tests are not practical, explain the TDD exception and use the smallest reliable structural check or manual reproduction.
5. Validate affected frontend flows in a browser when practical. Use existing end-to-end tests where appropriate and report when the client cannot perform browser validation.
6. Assess relevant security, reliability, compatibility, observability, rollout, and rollback risks using the shared guidance. Fix issues introduced by the change and rerun affected checks.

Modify only code, tests, and documentation needed for the requested task or existing target instructions. Do not add plugin setup, instruction files, copied presets, agent profiles, mandatory decision logs, or missing overviews just because the skill is running; Bootstrap A New Project is the only exception. Do not edit the installed plugin to complete a consuming project's task.

## Publish Stacked Pull Requests

When the user explicitly invokes `implementing`, that authorizes commits, pushes of its task branches, and opening pull requests for this task only, unless the user or the target's instructions restrict publication. Give each slice its own branch and pull request: create slice branches as `<type>/<slug>-<n>`, the first from the base branch and each later one from the previous slice's branch, which its pull request targets. Stage and commit only files changed for this task; never commit pre-existing user changes. Before each push, verify the branch, its base, and that no task changes remain uncommitted; if unrelated changes block this, report the blocker. When a lower slice changes, merge its branch into the upper ones instead of rebasing. Write each pull request body with a summary, the slice's position and merge order, and validation completed and pending. Do not add the `🤖 Generated with Claude Code` line or any other generated-by line to pull request descriptions. Do not request reviewers or mention people. Pushing may start CI; report it. Never merge, deploy, force push, or hard reset.

Finish in the user's language with what changed and why, main files, tests or reproductions actually run and their results, any TDD exception, security/reliability assessment, deviations from the refinement and how they were resolved, remaining blockers or risks, and the pull request links in stack order. Distinguish passing checks from checks that could not run. Never merge or deploy unless the user explicitly authorizes it in a separate request.
