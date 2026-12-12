# Maintenance

Keep this repository consistent by treating `CLAUDE.md` as the canonical source.

All documentation in this repository must be written in English. If a user provides instructions in another language, translate the durable documentation into English while preserving the intent.

## Update Order

1. Update `CLAUDE.md`.
2. Update matching files in `templates/`.
3. Update `presets` and templates if the change affects them.
4. Update `docs/project-overview.md` if the project shape, workflow, security model, or governance model changed.
5. Create a decision log entry under `docs/decisions/` for meaningful development decisions.
6. Review `docs/usage.md` if setup steps changed.

## Consistency Checklist

- `CLAUDE.md` remains the canonical agent instruction source.
- New canonical guidance appears in matching templates, usage, README, and overview files where relevant.
- All documentation is in English.
- Agent instructions preserve the Senior Staff Engineer posture.
- Presets include concrete focus areas and output expectations.
- Keep the `almont` manifest and catalog aligned on name and version, and the catalog pointed at `plugins/almont/`. Maintain the package-local engineering reference alongside relevant canonical principle changes; the validation scripts only check that key principle terms remain in both files, so review wording changes by hand. Follow the [plugin validation checklist](usage.md#validate-plugin-changes); keep consumer workflows free of required setup files.
- Keep exactly the `planning`, `architecting`, `refining`, `implementing`, and `reviewing` plugin skills aligned with their documented handoffs. Verify all five load shared protections, planning/architecting/refining/reviewing write only their required Markdown results and necessary directories, and implementation consumes agreed problem and technical decisions. Check output paths, saved-file verification, draft status, blocked-write reporting, and preservation of existing user content.
- Change a guarded sentence in the skill or reference and in `scripts/plugin-rules.tsv` together, with a matching row in `scripts/plugin-test-cases.tsv`. Change a structural check in both the Bash and the PowerShell validator.
- `docs/project-overview.md` reflects current repository behavior.
- Meaningful development decisions have one decision log entry under `docs/decisions/`.
- No secrets, tokens, credentials, personal data, regulated data, or other sensitive data appear in examples.

## Documentation Validation

This repository has no runtime test suite. For documentation changes, run lightweight validation before finishing:

```bash
find . -maxdepth 3 -type f | sort
rg -n "[U]NFINISHED|[P]LACEHOLDER|[R]EPLACE_ME|[s]ample credential" . -g "*.md"
```

Review the output for:

- References to files that do not exist.
- Unfinished markers or accidental example secrets.
- New presets or templates missing from usage or overview docs.
- Drift between `CLAUDE.md`, matching templates, `README.md`, `docs/usage.md`, and `docs/project-overview.md` when canonical behavior changes.

## Decision Logs

Use `templates/decision-log-entry.md` when creating new entries under `docs/decisions/`.

Create a decision log entry for changes that affect:

- Agent behavior.
- Repository structure.
- New project or new feature workflows.
- Permission policy.
- Review standards.
- Documentation governance.
- Operational or maintenance trade-offs.

## Versioning

For small teams, use git history as the version log. If the presets become shared across many teams, add a `CHANGELOG.md` later.
