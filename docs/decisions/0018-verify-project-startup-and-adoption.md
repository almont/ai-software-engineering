# Verify Project Startup And Adoption

## Status

Accepted

## Date

2026-12-06

## Context

Projects without an application need an initial working pattern. Legacy projects need evidence of existing behavior before it changes. During adoption, source assets can share a path with customized target files, which puts complete copying and preservation in conflict.

## Decision

Use a single project instructions template with guidance for both starting from scratch and changing an existing system. Start a new application with a minimal runnable workflow, record consequential decisions, and verify the documented commands. For legacy work, establish a focused validation baseline and compare results after the change.

Clarify the full-copy requirement in `0017-preserve-adoption-assets-and-instructions.md`. Inspect every source entry, copy missing entries, and preserve identical or colliding target entries. Continue with unaffected entries. Report the copy as incomplete while any source entry lacks a matching target entry.

## Consequences

New projects gain a working example for subsequent changes. Legacy changes have evidence to distinguish pre-existing failures from regressions. Repositories with customized assets retain them and require a reconciliation decision before a complete source copy can be verified.

## Follow-Up

Keep the setup template, legacy preset, and usage guidance aligned when the workflow changes.
