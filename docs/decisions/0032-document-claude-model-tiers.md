# Document Claude Model Tiers For Agent Roles

## Status

Accepted

The primary agent's effort and the Git operator's model in the table below are superseded by [decision 0035](0035-harden-agent-prompts-and-primary-effort.md).

## Date

2026-12-07

## Context

The Claude Code configuration pins a model and effort per role, but no decision log recorded why. [Decision 0023](0023-verify-client-profiles-and-hybrid-handoffs.md) covers only the Codex side, and [decision 0030](0030-route-git-docs-and-test-writing-to-agents.md) explains the Git, docs, and test-writing roles but not the tiering as a whole. The current Claude settings are:

| Role | Model | Effort |
| --- | --- | --- |
| Primary agent (`.claude/settings.json`) | `sonnet` | low |
| `project-explorer` | `haiku` | low |
| `project-validator` | `haiku` | low |
| `project-git` | `haiku` | low |
| `project-docs` | `haiku` | medium |
| `project-implementer` | `sonnet` | medium |
| `project-reviewer` | `sonnet` | medium |
| `project-test-writer` | `sonnet` | medium |
| `project-critical-reviewer` | `opus` | high |

Anthropic's [guide to choosing a model](https://platform.claude.com/docs/en/about-claude/models/choosing-a-model), read on 2026-12-07, states that:

- Claude Fable 5.2 offers the highest capability, Opus 5.5 targets complex agentic coding, Sonnet 5.5 balances speed and capability for everyday coding and agent work, and Haiku 5.5 has the lowest latency and price and is suited to subagent tasks.
- Models are chosen on capability, speed, cost, and effort, and "tuning effort is often a better lever than switching models."
- Multi-model strategies pair a lower-cost model with a frontier model, and a team can start with Haiku and upgrade only for specific capability gaps.

The guide does not assign exploration, validation, implementation, or review to tiers. That mapping is this repository's choice.

## Decision

Keep the tiering above, chosen on cost, latency, and risk of a wrong answer:

- **Haiku** for the explorer, validator, Git operator (low effort), and docs writer (medium effort). Their work is bounded: locating facts, running known commands, performing Git operations, and updating documentation, with the primary agent integrating and checking the result.
- **Sonnet, medium effort** for the implementer, reviewer, and test writer, where code is written or judged but the change is scoped and reviewed again by the primary agent.
- **Sonnet, low effort** for the primary agent, because routine Git, documentation, and test-writing work moved to subagents ([decision 0030](0030-route-git-docs-and-test-writing-to-agents.md)), which keeps the primary session small.
- **Opus, high effort** only for the critical reviewer, reserved for complex investigations and high-risk changes.

Effort is set below some documented defaults on purpose (the guide lists Sonnet 5.5 at `high` and Haiku 5.5 at `medium`) to spend capability only where the role needs it. Names use the client's `haiku`, `sonnet`, and `opus` aliases, so they follow the client's current model for each tier rather than pinning a version.

## Consequences

Routine delegation stays cheap and fast, and the expensive tier is used rarely. The cost is that a cheaper model can miss a fact or a failure, so the primary agent must verify subagent findings and decisive validation output. The tiering is a starting point not backed by this repository's own evaluations, which the guide calls the most important step in model selection. The guide says most workloads start with Opus 5.5 and that Fable 5.2 is the highest tier; this setup starts lower and does not use Fable, which is a cost-first stance rather than a capability-first one.

## Follow-Up

- Compare outcomes by role on real tasks and raise a role's model or effort where it misses work.
- Decide whether the critical reviewer should use Fable 5.2 where available.
- Re-read the guide when model families change and update `docs/usage.md` and the agent profiles together.
