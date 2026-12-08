# Planning: Cross-Platform Instructions For Windows, macOS, And Linux

Status: agreed on the points below; technical details are left to `refining`.

Git note: written on branch `docs/cross-platform-instructions`, created from verified `origin/main` (`2f1f354`, fetched and matched). The worktree carried one unrelated untracked file, `docs/plans/reviewing-skill/review.md`, which was left untouched by the user's choice.

## Problem

The request: the instructions that today only cover Windows must also cover macOS and Linux.

Confirmed state of `main`:

- **Plugin installation** is documented only as Windows PowerShell with `C:/path/...` paths: `README.md:13-16` (`claude plugin marketplace add`, `claude plugin install`), `README.md:29-31` (`claude --plugin-dir`), `docs/usage.md:44-47` and `docs/usage.md:53-55` (same commands).
- **Plugin validation** is documented only as Windows PowerShell 5.1: `docs/usage.md:63` runs `powershell -NoProfile -File scripts/validate-plugin.ps1` and `scripts/test-validate-plugin.ps1`; `docs/usage.md:65` (step 3) runs `claude plugin validate "C:/path/..."`. The `powershell` executable does not exist on macOS or Linux, where PowerShell 7 is `pwsh`.
- **The test runner is tied to Windows**: `scripts/test-validate-plugin.ps1:198` invokes `& powershell.exe` to run the validator, so it fails on macOS and Linux even under `pwsh`.
- **The validator's containment check ignores case**: `Test-InsideDirectory` in `scripts/validate-plugin.ps1:41-45` uses `OrdinalIgnoreCase`. On case-sensitive file systems (typical Linux), a path that differs only in case from the plugin package directory is treated as inside it.
- The rest of both scripts already uses portable APIs (`Join-Path`, `[System.IO.Path]::GetFullPath`, `GetTempPath`, `DirectorySeparatorChar`, `TrimEnd('\', '/')`).
- **CI** runs only on `windows-latest` with `shell: powershell` (`.github/workflows/validate-plugin.yml`).
- `docs/project-overview.md:50` describes `scripts/validate-plugin.ps1` as "PowerShell structural validation" without naming supported hosts.
- `docs/maintenance.md:33-36` already uses POSIX `find` and `rg`; `.claude/settings.json` already carries rules for both the `Bash` and `PowerShell` tools. Neither is Windows-only.
- The plugin package (`plugins/almont/`) has no platform-specific content.

## Agreed Scope

1. **Coverage** (decision): documentation and scripts. Installation and validation instructions gain macOS and Linux variants, and the validation scripts must run on macOS and Linux. CI is not changed.
2. **Script runtime** (decision): keep the single PowerShell implementation. macOS and Linux maintainers use PowerShell 7 (`pwsh`); Windows keeps working with Windows PowerShell 5.1 (`powershell`), as CI uses today. No bash port.
3. **Test runner host** (follows from 2): `scripts/test-validate-plugin.ps1` must start the validator with a PowerShell host that exists on the current platform rather than the hard-coded `powershell.exe`. Windows behavior under 5.1 must not change.
4. **Documentation format** (decision): per-OS labeled blocks. A "Windows (PowerShell)" block with `C:/path/...` paths and a "macOS and Linux" block (`bash`) with `~/path/...` paths, for:
   - `claude plugin marketplace add` and `claude plugin install` (`README.md`, `docs/usage.md`).
   - `claude --plugin-dir` (`README.md`, `docs/usage.md`).
   - `claude plugin validate` (`docs/usage.md` step 3).
   - The two validation scripts (`docs/usage.md` step 1): `powershell -NoProfile -File ...` on Windows, `pwsh -NoProfile -File ...` on macOS and Linux, with a note that PowerShell 7 is required there.
5. **Case-sensitive containment** (decision): fix `Test-InsideDirectory` so the comparison is case-sensitive on hosts with case-sensitive paths (non-Windows) and stays case-insensitive on Windows. Add a test case for it in `scripts/test-validate-plugin.ps1`.
6. **Project documentation** (repository rule): update `docs/project-overview.md` where it describes the scripts, and add decision log `docs/decisions/0042-...` using `templates/decision-log-entry.md`.

Out of scope: CI changes (no OS matrix, no `pwsh` job), a bash port of the scripts, any change to `plugins/almont/` (skills, references, manifest), a plugin version bump or new `Version X.Y.Z` note, changes to `.claude/settings.json`, `CLAUDE.md`, and `docs/maintenance.md`.

## Desired Behavior And Acceptance Criteria

- A macOS or Linux user can copy the installation, `--plugin-dir`, and `claude plugin validate` commands from `README.md` and `docs/usage.md` without translating Windows paths or syntax.
- Windows instructions remain present and unchanged in meaning.
- `pwsh -NoProfile -File scripts/validate-plugin.ps1` exits 0 on a clean checkout on macOS or Linux.
- `pwsh -NoProfile -File scripts/test-validate-plugin.ps1` passes all cases on macOS or Linux.
- `powershell -NoProfile -File scripts/validate-plugin.ps1` and `scripts/test-validate-plugin.ps1` still pass on Windows PowerShell 5.1, and the existing `Validate plugin` workflow stays green.
- On a non-Windows host, a path that differs from the plugin package directory only in letter case is not treated as inside the package. On Windows the comparison stays case-insensitive.
- The case count stated in `docs/usage.md` ("it exercises 73 pass and fail cases") matches the actual count after the new test is added.
- `docs/project-overview.md` and a new decision log record the supported hosts.

## Assumptions

- The `claude` CLI commands are identical across operating systems; only path format and shell differ.
- `~/path/to/ai-software-engineering` is an acceptable placeholder for macOS and Linux; quoting is kept for paths with spaces.
- No plugin version bump is needed because `plugins/almont/` does not change; the validator's version-note check is therefore unaffected.
- Branch type `docs` was chosen by the user even though scripts also change; refining may confirm whether `feat` or `fix` better fits the primary commit.

## Risks And Constraints

- **Unverified platforms in CI**: CI stays Windows-only by decision, so macOS and Linux support, including the new case-sensitivity test, is not proven automatically on each pull request and can regress silently. Mitigation lies outside this scope; a CI matrix is a natural follow-up.
- **Platform-conditional test**: the case-sensitivity test behaves differently by host. On Windows CI it can only assert that the comparison stays case-insensitive; the case-sensitive branch runs only on macOS or Linux.
- **No local `pwsh`**: this machine has no PowerShell 7 installed, so macOS and Linux validation needs another environment (for example WSL, a container, or a maintainer's machine).
- **Windows 5.1 regression**: changing how the test runner picks its host must keep the stderr-handling workaround at `scripts/test-validate-plugin.ps1:196-199` working under 5.1.
- **Protected paths**: no edits to `.github/`, `.claude/`, or `CLAUDE.md` are planned, so no ask-gated edits are expected.
- **Documentation drift**: `README.md` and `docs/usage.md` duplicate installation commands; both must change together.

## Questions And Checks For Refining

1. How does the test runner find the current host (for example, the running process path or `$PSVersionTable.PSEdition` to choose `powershell` or `pwsh`), and how does that keep 5.1 behavior on Windows?
2. How is "non-Windows host" detected in a way that works in both 5.1 (no `$IsWindows`) and 7?
3. What fixture does the new case-sensitivity test use, and what does it assert on each platform?
4. Exact wording and placement of the per-OS blocks and the PowerShell 7 prerequisite note in `README.md` and `docs/usage.md`.
5. Decision log number and title (next free number is `0042`).
6. Proposed verification:
   - Windows: `powershell -NoProfile -File scripts/validate-plugin.ps1` and `powershell -NoProfile -File scripts/test-validate-plugin.ps1`.
   - macOS or Linux (or WSL or a container with `pwsh`): the same two scripts through `pwsh -NoProfile -File`.
   - Documentation validation from `docs/maintenance.md`, plus a manual read of the new blocks.
   - The `Validate plugin` workflow on the pull request.
