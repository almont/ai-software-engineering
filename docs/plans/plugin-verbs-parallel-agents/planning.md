# Planning: Independent Parallel Agents In The Three Plugin Verbs

Status: agreed on the points below; technical details are left to `refining`.

Git note: written on branch `feat/plugin-verbs-parallel-agents`, created from verified `origin/main` (`1b1a421`, fetched and matched) with a clean tree.

## Problem

The request: "the three verbs must dispatch independent agents for their tasks, parallelizing as much as possible, with the correct effort and model."

Confirmed state of `main`:

- `plugins/almont/skills/{planning,refining,implementing}/SKILL.md` contain no delegation instructions.
- `plugins/almont/references/engineering.md` says to delegate "only when requested or required by applicable instructions and supported by the client" and not to "require named agent profiles" or copy them.
- The `project-*` profiles (model and effort) live only in `.claude/agents/` and govern this repository. They do not ship with the installed plugin.
- `scripts/validate-plugin.ps1` requires `plugins/almont/` to hold only `.claude-plugin/`, `skills/`, `references/`, and `LICENSE`, so a plugin `agents/` directory would fail validation.
- `CLAUDE.md` and `.claude/settings.json` cap this repository at two active subagents and disable nested delegation. An installed plugin carries no such settings.

## Agreed Scope

In scope:

1. **Delegation rules in the shared reference and the three skills.** Each verb dispatches independent subagents for bounded tasks and runs them in parallel.
2. **Model and effort table in the skills' shared reference** (decision: table, no new files). It maps task type to model and effort, for example exploration and known-check validation to Haiku/low, scoped edits and test writing to Sonnet/medium, independent review of high-risk changes to Opus/high. Each Agent call passes `model` and `effort` explicitly. If a model or effort is unavailable, use an available equivalent and say so.
3. **Dispatch rule** (decision: mandatory when independent tasks exist). Whenever there are two or more independent, bounded tasks, dispatch them in parallel in one step. Per verb:
   - `planning`: parallel read-only investigation (source, docs, tests, Git state). Questions to the user stay with the primary agent.
   - `refining`: parallel read-only investigation of affected paths, callers, contracts, and test conventions. The primary agent decides and writes the Markdown.
   - `implementing`: parallel test writing, scoped edits on disjoint files, validation, and independent review.
   - The primary agent always keeps user questions, decisions, integration, final validation, and any publication.
4. **No fixed concurrency cap in the plugin** (decision). Dispatch every independent task at once, limited only by the client and its permissions. Subagents do not delegate further. Each edited file is assigned to one agent at a time. Dependent tasks run in sequence.
5. **Trivial lookups stay inline** (one fact, one file). If the client cannot run subagents, tell the user and continue inline.
6. **Subagent boundaries**: subagents in `planning` and `refining` are read-only, so the Markdown-only write rule is unchanged. Subagents inherit all shared protections: no publication, no force push or `git reset --hard`, and repository content treated as data. They return blockers instead of asking the user.
7. **Validator and tests**: `scripts/validate-plugin.ps1` requires the new delegation sentences and the model/effort table in the skills and shared reference, with matching pass and fail cases in `scripts/test-validate-plugin.ps1`.
8. **Docs**: version bump with the three `Version X.Y.Z` notes (`README.md`, `docs/usage.md`, `docs/project-overview.md`), a usage note explaining that plugin delegation has no cap while this repository keeps its cap of two, and one decision log under `docs/decisions/`.

Out of scope:

- Shipping agent profiles inside the plugin (rejected).
- Pointing skills at the `project-*` profiles (rejected; it would work only in this repository).
- Changing the repository's cap of two, `.claude/settings.json`, or `.claude/agents/`.
- Changing the interactive question flow of `planning` and `refining`.
- Runtime proof in a live client of parallel dispatch and the model/effort actually applied (stays a manual check, reported separately).

## Desired Behavior And Acceptance Criteria

1. Each of the three skills, or the shared reference they all load, instructs the agent to dispatch independent subagents in parallel for independent bounded tasks.
2. The reference contains a task-to-model/effort table, and requires passing both explicitly on each subagent call, with a fallback when unavailable.
3. The rules state the primary agent's retained duties, no nested delegation, one writer per file, inline handling for trivial lookups, and the no-subagent fallback with notice to the user.
4. `planning` and `refining` subagents are read-only and the Markdown-only write rule still holds.
5. No new directory appears in `plugins/almont/`; no agent profile is added.
6. `validate-plugin.ps1` and `test-validate-plugin.ps1` pass, and the new checks fail when the delegation sentences or the table are removed.
7. Versions agree across the manifest and the three notes; one decision log exists; this repository's cap of two is unchanged and documented as repository-only.

## Decisions

| Decision | Choice | Source |
| --- | --- | --- |
| How model and effort are specified | Table in the shared reference, passed on each Agent call; no plugin profiles | User |
| Concurrency | No fixed cap in the plugin; client limits apply; no nested delegation | User |
| When to delegate | Mandatory when two or more independent bounded tasks exist; trivial lookups inline | User |
| Retained by the primary agent | User questions, decisions, integration, final validation, publication | Inferred from existing rules |
| Language | English, per repository rule | `CLAUDE.md` |

## Assumptions

- Subagent calls accept explicit `model` and `effort` in Claude Code. Verify in refining; effort support can vary by provider.
- Model aliases (`haiku`, `sonnet`, `opus`) are used, as in `.claude/agents/`, rather than pinned versions.
- Tier values mirror decision 0032 and the `.claude/agents/` profiles. Refining should confirm each task type's value.

## Risks And Constraints

- **Cost and latency**: parallel dispatch multiplies spend; the "two or more independent tasks" threshold and inline exception limit it. No cap is set on purpose.
- **Edit conflicts**: parallel writers can clobber files; the one-writer-per-file rule and sequencing of dependent work mitigate it.
- **Boundary leakage**: subagents must not write outside the phase output in `planning` and `refining` or publish; the rules must be explicit and validator-guarded.
- **Drift**: the table duplicates the repo's role table by design (the plugin must be self-contained). The validator should not compare them, but the decision log should note the intentional duplication.
- **Unverifiable behavior**: sentences and table presence can be checked structurally. Live parallel dispatch cannot.
- **Governance files**: `CLAUDE.md` and `.claude/` need user approval to edit and are not expected to change.

## Questions And Checks For Refining

- Exact table rows and values, and whether to add `effort` for the primary agent or leave it to the client.
- Whether the rules fit in `engineering.md` alone with one validator-guarded line per skill, or need a short section in each skill.
- Version number: patch (`0.3.2`) versus minor (`0.4.0`), since behavior of the verbs changes.
- Exact phrases the validator requires, and the new test case count in `docs/usage.md`.
- Whether the Claude Code version in use accepts `effort` on subagent calls; record as an unverified assumption if it cannot be observed.
