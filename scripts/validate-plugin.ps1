<#
.SYNOPSIS
Validates the structure of the almont plugin package and its marketplace catalog on Windows.

.DESCRIPTION
Covers the structural checks from docs/usage.md "Validate Plugin Changes" (items 1 and 2):
the manifest and catalog parse as JSON, the name matches, the catalog path resolves to
the plugin package, the skill set is exactly the one in plugin-rules.tsv, each skill has
valid frontmatter, and local links stay inside the package.

validate-plugin.sh implements the same checks for macOS and Linux. Both read the guarded
content from plugin-rules.tsv; keep the structural checks aligned.

It does not prove installation, command discovery, or write boundaries in a live client.
Exits with 0 when all checks pass and 1 otherwise.
#>
[CmdletBinding()]
param(
    [string]$RepoRoot
)

$ErrorActionPreference = 'Stop'
if (-not $RepoRoot) { $RepoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path) }
$PluginName = 'almont'
$failures = New-Object System.Collections.Generic.List[string]

# Records a failure once, even when several rules hit the same problem.
function Add-Failure([string]$Message) { if (-not $script:failures.Contains($Message)) { $script:failures.Add($Message) } }

function Read-Json([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        Add-Failure "Missing file: $Path"
        return $null
    }
    try {
        $data = Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($data -isnot [System.Management.Automation.PSCustomObject]) { throw 'expected an object' }
        return $data
    } catch {
        Add-Failure "Invalid JSON in ${Path}: $($_.Exception.Message)"
        return $null
    }
}

function Test-InsideDirectory([string]$Path, [string]$Directory) {
    $full = [System.IO.Path]::GetFullPath($Path)
    $root = [System.IO.Path]::GetFullPath($Directory).TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
    return $full.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase)
}

$RepoRoot = [System.IO.Path]::GetFullPath($RepoRoot)
$pluginDir = Join-Path $RepoRoot "plugins/$PluginName"

# 0. Shared rules. Any defect in this file is a failure, so it cannot disable a check silently.
$rulesFile = 'scripts/plugin-rules.tsv'
$ruleKinds = @('skill', 'principle-exact', 'principle', 'protection', 'parallel', 'delegation', 'deny', 'ask')
$rules = New-Object System.Collections.Generic.List[object]
$rulesPath = Join-Path $RepoRoot $rulesFile
if (-not (Test-Path -LiteralPath $rulesPath -PathType Leaf)) {
    Add-Failure "Missing file: $rulesFile"
} else {
    foreach ($line in (Get-Content -LiteralPath $rulesPath -Encoding UTF8)) {
        if ($line.StartsWith('#') -or [string]::IsNullOrWhiteSpace($line)) { continue }
        $fields = $line.Split("`t")
        if ($fields.Count -ne 3 -or $fields -contains '') { Add-Failure "$rulesFile row needs 3 non-empty fields: $line"; continue }
        if ($ruleKinds -cnotcontains $fields[0]) { Add-Failure "$rulesFile has an unknown kind '$($fields[0])'."; continue }
        if (@('deny', 'ask') -ccontains $fields[0] -and $fields[1] -cne '.claude/settings.json') { Add-Failure "$rulesFile $($fields[0]) rule must name .claude/settings.json: $($fields[2])" }
        $rules.Add([pscustomobject]@{ Kind = $fields[0]; File = $fields[1]; Text = $fields[2] })
    }
    foreach ($kind in $ruleKinds) {
        if (@($rules | Where-Object { $_.Kind -ceq $kind }).Count -eq 0) { Add-Failure "$rulesFile has no '$kind' rule." }
    }
}
function Get-Rules([string]$Kind) { $script:rules | Where-Object { $_.Kind -ceq $Kind } }
$ExpectedSkills = @(Get-Rules 'skill' | ForEach-Object { $_.Text } | Sort-Object)

# 1. Plugin manifest: name and version.
$claudeManifest = Read-Json (Join-Path $pluginDir '.claude-plugin/plugin.json')
if ($claudeManifest) {
    if ($claudeManifest.name -ne $PluginName) { Add-Failure "Claude manifest name is '$($claudeManifest.name)', expected '$PluginName'." }
    if ([string]::IsNullOrWhiteSpace($claudeManifest.version)) { Add-Failure "Claude manifest has no version." }
}

# 2. Catalog: plugin entry named almont, source resolving to the plugin package.
$claudeCatalog = Read-Json (Join-Path $RepoRoot '.claude-plugin/marketplace.json')
$catalogs = @(
    @{ Label = 'Claude catalog'; Data = $claudeCatalog; Source = { param($p) $p.source } }
)
foreach ($catalog in $catalogs) {
    if ($null -eq $catalog.Data) { continue }
    $entries = @($catalog.Data.plugins | Where-Object { $_.name -eq $PluginName })
    if ($entries.Count -ne 1) {
        Add-Failure "$($catalog.Label) must list exactly one '$PluginName' plugin; found $($entries.Count)."
        continue
    }
    $source = & $catalog.Source $entries[0]
    if ([string]::IsNullOrWhiteSpace($source)) {
        Add-Failure "$($catalog.Label) entry has no source path."
        continue
    }
    $resolved = Join-Path $RepoRoot $source
    if (-not (Test-InsideDirectory $resolved $RepoRoot)) {
        Add-Failure "$($catalog.Label) source '$source' resolves outside the repository."
    } elseif ([System.IO.Path]::GetFullPath($resolved).TrimEnd('\', '/') -ne [System.IO.Path]::GetFullPath($pluginDir).TrimEnd('\', '/')) {
        Add-Failure "$($catalog.Label) source '$source' does not point to plugins/$PluginName."
    }
}

# 3. Skills: exact set, valid frontmatter, local links inside the package.
$skillsDir = Join-Path $pluginDir 'skills'
$skillNames = @()
if (Test-Path -LiteralPath $skillsDir -PathType Container) {
    $skillNames = @(Get-ChildItem -LiteralPath $skillsDir -Directory | ForEach-Object { $_.Name } | Sort-Object)
} else {
    Add-Failure "Missing skills directory: $skillsDir"
}
if ($skillNames.Count -gt 0 -and (($skillNames -join ',') -ne ($ExpectedSkills -join ','))) {
    Add-Failure "Skills are [$($skillNames -join ', ')], expected exactly [$($ExpectedSkills -join ', ')]."
}

foreach ($skill in $skillNames) {
    $skillFile = Join-Path $skillsDir "$skill/SKILL.md"
    if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf)) {
        Add-Failure "Skill '$skill' has no SKILL.md."
        continue
    }
    $text = Get-Content -LiteralPath $skillFile -Raw -Encoding UTF8
    $match = [regex]::Match($text, '(?s)\A---\r?\n(.*?)\r?\n---\r?\n')
    if (-not $match.Success) {
        Add-Failure "Skill '$skill' has no frontmatter block."
    } else {
        $frontmatter = $match.Groups[1].Value
        $nameMatch = [regex]::Match($frontmatter, '(?m)^name:[ \t]*(\S.*?)[ \t\r]*$')
        $descMatch = [regex]::Match($frontmatter, '(?m)^description:[ \t]*(\S.*?)[ \t\r]*$')
        if (-not $nameMatch.Success -or $nameMatch.Groups[1].Value -ne $skill) {
            Add-Failure "Skill '$skill' frontmatter name must equal its directory name."
        }
        if (-not $descMatch.Success) { Add-Failure "Skill '$skill' frontmatter has no description." }
    }

    $skillFolder = Split-Path -Parent $skillFile
    # Inline links, with optional <angle brackets> or "title", and reference-style definitions.
    $linkPattern = '\]\(\s*<?([^)\s>]+)>?(?:\s+"[^"]*")?\s*\)|(?m)^\s{0,3}\[[^\]]+\]:\s*<?(\S+?)>?(?:\s+"[^"]*")?\s*$'
    foreach ($link in [regex]::Matches($text, $linkPattern)) {
        $target = if ($link.Groups[1].Success) { $link.Groups[1].Value } else { $link.Groups[2].Value }
        if ($target -match '^(https?:|mailto:|#)') { continue }
        $path = ($target -split '#')[0]
        $resolved = Join-Path $skillFolder $path
        if (-not (Test-InsideDirectory $resolved $pluginDir)) {
            Add-Failure "Skill '$skill' link '$target' resolves outside the plugin package."
        } elseif (-not (Test-Path -LiteralPath $resolved)) {
            Add-Failure "Skill '$skill' link '$target' does not resolve."
        }
    }
}

# 3b. Claude Code exclusivity: no artifact of another client, and nothing in the package
# outside the allowlist. To add a legitimate package entry, extend $allowedPackageEntries.
$otherClientPaths = @('.codex', '.agents', 'AGENTS.md', "plugins/$PluginName/.codex-plugin")
foreach ($relative in $otherClientPaths) {
    if (Test-Path -LiteralPath (Join-Path $RepoRoot $relative)) { Add-Failure "Non-Claude Code artifact present: $relative." }
}
foreach ($manifest in @('plugins/almont/.claude-plugin/plugin.json', '.claude-plugin/marketplace.json')) {
    $manifestPath = Join-Path $RepoRoot $manifest
    if ((Test-Path -LiteralPath $manifestPath -PathType Leaf) -and ((Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8) -match '(?i)codex')) {
        Add-Failure "$(Split-Path -Leaf $manifest) mentions another client."
    }
}
$allowedPackageEntries = @('.claude-plugin', 'skills', 'references', 'LICENSE')
if (Test-Path -LiteralPath $pluginDir -PathType Container) {
    foreach ($entry in Get-ChildItem -LiteralPath $pluginDir -Force) {
        if ($entry.Name -cne '.DS_Store' -and $allowedPackageEntries -cnotcontains $entry.Name) {
            Add-Failure "Package entry '$($entry.Name)' is outside the plugin package allowlist [$($allowedPackageEntries -join ', ')]; update the allowlist in both validators if it is intended."
        }
    }
}

# 4. Documentation version notes: the newest "Version X.Y.Z" note must match the manifests.
if ($claudeManifest -and $claudeManifest.version) {
    foreach ($doc in @('README.md', 'docs/usage.md', 'docs/project-overview.md')) {
        $docPath = Join-Path $RepoRoot $doc
        if (-not (Test-Path -LiteralPath $docPath -PathType Leaf)) {
            Add-Failure "Missing documentation file: $doc"
            continue
        }
        $docText = Get-Content -LiteralPath $docPath -Raw -Encoding UTF8
        $noted = @([regex]::Matches($docText, '(?m)^Version (\d+\.\d+\.\d+)\b') | ForEach-Object { [version]$_.Groups[1].Value })
        if ($noted.Count -eq 0) {
            Add-Failure "$doc has no 'Version X.Y.Z' note."
        } else {
            $newest = ($noted | Sort-Object -Descending | Select-Object -First 1).ToString()
            if ($newest -ne $claudeManifest.version) {
                Add-Failure "$doc newest version note is $newest, but the manifest is $($claudeManifest.version)."
            }
        }
    }
}

# 5. Engineering reference: key principles must stay present in CLAUDE.md and in the package copy.
# This guards against a principle disappearing from either side; it does not compare meaning.
# Acronyms match case-sensitively; other terms ignore case. Both match whole words with an
# optional plural "s", and spaces in a phrase match any whitespace so a Markdown line wrap
# does not break the match.
foreach ($rule in @(Get-Rules 'principle-exact') + @(Get-Rules 'principle')) {
    $sourcePath = Join-Path $RepoRoot $rule.File
    if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
        Add-Failure "Missing file: $($rule.File)"
        continue
    }
    $sourceText = Get-Content -LiteralPath $sourcePath -Raw -Encoding UTF8
    $pattern = '\b' + ([regex]::Escape($rule.Text) -replace '\\ ', '\s+') + 's?\b'
    $options = if ($rule.Kind -ceq 'principle-exact') { [System.Text.RegularExpressions.RegexOptions]::None } else { [System.Text.RegularExpressions.RegexOptions]::IgnoreCase }
    if (-not [regex]::IsMatch($sourceText, $pattern, $options)) {
        Add-Failure "$($rule.File) no longer mentions '$($rule.Text)'; keep the engineering principles aligned."
    }
}

function Test-GuardedText([string]$Kind, [string]$Label) {
    foreach ($rule in @(Get-Rules $Kind)) {
        $checkPath = Join-Path $RepoRoot $rule.File
        if (-not (Test-Path -LiteralPath $checkPath -PathType Leaf)) { Add-Failure "Missing file: $($rule.File)"; continue }
        $checkText = Get-Content -LiteralPath $checkPath -Raw -Encoding UTF8
        if ($checkText.IndexOf($rule.Text, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
            Add-Failure "$($rule.File) no longer contains the $Label '$($rule.Text)'."
        }
    }
}

# 5b. Protections a consuming project depends on: the plugin carries no settings.json, so these
# sentences in the package are its only safeguards. Like section 5, this guards against deletion,
# not against a change of meaning.
Test-GuardedText 'protection' 'protection sentence'

# 5c. Parallel delegation rules the plugin verbs depend on. Kept apart from the protections above
# because the two rules evolve independently. Like section 5, this guards against deletion only.
Test-GuardedText 'parallel' 'parallel delegation sentence'

# 6. Agent configuration: profiles, permission rules, the usage guide table, and the shared
# delegation rule must agree. This catches drift and a silently removed protection.
function Get-MatchValue([string]$Text, [string]$Pattern) {
    $m = [regex]::Match($Text, $Pattern)
    if ($m.Success) { return $m.Groups[1].Value } else { return $null }
}

$settingsPath = Join-Path $RepoRoot '.claude/settings.json'
$settings = Read-Json $settingsPath
if ($settings) {
    # Rules are tool specific: a Bash rule does not apply to the PowerShell tool, so both are required.
    # Case-sensitive: git -C and git -c are different options, and -notcontains ignores case.
    foreach ($rule in @(Get-Rules 'deny')) {
        if (@($settings.permissions.deny) -cnotcontains $rule.Text) { Add-Failure ".claude/settings.json no longer denies '$($rule.Text)'." }
    }
    foreach ($rule in @(Get-Rules 'ask')) {
        if (@($settings.permissions.ask) -cnotcontains $rule.Text) { Add-Failure ".claude/settings.json no longer asks before '$($rule.Text)'." }
    }
}

$claudeProfiles = @{}
$claudeAgentsDir = Join-Path $RepoRoot '.claude/agents'
if (Test-Path -LiteralPath $claudeAgentsDir -PathType Container) {
    foreach ($file in Get-ChildItem -LiteralPath $claudeAgentsDir -Filter '*.md') {
        $profileText = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
        $front = [regex]::Match($profileText, '(?s)\A---\r?\n(.*?)\r?\n---')
        if (-not $front.Success) { Add-Failure "Claude profile $($file.Name) has no frontmatter."; continue }
        $frontText = $front.Groups[1].Value
        # Match within one line only: \s would cross a line break and capture the next field.
        $profileName = Get-MatchValue $frontText '(?m)^name:[ \t]*(\S+)[ \t\r]*$'
        if (-not $profileName) { Add-Failure "Claude profile $($file.Name) has no name."; continue }
        if (-not (Get-MatchValue $frontText '(?m)^tools:[ \t]*(\S.*)$')) { Add-Failure "Claude profile $($file.Name) has no 'tools' allowlist." }
        if ((Get-MatchValue $frontText '(?m)^disallowedTools:[ \t]*(.*)$') -notmatch '\bAgent\b') { Add-Failure "Claude profile $($file.Name) does not disallow the Agent tool." }
        $claudeProfiles[$profileName] = @{
            Model = Get-MatchValue $frontText '(?m)^model:[ \t]*(\S+)[ \t\r]*$'
            Effort = Get-MatchValue $frontText '(?m)^effort:[ \t]*(\S+)[ \t\r]*$'
        }
    }
} else {
    Add-Failure "Missing directory: .claude/agents"
}

$usagePath = Join-Path $RepoRoot 'docs/usage.md'
if (-not (Test-Path -LiteralPath $usagePath -PathType Leaf)) {
    Add-Failure 'Missing docs/usage.md.'
} else {
    $tableClaude = @{}
    foreach ($line in (Get-Content -LiteralPath $usagePath -Encoding UTF8)) {
        $cells = [regex]::Match($line, '^\|\s*([^|]+?)\s*\|\s*([^|]+?)\s*\|\s*$')
        if (-not $cells.Success) { continue }
        $claudeCell = $cells.Groups[2].Value
        $row = [regex]::Match($claudeCell, '^`(project-[a-z-]+)`:\s*(\w+),\s*(\w+)$')
        if ($row.Success) { $tableClaude[$row.Groups[1].Value] = @{ Model = $row.Groups[2].Value.ToLowerInvariant(); Effort = $row.Groups[3].Value } }
        $primary = [regex]::Match($claudeCell, '^\w+ \(`(\w+)`\),\s*(\w+)$')
        if ($primary.Success) { $tableClaude['(primary)'] = @{ Model = $primary.Groups[1].Value; Effort = $primary.Groups[2].Value } }
    }
    if ($tableClaude.Count -eq 0) { Add-Failure 'docs/usage.md has no parsable Claude Code role table.' }

    $claudeActual = @{} + $claudeProfiles
    if ($settings) { $claudeActual['(primary)'] = @{ Model = $settings.model; Effort = $settings.effortLevel } }
    foreach ($key in $claudeActual.Keys) {
        if (-not $tableClaude.ContainsKey($key)) { Add-Failure "Claude Code role '$key' is configured but missing from the docs/usage.md table."; continue }
        $want = $tableClaude[$key]; $have = $claudeActual[$key]
        if ($want.Model -ne $have.Model -or $want.Effort -ne $have.Effort) {
            Add-Failure "Claude Code role '$key': docs/usage.md says $($want.Model)/$($want.Effort) but the configuration is $($have.Model)/$($have.Effort)."
        }
    }
    foreach ($key in $tableClaude.Keys) {
        if (-not $claudeActual.ContainsKey($key)) { Add-Failure "Claude Code role '$key' is in the docs/usage.md table but has no configuration." }
    }
}

# The shared delegation rule is repeated in several instruction files; keep its key sentences aligned.
Test-GuardedText 'delegation' 'delegation rule sentence'

if ($failures.Count -gt 0) {
    Write-Host "Plugin validation FAILED ($($failures.Count) problem(s)):"
    $failures | ForEach-Object { Write-Host " - $_" }
    exit 1
}

Write-Host "Plugin validation passed: $PluginName $($claudeManifest.version), skills [$($skillNames -join ', ')]."
exit 0
