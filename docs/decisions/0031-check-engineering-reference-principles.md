# Check Engineering Reference Principles

## Status

Accepted

## Date

2026-12-07

## Context

`plugins/almont/references/engineering.md` is a hand-maintained adaptation of the principles in `CLAUDE.md`, kept self-contained so the plugin works without the source repository. It is reworded, not copied, so the two files cannot be compared textually, and a principle could be dropped from either one without any check noticing.

## Decision

Extend `scripts/validate-plugin.ps1` to require that both files still mention 13 key terms: Senior Staff Engineer, DDD, SOLID, DRY, TDD, idempotency, SSRF, unsafe file handling, authorization, backward compatibility, trade-off, secrets, and browser. Matching is by whole word, with an optional plural "s" because the reference writes "trade-offs" where `CLAUDE.md` writes "trade-off". The five acronyms match case-sensitively so `DRY` cannot be satisfied by "dry-run"; the other terms ignore case, and spaces in a phrase match any whitespace so a line wrap does not break it. "Injection" was not used as a term because "dependency injection" in the SOLID guidance would satisfy it. Add two cases to `scripts/test-validate-plugin.ps1`, one removing a term from each side.

Generating the reference from `CLAUDE.md` was rejected: the plugin text is intentionally adapted for use outside the repository, and generation would need a templating layer for one file.

## Consequences

Removing or renaming a principle in only one file now fails CI. The check is a presence test: it does not detect changed meaning, contradictions, or new principles added to only one side, and the term list must be edited by hand when the principles change. A reworded principle that drops its key term needs a matching list change, which is a deliberate prompt to review both files.

## Follow-Up

- Review the term list when `CLAUDE.md` gains or loses a principle.
- Decide whether to make the `Validate plugin` check required through branch protection.
