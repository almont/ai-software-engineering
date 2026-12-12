# Add An `architecting` Skill And Greenfield Support

## Status

Accepted

## Date

2026-12-12

## Context

Every plugin verb assumed an existing codebase. In a new project there was no source to ground a refinement in, no place to debate the architecture and stack, and no way for `implementing` to start without `origin`. See `docs/plans/greenfield-architecting/`.

## Decision

- Add the `architecting` verb, exposed as `/almont:architecting`, between `planning` and `refining`. It is chosen by the kind of decision, not by an empty repository, so it also covers large architectural changes in existing projects.
- A decision belongs to `architecting` when it constrains more than one future slice and is expensive to reverse. Everything else belongs to `refining`.
- Hard decisions are debated one at a time with researched options. Easy ones are approved as one list and recorded as conventions, without an ADR.
- `architecting` writes only `docs/architecture.md` and ADRs. `implementing` creates `CLAUDE.md`, the project overview, and CI in the walking skeleton of a new project, from commands it has run.
- `implementing` can bootstrap a new project. Creating a remote repository or publishing the initial `main` needs one confirmation with owner, name, and visibility. This task's phase documents are committed in the first slice; any other local change blocks.
- `architecting` is recommended when structural decisions are open, never required.
- `reviewing` treats contradicting an accepted ADR as blocking unless another accepted ADR supersedes it.

Alternatives considered: a greenfield mode in `planning`, which mixes requirements with stack choices; and one in `refining`, which would give it two sets of write rules and exclude existing projects.

## Consequences

- Structural decisions are explicit, researched, and enforced in later phases.
- There is one more verb and handoff. Small projects can skip it, and then have no ADRs.
- The rule against creating project files has a narrow exception, limited to new projects and guarded by the validator.
- Whether a decision is expensive to reverse needs judgment. Borderline cases stay in `refining`.
- Validation checks phrase presence, not live behavior.

## Follow-Up

- Run the greenfield flow in a live session, as described in `docs/usage.md`, including a declined and a confirmed remote creation.
- Consider a local-only mode for `reviewing` when no pull request exists.
