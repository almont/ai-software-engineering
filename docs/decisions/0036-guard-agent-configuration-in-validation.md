# Guard Agent Configuration In Validation

## Status

Accepted

## Date

2026-12-07

## Context

[Decision 0034](0034-enforce-agent-protections-by-configuration.md) moved the main protections into configuration, and [decision 0035](0035-harden-agent-prompts-and-primary-effort.md) changed models, effort, and the shared delegation rule. Nothing stopped a later edit from silently removing a profile's `tools` list, a permission rule, or a delegation sentence from one of the instruction files that repeat it, and nothing compared the role table in `docs/usage.md` with the actual profile files. [Decision 0029](0029-test-and-extend-plugin-validation.md) had already left drift between repeated rules as a known gap.

## Decision

Extend `scripts/validate-plugin.ps1`, which CI already runs, to check that:

- every `.claude/agents/*.md` profile has a name, a non-empty `tools` allowlist, and disallows `Agent`. Fields are matched within one line, because a pattern that crosses a line break would let an empty `tools:` capture the next field;
- `.claude/settings.json` still denies `git push --force`, `git push -f`, and `git reset --hard` (including the `-C` and `-c` forms), and still asks before `git push` (including the `-C` and `-c` forms), `gh pr create`, and `gh pr merge`, with each rule present for both the `Bash` and the `PowerShell` tool. Rule names are compared case-sensitively, because `git -C` and `git -c` are different options and PowerShell's `-contains` would treat them as equal;
- the model and effort for every role in the `docs/usage.md` table match the Claude Code profiles and `.claude/settings.json`, and the Codex profiles and `.codex/config.toml`, and no role is configured but missing from the table or listed but not configured;
- `CLAUDE.md`, `AGENTS.md`, and `templates/new-project-CLAUDE.md` still contain the key sentences of the delegation rule.

Add sixteen cases to `scripts/test-validate-plugin.ps1`, covering each guard, bringing it to 39. The tests run against a temporary copy that now also includes `.claude/agents`, `.claude/settings.json`, `.codex`, `AGENTS.md`, and the template, so a local `settings.local.json` is never copied. An independent review and one failing test found the line-crossing pattern and the case-insensitive comparison before this was merged.

## Consequences

Removing a protection, changing a model or effort without updating the guide, or rewording the delegation rule in only one file now fails CI. The delegation check is a presence test of fixed sentences, so a legitimate rewording needs the matching list edit in the script, which is a deliberate prompt to update every copy. The table parser depends on the current table layout and fails with a clear message if the table is missing or unparsable. The checks cover configuration, not behavior: they do not prove a client enforces a rule, and the `tools` allowlists and permission rules remain unverified in a live client.

## Follow-Up

- Verify in a live Claude Code session that a profile with a `tools` allowlist cannot use the omitted tools and that the ask and deny rules prompt as documented.
- Enable branch protection with the required `validate-plugin` check so CI failures block merging.
