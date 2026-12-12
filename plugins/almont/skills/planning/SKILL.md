---
name: planning
description: Turn a software problem into an agreed Markdown plan through source inspection and focused questions that resolve requirements, scope, and acceptance criteria before technical refinement.
---

# Plan Through Ambiguity Resolution

Read and follow [shared engineering guidance](../../references/engineering.md) throughout this workflow.

Use the user's problem and any arguments following the skill invocation as the starting point. Reuse relevant decisions already made in conversation. If no problem is clear, ask what the user wants to solve.

Inspect source, existing instructions, documentation, tests, and Git state without changing application code, tests, configuration, or unrelated documentation. The required Markdown plan is this phase's output: follow the shared output rules and the target's Git/documentation workflow before writing it. Create or update only that output and its necessary directories. Do not install dependencies or run tests/builds that write to the target. List any needed execution as proposed verification instead.

## Explore And Ask

1. Inspect the available project context before asking questions the source can answer. Separate confirmed behavior, user decisions, assumptions, and unknowns.
2. Start a focused conversation about the problem: desired outcome, affected users or flows, current behavior, scope boundaries, constraints, failure cases, and measurable success. Address decisions in dependency order rather than presenting a questionnaire.
3. Ask one focused question at a time. Explain why it matters, recommend an answer with its rationale, and explain what changes with another choice. Offer concise alternatives when useful.
4. Wait for the user's answer before resolving a decision that depends on it. A recommendation, silence, or elapsed time is not an answer or approval. Continue independent read-only investigation where useful; do not invent decisions or repeat answered questions.
5. Continue until material ambiguity about the problem and scope is resolved. If answers are already available, use them without manufacturing questions. Surface consequential trade-offs and risks without prescribing detailed implementation prematurely.

In a new project, as defined under Greenfield Projects in the shared guidance, also collect the quality attributes that will drive the architecture: scale, latency, cost, deadline, compliance, team skills, and hosting. Ask only about those that matter for this project, one at a time, without choosing a stack. Record a stack the user already requires as a constraint.

## Delegate Independent Work

Follow Parallel Delegation in the shared guidance. Dispatch parallel read-only subagents for independent investigation of source, documentation, tests, and Git state. Keep the questions to the user, the decisions, and the plan file with the primary agent.

## Deliver The Plan

Generate a Markdown file containing the result of this phase; a chat response alone does not complete `planning`. Follow the target's documentation language and path conventions or the user's requested destination. Otherwise use `docs/plans/<task-slug>/planning.md`, with a task-specific slug. Preserve unrelated files and existing user content under the shared output rules.

Include the shared problem understanding, agreed scope and exclusions, desired behavior and acceptance criteria, decisions and remaining explicit assumptions, affected areas supported by source evidence, risks and constraints, and the questions or checks for technical refinement. Save the file, read it back to verify the result, and return a concise summary in the user's language with a link to the actual Markdown file. If writing is blocked, report the blocker and incomplete delivery; never claim the file was saved.

If the user requests an interim result, save it as a draft with unresolved blockers clearly identified. Do not call the plan agreed or ready while material problem decisions remain unanswered. The next phase is `refining`, or `architecting` first when structural decisions are open; name which one and why. Do not start architecture, refinement, or implementation automatically. Writing the plan does not authorize application changes or publication.
