# Distribute Only As A Claude Code Plugin

## Status

Accepted

## Date

2026-12-07

## Context

The repository supported two clients (Claude Code and Codex) and two distribution modes: the `almont` plugin and copy-based adoption of `CLAUDE.md`, presets, templates, and agent profiles into other repositories. Decisions 0010, 0011, 0020, 0023, 0024, 0029, 0030, 0034, and 0035 shaped parts of that setup. Maintaining a second client and a second distribution path doubled the places where instructions, manifests, and documentation had to stay aligned, and the project now targets Claude Code only.

## Decision

- Remove Codex support: `.codex/`, `.agents/plugins/marketplace.json`, `plugins/almont/.codex-plugin/`, `AGENTS.md`, `templates/codex-allow-permissions.md`, and Codex setup, installation, and handoff documentation.
- Remove the copy-based adoption workflow: `examples/`, `templates/new-project-CLAUDE.md`, `templates/claude-allow-permissions.md`, the README adoption prompt, and the "Adopt In Another Repository" and "New Project Setup" guidance.
- Keep `presets/` and the remaining `templates/`, because `CLAUDE.md` and `.claude/agents/` reference them, and keep `CLAUDE.md` and `.claude/` as this repository's own configuration.
- Update `scripts/validate-plugin.ps1` and its test script to check a single manifest and catalog.
- Bump the plugin to `0.3.0`, because dropping a supported client is a breaking change for its users. The three documented version notes are updated to match.
- Earlier decision logs are historical and are not rewritten. Where they describe Codex or copy-based adoption, this decision supersedes them.

## Consequences

- One client, one manifest, one catalog, and one install path to maintain and validate.
- Teams that used the Codex plugin or the adoption prompt lose that path. An installed Codex copy is not updated or removed by this change.
- Consuming projects can no longer copy a ready-made `CLAUDE.md` template; the plugin carries its own engineering reference.
- `.claude/settings.json` must not reintroduce `Edit(AGENTS.md)` or `Edit(.codex/**)` rules, and `AGENTS.md` and `.codex/` must not be restored when other in-flight branches that still modify them are merged.
- Some presets and templates are now referenced only by documentation lists.

## Follow-Up

- Decide whether the presets that no instruction references (review and flow-mapping prompts) still belong in this repository.
- Validate in a fresh Claude Code session that `/almont:planning`, `/almont:refining`, and `/almont:implementing` are discovered after installing version 0.3.0.
- Merge or rebase against `fix/harden-agent-prompts` and resolve its modifications to the removed files by deleting them. Renumber this entry if its number collides.
