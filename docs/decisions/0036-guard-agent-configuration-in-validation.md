# Guard Agent Configuration In Validation

## Status

Accepted

## Date

2026-12-07

## Context

[Decision 0034](0034-enforce-agent-protections-by-configuration.md) moved the main protections into configuration, and [decision 0035](0035-harden-agent-prompts-and-primary-effort.md) changed models, effort, and the shared delegation rule. Nothing stopped a later edit from silently removing a profile's `tools` list, a permission rule, or a delegation sentence from one of the instruction files that repeat it, and nothing compared the role table in `docs/usage.md` with the actual profile files. [Decision 0029](0029-test-and-extend-plugin-validation.md) had already left drift between repeated rules as a known gap.

## Decision

Extend `scripts/validate-plugin.ps1`, which CI already runs, to check that:

- every `.claude/agents/*.md` profile has a `tools` allowlist and disallows `Agent`;
- `.claude/settings.json` still denies `git push --force`, `git push -f`, and `git reset --hard`, and still asks before `git push` and `gh pr merge`;
- the model and effort for every role in the `docs/usage.md` table match the Claude Code profiles and `.claude/settings.json`, and the Codex profiles and `.codex/config.toml`, and no role is configured but missing from the table or listed but not configured;
- `CLAUDE.md`, `AGENTS.md`, and `templates/new-project-CLAUDE.md` still contain the key sentences of the delegation rule.

Add ten cases to `scripts/test-validate-plugin.ps1`, one per guard, bringing it to 33. The tests run against a temporary copy that now also includes `.claude`, `.codex`, `AGENTS.md`, and the template.

## Consequences

Removing a protection, changing a model or effort without updating the guide, or rewording the delegation rule in only one file now fails CI. The delegation check is a presence test of fixed sentences, so a legitimate rewording needs the matching list edit in the script, which is a deliberate prompt to update every copy. The table parser depends on the current table layout and fails with a clear message if the table is missing or unparsable. The checks cover configuration, not behavior: they do not prove a client enforces a rule, and the `tools` allowlists and permission rules remain unverified in a live client.

## Follow-Up

- Verify in a live Claude Code session that a profile with a `tools` allowlist cannot use the omitted tools and that the ask and deny rules prompt as documented.
- Enable branch protection with the required `validate-plugin` check so CI failures block merging.
