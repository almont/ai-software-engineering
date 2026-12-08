# Support macOS And Linux In Instructions And Validation

## Status

Accepted

## Date

2026-12-08

## Context

Installation, `--plugin-dir`, `claude plugin validate`, and validation instructions covered only Windows PowerShell with `C:/` paths. The validator test runner called `powershell.exe` directly, which does not exist on macOS or Linux. Path containment checks ignored case, so a path that differed only in case passed on Windows and macOS but broke on case-sensitive Linux file systems. See `docs/plans/cross-platform-instructions/`.

## Decision

- `README.md` and `docs/usage.md` show separate "Windows (PowerShell)" and "macOS and Linux" commands.
- The validation scripts stay in PowerShell. macOS and Linux use PowerShell 7 (`pwsh`); Windows keeps Windows PowerShell 5.1. No bash port.
- `scripts/test-validate-plugin.ps1` runs the validator with the PowerShell edition that runs the tests, resolved from `$PSHOME`.
- `scripts/validate-plugin.ps1` compares the plugin package prefix of skill links and the catalog source path case-sensitively on every platform, so the result is the same on every OS and Windows CI can prove it. Two mutation cases cover it, for 75 in total.
- The invalid JSON test case now uses input that both PowerShell 5.1 and 7 reject.
- CI stays Windows-only.

## Consequences

- macOS and Linux maintainers can install the plugin and run validation without translating commands, after installing PowerShell 7.
- A catalog source path, or a skill link whose package prefix, differs in case from the real path now fails on Windows too. The case of file and directory names inside the package is not checked: `Test-Path` ignores case on Windows and default macOS, so a link like `../../references/ENGINEERING.md` still passes there and breaks only on Linux.
- Under PowerShell 7 the validator inherits a more lenient JSON parser; for example, a stray comma in an array passes.
- Linux support was verified once on WSL Ubuntu 22.04 with PowerShell 7.7.0. macOS was not run, and CI does not exercise either platform, so regressions there can go unnoticed.

## Follow-Up

- Consider checking the real on-disk case of each link target inside the package.
- Consider a CI matrix with `ubuntu-latest` and `macos-latest` running both scripts under `pwsh`.
