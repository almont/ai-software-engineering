# Verify Assets Before Activating Adoption Rules

## Status

Accepted

## Date

2026-12-06

## Context

The adoption workflow preserves target paths in a collision. A missing preset or a different file at the same path can therefore leave a newly imported instruction unusable or misleading.

## Decision

Verify incoming preset and template assets before activating rules that depend on them. Enable each incoming rule after its dependencies match the source or have been reconciled. Preserve existing target instructions and record deferred source sections and blocked paths in the adoption report.

## Consequences

Unrelated assets and rules can be adopted while a collision remains pending. The report identifies the work required to complete the copy and activate the deferred rules.
