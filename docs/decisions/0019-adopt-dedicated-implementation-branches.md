# Adopt A Dedicated Branch For Each Implementation

## Status

Accepted

## Date

2026-12-06

## Context

New work needs a predictable branch base and a pull request target. Agents also need to recognize when switching branches would interfere with existing local changes.

## Decision

Start each new implementation on a dedicated branch from freshly fetched remote `main`. If the remote confirms that `main` is absent, use the remote default branch for the implementation base and pull request target. Continue existing tasks on their own branches. Report a dirty worktree before switching branches.

Document the same policy in `CLAUDE.md` and the reusable project template. Keep publication under user authorization and verify risk-based checks and repository-required reviews before merging.

## Consequences

Changes are easier to review independently, and an existing worktree can be preserved by using an authorized separate worktree. Creating a branch depends on being able to verify the remote base.

## Follow-Up

Keep the canonical instructions and project template aligned when the workflow changes.
