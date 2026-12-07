# Test And Extend Plugin Validation

## Status

Accepted

## Date

2026-12-07

## Context

Decisions [0027](0027-add-plugin-structure-validation-script.md) and [0028](0028-run-plugin-validation-in-ci.md) added and automated `scripts/validate-plugin.ps1`. Three gaps remained: the script itself had only manual negative checks, the Codex manifest and catalog paths were untested, links with a title or in reference style were skipped, and version notes in `README.md`, `docs/usage.md`, and `docs/project-overview.md` had to be kept in step with the manifests by hand.

## Decision

- Add `scripts/test-validate-plugin.ps1`. For each of 21 cases it copies only the files the validator reads into a temporary directory, applies one mutation, runs the validator with `-RepoRoot`, and checks the exit code and message. It covers both clients' manifests and catalogs, skill set and frontmatter, link forms, and version notes. The repository is never modified, and the CI workflow runs the tests after the validator.
- Extend the validator to resolve inline links with an optional title or angle brackets, and reference-style definitions.
- Extend the validator to require that the newest line-initial `Version X.Y.Z` note in the three documents equals the manifest version.

## Consequences

Validator regressions are caught in CI, and a version bump now fails until all three documents carry a matching note. The version check relies on the convention that release notes start a line with `Version X.Y.Z`; a different phrasing would report a missing note rather than pass silently. Links inside code fences are still resolved, which is an accepted false-positive risk. The tests spawn one PowerShell process per case; the whole workflow job, validator and tests together, took 30 seconds on its first run.

## Follow-Up

- Check drift between `plugins/almont/references/engineering.md` and `CLAUDE.md`.
- Decide whether to make the `Validate plugin` check required through branch protection.
