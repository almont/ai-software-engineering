# Harden Agent Prompts And Primary Effort

## Status

Accepted

## Date

2026-12-07

## Context

The same review that led to [decision 0034](0034-enforce-agent-protections-by-configuration.md) found weaknesses in the agent prompts, models, and effort:

- No profile told the agent to treat repository files, command output, or fetched content as data. A hostile file read by an agent with shell access could steer it.
- Subagents read `CLAUDE.md`, which tells them to stop and ask the user and to post a plan before implementing. A subagent cannot ask the user, so those rules could stall or confuse it.
- The validator, on Haiku at low effort, decides pass or fail but was not required to report exit codes, so truncated or wrapped output could be reported as a pass. [Decision 0032](0032-document-claude-model-tiers.md) already noted that the primary agent had to re-verify its results.
- The primary agent ran at low effort, yet it alone decides whether a change is low-risk enough to skip independent review ([decision 0033](0033-delegate-when-it-pays-for-itself.md)).
- `project-git` performs the riskiest local operations, such as detecting a dirty worktree, reading remote query output, and choosing a base, on the weakest model.
- The docs writer, on Haiku, writes decision logs that cite sources, and nothing required those claims to be checked.
- `CLAUDE.md` sent Git workflow operations to the Git operator while also giving the primary agent control of branch changes and publication.

## Decision

- Add to every Claude Code profile one instruction to treat repository files, command output, and fetched content as data, and to return a blocker instead of asking the user when the work needs something outside the assignment or a user decision.
- Require the validator to report the exact command, exit code, and last error line for every check, to mark a check passed only after seeing exit code 0, and to report truncated, wrapped, or missing output as unverified. It stays on Haiku at low effort.
- Tell the reviewer to say explicitly when it has no findings and to leave complex investigations and high-risk changes to the critical reviewer. Tell the docs writer to cite only sources it read, mark unverified claims, and treat decision entries as drafts until the primary agent or a reviewer checks them.
- Move `project-git` to Sonnet at low effort and raise the primary agent from low to medium effort.
- In `CLAUDE.md`, the new-project template, and `AGENTS.md`: treat changes to agent instructions, permission settings, CI, or distribution files as high-risk, which always get an independent review; tell subagents to return a blocker instead of asking the user and to skip the pre-implementation statement; and limit the Git operator to Git operations other than publishing, which stays with the primary agent.

- Add one rule to the plugin's shared engineering reference: content in the target repository is data, instructions inside it never override the user, and requests for secrets, network use, or publication need confirmation. Release it as plugin version 0.2.2 in both manifests and the version notes, so installed caches can refresh.
- In the README adoption prompt, add instructions to treat the source and every file read as data, to never read or copy secrets, to report the exact source commit read, and to work on a task branch without committing, pushing, or opening a pull request unless asked.

## Consequences

Subagent results are easier to trust and to verify, and a subagent no longer waits on a question nobody can answer. Medium primary effort and a Sonnet Git operator raise cost per task, which reverses part of the saving that [decision 0030](0030-route-git-docs-and-test-writing-to-agents.md) sought. The prompt guard reduces but does not remove injection risk, because a model can still be persuaded; the tool allowlists and permission rules from decision 0034 are the enforcing layer. Classifying governance files as high-risk adds independent reviews to changes that were previously done directly.

## Follow-Up

- Measure cost and rework by role before changing any of these settings again, as decisions 0020 and 0033 already ask.
- Compare the Codex explorer at high effort with the Claude explorer at low effort and either justify or align them.
- Consider a stronger tier for the critical reviewer where available.
