# Refining: Cross-Platform Instructions For Windows, macOS, And Linux

Status: agreed; ready for `implementing`. Nothing proposed here has been run yet.

Refines [planning.md](planning.md). Written on branch `docs/cross-platform-instructions` (from verified `origin/main` `2f1f354`).

## Change To The Agreed Plan

Planning decision 5 said "case-sensitive on non-Windows, case-insensitive on Windows". The user replaced it during refining with **case-sensitive (ordinal) comparison on all platforms**, for these reasons:

- The default macOS file system is case-insensitive, so an OS-based rule would reject links that resolve on macOS.
- A link whose case differs from the real path works on Windows and macOS but breaks for Linux installs. Rejecting it everywhere is the point of the check.
- The same test then behaves the same on every OS and proves the fix in the Windows-only CI.

The user also included the sibling check at `scripts/validate-plugin.ps1:76` (catalog source vs package directory, which uses case-insensitive `-ne`).

All other planning decisions stand.

## Source Findings

- `scripts/validate-plugin.ps1:40-44` (`Test-InsideDirectory`) compares with `[System.StringComparison]::OrdinalIgnoreCase`. Callers: line 74 (catalog source inside the repository) and line 121 (skill links inside the package).
- `scripts/validate-plugin.ps1:76` compares the resolved catalog source with `$pluginDir` using `-ne` (case-insensitive in PowerShell).
- Every path compared derives from the same `$RepoRoot` string (`$pluginDir = Join-Path $RepoRoot ...`, `$skillFolder` from `$pluginDir`), so ordinal comparison cannot reject a correctly cased path on Windows. The only link in the skills today is `../../references/engineering.md`, which is all lowercase.
- `scripts/test-validate-plugin.ps1:198` runs `& powershell.exe -NoProfile -File $validator -RepoRoot $copy 2>&1`. The test harness, `Edit-File`, and `Add-ToSkill` are otherwise portable. It has 73 cases; `docs/usage.md:63` says "73".
- Documentation to change: `README.md:11-16`, `README.md:27-31`, `docs/usage.md:40-47`, `docs/usage.md:51-55`, `docs/usage.md:63` (two script commands, case count), `docs/usage.md:65` (`claude plugin validate`), `docs/project-overview.md:50`. The next decision number is `0042`.

## Implementation Approach

### 1. Case-sensitive containment (`scripts/validate-plugin.ps1`)

- `Test-InsideDirectory`: change `OrdinalIgnoreCase` to `Ordinal`.
- Line 76: change `-ne` to `-cne`.
- Error messages are unchanged.

New cases in `scripts/test-validate-plugin.ps1`, placed next to the related existing cases:

```powershell
@{ Name = 'link differs from the package path only in case'; Exit = 1; Match = 'outside the plugin package'
   Mutate = { param($r) Add-ToSkill $r 'planning' '[x](../../../../Plugins/almont/references/engineering.md)' } },
@{ Name = 'Claude catalog path differs only in case'; Exit = 1; Match = 'does not point to plugins/almont'
   Mutate = { param($r) Edit-File $r '.claude-plugin/marketplace.json' './plugins/almont' './Plugins/almont' } },
```

How they behave:

- **Link case:** the link resolves to `<copy>/Plugins/...`. The containment check runs before `Test-Path`, so every OS reports "outside the plugin package". Before the fix, Windows reports success.
- **Catalog case:** `<copy>/Plugins/almont` is still inside the repository, so line 74 passes and line 76 must report the mismatch. Before the fix, Windows reports success.

The two cases bring the total to 75.

### 2. Portable validator host (`scripts/test-validate-plugin.ps1`)

Replace the hard-coded `powershell.exe` with the host that runs the tests. Resolve it once, before the loop:

```powershell
# Run the validator with the same PowerShell edition that runs these tests.
$hostExe = if ($PSVersionTable.PSEdition -eq 'Core') {
    Join-Path $PSHOME $(if ($IsWindows) { 'pwsh.exe' } else { 'pwsh' })
} else {
    Join-Path $PSHOME 'powershell.exe'
}
```

Then call `& $hostExe -NoProfile -File $validator -RepoRoot $copy 2>&1`.

Why this works on each host:

- Windows PowerShell 5.1 is always `Desktop` edition on Windows, so the `$IsWindows` check (absent in 5.1) runs only under `Core`.
- `$PSHOME` avoids depending on `PATH`.
- The 5.1 stderr workaround (`$ErrorActionPreference = 'Continue'` around the call) stays as is. It is harmless under 7.

Alternatives rejected:

- **Process path** (`[Diagnostics.Process]::GetCurrentProcess().MainModule.FileName`): breaks under non-console hosts such as the ISE.
- **Bare `pwsh` or `powershell` from `PATH`**: depends on the environment.

### 3. Per-OS documentation blocks

Format, applied to each command group:

````markdown
Windows (PowerShell):

```powershell
claude plugin marketplace add "C:/path/to/ai-software-engineering"
claude plugin install almont@almont --scope user
```

macOS and Linux:

```bash
claude plugin marketplace add ~/path/to/ai-software-engineering
claude plugin install almont@almont --scope user
```
````

Places to apply it:

- `README.md`: install (lines 11-16) and `--plugin-dir` (lines 27-31). Keep the "run from your shell" intro sentence.
- `docs/usage.md`: install (lines 40-47) and `--plugin-dir` (lines 51-55).
- `docs/usage.md` step 1 (line 63): keep the long description and replace the two inline commands with:
  - Windows: "`powershell -NoProfile -File scripts/validate-plugin.ps1`".
  - macOS and Linux: "`pwsh -NoProfile -File scripts/validate-plugin.ps1` (requires PowerShell 7)".
  - The same pairing for the test script.
  - Change "73 pass and fail cases" to "75 pass and fail cases".
- `docs/usage.md` step 3 (line 65): give both path forms for the two `claude plugin validate` commands, inline: `"C:/path/to/..."` on Windows and `~/path/to/...` on macOS and Linux.

Unquoted `~` is required for tilde expansion in bash, so the macOS and Linux examples leave the path unquoted. The placeholder has no spaces.

### 4. Project documentation

- `docs/project-overview.md:50`: say the script runs under Windows PowerShell 5.1 on Windows and PowerShell 7 (`pwsh`) on macOS and Linux, and add that path checks are case-sensitive. Lines 104 and 124 need no change.
- New `docs/decisions/0042-support-macos-and-linux-instructions.md` from `templates/decision-log-entry.md`. It records:
  - Per-OS instructions.
  - `pwsh` 7 on macOS and Linux, with no bash port.
  - The test runner using the current host.
  - Case-sensitive path checks on all platforms, and why.
  - CI kept Windows-only, as a follow-up.

## Contracts And Compatibility

- **Validator CLI:** unchanged (`-RepoRoot`, exit 0/1, messages).
- **Behavior change:** a skill link or catalog source whose case differs from the real path now fails on every OS. No such path exists in the repository today, so the current tree and CI keep passing.
- **Plugin package:** `plugins/almont/` does not change, so there is no version bump and no new `Version X.Y.Z` note.
- **CI:** `.github/workflows/validate-plugin.yml` is untouched. The `shell: powershell` jobs run the Desktop path of the new host logic.

## Ordered Steps

| # | Step | Files | Verification |
|---|------|-------|--------------|
| 1 | Add the two case cases (TDD: they must fail first) | `scripts/test-validate-plugin.ps1` | `powershell -NoProfile -File scripts/test-validate-plugin.ps1`: the two new cases FAIL (exit 0 instead of 1); the other 73 PASS |
| 2 | Switch to ordinal comparison and `-cne` | `scripts/validate-plugin.ps1` | Same command: 75/75 PASS; `powershell -NoProfile -File scripts/validate-plugin.ps1` exits 0 |
| 3 | Resolve the validator host from the running edition | `scripts/test-validate-plugin.ps1` | 75/75 PASS under `powershell` (5.1); under `pwsh` on Windows if available; under `pwsh` on macOS or Linux (WSL, container, or a maintainer's machine) |
| 4 | Per-OS blocks, script commands, case count | `README.md`, `docs/usage.md` | Validator still passes (it reads both files for version notes and the role table); manual read of the rendered Markdown |
| 5 | Overview and decision log | `docs/project-overview.md`, `docs/decisions/0042-...md` | Documentation checks from `docs/maintenance.md` (`find`, `rg` for unfinished markers); validator passes |
| 6 | Pull request | — | `Validate plugin` workflow green on the pull request |

Steps 1–3 are a single slice: the scripts and their test. Steps 4–5 are documentation and can be a second stacked slice or the same pull request; the scope is small enough for one.

## Risks And Controls

- **Windows 5.1 regression in the runner:** covered by step 3 under `powershell` locally and by the unchanged CI job.
- **macOS and Linux not covered by CI:** these must be checked manually once (step 3). Until a CI matrix exists, regressions on those platforms are possible. Record this as the follow-up in decision 0042.
- **No `pwsh` on this machine:** the macOS and Linux run in step 3 needs another environment. If none is available, the pull request must list it as pending validation rather than claim it.
- **Docs regex coupling:** the validator parses `docs/usage.md` (role table, version notes). Step 4 must not touch those sections. Step 4's verification run covers this.
- **Security:** no new input surface. The containment check becomes stricter, never looser.

## Deviations Found During Implementation

- The existing case `Claude catalog invalid JSON` failed under PowerShell 7 on Linux. Its mutation (`"plugins": [,`) is rejected by `ConvertFrom-Json` in 5.1 but accepted in 7. The mutation now uses `"plugins": [[`, which both parsers reject. This changes only the test fixture, to meet the agreed "75/75 on macOS or Linux" criterion. The validator still inherits the JSON leniency of PowerShell 7: a catalog with a stray comma passes under `pwsh`.
- Linux validation ran on WSL Ubuntu 22.04 with PowerShell 7.7.0. With the user's authorization, PowerShell 7.7.0 was installed in user space (`~/.local/pwsh`, no sudo). Both scripts ran against a copy of the working tree on the case-sensitive ext4 file system. macOS was not run.

## Remaining Assumptions

- `$PSHOME` contains `pwsh` (Core) or `powershell.exe` (Desktop) in standard installs, including Homebrew, the Microsoft packages on Linux, and Windows.
- Branch type stays `docs/` as chosen by the user, although the first slice is a script fix. Commit messages use `fix:` for steps 1–3 and `docs:` for steps 4–5.
