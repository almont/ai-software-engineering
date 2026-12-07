# Refining: Remove Codex and Distribute Only as a Claude Code Plugin

Plan being refined: [planning.md](planning.md) (scope: remove Codex; remove copy-based adoption but keep `presets/` and internal `templates/`; separate worktree from `main`).

Status: ready for `implementing`. All material decisions are answered. Facts below were read from `main` (`git show main:<path>`), not from the dirty working tree.

## Findings that adjust the plan

1. **`.claude/settings.json` on `main` has no Codex rules** (it only sets `model`, `effortLevel`, and two `env` limits). The `Edit(AGENTS.md)` and `Edit(.codex/**)` rules exist only in the unmerged `fix/harden-agent-prompts` work. Plan item 4 therefore does not apply on `main`; it becomes a merge-time obligation (see Risks).
2. **The validator reads documentation.** `scripts/validate-plugin.ps1` section 4 requires that the newest `Version X.Y.Z` line at the start of a line in `README.md`, `docs/usage.md`, and `docs/project-overview.md` equals the manifest version. A version bump must update all three, or validation fails.
3. **`AGENTS.md` mentioned in `plugins/almont/references/engineering.md:11`** refers to files a consuming project should not need. It is generic target-repository guidance, not a Codex dependency, and contains no "codex" string. It stays unchanged, so the plugin skills are not edited.
4. **Some presets and templates are referenced only by copy-mode docs.** Only `ambiguity-resolution`, `change-risk-calibration`, `post-change-assessment`, `legacy-change-guidelines`, and `templates/decision-log-entry.md` are referenced by `CLAUDE.md` or `.claude/agents/`. Per the agreed B2 choice, all other `presets/` and `templates/` files stay, and the README and usage guide keep listing them as a prompt library.

## Decisions

| Decision | Choice |
| --- | --- |
| Base and branch | New worktree from `main` (fetch and verify `origin/main` first); branch `chore/remove-codex-claude-plugin-only` |
| Plugin version | Bump `0.2.1` to `0.3.0` (user choice) |
| Old decision logs | Unchanged; one new log supersedes the Codex-related ones |
| Cross-client handoff text in `templates/pr-review-request.md` | Rewrite to client-neutral wording ("handoff to another reviewer or session"), keeping the SHA, scope, checks, and risks list |
| `.codex` references inside `docs/decisions/*` | Left as history; accepted that `git grep -i codex` still matches there |

## Implementation approach

Delete, then update the validator and documentation so nothing references a removed path. No new code or abstractions.

### Deletions

- `.codex/` (config and five agent profiles)
- `.agents/` (Codex catalog)
- `plugins/almont/.codex-plugin/`
- `AGENTS.md`
- `templates/codex-allow-permissions.md`
- `templates/new-project-CLAUDE.md`
- `templates/claude-allow-permissions.md`
- `examples/`

### Edits

| File | Change |
| --- | --- |
| `plugins/almont/.claude-plugin/plugin.json` | `version` to `0.3.0` |
| `scripts/validate-plugin.ps1` | Drop `$codexManifest`, the Codex entry in the manifest loop, the cross-manifest version comparison, `$codexCatalog` and its catalog entry. Keep the remaining checks. Update the header comment ("manifests and catalogs" wording). |
| `scripts/test-validate-plugin.ps1` | Remove `.agents` from `$tracked`; remove the five Codex cases; rename or retarget "Claude manifest version differs" (it matches the now-removed "Manifest versions differ" message) so it covers the manifest-vs-docs version note instead. |
| `README.md` | Remove Codex install block, "How To Use In A New Project", the adoption prompt section, `AGENTS.md`/`.codex`/`.agents` entries in structure and core files, and `examples/`. Reword line 3 and the parallel-agents paragraph. Add a `Version 0.3.0` note (start of line). |
| `docs/usage.md` | Remove "Install In Codex" and its WSL subsection, the Codex catalog sentence, "New Project Setup", "Adopt In Another Repository", "Hand Off Work Between Clients" (Codex pilot), "Choosing Examples", and the Codex column of the agent table. Rename "Optional Copy-Based Setup" to a heading that describes repository workflows, since its paragraphs also describe how agents work. Reword the "Verify Both Clients" section for Claude Code only. Update the validation steps (one manifest, one catalog). Add a `Version 0.3.0` note. |
| `docs/project-overview.md` | Remove Codex manifest, catalog, and `AGENTS.md` bullets; remove copy-based setup, adoption, and examples paragraphs; add a `Version 0.3.0` note. |
| `docs/maintenance.md` | Remove the `AGENTS.md`/`.codex` checklist item; change "both catalogs" and "client manifests" to the single manifest and catalog; remove `examples/` and "Templates are copy-ready" lines and the `examples/` check command. |
| `CLAUDE.md:80` | Remove the sentence "In Codex, select the matching `project_*` profile from `.codex/agents/` for the original five roles." |
| `templates/pr-review-request.md` | Client-neutral handoff sentence (see Decisions). |
| `docs/decisions/` | Add one entry from `templates/decision-log-entry.md`: context, decision (Claude-only plugin distribution, copy mode removed), consequences (stale Codex installs, removed adoption prompt, `.claude/settings.json` Codex rules must not be reintroduced), follow-up. Use the next free number on the task base. |

Not touched: `plugins/almont/skills/`, `plugins/almont/references/`, `.claude/agents/`, `.claude-plugin/marketplace.json`, `presets/`, remaining `templates/`.

## Contracts

- Plugin manifest: name `almont`, version `0.3.0`. The Claude manifest has no `skills` key and relies on the default `skills/` directory, so removing the Codex manifest changes nothing for Claude Code.
- Catalog `.claude-plugin/marketplace.json` is unchanged.
- No data, migration, or runtime change.

## Ordered steps

1. **Prepare.** Run `git status --porcelain` on the current tree (already dirty, reported in planning). Fetch `origin/main` explicitly, verify it, and create the worktree and branch from it: `git worktree add --no-track -b chore/remove-codex-claude-plugin-only ../ai-software-engineering-remove-codex origin/main`. Move the two plan files into this worktree under `docs/plans/remove-codex-claude-plugin-only/`.
   - Check: `git -C <worktree> status` clean on the new branch.
2. **Failing test first.** In `test-validate-plugin.ps1`, remove `.agents` from `$tracked`, delete the Codex cases, and retarget the version case. Run it against the unmodified validator.
   - Expected failure: "unchanged tree passes" fails because the validator reports `Missing file` for the absent Codex files. (This confirms the test exercises the validator.)
3. **Validator.** Edit `validate-plugin.ps1` until the test script passes.
4. **Deletions and manifest.** Delete the listed paths; bump `plugin.json` to `0.3.0`.
5. **Documentation edits** in the order of the table (README, usage, overview, maintenance, `CLAUDE.md`, `pr-review-request.md`), including the three `Version 0.3.0` notes.
   - Check: validator passes (section 4 enforces the notes).
6. **Decision log.**
7. **Verification** (below), then an independent review: the change touches distribution files and agent instructions, so `CLAUDE.md` requires one (use `project-reviewer`; the change is not high-risk enough for the critical reviewer unless the review finds something).

## Verification (proposed, not yet run)

- `powershell -NoProfile -File scripts/validate-plugin.ps1` exits 0.
- `powershell -NoProfile -File scripts/test-validate-plugin.ps1` exits 0.
- `git grep -i -n codex -- . ':!docs/decisions' ':!docs/plans'` returns nothing.
- Link check: every relative link in `README.md`, `docs/`, `CLAUDE.md`, `.claude/agents/`, and `templates/` resolves (script or `rg` over `](` targets); in particular no anchor to `#adopt-in-another-repository` or `#parallel-agents-in-claude-code-and-codex` remains, and renamed headings match their links.
- `git ls-files | rg "(\.codex|\.agents|AGENTS\.md|examples/)"` returns nothing.
- Manual, in Claude Code: `claude plugin validate` for the package and marketplace, then a fresh session showing `/almont:planning`, `/almont:refining`, and `/almont:implementing`. These are not covered by the scripts.

## Risks and controls

| Risk | Control |
| --- | --- |
| Conflicts with the unmerged `fix/harden-agent-prompts` work (modifies `AGENTS.md`, `CLAUDE.md`, `docs/usage.md`, `.claude/settings.json`, `.codex/**`, decisions 0030 and 0032, and adds decision 0035) | Merge that branch first when possible, then rebase this one. Resolve modify/delete conflicts by deleting the Codex files, and remove the `Edit(AGENTS.md)` and `Edit(.codex/**)` rules from `.claude/settings.json` during that resolution. Renumber the new decision log if 0035 is taken. |
| Dangling links after section removals | Link check above; reviewer verifies |
| Validator and docs version drift | Section 4 of the validator fails on mismatch |
| Stale Codex installs and cached plugin copies | Recorded in the decision log; no automated mitigation |
| Over-deleting presets or templates that `CLAUDE.md` needs | Deletion list is explicit; the `CLAUDE.md` and `.claude/agents/` references were checked above and still resolve |
| Governance files changed (`CLAUDE.md`, validator) | Independent review required; explained in the decision log |

## Assumptions and remaining blockers

- No blockers. Assumption: the heading rename in `docs/usage.md` and exact wording of notes are left to the implementer, within the table above.
- Assumption: decision logs keep stale `.codex` links as history, since they are append-only records.
- Suggested follow-up, not in scope: reconsider whether the unreferenced presets (review and flow-mapping prompts) still belong in this repository now that copy-based adoption is gone.
