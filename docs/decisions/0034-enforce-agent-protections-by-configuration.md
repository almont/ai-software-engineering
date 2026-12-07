# Enforce Agent Protections By Configuration

## Status

Accepted

## Date

2026-12-07

## Context

A review of the agent system found that its main protections existed only as instructions. No profile listed `tools`, so every Claude Code subagent inherited all tools, including Bash, edit tools, web access, and any connected MCP connector. `.claude/settings.json` had no permission rules, `project-git` could push when the assignment said the user had authorized it (an assertion the primary agent writes), and the Codex profiles described "read-only" roles without any configuration behind it.

Documentation read on 2026-12-07 establishes the available controls:

- A subagent's `tools` frontmatter is an allowlist, and `disallowedTools` removes tools. Neither narrows `Bash` to specific commands.
- `permissions.deny` and `permissions.ask` apply to subagents and take effect without the workspace trust prompt. `allow` rules and `env` values need it.
- A `Bash(git push *)` rule does not match `git -c ... push` or `git -C ... push`.
- A custom Codex agent file cannot set `sandbox_mode` or `approval_policy`; subagents inherit them from the parent session. No Codex depth limit is documented.

## Decision

- Add a `tools` allowlist to every Claude Code profile: `Read, Grep, Glob, Bash` for explorer, reviewer, critical reviewer, validator, and Git operator; `Read, Grep, Glob, Edit, Write` for the docs writer; and `Read, Grep, Glob, Edit, Write, Bash` for the implementer and test writer. Keep `disallowedTools: Agent`.
- Add `permissions` to `.claude/settings.json`. Deny `git push --force`, `git push -f`, and `git reset --hard` (including the `-c` and `-C` forms of the reset). Ask before `git push` (including `-c` and `-C` forms), `gh pr create`, `gh pr merge`, and edits to `/CLAUDE.md`, `/AGENTS.md`, `/.claude/**`, `/.codex/**`, and `/.github/**`. Write each Git rule for both the `Bash` and the `PowerShell` tool, since the review of this change found that a rule for one tool does not apply to the other and the primary agent on Windows has both. Edit paths start with `/` so they resolve from the project root.
- Remove push authority from `project-git`; the primary agent publishes after the user authorizes it, and the ask rule makes the client confirm.
- Document the Codex limits in `docs/usage.md` instead of adding configuration the client ignores. Rejected for Codex: `features.shell_tool = false`, which would also remove the file reading the roles need.
- Governance files use `ask`, not `deny`, so the maintainer can still change them deliberately.

## Consequences

A read-only role can no longer edit files with edit tools, reach the web, or use MCP connectors, and force pushes are blocked for every agent. The main session now asks before pushes, pull requests, merges, and governance edits, which adds prompts to routine work. `Bash` remains an escape hatch because it cannot be narrowed: a read-only role can still write through the shell, and a flag order or command form not covered by a rule can slip past it. The profiles grant `Bash` only. On a Windows setup without Git Bash, where the client may offer only a PowerShell tool, the roles that need a shell could have none; this was not verified in a live client. Codex enforcement depends on how the user starts the session. Branch protection is a GitHub setting this repository cannot create.

## Follow-Up

- Enable branch protection with a required pull request and the required `validate-plugin` check.
- Add checks that every profile keeps its `tools` list and that the settings keep their deny rules.
- Revisit hooks if a command-level restriction for subagents becomes necessary.
