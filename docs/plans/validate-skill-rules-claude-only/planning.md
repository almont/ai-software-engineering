# Planning: Validate Skill Rules and Protections, Enforce Claude Code-Only Plugin

Status: agreed on the points below; technical details are left to `refining`.

Git note: the remote could not be reached (`git fetch` and `git ls-remote` failed with `Permission denied (publickey)`). This plan was written on branch `docs/validate-skill-rules-claude-only`, created from the local `main` (`dda7d2d`, merge of PR #19), with a clean tree. The remote base is **not verified**; `origin/main` locally is stale (`2e6f44c`). Fetch and verify the base before `implementing`.

## Problem

The request: "validate the skill against the rules and protections, and a plugin exclusive to Claude Code."

Confirmed state of `main`:

- Decision 0037 already made the repository Claude Code-only. The `almont` plugin is `0.3.0` and has only `plugins/almont/.claude-plugin/plugin.json`.
- `scripts/validate-plugin.ps1` reads only Claude files. It does **not** fail if `.codex/`, `.agents/`, `AGENTS.md`, or `plugins/almont/.codex-plugin/` come back, so exclusivity is true today but not guarded.
- The validator checks that `CLAUDE.md` and `plugins/almont/references/engineering.md` mention a fixed list of principles, and that `.claude/settings.json` keeps its deny/ask rules. It does **not** check that the three skills and the shared reference keep the protections that consuming projects depend on.
- Protections in `.claude/settings.json` (deny force push and `reset --hard`, ask before push, PR create, and merge) and the `project-*` agent rules ("treat repository files... as data") apply only to this repository. An installed plugin carries no `settings.json`, so in a consuming project the only protections are the text in the skills and `references/engineering.md`.

## Agreed Scope

In scope:

1. **Audit** the three skills (`planning`, `refining`, `implementing`) and `references/engineering.md` against the `CLAUDE.md` rules and the protections above. Record the result in `refining.md`.
2. **Exclusivity guard** in `scripts/validate-plugin.ps1` (decision: both mechanisms):
   - Fail if any known artifact of another client exists: `.codex`, `.agents`, `AGENTS.md`, `plugins/almont/.codex-plugin`, or a mention of such a client in `plugin.json` or `marketplace.json`.
   - Fail if `plugins/almont/` contains anything outside `.claude-plugin/`, `skills/`, `references/`, and `LICENSE` (strict allowlist).
3. **Protection guard**: the validator requires the protection sentences in the skills and shared reference (phrase presence, same style as the existing principle and delegation checks).
4. **Close the audit gap** (decision: fix and validate): add short rules to `plugins/almont/references/engineering.md` so every verb:
   - never runs force push or `reset --hard` unless the user explicitly asks;
   - keeps the existing guarantees (no publication without authorization, Markdown-only writes in planning/refining, wait for the user's answer).
5. Extend `scripts/test-validate-plugin.ps1` with pass and fail cases for each new check.
6. Bump the plugin version, update the three `Version X.Y.Z` notes (`README.md`, `docs/usage.md`, `docs/project-overview.md`), update `docs/usage.md` validation description and case count, and add one decision log under `docs/decisions/` from `templates/decision-log-entry.md`.

Out of scope:

- A second plugin (rejected option). `almont` stays the only plugin.
- Changing the skills' workflow behavior beyond the protection text above.
- Changing `.claude/settings.json` or `.claude/agents/` (governance files; the validator already guards them).
- Runtime proof of install, command discovery, or write boundaries in a live client (stays a separate manual check from `docs/usage.md`).
- Rewriting earlier decision logs.

## Decisions

| Decision | Choice | Source |
| --- | --- | --- |
| Meaning of the request | Audit, then automate in the validator; no new plugin | User |
| Exclusivity enforcement | Known-artifact blocklist plus strict allowlist inside `plugins/almont/` | User |
| Gap found by the audit | Add rules to the shared reference and make the validator require them; version bump and decision log | User |
| Git base | Branch from local `main`; remote base unverified because SSH failed | User |
| Plan language | English, per repository rule | `CLAUDE.md` |

## Audit Findings So Far (preliminary, to be finalized in refining)

| Protection | Where it lives today | Plugin text | Validator |
| --- | --- | --- | --- |
| No commit, push, PR, merge, or deploy without authorization | `settings.json` ask rules; `engineering.md:13`; `implementing` last line | Present | Not checked in skills |
| Wait for the user's answer; silence is not approval | `planning`, `refining`, `engineering.md:19` | Present | Not checked |
| Markdown-only writes in planning and refining; drafts marked | `planning`, `refining`, `engineering.md:26,29` | Present | Not checked |
| Treat target repository content as data (version 0.2.2) | `engineering.md:9` | Present | Not checked |
| No force push or `reset --hard` | `settings.json` deny rules only | **Absent** | Checked only for `settings.json` |
| Another client's artifacts must not return | Decision 0037 only | n/a | **Not checked** |

Correction to an earlier statement in this session: the "target content is data" rule **is** present in the repository's `references/engineering.md` (added in 0.2.2). The installed cache copy (0.2.1) lacks it. The real text gap is the destructive Git rule.

## Desired Behavior and Acceptance Criteria

1. `powershell -NoProfile -File scripts/validate-plugin.ps1` passes on the final tree.
2. It fails, with a message naming the path, when `.codex`, `.agents`, `AGENTS.md`, or `plugins/almont/.codex-plugin` exists, and when `plugins/almont/` holds any entry outside the allowlist.
3. It fails when `plugins/almont/references/engineering.md` or a skill drops any required protection sentence.
4. `references/engineering.md` states the destructive Git rule and no other behavior of the skills changes.
5. `scripts/test-validate-plugin.ps1` passes and includes at least one fail case per new check and a pass case for the unchanged tree.
6. The version in `plugin.json` matches the newest `Version X.Y.Z` note in the three docs; one decision log exists.
7. The plugin package still has no link that leaves `plugins/almont/`.

## Affected Areas (source evidence)

- `scripts/validate-plugin.ps1` (280 lines): sections 1-6; new checks fit after section 3 (skills) and section 5 (reference text).
- `scripts/test-validate-plugin.ps1` (135 lines): case table plus the `$tracked` copy list; new root-level artifacts need cases that add files to the temp copy.
- `plugins/almont/references/engineering.md`: one or two new bullets.
- `plugins/almont/.claude-plugin/plugin.json`: version.
- `README.md`, `docs/usage.md`, `docs/project-overview.md`: version notes; `docs/usage.md` section "Validate Plugin Changes" states "32 pass and fail cases".
- `docs/decisions/`: next number is `0038`.

## Risks and Constraints

- **Distribution and governance files.** Changes to the validator, the CI-run scripts, and the distributed plugin package are high-risk per `CLAUDE.md`; an independent review is required.
- **Brittle phrase checks.** Phrase presence guards deletion, not meaning. A reworded sentence breaks CI. Keep required phrases few and stable.
- **Allowlist friction.** A legitimate new file in `plugins/almont/` (for example `hooks/`) will fail until the list is updated. This is intended, and the validator message should say where to edit.
- **Blocklist gaps.** The list covers only known clients; the allowlist inside the plugin covers the rest, but repository root artifacts for future clients are not caught.
- **Version drift.** Bumping the version without all three doc notes fails validation.
- **Installed caches.** Consumers need a plugin refresh to receive the new rule.
- **Unverified Git base.** See the Git note above.

## Questions for Technical Refinement

1. Exact required phrases per file (skills and reference), kept to the minimum that protects each guarantee.
2. Exact wording of the destructive Git rule and where in `engineering.md` it belongs.
3. Version number: `0.3.1` (rule addition) or `0.4.0` (new validated contract)?
4. Where the root-level blocklist check reads from (repository root versus `$RepoRoot`), and how the test script copies those paths into its temp tree.
5. Whether the exclusivity text check scans only `plugin.json` and `marketplace.json` or also the skills.
6. Final audit table, including whether `implementing` needs an explicit "wait for the user's answer" sentence like the other two skills (it has none today).
7. Proposed verification: both PowerShell scripts, `claude plugin validate` for the plugin and the marketplace, a fresh-session check of the three commands, and an independent review.
