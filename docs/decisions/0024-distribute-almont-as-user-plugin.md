# Distribute Almont As A User Plugin

## Status

Accepted

The initial verb selection is superseded by [decision 0025](0025-use-planning-refining-implementing-workflow.md). The version 0.1.0 validation below remains historical evidence for the original commands.

## Date

2026-12-06

## Context

Copy-based adoption requires instruction files, presets, documentation, and client configuration in every consuming repository. The requested workflow instead installs reusable engineering commands once and uses them without adding companion project files. The chosen command namespace is `almont`.

## Decision

Distribute a self-contained instruction-only plugin under `plugins/almont/`, initially at version 0.1.0, with `plan`, `review`, and `implement` skills. Provide client manifests and local catalogs for Claude Code and Codex. Use user-scope installation; Claude Code commands are `/almont:plan`, `/almont:review`, and `/almont:implement`. Codex uses its supported installed-skill selection mechanism.

Adapt shared engineering principles from canonical `CLAUDE.md` into a package-local reference. Consume existing target instructions without copying this repository's governance or creating missing documentation. Planning and review inspect source and respond in chat without project writes or branch creation. Implementation edits only task-related files. Preserve copy-based adoption as an explicit optional workflow.

## Consequences

Plugin maintenance and versioning are centralized, and consuming repositories need no setup files. Installation uses client user storage. The package has no runtime, MCP server, hooks, or install script. Local catalog paths and references must remain valid after the package is installed independently of this checkout.

Users must install and refresh the plugin in each supported client. Command syntax and discovery differ between clients, and structural validation alone does not prove live-client behavior. Shared guidance must be kept aligned with the canonical engineering principles without importing repository-specific setup requirements.

## Follow-Up

Verify Claude Code installation and slash-command discovery when that CLI is available. Publish or install in a real user profile only when authorized; this decision does not itself publish the plugin.

## Validation

- JSON manifests and catalogs, skill frontmatter, package-local references, and diff whitespace checks passed. Python was unavailable for the bundled skill validator; equivalent frontmatter/name/reference checks ran in PowerShell.
- Codex CLI `0.174.0-alpha.17` registered the local marketplace and installed `almont@almont` version `0.1.0` in a disposable profile. `plugin list --json` reported it installed and enabled. The cached copy contained all three skills, their shared reference, and the license.
- The same client's app-server `skills/list` discovered enabled `almont:plan`, `almont:review`, and `almont:implement` skills from the installed cache for a separate fixture repository without agent setup files.
- Independent agents exercised the standalone skill instructions in that fixture. Planning and review preserved clean Git status and the branch. Implementation first reproduced a failing 100 percent discount case, fixed the boundary condition, and passed cases for 0, 25, and 100 percent plus rejection of -1 and 101 percent. Only task source and test files changed. Trusted fixture scripts used a per-process execution-policy override; no persistent policy was changed.
- An independent review found no actionable package or workflow defects. These agent exercises verify instruction behavior, not live model invocation through a slash command. Claude Code was unavailable, so its native validation and slash-command execution remain unverified. The real user profile was not modified.
