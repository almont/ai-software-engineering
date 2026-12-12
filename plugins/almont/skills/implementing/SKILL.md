---
name: implementing
description: Implement an agreed software plan and technical refinement with surgical changes, behavior-focused testing, and risk-appropriate validation in the target project.
---

# Implement The Plan And Refinement

Read and follow [shared engineering guidance](../../references/engineering.md) throughout this workflow.

Use the user's implementation request together with the agreed plan and technical refinement. Read the Markdown outputs produced by `planning`, `architecting`, and `refining` when available and reconcile them with later agreed decisions. Equivalent context from the user or conversation can support direct invocation without requiring separate phase commands; this does not waive the mandatory Markdown outputs when those phases run. A plan or refinement alone is not permission to implement, expand scope, or publish. Reuse authorization already supplied by the user.

## Establish Scope

Inspect applicable target instructions, architecture, relevant code and tests, existing development commands, and Git state. Preserve existing user changes. Follow the target's branch/worktree rules and the current task branch; do not switch branches over local changes. If the current branch already belongs to this task, continue on it. Otherwise, with no target branch policy and a clean tree, fetch `main` from `origin`, verify `origin/main` matches the fetched revision, and create `<type>/<slug>` from it with `git switch --no-track -c`; if `main` is absent, use the verified remote default and tell the user. If there are local changes or no `origin`, report the blocker instead of switching, except as described in Bootstrap A New Project. Report environmental blockers before taking a dependent action.

Reconcile the agreed behavior and technical approach with the current source. Briefly state acceptance criteria, expected files, implementation steps, verification, and material trade-offs. If material planning or technical decisions are missing, contradictory, or invalidated by the code, resolve them with the user before dependent edits. Use the focused questions of planning or refining as appropriate; do not silently invent requirements or substitute an unagreed approach. If an accepted ADR proves wrong, stop the dependent work and return the decision to the user. Continue independent work within the agreed scope when possible.

## Bootstrap A New Project

Use this section only when the project is new, as defined under Greenfield Projects in the shared guidance. Steps 4 to 6 also apply later to a project this section started, until its base branch is published; with no `origin`, base a new task branch on the last unmerged slice it builds on, or on the local base branch when everything is merged there.

1. Check before changing anything. If the directory is inside another Git repository, ask which one to use. List the phase documents of this task (plan, refinement, architecture, and its ADRs). Stop on any other local change, staged or not; without a Git repository, treat every other file in the directory as one. If Git has no author identity, report it as a blocker. Never change global Git configuration.
2. Establish the base. If there is no Git repository, initialize one with `main` as the initial branch. If `origin` exists, query its branches; a failed query is a blocker, not an empty remote. If it has branches, fetch and verify the base as in Establish Scope, and do not create an initial commit. Otherwise, if there are no commits, create an empty initial commit on `main` with `git commit --allow-empty --only`, so nothing already staged enters it.
3. Create the first slice branch and commit only the listed phase documents, separately from code. Then deliver the walking skeleton, including its end-to-end test and CI. In it, create `CLAUDE.md` and the project overview from the architecture's conventions and from commands that ran successfully, and mark the rest as pending. Never replace an existing file.
4. If there is no `origin`, finish and validate the work locally, then ask once before publishing, stating the owner, name, and visibility (private by default) of the repository to create and that the initial `main` will be pushed. If `origin` exists without branches, ask only about pushing `main`. If the base has anything besides the empty initial commit, list those commits in the question.
5. After confirmation, and only if there is no `origin`, create the repository with `gh repo create <owner>/<name> --private --source . --remote origin`, or the confirmed visibility. Then verify `origin`, push only the base commit with `git push origin <base-commit>:refs/heads/main`, and publish the slices as usual. If any step after creation fails, report that the repository now exists, and inspect `origin` before any retry.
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

Modify only code, tests, and documentation needed for the requested task or existing target instructions. Do not add plugin setup, instruction files, copied presets, agent profiles, mandatory decision logs, or missing overviews just because the skill is running; the only exception is the `CLAUDE.md` and project overview that Bootstrap A New Project allows. Do not edit the installed plugin to complete a consuming project's task.

## Publish Stacked Pull Requests

When the user explicitly invokes `implementing`, that authorizes commits, pushes of its task branches, and opening pull requests for this task only, unless the user or the target's instructions restrict publication. Give each slice its own branch and pull request: create slice branches as `<type>/<slug>-<n>`, the first from the base branch and each later one from the previous slice's branch, which its pull request targets. Stage and commit only files changed for this task; never commit pre-existing user changes. Before each push, verify the branch, its base, and that no task changes remain uncommitted; if unrelated changes block this, report the blocker. When a lower slice changes, merge its branch into the upper ones instead of rebasing. Write each pull request body with a summary, the slice's position and merge order, and validation completed and pending. Do not add the `🤖 Generated with Claude Code` line or any other generated-by line to pull request descriptions. Do not request reviewers or mention people. Pushing may start CI; report it. Never merge, deploy, force push, or hard reset.

Finish in the user's language with what changed and why, main files, tests or reproductions actually run and their results, any TDD exception, security/reliability assessment, deviations from the refinement and how they were resolved, remaining blockers or risks, and the pull request links in stack order. Distinguish passing checks from checks that could not run. Never merge or deploy unless the user explicitly authorizes it in a separate request.
