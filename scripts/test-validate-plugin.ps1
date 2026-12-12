<#
.SYNOPSIS
Behavior tests for scripts/validate-plugin.ps1 on Windows.

.DESCRIPTION
test-validate-plugin.sh is the macOS and Linux version. Both run every row of
plugin-test-cases.tsv. Copies the files the validator reads into a temporary directory, applies one mutation per
case, runs the validator with -RepoRoot against the copy, and checks the exit code and
message. The repository itself is never modified. Exits with 0 when all cases behave as
expected and 1 otherwise.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$validator = Join-Path $repoRoot 'scripts/validate-plugin.ps1'
$tracked = @('plugins', '.claude-plugin', '.claude/agents', '.claude/settings.json', 'CLAUDE.md', 'README.md', 'docs/usage.md', 'docs/project-overview.md', 'scripts/plugin-rules.tsv')

function Edit-File([string]$Root, [string]$Relative, [string]$Old, [string]$New) {
    $path = Join-Path $Root $Relative
    $text = Get-Content -LiteralPath $path -Raw -Encoding UTF8
    if (-not $text.Contains($Old)) { throw "Mutation target '$Old' not found in $Relative." }
    $index = $text.IndexOf($Old)
    [System.IO.File]::WriteAllText($path, $text.Remove($index, $Old.Length).Insert($index, $New), (New-Object System.Text.UTF8Encoding($false)))
}

function Write-Text([string]$Path, [string]$Text) {
    [System.IO.File]::WriteAllText($Path, $Text, (New-Object System.Text.UTF8Encoding($false)))
}

function Invoke-Mutation([string]$Root, $Case) {
    $path = Join-Path $Root $Case.File
    switch -CaseSensitive ($Case.Action) {
        'none' { }
        'replace' { Edit-File $Root $Case.File $Case.Old $Case.New }
        'append' { Write-Text $path ((Get-Content -LiteralPath $path -Raw -Encoding UTF8) + "`n$($Case.New)`n") }
        'mkdir' { New-Item -ItemType Directory -Path $path | Out-Null }
        'write' { Write-Text $path "$($Case.New)`n" }
        'remove' { Remove-Item -LiteralPath $path -Recurse -Force }
        'custom' {
            $text = Get-Content -LiteralPath $path -Raw -Encoding UTF8
            switch -CaseSensitive ($Case.New) {
                'stale-readme-note' {
                    $manifest = Get-Content -LiteralPath (Join-Path $Root 'plugins/almont/.claude-plugin/plugin.json') -Raw -Encoding UTF8 | ConvertFrom-Json
                    Edit-File $Root $Case.File "Version $($manifest.version)" 'Version 0.0.1'
                }
                'remove-usage-notes' { Write-Text $path ($text -replace '(?m)^Version ', 'Release ') }
                'drop-deny-rules' { Write-Text $path ($text -creplace '(?m)^deny.*\n', '') }
                'add-wrapped-link' { Write-Text $path ($text + "`n[x](`n./missing.md)`n") }
                'add-unknown-kind' { Write-Text $path ($text + "other`tCLAUDE.md`ttext`n") }
                default { throw "Unknown custom mutation '$($Case.New)'." }
            }
        }
        default { throw "Unknown action '$($Case.Action)'." }
    }
}

$casesPath = Join-Path $repoRoot 'scripts/plugin-test-cases.tsv'
$cases = New-Object System.Collections.Generic.List[object]
foreach ($line in (Get-Content -LiteralPath $casesPath -Encoding UTF8)) {
    if ($line.StartsWith('#') -or [string]::IsNullOrWhiteSpace($line)) { continue }
    $fields = $line.Split("`t")
    if ($fields.Count -ne 7 -or $fields -contains '') { throw "Malformed case row: $line" }
    $cases.Add([pscustomobject]@{
        Name = $fields[0]; Exit = [int]$fields[1]; Match = $fields[2]; Action = $fields[3]
        File = $fields[4]; Old = $fields[5]; New = $fields[6] })
}
if ($cases.Count -eq 0) { throw "No cases in $casesPath." }

# Use the PowerShell that is running this script, so the tests do not depend on an executable name.
$powerShell = (Get-Process -Id $PID).Path
$work = Join-Path ([System.IO.Path]::GetTempPath()) ("validate-plugin-tests-" + [guid]::NewGuid().ToString('N'))
$failed = New-Object System.Collections.Generic.List[string]
try {
    foreach ($case in $cases) {
        $copy = Join-Path $work ([guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path (Join-Path $copy 'docs') -Force | Out-Null
        New-Item -ItemType Directory -Path (Join-Path $copy 'scripts') -Force | Out-Null
        New-Item -ItemType Directory -Path (Join-Path $copy '.claude') -Force | Out-Null
        foreach ($item in $tracked) {
            Copy-Item -LiteralPath (Join-Path $repoRoot $item) -Destination (Join-Path $copy $item) -Recurse -Force
        }
        Invoke-Mutation $copy $case
        # Windows PowerShell 5.1 turns redirected native stderr into errors; keep them from aborting the run.
        $ErrorActionPreference = 'Continue'
        $output = (& $powerShell -NoProfile -File $validator -RepoRoot $copy 2>&1 | Out-String)
        $code = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($code -eq $case.Exit -and $output -match [regex]::Escape($case.Match)) {
            Write-Host "PASS  $($case.Name)"
        } else {
            Write-Host "FAIL  $($case.Name) (exit $code, expected $($case.Exit), expected message '$($case.Match)')"
            $failed.Add($case.Name)
        }
    }
} finally {
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
}

if ($failed.Count -gt 0) {
    Write-Host "$($failed.Count) of $($cases.Count) case(s) failed."
    exit 1
}
Write-Host "All $($cases.Count) cases passed."
exit 0
