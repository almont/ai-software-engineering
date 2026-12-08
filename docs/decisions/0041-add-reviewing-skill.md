# Add A Report-Only `reviewing` Skill

## Status

Accepted

## Date

2026-12-07

## Context

After `implementing` opens stacked pull requests, nothing checked that they followed the saved plan and refinement, engineering practices, test results, and codebase impact. See `docs/plans/reviewing-skill/`.

## Decision

- Add the `reviewing` verb, exposed as `/almont:reviewing`, that reviews the pull request or the whole stack and saves `docs/plans/<task-slug>/review.md` in the invoking working tree, uncommitted.
- The review is report-only: it never comments on, approves, merges, or changes a pull request, and does not fix findings.
- Tests run in a temporary worktree outside the repository at the verified head of the stack. The documented dependency install command may run only there; secrets, credentials, and global installs stop the run, and cross-repository or untrusted pull requests need the user's confirmation.
- Findings are grouped as blocking, important, and minor, with a verdict per pull request and for the stack.
- An independent review added safeguards: the pull request head is fetched and checked against its SHA, cross-repository or untrusted pull requests need confirmation, a failed worktree removal is reported and pruned without deleting other paths, and an untracked or modified `review.md` is replaced only after asking.
- The validator expects four skills and guards the report-only, worktree, confirmation, and delegation sentences; fifteen mutation cases cover them. Plugin version is `0.6.0`.

## Consequences

- Reviews are independent of the implementer and leave the pull requests untouched; the user acts on findings manually.
- Reviewing a whole stack costs more time and tokens; one read-only reviewer per pull request runs in parallel.
- Running target tests executes untrusted code, so it is isolated and limited to documented commands.
- Validation checks phrase presence, not live behavior.

## Follow-Up

- Confirm in a live session that stack discovery with `gh`, the worktree cleanup, and the saved report behave as described.
- Consider an opt-in way to post findings as pull request comments if the team wants it.
