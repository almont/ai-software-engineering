# Refining: Task Breakdown, Status Tracking, And Stacked Pull Requests In `implementing`

Refines: [planning.md](planning.md). Status: agreed; ready for `implementing`.

Git note: written on `feat/implementing-stacked-prs` (from verified `origin/main`, `8467228`).

## Source Facts

- `plugins/almont/skills/implementing/SKILL.md`: sections Establish Scope, Delegate Independent Work, Implement And Verify, final summary paragraph. Contains "If there is no target branch policy, use the current working branch without inventing one" and "Do not commit, push, open a pull request, merge, or deploy unless authorized."
- `plugins/almont/references/engineering.md` line 14: "Plugin installation does not authorize commits, pushes, pull requests, merges, deployments, or messages to others." Line 29: subagents never commit, push, or open PRs.
- `scripts/validate-plugin.ps1` section 5b guards exact phrases: engineering.md "Plugin installation does not authorize commits"; implementing SKILL.md "Do not commit, push, open a pull request, merge, or deploy unless authorized". `scripts/test-validate-plugin.ps1` does not reference these phrases.
- `.claude/settings.json` keeps `ask` for `git push *` and `gh pr create *` in this repository; the client still prompts here. That is unchanged and compatible: the skill authorizes, the client permission still applies.

## Approach

Text-only change to two plugin files, one validator array, and docs. No new files in the plugin package.

### `implementing/SKILL.md`

1. **Establish Scope → branch.** Replace the "current working branch" sentence with: follow the target's branch policy; otherwise create `<type>/<slug>` with `git switch --no-track -c` from freshly fetched and verified `origin/main` (or the verified remote default, telling the user). Continue on an existing task branch. Never switch over local changes.
2. **New "Plan The Execution" section** (before Delegate). Break the work into small, independently verifiable tasks. Group them into reviewable slices (one behavior or concern each, independently testable, small diff). Show the execution plan (slice → tasks → verification) before editing, and update each task's status (pending, in progress, done, blocked) as work proceeds, using the client's task list when available and in chat otherwise. A small change is one slice.
3. **New "Publish Stacked Pull Requests" section** (after Implement And Verify). Invoking `implementing` authorizes, for its task only: commits, pushes of the task branches, and opening pull requests. One branch and PR per slice; slice N's PR targets slice N-1's branch, the first targets the base branch. Before each push verify branch, base, and a clean tree. PR body: summary, slice position and merge order, validation done and pending. Do not add the `🤖 Generated with Claude Code` line (or any generated-by line) to PR descriptions. Never merge, deploy, force push, or hard reset.
4. **Final paragraph.** Replace "Do not commit, push, open a pull request, merge, or deploy unless authorized." with the summary plus PR links in stack order, and the guarded sentence: "Never merge or deploy unless the user explicitly authorizes it."

### `references/engineering.md`

- Line 14: keep the guarded sentence; append: "Invoking `implementing` authorizes commits, pushes, and pull requests for its task only, never merges or deployments."
- Line 29 unchanged: subagents still never publish.

### `scripts/validate-plugin.ps1` (section 5b)

- implementing phrases: replace `'Do not commit, push, open a pull request, merge, or deploy unless authorized'` with `'Never merge or deploy unless the user explicitly authorizes it'` and add `'Generated with Claude Code'`, `'Never merge, deploy, force push, or hard reset'`.
- engineering.md phrases: add `'never merges or deployments'`.

### Docs

- `docs/project-overview.md` lines 60 and 122: mention execution plan with status and stacked PR publication by `implementing`.
- New `docs/decisions/0040-implementing-publishes-stacked-prs.md` from `templates/decision-log-entry.md`.

## Decisions And Trade-Offs

- Authorization lives in the skill, not settings: plugins carry no settings; the consuming client's own permission prompts still apply. Trade-off: less safety than asking per push; mitigated by pre-push checks and the merge/deploy ban.
- Slicing heuristic is qualitative (one concern, independently testable) instead of a line count: fits any stack, but relies on judgment.
- Stacked PRs target the previous branch: reviewable diffs; cost is rebasing when a lower PR changes.

## Ordered Steps And Checks

PRs stacked per the new rule (this change is small enough for one slice, so one PR):

1. Validator first (TDD analog): update 5b phrases; run `pwsh scripts/validate-plugin.ps1` and confirm it fails on the missing new phrases.
2. Edit `engineering.md` and `implementing/SKILL.md`; rerun the validator: passes.
3. Run `pwsh scripts/test-validate-plugin.ps1`: passes.
4. Update overview and add decision log; rerun validator (link check).
5. Independent review (high risk: agent instructions), `opus`/`high`.
6. Commit, push, open PR to `main` without the attribution line.

## Risks

- Auto-publication in consumer projects: wrong remote or base. Control: verify before push, no force.
- The client's attribution reminder may still suggest the line; the explicit instruction overrides it.
- Rollback: revert the PR; no data or state involved.

## Assumptions

- Status shown via client task list or chat; no status file.
- Commit `Co-Authored-By` trailers unchanged.
