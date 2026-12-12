# Planning: Greenfield Support And The `architecting` Skill

Status: agreed. Decisions 1 to 8 were answered by the user; the items under Assumptions were not discussed individually and can be vetoed before or during `refining`.

Git note: written on branch `feat/greenfield-architecting`, created from verified `origin/main` (`2f1f354`, fetched and matched) with a clean tree.

## Problem

The `almont` plugin should support building a project from scratch: define the architecture and stack, and debate the trade-offs with the user, before any code is written. Today every verb assumes an existing codebase.

Confirmed state of `main`:

- `plugins/almont/references/engineering.md` tells every verb to follow the target's architecture, naming, framework, and test conventions. An empty repository has none.
- The same file says that using the plugin requires no new `CLAUDE.md`, overview, or decision log, and allows project documentation updates only when the requested change or existing instructions require them. This applies to all verbs, not only `implementing`.
- `refining` grounds its design in source, with no alternative basis when there is no code.
- `implementing` reports a blocker when there is no `origin`, and does not add instruction files, decision logs, or missing overviews.
- `scripts/validate-plugin.ps1` accepts exactly four skills (`$ExpectedSkills`) and requires specific protection and delegation sentences in each skill and in the shared reference. It also requires the newest version note in `README.md`, `docs/usage.md`, and `docs/project-overview.md` to match the manifest.

## Desired Outcome

In an empty or new repository, the user can go from an idea to a first working end-to-end slice through `planning`, `architecting`, `refining`, `implementing`, and `reviewing`. Structural decisions are debated, recorded, and then enforced. Behavior in existing projects does not change unless the user invokes `architecting`.

## Decisions

1. **New verb.** Add `architecting`, exposed as `/almont:architecting`, between `planning` and `refining`. The trigger is the kind of decision, not an empty repository, so it also serves large architectural changes in existing projects. Reasons: it writes different files from the other phases, and architecture belongs to the project while a refinement belongs to one task. The name follows the gerund pattern; `designing` was rejected because it suggests UI design and overlaps with the implementation design that `refining` produces. Cost: a fifth verb and one more handoff.
2. **Boundary with `refining`.** A decision belongs to `architecting` when both conditions hold: it constrains more than one future slice or task, and reversing it later requires a migration, a rewrite, or a contract change across several parts. Everything else belongs to `refining`; borderline cases default to `refining`.
   - Cheap cross-cutting choices, such as a linter or date library, are recorded as one-line conventions, without debate or an ADR.
   - `refining` does not reopen ADRs. If a slice shows that an ADR is wrong, it stops, explains the conflict, and returns the decision to the user. A change is recorded as a new ADR that supersedes the old one.
   - If `refining` finds a missing architectural decision, it recommends `architecting` for that decision only.
3. **File ownership.** `architecting` writes only `docs/architecture.md` and the ADRs. Conventions go in a section of `docs/architecture.md`. `implementing` creates `CLAUDE.md` and `docs/project-overview.md` in the walking skeleton, from that section and from commands it has actually run. This changes the original proposal, because instruction files written before any code exists would describe unverified commands.
4. **Debate format.** Decisions that are hard to reverse are handled one at a time. Each has a table of two or three options, criteria tied to the agreed quality attributes, a recommendation, and what the recommendation makes harder. If the user says "challenge", the skill argues for the best alternative before closing the decision. Easily reversed choices are presented together as a list of recommended defaults, which the user explicitly approves or adjusts. Silence is never approval.
5. **Bootstrap without a remote.** `implementing` works locally from an empty initial commit on `main`. Before publishing, it asks for one confirmation that states the owner, name, and visibility (private by default). That confirmation covers creating the repository with `gh` and publishing the initial `main`. Without it, `implementing` delivers local branches and reports the pull requests as pending.
6. **Walking skeleton.** In a project without code, the first slice is one minimal flow through the containers defined in `docs/architecture.md`, with one end-to-end test and CI. It does not assume a frontend, backend, or database. Deployment configuration is included when an ADR calls for it, but the user runs the deployment, and its result is reported as pending validation.
7. **Recommended, not required.** `planning` names `architecting` as the next step when structural decisions are open. If the user skips it, `refining` says so, resolves only the indispensable decisions with the user, and records them in `refining.md`. This keeps the existing rule that earlier commands are not prerequisites.
8. **Conformance in `reviewing`.** Contradicting an accepted ADR is a blocking finding unless an accepted ADR supersedes it. If the code is right and the ADR is wrong, the fix is to update the decision.

## Scope By Component

- **`architecting` (new):** work through decisions in dependency order: constraints, architectural style, data, backend, frontend, infrastructure and deployment, observability, CI/CD. Skip areas that do not apply. Use parallel read-only subagents to check current versions, compatibility, and maturity of candidate technologies against current sources; never recommend from memory alone. Write `docs/architecture.md` with C4 context and container diagrams and conventions, plus one ADR per decision that meets the boundary test. Each ADR has context, options, decision, consequences, and reversibility. Mark the architecture as a draft while material decisions are open. Do not scaffold code.
- **`planning`:** detect an empty or new repository and collect the quality attributes that matter: scale, latency, cost, deadline, compliance, team skills, and hosting. Ask one question at a time and do not choose the stack.
- **`refining`:** accept `docs/architecture.md` and ADRs as its basis when there is no code, and apply decisions 2, 6, and 7.
- **`implementing`:** add the bootstrap behavior in decisions 3, 5, and 6. Existing bans on merge, deploy, force push, and hard reset stay.
- **`reviewing`:** check accepted ADRs as part of plan conformance.
- **`references/engineering.md`:** add a short greenfield section with the decision order, boundary test, and reversibility rule. Update the handoffs, write limits, delegation rules, and deliverables for the fifth verb. The exception for creating project files must be limited to `implementing` in a project being bootstrapped.
- **Repository:** the validator and its tests, manifest and catalog descriptions, version `0.7.0`, version notes and workflow text in `README.md`, `docs/usage.md`, and `docs/project-overview.md`, and `docs/decisions/0042-*.md`.

## Out Of Scope

- Project templates, stack presets, code generators, or a bundled runtime.
- Scaffolding code from `architecting`.
- Running deployments, provisioning infrastructure, or merging.
- Creating `CLAUDE.md`, an overview, or ADRs in existing projects merely because the plugin is used.
- Adding `gh repo create` rules to this repository's `.claude/settings.json`.

## Acceptance Criteria

1. The plugin exposes exactly five skills, and the validator and its tests pass with the new set.
2. `architecting` writes only `docs/architecture.md`, ADRs, and their parent directories. Every ADR meets the boundary test, and easily reversed choices do not produce ADRs.
3. Hard-to-reverse decisions wait for an answer one at a time. Easily reversed ones wait for explicit approval of the batch. "challenge" produces an argument for the best alternative.
4. Technology recommendations cite what was checked and when. Anything that could not be checked is labeled as unverified.
5. In an empty repository, `planning` collects quality attributes and names `architecting` as the next step when structural decisions are open.
6. `refining` can produce a refinement from the architecture and ADRs without code, and its first slice is the walking skeleton from decision 6.
7. `implementing` never creates a remote repository without the confirmation in decision 5, and still completes its local work when the user declines.
8. `CLAUDE.md` and the overview created during bootstrap contain only commands that were run successfully, or mark them as pending.
9. `reviewing` reports an unsuperseded ADR contradiction as blocking.
10. In a project with existing code, the four current verbs behave as before when `architecting` is not used.
11. The skills stay close to the current size range (535 to 1059 words each), with shared rules in `references/engineering.md`.

## Assumptions

- ADRs follow the target's existing location, numbering, and format. Otherwise they use `docs/decisions/NNNN-<slug>.md`.
- An ADR becomes accepted when the user answers that decision, and `docs/architecture.md` leaves draft status when no material decision is open.
- Invoking `architecting` in an existing project counts as the explicit request that the shared guidance requires for architectural change. It authorizes the documents, not the migration.
- `architecting` does not commit, matching `planning` and `refining`.
- Web lookups use only public technology names and versions, never project or user details. If web access is unavailable, the skill says so.

## Risks

- **Weakened protections.** The file-creation and remote-creation exceptions touch rules that consuming projects rely on. Keep them narrow, guard them in the validator, and get an independent high-risk review, as `CLAUDE.md` requires for agent instructions.
- **Subjective boundary.** "Expensive to reverse" needs judgment. The default to `refining` limits ADR growth.
- **Stale or wrong research.** Versions and maturity change quickly, so recommendations must cite current sources.
- **Validation limits.** The validator checks that sentences exist, not how the skills behave. `pwsh` was not found on this machine, so the PowerShell scripts run only in CI unless it is installed.

## Questions For Refining

1. How should `implementing` handle uncommitted `docs/plans/`, `docs/architecture.md`, and ADR files in a new repository? It currently stops on local changes and never commits pre-existing ones. The likely answer is to commit these deliverables in the first slice, as a narrow exception.
2. What exact signals identify a new project: no commits, no source files, or only documentation? What happens when the directory is not yet a Git repository?
3. Where does the bootstrap behavior live, given that `implementing` already has 895 words: in the skill or in the shared greenfield section?
4. Which new sentences should the validator guard, and which mutation tests cover them?
5. Which row of the model and effort table covers technology research?
6. How should the work be split into pull requests so that each one passes validation, given that the skill set and version notes are checked together?

## Verification

TDD applies to the validator: add failing cases to `scripts/test-validate-plugin.ps1` first. The skill and documentation changes are instruction text, so use structural validation and a live check. No tests were run in this phase.

- Run `scripts/validate-plugin.ps1` and `scripts/test-validate-plugin.ps1`, locally with PowerShell or in CI.
- Run `claude plugin validate` on the package and the marketplace.
- In an empty fixture repository, run the full flow once with the remote creation declined, then once with it confirmed against a disposable private repository, if the user agrees to create one.
- In a fixture with existing code, confirm that the current flow creates no architecture, `CLAUDE.md`, or overview files.

The next phase is `refining`. This plan does not authorize implementation or publication.
