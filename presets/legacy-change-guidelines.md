# Legacy Change Guidelines Preset

Use this preset when working in a legacy project, an under-tested codebase, or a codebase whose architecture is inconsistent or unfamiliar.

## Principles

- Fit the change into the current structure unless the user explicitly asks for an architecture migration.
- Follow documented project conventions. Where conventions are absent and patterns differ, use the established pattern in the affected module.
- Do not introduce DDD layers, new architectural patterns, structural migrations, or DDD terminology unless the existing architecture already uses them or the user explicitly requests that migration.
- Prefer characterization tests or the smallest practical reproduction before changing behavior.
- Keep refactors local to the change and only when they reduce risk for the requested work.
- Preserve backward compatibility unless the user explicitly requests a behavior change.
- List broader architecture improvements as follow-up work instead of implementing them opportunistically.

## Workflow

1. Read the project overview when present.
2. Identify the current architecture, naming, test style, and local patterns.
3. Before editing, run focused checks for the affected workflow and record the commands, results, and any pre-existing failures. If a check cannot run, record why and use the smallest reliable alternative where possible.
4. Find the smallest safe place to make the requested change.
5. If coverage is missing, capture behavior that must survive with a passing characterization test where practical. For a bug fix or intended behavior change, identify a failing test or focused reproduction that demonstrates the gap before implementation.
6. Implement the smallest compatible change.
7. Rerun the baseline checks and applicable new tests. Distinguish pre-existing failures from regressions and report anything that could not be verified.
8. Perform the post-change security and reliability assessment.

## Review Questions

- Did this change fit the existing architecture?
- Did it avoid unrelated modernization?
- Did it preserve existing behavior outside the requested scope?
- Are any architectural improvements listed separately as follow-up work?
- Are tests or characterization coverage sufficient for the touched legacy behavior?
- Do the before-and-after results show what changed and which failures already existed?
