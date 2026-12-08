# Guard Plugin Exclusivity And Protections

## Status

Accepted

## Date

2026-12-07

## Context

Decision 0037 made the repository and the `almont` plugin Claude Code-only, but nothing prevented another client's artifacts from returning: the validator read only Claude files. An audit of the three skills and `references/engineering.md` also showed that the protections in `.claude/settings.json` (deny force push and `git reset --hard`, ask before push, pull request, and merge) do not ship with the plugin, so a consuming project had no text-level rule against destructive Git commands. The other protections (no publication without authorization, waiting for the user's answer, Markdown-only writes, content treated as data) existed in the package but were not checked.

## Decision

- Add a shared-reference rule: never run a force push, `git reset --hard`, or another command that discards unpublished work or rewrites published history unless the user explicitly asks for that exact action.
- Make `scripts/validate-plugin.ps1` fail when `.codex`, `.agents`, `AGENTS.md`, or `plugins/almont/.codex-plugin` exists, when `plugin.json` or `marketplace.json` names Codex, or when `plugins/almont/` holds an entry outside `.claude-plugin/`, `skills/`, `references/`, and `LICENSE`.
- Make the validator require a small set of protection sentences in the three skills and the shared reference. The check is separate from the delegation-rule check because the two rules evolve independently.
- Extend `scripts/test-validate-plugin.ps1` from 32 to 45 cases and bump the plugin to `0.3.1`, a compatible addition.

## Consequences

- Returning another client's artifacts, or adding an unreviewed file to the package, fails CI.
- Installed plugins gain a text-level safeguard against destructive Git commands after a cache refresh.
- Phrase checks guard deletion, not meaning: a reworded sentence breaks CI and a weakened sentence passes, so review stays necessary.
- A legitimate new package entry, such as `hooks/`, requires updating the allowlist in the validator.
- The root blocklist covers only known clients; the package allowlist covers anything else that would ship.

## Follow-Up

- Validate in a fresh Claude Code session that the three commands are discovered after installing `0.3.1`.
- Revisit the phrase list if a skill is reworded on purpose.
