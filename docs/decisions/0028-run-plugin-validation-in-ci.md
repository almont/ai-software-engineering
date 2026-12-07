# Run Plugin Validation In CI

## Status

Accepted

## Date

2026-12-07

## Context

[Decision 0027](0027-add-plugin-structure-validation-script.md) added `scripts/validate-plugin.ps1` but left running it to maintainers. The repository had no CI, so a version mismatch, catalog drift, or renamed skill could still be merged if the script was not run by hand.

## Decision

Add `.github/workflows/validate-plugin.yml`. It runs the script on `windows-latest` with Windows PowerShell 5.1, the version the script was validated against, for every pull request and every push to `main`. The workflow has read-only `contents` permission, does not persist checkout credentials, has a 5-minute timeout, and pins `actions/checkout` to a full commit SHA (v7.0.1).

The workflow does not use path filters, so the check always reports a status and can later be made a required check without gaps.

## Consequences

Structural drift in the plugin package is caught before merge. The job adds a Windows runner cost on each pull request and a dependency on one third-party action, which must be bumped manually because it is pinned by SHA. The check is not yet required: `main` has no branch protection, so a failing run does not block merging. It still covers only structure, not live-client installation or discovery.

## Follow-Up

- Decide whether to make the `Validate plugin` check required through branch protection.
- Extend the script for documentation version notes and engineering-reference drift.
- Review the pinned `actions/checkout` SHA periodically.
