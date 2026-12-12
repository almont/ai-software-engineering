# Validate The Plugin Natively On Each System

## Status

Accepted

## Date

2026-12-12

## Context

The plugin validator and its tests existed only as Windows PowerShell scripts, and the tests called `powershell.exe` by name. Maintainers on macOS and Linux could run them only in CI. See `docs/plans/greenfield-architecting/`.

## Decision

- macOS and Linux use Bash scripts, and Windows keeps the PowerShell scripts. Both have the same checks and exit codes, with equivalent messages.
- Guarded sentences, the skill set, and permission rules live in `scripts/plugin-rules.tsv`. Test cases live in `scripts/plugin-test-cases.tsv`. Both implementations read them, so each rule and case is written once.
- A missing or malformed rules file, or one with no rules of a kind, fails validation. Deleting a single rule is not detected, as before; review changes to this file.
- The Bash scripts target Bash 3.2 and tools common to BSD and GNU, and use `jq` for JSON.
- CI keeps the Windows job and adds Linux and macOS.

Alternatives considered: PowerShell 7 on every system, rejected because installing it on macOS and Linux is not natural for those users; and one Python implementation, which avoids duplication but needs Python on Windows and a full rewrite.

## Consequences

- Maintainers can validate on their own system before pushing.
- Structural checks, such as links, frontmatter, and the role table, exist twice and must change together. The shared cases detect differences only for the behavior they cover.
- macOS and Linux maintainers need `jq`.

## Follow-Up

- If structural checks grow enough to make the duplication costly, reconsider a single implementation.
