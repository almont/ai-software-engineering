# Bootstrap And Verify Git Task Bases

## Status

Accepted

## Date

2026-12-06

## Context

A newly initialized repository may have no remote branch. A single-branch clone may fetch a branch into FETCH_HEAD without updating its corresponding remote-tracking ref.

## Decision

Use an explicit fetch refspec when a remote branch exists and verify the remote-tracking ref. When there is no remote or the remote has no branches, use an intended local base. Seed an unborn base with an empty commit when initialization is in scope. Task edits still start on a dedicated branch.

## Consequences

The same branch policy works for empty repositories and narrow clones. A pull request still needs a published base, and remote errors still block use of an unverified base.
