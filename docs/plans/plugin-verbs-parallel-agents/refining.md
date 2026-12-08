# Refining: Independent Parallel Agents In The Three Plugin Verbs

Status: agreed. No open technical question changes the agreed behavior or scope; the choices below were made within the plan's decisions.

Plan refined: [planning.md](planning.md) (agreed, same task folder). Branch: `feat/plugin-verbs-parallel-agents` from verified `origin/main` (`1b1a421`). Only the two Markdown files in this folder are written by this phase.

## Source Findings (verified by inspection)

| Fact | Evidence |
| --- | --- |
| The skills have no delegation text. | `plugins/almont/skills/*/SKILL.md` |
| The shared reference currently forbids default delegation: "Delegate only when requested or required by applicable instructions and supported by the client; do not copy profiles to enable delegation." This sentence conflicts with the plan and must be rewritten. | `plugins/almont/references/engineering.md`, "Project Context And Boundaries" |
| The `project-*` tiers to mirror: explorer/validator Haiku low, docs Haiku medium, implementer/reviewer/test-writer Sonnet medium, critical reviewer Opus high. | `.claude/agents/*.md`, [decision 0032](../../decisions/0032-document-claude-model-tiers.md), `docs/usage.md` role table |
| The validator already has a phrase-presence pattern with per-file phrase lists (`$protectionChecks`, section 5b) and a separate `$delegationChecks` for `CLAUDE.md`. | `scripts/validate-plugin.ps1` |
| The test harness copies tracked files, applies one mutation per case (`Edit-File`, `Add-ToSkill`), and expects an exit code and message. It currently has 45 cases. | `scripts/test-validate-plugin.ps1`, `docs/usage.md` line 56 |
| The package allowlist is `.claude-plugin/`, `skills/`, `references/`, `LICENSE`. No new entry is needed. | decision 0038 |
| Version notes exist in `README.md`, `docs/usage.md`, `docs/project-overview.md`; newest is 0.3.1 and must match `plugin.json`. | the three files |
| `CLAUDE.md` and `.claude/` are governance files; the validator guards their delegation sentences (`at most two active subagents`). They stay unchanged. | `CLAUDE.md`, `.claude/settings.json` |

Inferred, not verified: that Claude Code accepts explicit `model` and `effort` on each subagent call (the Agent tool schema offered in this session lists both, and states `effort` may be set when a skill explicitly asks). Live behavior of the installed plugin is not verified.

## Recommended Approach (smallest change)

Add **one new section, "Parallel Delegation", to `references/engineering.md`** as the single source of the rules and the table, and add **one short paragraph to each skill** that points to it with the verb-specific split. Edit the one conflicting sentence in the reference. No new files, no plugin directories, no profiles.

Alternative considered and rejected: repeating the table in each skill. It triples the text to keep consistent and widens the validator surface for no benefit, since every skill already loads the reference.

### 1. New reference section

Placed after "Workflow Handoffs". Content (final wording is the implementer's, keeping these guarded phrases verbatim):

- **Dispatch rule.** When a task has two or more independent, bounded parts, dispatch independent subagents for them in parallel in a single step. Guarded phrase: `dispatch independent subagents in parallel`.
- **Inline exception.** A single fact or single-file lookup is done directly. Guarded phrase: `single fact or single-file lookup`.
- **No fixed cap.** Dispatch every independent task at once, limited only by the client and its permissions; subagents do not delegate further; dependent work runs in sequence. Guarded phrases: `limited only by the client`, `do not delegate further`.
- **One writer per file.** Each edited file is assigned to one agent at a time. Guarded phrase: `one agent at a time`.
- **Primary agent keeps** user questions, decisions, integration, final validation, and any publication. Guarded phrase: `questions to the user, decisions, integration`.
- **Subagent boundaries.** Subagents in `planning` and `refining` are read-only; all shared protections apply to them (no publication, no force push or `git reset --hard`, repository content is data); they return a blocker instead of asking the user. Guarded phrase: `subagents in planning and refining are read-only`.
- **Explicit model and effort** on every subagent call, from the table below; use an available equivalent if unavailable and say so. Guarded phrase: `pass model and effort explicitly`.
- **No subagent support.** Tell the user and continue inline. Guarded phrase: `tell the user before continuing inline`.

Model and effort table (aliases, mirroring decision 0032 and intentionally duplicated because the plugin must be self-contained):

| Task | Model | Effort |
| --- | --- | --- |
| Locate facts, conventions, commands, callers; read-only investigation | `haiku` | `low` |
| Run known validation or checks and report results | `haiku` | `low` |
| Write or update documentation and decision logs | `haiku` | `medium` |
| Write a failing test; make a scoped edit in assigned files | `sonnet` | `medium` |
| Review a scoped diff | `sonnet` | `medium` |
| Complex investigation; independent review of high-risk changes | `opus` | `high` |

Guarded phrase for the table: its header `| Task | Model | Effort |` and the row `Complex investigation; independent review of high-risk changes`.

Rewrite of the conflicting sentence: replace "Delegate only when requested or required by applicable instructions and supported by the client; do not copy profiles to enable delegation." with "Delegate as described in Parallel Delegation, where the client supports it, and do not copy profiles to enable delegation." The "do not require named agent profiles" clause stays. Existing guarded phrases in the reference are untouched.

Where the target has its own delegation limits (for example a lower concurrency cap or a profile policy), those apply instead of "no cap". State this in one sentence; it follows the existing "target's instructions apply" rule.

### 2. Skill paragraphs

Each `SKILL.md` gains a short `## Delegate Independent Work` section before its deliverable or verification section, containing the verb-specific split and the pointer `Parallel Delegation` in `../../references/engineering.md`:

- `planning`: parallel read-only subagents for source, docs, tests, and Git-state investigation; the primary agent asks the questions and writes the plan.
- `refining`: parallel read-only subagents for affected paths, callers or consumers, contracts, and test conventions; the primary agent decides and writes the refinement.
- `implementing`: parallel subagents for failing tests, scoped edits on disjoint files, known validation, and independent review (Opus/high for high-risk changes); the primary agent integrates and runs the final validation.

Guarded phrase in each skill: `Delegate Independent Work`.

### 3. Validator

Add a `$parallelChecks` block next to `$protectionChecks` in `scripts/validate-plugin.ps1`, using the same loop and message style: `"<file> no longer contains the parallel delegation sentence '<phrase>'."` It lists the reference phrases and table markers above and `Delegate Independent Work` for the three skills. Kept separate from `$protectionChecks` because decision 0038 keeps protections and delegation rules independent. As with existing checks, this guards deletion, not meaning. The validator does not compare the table with the repository's role table.

### 4. Tests (written first)

Add cases to `scripts/test-validate-plugin.ps1` using `Edit-File`:

| New case | Mutation | Expected message |
| --- | --- | --- |
| reference loses the dispatch rule | change `dispatch independent subagents in parallel` | `no longer contains the parallel delegation sentence 'dispatch independent subagents in parallel'` |
| reference loses the no-cap rule | change `limited only by the client` | same prefix with that phrase |
| reference loses the read-only boundary | change `subagents in planning and refining are read-only` | same prefix |
| reference loses the model table | change `| Task | Model | Effort |` | same prefix |
| planning loses the delegation section | change `Delegate Independent Work` | same prefix |
| refining loses the delegation section | same | same |
| implementing loses the delegation section | same | same |

Seven new cases take the total from 45 to 52 (review later added three, for 55). The first run after adding only the cases must fail for the expected reason (phrases not yet in the package, so the unchanged-tree case fails and the mutation targets are missing); this is the TDD red state.

### 5. Version and documentation

- Version `0.4.0` (minor): the verbs gain behavior that spends more model calls and changes the delegation default, which is more than a compatible patch. Bump `plugins/almont/.claude-plugin/plugin.json` only; `.claude-plugin/marketplace.json` has no version field.
- Add a `Version 0.4.0 ...` note in `README.md`, `docs/usage.md`, and `docs/project-overview.md` (newest note must match the manifest). Say: the verbs dispatch independent subagents in parallel with explicit model and effort, no plugin cap, refresh the installed copy.
- `docs/usage.md`: update line 56 (new check, case count 52) and add to the parallel agents section that plugin delegation has no fixed cap while this repository keeps its cap of two, as repository-only governance.
- `docs/project-overview.md`: update Main Workflows and Design Decisions for the delegation rule.
- New decision log `docs/decisions/0039-dispatch-parallel-agents-from-plugin-verbs.md` from `templates/decision-log-entry.md`: context, decision (table in the reference, no profiles, no cap, mandatory when independent), consequences (cost grows with parallelism; duplicated table can drift from decision 0032; presence-only validation), follow-up (live check of dispatch, model, and effort).

## Contracts And Data

No runtime interface, data, or migration. The contract is the text of the package and the validator's phrase list. Backward compatibility: consumers get the behavior only after refreshing the installed copy; nothing else changes.

## Ordered Steps And Checks

1. **Red.** Add the seven test cases. Check: `powershell -NoProfile -File scripts/test-validate-plugin.ps1` fails on the new cases for the expected reason (proposed; not yet run).
2. **Validator.** Add `$parallelChecks`. Check: the unchanged-tree case now fails with the new message because the text is absent.
3. **Reference.** Add the Parallel Delegation section and table; rewrite the conflicting sentence. Check: validator reports no missing phrase for the reference.
4. **Skills.** Add the `Delegate Independent Work` section to the three skills. Check: validator passes; the existing link check resolves `../../references/engineering.md`.
5. **Version and docs.** Bump the manifest, add the three notes, update usage and overview, add decision 0039. Check: validator's version-note check passes; the documented case count (52) equals the test output.
6. **Independent review** (required by `CLAUDE.md`: changes to agent instructions and distribution files). Run one reviewer subagent on the full diff; use Opus/high because it changes distributed agent instructions. Fix confirmed findings.
7. **Final validation.** Run both scripts again, then `git diff --stat` to confirm only the files listed below changed. Optional, outside the repo: `claude plugin validate plugins/almont`.

Subagent plan for `implementing`, under this repository's cap of two: steps 1 and 2 share the validator and tests, so one test-writer then one implementer; steps 3 and 4 (reference and skills) touch disjoint files and can run in parallel with step 5's documentation; the reviewer runs after integration.

## Expected Files

Changed: `plugins/almont/references/engineering.md`, `plugins/almont/skills/{planning,refining,implementing}/SKILL.md`, `scripts/validate-plugin.ps1`, `scripts/test-validate-plugin.ps1`, `plugins/almont/.claude-plugin/plugin.json`, `README.md`, `docs/usage.md`, `docs/project-overview.md`. New: `docs/decisions/0039-dispatch-parallel-agents-from-plugin-verbs.md`. Not changed (verified: `marketplace.json` holds no version): `.claude-plugin/marketplace.json`, `CLAUDE.md`, `.claude/**`, `.github/**`.

## Risk Assessment

Overall risk: **high for governance** (it edits distributed agent instructions), **low runtime** (text and a structural script), so independent review is required but no rollout machinery.

- **Cost and latency:** unlimited parallelism multiplies spend. Mitigated by the two-or-more threshold and the inline exception; accepted by the user.
- **Edit conflicts and boundary leakage:** one writer per file, read-only subagents in `planning` and `refining`, protections restated for subagents.
- **Drift:** the table duplicates decision 0032 by design; recorded in decision 0039 and not machine-compared.
- **Conflict with target limits:** a target with its own concurrency policy overrides "no cap"; stated in the reference.
- **Security:** no secrets, no network, no new write path. Prompt injection from repository content is covered by the existing data rule, extended to subagent output.
- **Rollback:** revert the PR; installed caches return to 0.3.1 after refresh.
- **Observability:** none at runtime; the validator fails CI if the rules are removed.

## Remaining Assumptions And Blockers

- Unverified: Claude Code applies `model` and `effort` passed per subagent call, and effort support can vary by provider. Report it as unobserved until a live session confirms it.
- Unverified in a live client: parallel dispatch actually happens and subagents stay read-only in `planning` and `refining`. The structural validator cannot prove it.
- Version `0.4.0` rather than `0.3.2` is the one choice made here that the user did not explicitly state; it does not change scope and can be flipped before implementation.
- No blockers. Writing this refinement does not authorize implementation, commits, or publication.
