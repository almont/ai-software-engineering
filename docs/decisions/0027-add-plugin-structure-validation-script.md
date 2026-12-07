# Add Plugin Structure Validation Script

## Status

Accepted

## Date

2026-12-07

## Context

Plugin manifests, marketplace catalogs, and skill files were validated only through a manual checklist in `docs/usage.md`. The repository has no automated checks, so a version mismatch, a catalog path that no longer points at `plugins/almont/`, a renamed skill, or a broken reference link could be merged unnoticed.

## Decision

Add `scripts/validate-plugin.ps1`, a single PowerShell script with no dependencies. It verifies that both manifests and both catalogs parse as JSON, that plugin names are `almont` and manifest versions match, that each catalog resolves to `plugins/almont/` inside the repository, that the skills are exactly `planning`, `refining`, and `implementing`, that each skill's frontmatter name matches its directory and has a description, and that local links stay inside the package and resolve. It exits non-zero on any failure.

PowerShell was chosen because it is the primary shell of the maintainers' environment and needs no extra runtime. This supersedes the "script-free" statement in the project overview for this one script only.

## Consequences

Structural drift is detected in seconds and the script can be wired into CI later. The script does not prove installation, command discovery, or write boundaries in a live client, and it does not check that `plugins/almont/references/engineering.md` stays aligned with `CLAUDE.md` or that version notes in documentation match the manifests. A second script language would be needed for non-Windows CI without PowerShell.

## Follow-Up

- Decide whether to run the script in CI.
- Consider checks for documentation version notes and for drift in the package-local engineering reference.
