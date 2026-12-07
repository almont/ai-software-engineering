# Codex Entry Point

Read `CLAUDE.md` before working. It is the canonical source for project instructions.

The primary agent delegates a bounded part of a request to a subagent when it pays for its startup cost, and handles small read-only questions and low-risk single-file edits directly. High-risk changes always get an independent review. Follow the [parallel agent workflow](CLAUDE.md#parallel-agent-workflow) to decide, select a role, and combine results. If you are already a subagent, complete your assignment directly and return a blocker instead of asking the user.
