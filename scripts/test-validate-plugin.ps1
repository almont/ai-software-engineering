<#
.SYNOPSIS
Behavior tests for scripts/validate-plugin.ps1.

.DESCRIPTION
Copies the files the validator reads into a temporary directory, applies one mutation per
case, runs the validator with -RepoRoot against the copy, and checks the exit code and
message. The repository itself is never modified. Exits with 0 when all cases behave as
expected and 1 otherwise.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$validator = Join-Path $repoRoot 'scripts/validate-plugin.ps1'
$tracked = @('plugins', '.claude-plugin', '.agents', 'CLAUDE.md', 'README.md', 'docs/usage.md', 'docs/project-overview.md')

function Edit-File([string]$Root, [string]$Relative, [string]$Old, [string]$New) {
    $path = Join-Path $Root $Relative
    $text = Get-Content -LiteralPath $path -Raw -Encoding UTF8
    if (-not $text.Contains($Old)) { throw "Mutation target '$Old' not found in $Relative." }
    $index = $text.IndexOf($Old)
    [System.IO.File]::WriteAllText($path, $text.Remove($index, $Old.Length).Insert($index, $New), (New-Object System.Text.UTF8Encoding($false)))
}

function Add-ToSkill([string]$Root, [string]$Skill, [string]$Line) {
    $path = Join-Path $Root "plugins/almont/skills/$Skill/SKILL.md"
    [System.IO.File]::AppendAllText($path, "`n$Line`n", (New-Object System.Text.UTF8Encoding($false)))
}

$cases = @(
    @{ Name = 'unchanged tree passes'; Exit = 0; Match = 'validation passed'; Mutate = { param($r) } },
    @{ Name = 'Claude manifest version differs'; Exit = 1; Match = 'Manifest versions differ'
       Mutate = { param($r) Edit-File $r 'plugins/almont/.claude-plugin/plugin.json' '"version": "' '"version": "9.' } },
    @{ Name = 'Claude manifest name wrong'; Exit = 1; Match = 'Claude manifest name'
       Mutate = { param($r) Edit-File $r 'plugins/almont/.claude-plugin/plugin.json' '"name": "almont"' '"name": "other"' } },
    @{ Name = 'Codex manifest name wrong'; Exit = 1; Match = 'Codex manifest name'
       Mutate = { param($r) Edit-File $r 'plugins/almont/.codex-plugin/plugin.json' '"name": "almont"' '"name": "other"' } },
    @{ Name = 'Codex manifest version differs'; Exit = 1; Match = 'Manifest versions differ'
       Mutate = { param($r) Edit-File $r 'plugins/almont/.codex-plugin/plugin.json' '"version": "' '"version": "9.' } },
    @{ Name = 'Claude catalog invalid JSON'; Exit = 1; Match = 'Invalid JSON'
       Mutate = { param($r) Edit-File $r '.claude-plugin/marketplace.json' '"plugins": [' '"plugins": [,' } },
    @{ Name = 'Codex catalog invalid JSON'; Exit = 1; Match = 'Invalid JSON'
       Mutate = { param($r) Edit-File $r '.agents/plugins/marketplace.json' '"plugins": [' '"plugins": [,' } },
    @{ Name = 'Claude catalog points elsewhere'; Exit = 1; Match = 'Claude catalog source'
       Mutate = { param($r) Edit-File $r '.claude-plugin/marketplace.json' './plugins/almont' './plugins/other' } },
    @{ Name = 'Codex catalog points elsewhere'; Exit = 1; Match = 'Codex catalog source'
       Mutate = { param($r) Edit-File $r '.agents/plugins/marketplace.json' './plugins/almont' './plugins/other' } },
    @{ Name = 'Codex catalog lists another plugin'; Exit = 1; Match = "exactly one 'almont'"
       Mutate = { param($r) Edit-File $r '.agents/plugins/marketplace.json' '      "name": "almont",' '      "name": "other",' } },
    @{ Name = 'skill removed'; Exit = 1; Match = 'Skills are'
       Mutate = { param($r) Remove-Item -Recurse -Force (Join-Path $r 'plugins/almont/skills/planning') } },
    @{ Name = 'extra skill added'; Exit = 1; Match = 'Skills are'
       Mutate = { param($r) New-Item -ItemType Directory -Path (Join-Path $r 'plugins/almont/skills/extra') | Out-Null } },
    @{ Name = 'skill frontmatter name mismatch'; Exit = 1; Match = 'frontmatter name'
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/planning/SKILL.md' 'name: planning' 'name: plans' } },
    @{ Name = 'skill has no description'; Exit = 1; Match = 'no description'
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/planning/SKILL.md' 'description:' 'summary:' } },
    @{ Name = 'inline link does not resolve'; Exit = 1; Match = 'does not resolve'
       Mutate = { param($r) Add-ToSkill $r 'planning' '[x](./missing.md)' } },
    @{ Name = 'inline link with title does not resolve'; Exit = 1; Match = 'does not resolve'
       Mutate = { param($r) Add-ToSkill $r 'planning' '[x](./missing.md "Title")' } },
    @{ Name = 'reference-style link does not resolve'; Exit = 1; Match = 'does not resolve'
       Mutate = { param($r) Add-ToSkill $r 'planning' '[x]: ./missing.md' } },
    @{ Name = 'link escapes the package'; Exit = 1; Match = 'outside the plugin package'
       Mutate = { param($r) Add-ToSkill $r 'planning' '[x](../../../README.md)' } },
    @{ Name = 'valid link with title passes'; Exit = 0; Match = 'validation passed'
       Mutate = { param($r) Add-ToSkill $r 'planning' '[x](../../references/engineering.md "Title")' } },
    @{ Name = 'README version note is stale'; Exit = 1; Match = 'README.md newest version note'
       Mutate = { param($r)
           $current = (Get-Content -LiteralPath (Join-Path $r 'plugins/almont/.claude-plugin/plugin.json') -Raw -Encoding UTF8 | ConvertFrom-Json).version
           Edit-File $r 'README.md' "Version $current" 'Version 0.0.1' } },
    @{ Name = 'engineering reference loses a principle'; Exit = 1; Match = "engineering.md no longer mentions 'SSRF'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'SSRF' 'request forgery' } },
    @{ Name = 'CLAUDE.md loses a principle'; Exit = 1; Match = "CLAUDE.md no longer mentions 'idempotency'"
       Mutate = { param($r) Edit-File $r 'CLAUDE.md' 'idempotency' 'repeatability' } },
    @{ Name = 'usage guide has no version note'; Exit = 1; Match = "no 'Version X.Y.Z' note"
       Mutate = { param($r) $p = Join-Path $r 'docs/usage.md'
           $t = (Get-Content -LiteralPath $p -Raw -Encoding UTF8) -replace '(?m)^Version ', 'Release '
           [System.IO.File]::WriteAllText($p, $t, (New-Object System.Text.UTF8Encoding($false))) } }
)

$work = Join-Path ([System.IO.Path]::GetTempPath()) ("validate-plugin-tests-" + [guid]::NewGuid().ToString('N'))
$failed = New-Object System.Collections.Generic.List[string]
try {
    foreach ($case in $cases) {
        $copy = Join-Path $work ([guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path (Join-Path $copy 'docs') -Force | Out-Null
        foreach ($item in $tracked) {
            Copy-Item -LiteralPath (Join-Path $repoRoot $item) -Destination (Join-Path $copy $item) -Recurse -Force
        }
        & $case.Mutate $copy
        # Windows PowerShell 5.1 turns redirected native stderr into errors; keep them from aborting the run.
        $ErrorActionPreference = 'Continue'
        $output = (& powershell.exe -NoProfile -File $validator -RepoRoot $copy 2>&1 | Out-String)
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
