# Pull Request Review Request

Review this PR as a Senior Staff Engineer.

For a handoff between Claude Code and Codex, record the task branch and exact commit SHA, the scope and acceptance criteria, the checks run and their results, and any open risks or questions. Specify whether the receiving client should only review or also take over edits on the task branch.

Focus on:

- Code quality.
- Security.
- Reliability.
- Tests.
- Observability.
- Backward compatibility.
- Operational risk.
- Trade-offs in architecture or implementation choices.

If this change touches webhooks, async processing, external integrations, high-risk business workflows, or data consistency, also focus on idempotency, duplicate processing, race conditions, retries, timeouts, auditability, and sensitive data exposure.

Return findings first, grouped by severity, with concrete file references and suggested fixes.

Also explain what the chosen approach optimizes for and what it makes harder when the trade-off matters.
