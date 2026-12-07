# Planning: Remove Codex and Distribute Only as a Claude Code Plugin

Status: agreed on the points below; technical details are left to `refining`.

## Problem

The repository supports two clients (Claude Code and Codex) and two distribution modes (the `almont` plugin and copy-based adoption into other repositories). The goal is to make the repository a Claude Code-only project distributed through the `almont` plugin.

## Agreed Scope

In scope:

1. Remove every Codex artifact:
   - `.codex/` (config and 5 agent profiles)
   - `.agents/plugins/marketplace.json`
   - `plugins/almont/.codex-plugin/plugin.json`
   - `AGENTS.md`
   - `templates/codex-allow-permissions.md`
2. Remove the copy-based adoption mode (decision: option B2):
   - `examples/`
   - `templates/new-project-CLAUDE.md`
   - `templates/claude-allow-permissions.md`
   - the "Adopt in another repository" material in `docs/usage.md` and `README.md`
3. Remove Codex-specific references from living documentation: `README.md`, `docs/usage.md`, `docs/project-overview.md`, `docs/maintenance.md`, `CLAUDE.md`, `templates/pr-review-request.md`.
4. Remove Codex rules from `.claude/settings.json` (`Edit(AGENTS.md)`, `Edit(.codex/**)`).
5. Update `scripts/validate-plugin.ps1` and `scripts/test-validate-plugin.ps1` so they validate only the Claude manifest and catalog, and drop the Codex-only test cases and the cross-manifest version check.
6. Add one decision log under `docs/decisions/` (from `templates/decision-log-entry.md`) and update `docs/project-overview.md`.

Out of scope:

- `presets/` and the remaining `templates/` stay, because the internal `CLAUDE.md` and `.claude/agents/` reference them.
- The `almont` skills' behavior is unchanged.
- Existing decision logs under `docs/decisions/` are historical and stay as they are. The new log supersedes the Codex-related ones.

## Decisions

| Decision | Choice | Source |
| --- | --- | --- |
| Distribution after the change | Plugin only; copy-based adoption removed (B2) | User |
| What stays | `presets/`, `templates/` used internally, `CLAUDE.md`, `.claude/` | User (B2) |
| Git approach | Separate worktree from `main`; the current `fix/harden-agent-prompts` worktree is left untouched | User |

## Assumptions (to confirm in refining)

- Old decision logs are not rewritten; the new log records the supersession.
- The plugin version should be bumped (manifest and catalog) because the distributed package changes. Confirm the version and how the validator enforces it.
- Documentation of supported clients, such as the WSL Codex section and Codex model notes, is deleted rather than archived.

## Desired Behavior and Acceptance Criteria

- `git grep -i codex` outside `docs/decisions/` returns nothing, except possibly a line in the new decision log.
- No remaining link or reference points to a removed file (links in `README.md`, `docs/`, `CLAUDE.md`, `.claude/agents/`, and `templates/` all resolve).
- `scripts/validate-plugin.ps1` passes, and `scripts/test-validate-plugin.ps1` passes with the Codex cases removed.
- The plugin still installs and exposes `/almont:planning`, `/almont:refining`, and `/almont:implementing` in Claude Code, checked manually in a fresh session.
- `CLAUDE.md` and `.claude/agents/` still reference only existing files.

## Affected Areas (source evidence)

- 24 files mention Codex (86 occurrences). The heaviest are `docs/usage.md` (26) and `README.md` (14).
- `CLAUDE.md` and `docs/usage.md` also have long Codex lines that were truncated in the search. Read them fully during refining.
- The validators read `.codex-plugin/plugin.json` and `.agents/plugins/marketplace.json` directly (`scripts/validate-plugin.ps1:51-67`).

## Risks and Constraints

- **Merge conflicts.** The uncommitted work on `fix/harden-agent-prompts` modifies `AGENTS.md`, `CLAUDE.md`, `docs/usage.md`, `.claude/settings.json`, `templates/new-project-CLAUDE.md`, and decision logs 0030 and 0032. Because the new work is parallel, it will conflict on those files. Merge order matters.
- **Permission and settings change.** Editing `.claude/settings.json` is a governance change and needs an explicit rationale in the decision log.
- **Installed plugin caches.** Users with the Codex plugin installed keep a stale copy. Note this in the decision log.
- **Broken links.** Removing the adoption mode can leave dangling anchors, such as `usage.md#adopt-in-another-repository` and `#parallel-agents-in-claude-code-and-codex`.
- **Risk level.** Documentation, config, and validation-script changes affecting distribution files. An independent review is required by `CLAUDE.md`.

## Questions for Technical Refinement

1. Which exact sections of `docs/usage.md`, `README.md`, and `docs/project-overview.md` are removed or rewritten for Claude only?
2. Does the parallel-agents table in `docs/usage.md` stay as Claude-only?
3. Plugin version bump: which version, and which files?
4. Should `.claude/agents/` hand-off text in `templates/pr-review-request.md` (Claude↔Codex handoff) be removed entirely or reduced to Claude-only?
5. Which merge order for `fix/harden-agent-prompts` and this task minimizes conflicts?
6. Proposed verification: run both PowerShell validation scripts, `git grep -i codex`, a link check, and a fresh-session plugin load.
