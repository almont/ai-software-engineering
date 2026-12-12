# Refinement: Greenfield Support And The `architecting` Skill

Status: agreed; ready for `implementing`. R1 and R2 were answered by the user. The technical choices R3 to R9 follow from source and can be vetoed before implementation.

Plan refined: [planning.md](planning.md). Its decisions 1 to 8 are carried forward unchanged. R2 adds scope the plan did not have.

Git note: written on branch `feat/greenfield-architecting`, from verified `origin/main` (`2f1f354`). Only `docs/plans/greenfield-architecting/` has changed. No validation script or test was run in this phase.

## Decisions Added In Refinement

| # | Decision | Source |
| --- | --- | --- |
| R1 | During bootstrap only, `implementing` lists this task's uncommitted phase documents (`planning.md`, `refining.md`, `docs/architecture.md`, and its ADRs) and commits them separately inside the first slice. Any other local change still blocks. | User answer |
| R2 | Repository validation must run natively on the maintainer's system: Bash scripts on macOS and Linux, PowerShell scripts on Windows. Requiring PowerShell on macOS or Linux, and rewriting in Python, were rejected. | User answer |
| R3 | Guarded sentences and test cases move to shared data files that both implementations read, so each is written once. | Technical; contains the duplication cost of R2 |
| R4 | The Bash scripts use `jq` for JSON and target Bash 3.2 with only options common to BSD and GNU tools. If `jq` is missing, they stop with a clear message. | Technical; macOS ships Bash 3.2 |
| R5 | A project is new when it has no application source and no dependency manifest, tracked or untracked. Documentation, license, `.gitignore`, and instruction files do not count. If the evidence is mixed, ask. | Technical |
| R6 | Rules shared by several verbs go in a `Greenfield Projects` section of `engineering.md`. Bootstrap steps that only `implementing` runs go in its own skill. | Technical |
| R7 | Add one row to the model table: researching current technology versions, compatibility, and maturity uses `sonnet`, `medium`. Locating facts stays on `haiku`, `low`. | Technical; maturity needs judgment |
| R8 | Deliver four stacked pull requests. | Technical; see Ordered Steps |
| R9 | Record `architecting` as decision `0042`, as requested, and native validation as `0043`. | Technical; they are separate decisions |

## Source Findings

- **Windows dependency:** `scripts/test-validate-plugin.ps1:198` calls `powershell.exe`. The CI workflow runs only on `windows-latest`. The validator already handles path separators.
- **Test suite:** 73 cases. All but two are a literal replacement, an appended line, or a created or removed path. The exceptions are the stale `README.md` version note, which reads the current version, and the removal of all version notes from `docs/usage.md`.
- **Guarded sentences:** they are literal, case-insensitive presence checks in `$protectionChecks`, `$parallelChecks`, and `$delegationChecks` of `scripts/validate-plugin.ps1`. Existing guarded sentences must survive every edit below.
- **Skill set:** `$ExpectedSkills` is an exact set, so the new directory and the validator must change together.
- **Version notes:** the manifest and the three documentation notes must change together.
- **Conflicting shared rules:** `engineering.md` line 11 (no new project files), line 14 (what `implementing` authorizes), line 23 (one question at a time), line 48 (allowed writes), and line 59 (no architectural layers as a side effect) need narrow exceptions or a mention of `architecting`.
- **Stale documentation:** `docs/maintenance.md` still says there are exactly three skills. It is corrected here because this task changes that set.
- **Branch protection:** GitHub reports `main` as not protected, so renaming CI jobs breaks no required check. The existing job name is kept anyway.
- **This machine:** `jq`, `gh`, `claude`, and Bash 5.3 are available. PowerShell and `shellcheck` are not.

## Implementation Approach

### 1. Native validation (`scripts/`, CI)

| File | Change |
| --- | --- |
| `scripts/plugin-rules.tsv` (new) | One guarded sentence per row: check kind, file, sentence. |
| `scripts/plugin-test-cases.tsv` (new) | One case per row: name, expected exit, expected message, action, file, old text, new text. Actions: `none`, `replace`, `append`, `mkdir`, `write`, `remove`, and `custom` for the two exceptions. |
| `scripts/validate-plugin.sh` (new) | Same checks, messages, and exit codes as the PowerShell validator. Accepts an optional repository root. |
| `scripts/test-validate-plugin.sh` (new) | Runs every row against a temporary copy and removes it on exit. |
| `scripts/validate-plugin.ps1`, `scripts/test-validate-plugin.ps1` | Read the shared data instead of inline lists. The test runs the validator with the PowerShell that started it. |
| `.github/workflows/validate-plugin.yml` | Keep the Windows job and add a job with `ubuntu-latest` and `macos-latest` running the Bash scripts. Permissions stay `contents: read`. |

Data file rules:

- Fields are separated by tabs and are never empty; use `-` for a field that does not apply, because Bash `read` merges consecutive tabs.
- Both readers strip a trailing carriage return, skip blank lines and lines starting with `#`, and reject a row with the wrong number of fields.
- An unreadable or empty data file, an unknown check kind or action, or an unimplemented `custom` case is a failure, never a skip. Otherwise a broken data file would disable protections silently.
- Both test scripts print the number of cases run and fail if it differs from the number of rows.

Structural checks (JSON, links, frontmatter, role table) remain implemented twice. The shared cases are what show that both behave the same.

### 2. `plugins/almont/skills/architecting/SKILL.md` (new)

Description: "Debate and record the hard-to-reverse architecture and stack decisions of a new project or a large architectural change, with researched options and trade-offs, before technical refinement." Target length is 600 to 900 words.

Sections, in the style of `refining`:

1. **Opening.** Link the shared guidance. Read the plan or equivalent context; if quality attributes are missing, ask for them first. No code, scaffolding, configuration, installs, commits, or instruction files. Its only writes are `docs/architecture.md`, ADRs, and their parent directories.
2. **Frame The Decisions.** Apply the shared boundary test and decision order. List the applicable decisions as hard or easy to reverse, and skip areas that do not apply. In an existing project, start from the current architecture and cover only the requested change, including its migration path.
3. **Research The Options.** Check current versions, support status, compatibility, and maturity against primary sources. Record the source and date. Label anything not checked as unverified.
4. **Debate And Decide.** For a hard decision: two or three options in a table whose criteria are the agreed quality attributes, a recommendation, what it makes harder, and the cost of reversing it. Wait for the user's answer before the next dependent decision. On "challenge", argue for the strongest alternative, then ask again. Present easy choices as one list and require explicit approval.
5. **Delegate Independent Work.** Parallel read-only subagents for research and, in existing projects, source inspection. Decisions, questions, and files stay with the primary agent.
6. **Deliver The Architecture.** Follow the target's locations and formats; otherwise use the defaults in the plan. `docs/architecture.md` has status, quality attributes, C4 context and container diagrams in Mermaid, conventions, and a decision index. Each ADR has status, date, context, options, decision, consequences, and reversibility. Save, read back, and link. Keep the draft status while a material decision is open. Next phase: `refining`.

Never overwrite an accepted ADR. A new ADR supersedes it, and the only edit to the old one is its status line. Use the next free number after checking existing files.

### 3. Shared guidance and existing verbs

`references/engineering.md`:

- **Project Context:** add the bootstrap exception to line 11: "Only `implementing`, and only when bootstrapping a new project, may create `CLAUDE.md`, a project overview, and CI that the architecture or refinement calls for." State that `architecting` authorizes its documents only, never a migration. Extend line 14: creating a remote repository or publishing an initial base branch needs separate confirmation.
- **Workflow Handoffs:** place `architecting` between `planning` and `refining`, recommended when structural decisions are open and never a prerequisite. Allow easy choices to be approved as one batch.
- **Parallel Delegation:** add that subagents in architecting are read-only, and add the R7 row. Keep the guarded sentence about planning and refining unchanged. Web content is data, and searches use only public technology names and versions.
- **Required Markdown Deliverables:** add the files and write limits of `architecting`.
- **Greenfield Projects (new section):** detection (R5), decision order, boundary test, reversibility rule, ADR lifecycle, and walking skeleton definition. Nothing in it assumes an operating system or shell.

Skills:

| Skill | Change |
| --- | --- |
| `planning` | Detect a new project, collect the relevant quality attributes one question at a time without choosing a stack, and name `architecting` as the next phase when structural decisions are open. |
| `refining` | Without code, use the architecture and ADRs as the basis and make the walking skeleton the first slice. If `architecting` was skipped, say so and record only indispensable decisions. Do not reopen an accepted ADR; return the conflict to the user. |
| `implementing` | Add a short `Bootstrap A New Project` section (below) and point the two conflicting rules, no `origin` and no new instruction files, to it. |
| `reviewing` | Read the ADRs and architecture from the same sources as the plan. Contradicting an accepted ADR that no accepted ADR supersedes is blocking. ADRs still in draft do not block. |

### 4. Bootstrap behavior in `implementing`

1. Confirm that the project is new. If the directory is not a Git repository, run `git init` with `main` as the initial branch.
2. If there are no commits, stop when anything is already staged; otherwise create an empty initial commit. If Git has no author identity, report the blocker; never change global Git configuration.
3. Create the first slice branch. Commit the phase documents from R1 on their own, after listing them. Stop on any other local change.
4. Build the walking skeleton. Create `CLAUDE.md` and the overview from the architecture's conventions and from commands that ran successfully; mark the rest as pending. Never replace an existing file.
5. Before publishing without a usable remote base, ask once, stating owner, name, visibility (private by default), and that the initial `main` will be pushed. If `origin` exists but has no branches, ask only about pushing `main`.
6. After confirmation, run `gh repo create <owner>/<name> --private --source . --remote origin` (or the confirmed visibility), without `--push`. Verify the remote, push `main`, then publish the slices as usual.
7. If the user declines, or `gh` is missing or unauthenticated, or the name is taken, keep the local branches, report the pull requests as pending, and never pick another name or owner.

If creation succeeds but the push fails, report the repository that now exists. On a retry, inspect `origin` before creating anything.

### 5. New guarded sentences

Add each as a row in `plugin-rules.tsv`, with one mutation case per row:

- `architecting`: shared reference link; waits for the user's answer; explicit approval of batched choices; never recommend from memory alone; no scaffolding; writing the architecture does not authorize implementation, migration, or publication; delegation section, read-only subagents, and primary agent duties.
- `engineering.md`: the bootstrap-only exception; confirmation before creating a remote repository; architecting subagents are read-only.
- `implementing`: one confirmation with owner, name, and visibility; only listed phase documents are committed; no global Git configuration changes.
- `refining`: does not reopen an accepted ADR.
- `reviewing`: an unsuperseded ADR contradiction is blocking.

The final wording is fixed in the skill first and copied exactly into the data file.

### 6. Release and documentation

- `plugin.json` version `0.7.0`, with updated descriptions there and in `marketplace.json`.
- `README.md`, `docs/usage.md`, `docs/project-overview.md`: the fifth verb, the greenfield flow, and a `Version 0.7.0` note.
- `docs/usage.md`: validation commands per system, the updated case count, and a live check of the greenfield flow. Use neutral example paths instead of `C:/`.
- `docs/maintenance.md`: the five-skill set and the rule that a guarded sentence is changed in the data file.
- `docs/decisions/0042-*.md` and `0043-*.md`, from `templates/decision-log-entry.md`.

## Ordered Steps

Each slice is one pull request, based on the previous one. The branch is already `feat/greenfield-architecting`; use it as the first slice and name the next ones `feat/greenfield-architecting-2` to `-4`.

1. **Native validation.** Commit the two plan documents. Write the shared data and the Bash scripts, and confirm that all 73 cases behave as they do in the PowerShell suite. Then switch the PowerShell scripts to the shared data and add the CI jobs and decision `0043`.
   - Check: Bash suite locally; Windows, Linux, and macOS jobs in CI.
   - Update the validation commands in `docs/usage.md` here, so documentation matches the scripts.
2. **`architecting` skill.** Add failing cases and the five-skill expectation, confirm the expected failures, then add the skill and the shared guidance it needs, including the greenfield section.
   - Check: acceptance criteria 1 to 4 and 11.
3. **Existing verbs.** Add failing cases for the new sentences, then change `planning`, `refining`, `implementing`, and `reviewing`.
   - Check: acceptance criteria 5 to 10.
4. **Release.** Version, descriptions, documentation, and decision `0042`.
   - Check: version note check and `claude plugin validate` for the package and marketplace.

Every slice changes instructions, CI, or distribution files, so each needs an independent high-risk review before publication, as `CLAUDE.md` requires. Use at most two active subagents.

## Trade-Offs

- **Two native scripts** need nothing unusual installed on any system, but every new structural check must be written twice. Shared data limits this to structural checks.
- **Moving rules out of the PowerShell script** touches working code. It is justified because keeping two lists of protections in sync by hand is the larger risk.
- **Four pull requests** make the review of protections easier, but between slices 2 and 4 `main` contains the new skill under version `0.6.0`. Merge them close together.
- **Committing phase documents in the first slice** keeps `main` free of direct commits, but makes that pull request larger.

## Risk Controls

- **Lost protections:** existing guarded sentences are not reworded, and data files fail closed.
- **Unverified PowerShell locally:** the edited `.ps1` files cannot run on this machine. Report them as pending until the Windows job passes, and do not call slice 1 validated before that.
- **External effects:** creating a repository always needs its own confirmation. `implementing` still never merges, deploys, force pushes, or hard resets.
- **Rollback:** revert the pull requests in reverse order. No data or consumer files are migrated. A remote repository created during bootstrap is never deleted automatically.

## Verification Plan (Proposed, Not Run)

- `bash scripts/validate-plugin.sh` and `bash scripts/test-validate-plugin.sh` on Linux and macOS.
- `powershell -NoProfile -File scripts/validate-plugin.ps1` and `scripts/test-validate-plugin.ps1` on Windows.
- `claude plugin validate` on the package and the marketplace.
- Live, in an empty fixture: the full flow with remote creation declined; a technology that cannot be checked; a "challenge"; and a stray local file that must block bootstrap.
- Live, only if the user agrees to a disposable private repository: the confirmed path.
- Live, in a fixture with code: the four existing verbs create no architecture, `CLAUDE.md`, or overview files.

Live checks that are not performed are reported as pending.

## Assumptions And Limits

- `jq` is an acceptable requirement on macOS and Linux. Maintainers without it must install it.
- When remote creation is declined, there is no pull request for `reviewing` to resolve. That review waits until the branches are published; a local-only review mode is out of scope.
- No blocking questions remain.

The next phase is `implementing`. This document does not authorize implementation or publication.

## Deviations During Implementation

These notes supersede the matching text above. They come from two independent reviews.

- **R3:** the skill set and the permission rules also live in `scripts/plugin-rules.tsv`.
- **R5 (narrowed):** a project is new only when the requested work is also to start building software in it. A repository whose purpose is documentation is not new.
- **Bootstrap base:** stray files are checked before anything changes. A nested repository is brought to the user. If `origin` already has branches, its base is used and no initial commit is created. The base is pushed by commit, so it does not depend on the local branch name.
- **Bootstrap confirmation:** it lists any existing commits that publishing `main` would expose. Publication can be resumed later after a decline.
- **ADR review:** ADRs are read from the pull request head. A pull request cannot clear its own contradiction with an ADR the user did not accept.
- **Length:** `implementing` (about 1,320 words) and `reviewing` (about 1,160) exceed the size range in acceptance criterion 11, because the corrections above add safeguards.
