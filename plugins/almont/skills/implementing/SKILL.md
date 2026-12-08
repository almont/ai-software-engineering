---
name: implementing
description: Implement an agreed software plan and technical refinement with surgical changes, behavior-focused testing, and risk-appropriate validation in the target project.
---

# Implement The Plan And Refinement

Read and follow [shared engineering guidance](../../references/engineering.md) throughout this workflow.

Use the user's implementation request together with the agreed plan and technical refinement. Read the Markdown outputs produced by `planning` and `refining` when available and reconcile them with later agreed decisions. Equivalent context from the user or conversation can support direct invocation without requiring separate phase commands; this does not waive the mandatory Markdown outputs when those phases run. A plan or refinement alone is not permission to implement, expand scope, or publish. Reuse authorization already supplied by the user.

## Establish Scope

Inspect applicable target instructions, architecture, relevant code and tests, existing development commands, and Git state. Preserve existing user changes. Follow the target's branch/worktree rules and the current task branch; do not switch branches over local changes. If there is no target branch policy, use the current working branch without inventing one. Report environmental blockers before taking a dependent action.

Reconcile the agreed behavior and technical approach with the current source. Briefly state acceptance criteria, expected files, implementation steps, verification, and material trade-offs. If material planning or technical decisions are missing, contradictory, or invalidated by the code, resolve them with the user before dependent edits. Use the focused questions of planning or refining as appropriate; do not silently invent requirements or substitute an unagreed approach. Continue independent work within the agreed scope when possible.

## Delegate Independent Work

Follow Parallel Delegation in the shared guidance. Dispatch parallel subagents for independent parts: failing tests, scoped edits on disjoint files, and known validation, then independent review after integration, using the high-risk row for high-risk changes as defined in Risk And Verification. Keep integration, final validation, and any publication with the primary agent.

## Implement And Verify

1. Choose validation based on risk and the refinement. For behavior changes where practical, write or identify the smallest failing behavior test or reproduction and confirm the expected failure before editing production code.
2. Make the minimum change that satisfies the agreed plan and refinement. Follow existing patterns, preserve unrelated behavior, and leave unrelated cleanup as a follow-up.
3. Run focused tests and related checks. Refactor only with tests green. Avoid tests that merely mirror implementation details.
4. For documentation, configuration, or work where automated tests are not practical, explain the TDD exception and use the smallest reliable structural check or manual reproduction.
5. Validate affected frontend flows in a browser when practical. Use existing end-to-end tests where appropriate and report when the client cannot perform browser validation.
6. Assess relevant security, reliability, compatibility, observability, rollout, and rollback risks using the shared guidance. Fix issues introduced by the change and rerun affected checks.

Modify only code, tests, and documentation needed for the requested task or existing target instructions. Do not add plugin setup, instruction files, copied presets, agent profiles, mandatory decision logs, or missing overviews just because the skill is running. Do not edit the installed plugin to complete a consuming project's task.

Finish in the user's language with what changed and why, main files, tests or reproductions actually run and their results, any TDD exception, security/reliability assessment, deviations from the refinement and how they were resolved, and remaining blockers or risks. Distinguish passing checks from checks that could not run. Do not commit, push, open a pull request, merge, or deploy unless authorized.
