# Implementing Plans Execution And Publishes Stacked Pull Requests

## Status

Accepted

## Date

2026-12-07

## Context

`implementing` stated steps only briefly, used the current branch when the target had no branch policy, and forbade commits, pushes, and pull requests unless separately authorized. The user wants small tasks with visible status, branches from `main`, small stacked pull requests, a final pull request, and no `🤖 Generated with Claude Code` line in pull request descriptions. See `docs/plans/implementing-stacked-prs/`.

## Decision

- `implementing` breaks work into small tasks grouped into reviewable slices, shows the execution plan, and updates each task's status.
- Without a target branch policy, it branches `<type>/<slug>` from verified `origin/main`, or the verified remote default.
- An explicit user invocation of `implementing` authorizes commits, pushes, and pull requests for its task only, unless the user or target instructions restrict publication. Only task files are committed. One pull request per slice, each stacked on the previous slice's branch. Merge, deploy, force push, and hard reset stay forbidden.
- Pull request descriptions omit any generated-by line.
- The validator guards the new phrases; four mutation tests replace the old no-publish case.

## Consequences

- Publication no longer needs a separate approval; the client's own permission prompts still apply.
- A changed lower slice is merged into the upper branches; no rebase or force push.
- Validation checks phrase presence, not live behavior.

## Follow-Up

- Confirm in a live session that the execution plan, status updates, and stacked pull requests behave as described.
- Consider a plugin version bump so installed clients pick up the change.
