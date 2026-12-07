# Verify Client Profiles And Hybrid Handoffs

## Status

Accepted

## Date

2026-12-06

## Context

Model availability differs across Codex clients. Seeing activity from a subagent also does not establish that a named project profile loaded or that two agents ran concurrently.

## Decision

Use GPT-6.1 Sol for Codex roles shared across the app, CLI, and IDE extension, and keep GPT-6 Luna for bounded exploration. Keep role-specific effort and document model upgrades for clients that support them. Verify named profiles, model and effort, and overlapping execution separately. Hand off Claude Code and Codex work through a PR or equivalent review request pinned to a commit.

## Consequences

The profiles retain different effort levels and have a common default model option for IDE users. A hybrid handoff can be verified from the same Git revision even though the clients have separate sessions.
