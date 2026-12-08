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
$tracked = @('plugins', '.claude-plugin', '.claude/agents', '.claude/settings.json', 'CLAUDE.md', 'README.md', 'docs/usage.md', 'docs/project-overview.md')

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
    @{ Name = 'Claude manifest version differs from documented notes'; Exit = 1; Match = 'newest version note'
       Mutate = { param($r) Edit-File $r 'plugins/almont/.claude-plugin/plugin.json' '"version": "' '"version": "9.' } },
    @{ Name = 'Claude manifest name wrong'; Exit = 1; Match = 'Claude manifest name'
       Mutate = { param($r) Edit-File $r 'plugins/almont/.claude-plugin/plugin.json' '"name": "almont"' '"name": "other"' } },
    @{ Name = 'Claude catalog invalid JSON'; Exit = 1; Match = 'Invalid JSON'
       Mutate = { param($r) Edit-File $r '.claude-plugin/marketplace.json' '"plugins": [' '"plugins": [[' } },
    @{ Name = 'Claude catalog points elsewhere'; Exit = 1; Match = 'Claude catalog source'
       Mutate = { param($r) Edit-File $r '.claude-plugin/marketplace.json' './plugins/almont' './plugins/other' } },
    @{ Name = 'Claude catalog path differs only in case'; Exit = 1; Match = 'does not point to plugins/almont'
       Mutate = { param($r) Edit-File $r '.claude-plugin/marketplace.json' './plugins/almont' './Plugins/almont' } },
    @{ Name = 'Claude catalog lists another plugin'; Exit = 1; Match = "exactly one 'almont'"
       Mutate = { param($r) Edit-File $r '.claude-plugin/marketplace.json' '      "name": "almont",' '      "name": "other",' } },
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
    @{ Name = 'link differs from the package path only in case'; Exit = 1; Match = 'outside the plugin package'
       Mutate = { param($r) Add-ToSkill $r 'planning' '[x](../../../../Plugins/almont/references/engineering.md)' } },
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
    @{ Name = 'Claude profile loses its tools allowlist'; Exit = 1; Match = "no 'tools' allowlist"
       Mutate = { param($r) Edit-File $r '.claude/agents/project-validator.md' 'tools: Read, Grep, Glob, Bash' 'toolz: Read, Grep, Glob, Bash' } },
    @{ Name = 'Claude profile no longer disallows Agent'; Exit = 1; Match = 'does not disallow the Agent tool'
       Mutate = { param($r) Edit-File $r '.claude/agents/project-validator.md' 'disallowedTools: Agent' 'disallowedTools: None' } },
    @{ Name = 'usage table differs from a Claude profile'; Exit = 1; Match = 'says haiku/low but the configuration is haiku/high'
       Mutate = { param($r) Edit-File $r '.claude/agents/project-validator.md' 'effort: low' 'effort: high' } },
    @{ Name = 'usage table differs from the primary agent settings'; Exit = 1; Match = "role '(primary)'"
       Mutate = { param($r) Edit-File $r '.claude/settings.json' '"effortLevel":  "medium"' '"effortLevel":  "low"' } },
    @{ Name = 'configured role is missing from the usage table'; Exit = 1; Match = "role 'project-test-writer' is configured but missing"
       Mutate = { param($r) Edit-File $r 'docs/usage.md' '| `project-test-writer`: Sonnet, medium |' '| Not configured |' } },
    @{ Name = 'settings stop denying hard resets'; Exit = 1; Match = "no longer denies 'Bash(git reset --hard *)'"
       Mutate = { param($r) Edit-File $r '.claude/settings.json' '"Bash(git reset --hard *)"' '"Bash(echo *)"' } },
    @{ Name = 'settings stop asking before a push'; Exit = 1; Match = "no longer asks before 'Bash(git push *)'"
       Mutate = { param($r) Edit-File $r '.claude/settings.json' '"Bash(git push *)"' '"Bash(echo x)"' } },
    @{ Name = 'settings stop denying hard resets through git -C'; Exit = 1; Match = "no longer denies 'Bash(git -C * reset --hard *)'"
       Mutate = { param($r) Edit-File $r '.claude/settings.json' '"Bash(git -C * reset --hard *)"' '"Bash(echo *)"' } },
    @{ Name = 'settings stop asking before a git -C push'; Exit = 1; Match = "no longer asks before 'Bash(git -C * push *)'"
       Mutate = { param($r) Edit-File $r '.claude/settings.json' '"Bash(git -C * push *)"' '"Bash(echo x)"' } },
    @{ Name = 'settings stop denying hard resets in PowerShell'; Exit = 1; Match = "no longer denies 'PowerShell(git reset --hard *)'"
       Mutate = { param($r) Edit-File $r '.claude/settings.json' '"PowerShell(git reset --hard *)"' '"PowerShell(echo *)"' } },
    @{ Name = 'settings stop asking before a push in PowerShell'; Exit = 1; Match = "no longer asks before 'PowerShell(git push *)'"
       Mutate = { param($r) Edit-File $r '.claude/settings.json' '"PowerShell(git push *)"' '"PowerShell(echo x)"' } },
    @{ Name = 'Claude profile has an empty tools line'; Exit = 1; Match = "no 'tools' allowlist"
       Mutate = { param($r) Edit-File $r '.claude/agents/project-reviewer.md' 'tools: Read, Grep, Glob, Bash' 'tools:' } },
    @{ Name = 'Claude profile has no name'; Exit = 1; Match = 'has no name'
       Mutate = { param($r) Edit-File $r '.claude/agents/project-reviewer.md' 'name: project-reviewer' 'label: project-reviewer' } },
    @{ Name = 'usage guide has no version note'; Exit = 1; Match = "no 'Version X.Y.Z' note"
       Mutate = { param($r) $p = Join-Path $r 'docs/usage.md'
           $t = (Get-Content -LiteralPath $p -Raw -Encoding UTF8) -replace '(?m)^Version ', 'Release '
           [System.IO.File]::WriteAllText($p, $t, (New-Object System.Text.UTF8Encoding($false))) } },
    @{ Name = 'Codex directory at the repository root'; Exit = 1; Match = 'Non-Claude Code artifact present: .codex'
       Mutate = { param($r) New-Item -ItemType Directory -Path (Join-Path $r '.codex') | Out-Null } },
    @{ Name = 'agents directory at the repository root'; Exit = 1; Match = 'Non-Claude Code artifact present: .agents'
       Mutate = { param($r) New-Item -ItemType Directory -Path (Join-Path $r '.agents') | Out-Null } },
    @{ Name = 'AGENTS.md at the repository root'; Exit = 1; Match = 'Non-Claude Code artifact present: AGENTS.md'
       Mutate = { param($r) Set-Content -LiteralPath (Join-Path $r 'AGENTS.md') -Value 'x' } },
    @{ Name = 'Codex manifest folder inside the package'; Exit = 1; Match = 'Non-Claude Code artifact present: plugins/almont/.codex-plugin'
       Mutate = { param($r) New-Item -ItemType Directory -Path (Join-Path $r 'plugins/almont/.codex-plugin') | Out-Null } },
    @{ Name = 'Codex named in the plugin manifest'; Exit = 1; Match = 'plugin.json mentions another client'
       Mutate = { param($r) Edit-File $r 'plugins/almont/.claude-plugin/plugin.json' '"description": "' '"description": "Codex ' } },
    @{ Name = 'Codex named in the marketplace catalog'; Exit = 1; Match = 'marketplace.json mentions another client'
       Mutate = { param($r) Edit-File $r '.claude-plugin/marketplace.json' '"description": "' '"description": "Codex ' } },
    @{ Name = 'extra folder inside the package'; Exit = 1; Match = "'hooks' is outside the plugin package allowlist"
       Mutate = { param($r) New-Item -ItemType Directory -Path (Join-Path $r 'plugins/almont/hooks') | Out-Null } },
    @{ Name = 'extra file inside the package'; Exit = 1; Match = "'notes.md' is outside the plugin package allowlist"
       Mutate = { param($r) Set-Content -LiteralPath (Join-Path $r 'plugins/almont/notes.md') -Value 'x' } },
    @{ Name = 'reference loses the destructive Git rule'; Exit = 1; Match = "no longer contains the protection sentence 'force push'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'force push' 'forced upload' } },
    @{ Name = 'reference loses the silence rule'; Exit = 1; Match = "no longer contains the protection sentence 'silence is not agreement'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'silence is not agreement' 'silence is fine' } },
    @{ Name = 'planning loses the wait rule'; Exit = 1; Match = "no longer contains the protection sentence 'Wait for the user's answer'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/planning/SKILL.md' "Wait for the user's answer" 'Continue' } },
    @{ Name = 'implementing loses the no-merge rule'; Exit = 1; Match = 'no longer contains the protection sentence ''Never merge or deploy unless'
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/implementing/SKILL.md' 'Never merge or deploy unless' 'Merge and deploy unless' } },
    @{ Name = 'implementing loses the no-attribution rule'; Exit = 1; Match = 'no longer contains the protection sentence ''any other generated-by line'
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/implementing/SKILL.md' 'any other generated-by line' 'a generated-by line' } },
    @{ Name = 'implementing loses the publication limits'; Exit = 1; Match = 'no longer contains the protection sentence ''Never merge, deploy, force push, or hard reset'
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/implementing/SKILL.md' 'Never merge, deploy, force push, or hard reset' 'Merge when ready' } },
    @{ Name = 'reference loses the no-merge authorization limit'; Exit = 1; Match = 'no longer contains the protection sentence ''never authorizes merges or deployments'
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'never authorizes merges or deployments' 'also authorizes merges' } },
    @{ Name = 'refining stops linking the shared reference'; Exit = 1; Match = "no longer contains the protection sentence 'references/engineering.md'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/refining/SKILL.md' '[shared engineering guidance](../../references/engineering.md)' 'shared engineering guidance' } },
    @{ Name = 'reference loses the parallel dispatch rule'; Exit = 1; Match = "no longer contains the parallel delegation sentence 'dispatch independent subagents in parallel'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'dispatch independent subagents in parallel' 'consider subagents' } },
    @{ Name = 'reference loses the no-cap rule'; Exit = 1; Match = "no longer contains the parallel delegation sentence 'limited only by the client'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'limited only by the client' 'limited to two' } },
    @{ Name = 'reference loses the read-only subagent boundary'; Exit = 1; Match = "no longer contains the parallel delegation sentence 'subagents in planning and refining are read-only'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'subagents in planning and refining are read-only' 'subagents may write' } },
    @{ Name = 'reference loses the model and effort table'; Exit = 1; Match = "no longer contains the parallel delegation sentence '| Task | Model | Effort |'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' '| Task | Model | Effort |' '| Task | Notes |' } },
    @{ Name = 'reference loses the subagent prompt rule'; Exit = 1; Match = "no longer contains the parallel delegation sentence 'A subagent sees only the prompt it is given'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'A subagent sees only the prompt it is given' 'A subagent sees everything' } },
    @{ Name = 'planning loses the read-only subagent instruction'; Exit = 1; Match = "no longer contains the parallel delegation sentence 'parallel read-only subagents'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/planning/SKILL.md' 'parallel read-only subagents' 'parallel subagents' } },
    @{ Name = 'implementing loses the primary agent duties'; Exit = 1; Match = "no longer contains the parallel delegation sentence 'with the primary agent'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/implementing/SKILL.md' 'with the primary agent' 'with subagents' } },
    @{ Name = 'planning loses the delegation section'; Exit = 1; Match = "no longer contains the parallel delegation sentence 'Delegate Independent Work'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/planning/SKILL.md' 'Delegate Independent Work' 'Other' } },
    @{ Name = 'refining loses the delegation section'; Exit = 1; Match = "no longer contains the parallel delegation sentence 'Delegate Independent Work'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/refining/SKILL.md' 'Delegate Independent Work' 'Other' } },
    @{ Name = 'implementing loses the delegation section'; Exit = 1; Match = "no longer contains the parallel delegation sentence 'Delegate Independent Work'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/implementing/SKILL.md' 'Delegate Independent Work' 'Other' } },
    @{ Name = 'reviewing skill removed'; Exit = 1; Match = 'Skills are'
       Mutate = { param($r) Remove-Item -Recurse -Force (Join-Path $r 'plugins/almont/skills/reviewing') } },
    @{ Name = 'reviewing stops linking the shared reference'; Exit = 1; Match = "no longer contains the protection sentence 'references/engineering.md'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/reviewing/SKILL.md' 'references/engineering.md' 'references/other.md' } },
    @{ Name = 'reviewing loses the report-only rule'; Exit = 1; Match = "no longer contains the protection sentence 'never comments on'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/reviewing/SKILL.md' 'never comments on' 'may comment on' } },
    @{ Name = 'reviewing loses the publication limits'; Exit = 1; Match = 'no longer contains the protection sentence ''Never merge, deploy, force push, or hard reset'
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/reviewing/SKILL.md' 'Never merge, deploy, force push, or hard reset' 'Merge when ready' } },
    @{ Name = 'reviewing loses the no-authorization rule'; Exit = 1; Match = 'no longer contains the protection sentence ''Writing the review does not authorize fixes, comments, or publication'
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/reviewing/SKILL.md' 'Writing the review does not authorize fixes, comments, or publication' 'Writing the review is enough' } },
    @{ Name = 'reviewing loses the temporary worktree rule'; Exit = 1; Match = "no longer contains the protection sentence 'Create a temporary worktree outside the repository'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/reviewing/SKILL.md' 'Create a temporary worktree outside the repository' 'Use the current checkout' } },
    @{ Name = 'reviewing loses the no-invented-commands rule'; Exit = 1; Match = "no longer contains the protection sentence 'never invent commands'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/reviewing/SKILL.md' 'never invent commands' 'invent commands' } },
    @{ Name = 'reviewing loses the delegation section'; Exit = 1; Match = "no longer contains the parallel delegation sentence 'Delegate Independent Work'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/reviewing/SKILL.md' 'Delegate Independent Work' 'Other' } },
    @{ Name = 'reference loses the reviewing report-only rule'; Exit = 1; Match = "no longer contains the protection sentence 'never comments on, approves, merges, or changes a pull request'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'never comments on, approves, merges, or changes a pull request' 'may change a pull request' } },
    @{ Name = 'reference loses the reviewing read-only subagent rule'; Exit = 1; Match = "no longer contains the parallel delegation sentence 'in reviewing, subagents are read-only'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'In reviewing, subagents are read-only' 'In reviewing, subagents may write' } },
    @{ Name = 'reviewing loses the untrusted pull request confirmation'; Exit = 1; Match = "no longer contains the protection sentence 'ask the user before running any of its code'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/reviewing/SKILL.md' 'ask the user before running any of its code' 'run it' } },
    @{ Name = 'reviewing loses the worktree prune fallback'; Exit = 1; Match = "no longer contains the protection sentence 'git worktree prune'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/reviewing/SKILL.md' 'git worktree prune' 'rm -rf' } },
    @{ Name = 'reviewing loses the review.md overwrite guard'; Exit = 1; Match = "no longer contains the protection sentence 'is untracked or has uncommitted changes'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/skills/reviewing/SKILL.md' 'is untracked or has uncommitted changes' 'exists' } },
    @{ Name = 'reference loses the reviewing findings-only rule'; Exit = 1; Match = "no longer contains the protection sentence 'It produces findings, not changes'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'It produces findings, not changes' 'It may change code' } },
    @{ Name = 'reference loses the reviewing write limit'; Exit = 1; Match = "no longer contains the protection sentence 'its only other write is a temporary worktree that it removes'"
       Mutate = { param($r) Edit-File $r 'plugins/almont/references/engineering.md' 'its only other write is a temporary worktree that it removes' 'it may write elsewhere' } }
)

# Run the validator with the same PowerShell edition that runs these tests: Windows PowerShell 5.1
# (Desktop, Windows only) or PowerShell 7 (Core, any platform). $IsWindows exists only in Core.
$hostExe = if ($PSVersionTable.PSEdition -eq 'Core') {
    Join-Path $PSHOME $(if ($IsWindows) { 'pwsh.exe' } else { 'pwsh' })
} else {
    Join-Path $PSHOME 'powershell.exe'
}

$work = Join-Path ([System.IO.Path]::GetTempPath()) ("validate-plugin-tests-" + [guid]::NewGuid().ToString('N'))
$failed = New-Object System.Collections.Generic.List[string]
try {
    foreach ($case in $cases) {
        $copy = Join-Path $work ([guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path (Join-Path $copy 'docs') -Force | Out-Null
        New-Item -ItemType Directory -Path (Join-Path $copy 'templates') -Force | Out-Null
        New-Item -ItemType Directory -Path (Join-Path $copy '.claude') -Force | Out-Null
        foreach ($item in $tracked) {
            Copy-Item -LiteralPath (Join-Path $repoRoot $item) -Destination (Join-Path $copy $item) -Recurse -Force
        }
        & $case.Mutate $copy
        # Windows PowerShell 5.1 turns redirected native stderr into errors; keep them from aborting the run.
        $ErrorActionPreference = 'Continue'
        $output = (& $hostExe -NoProfile -File $validator -RepoRoot $copy 2>&1 | Out-String)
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
