<#
.SYNOPSIS
Validates the structure of the almont plugin package and its marketplace catalogs.

.DESCRIPTION
Covers the structural checks from docs/usage.md "Validate Plugin Changes" (items 1 and 2):
manifests and catalogs parse as JSON, names and versions align, catalog paths resolve to
the plugin package, the skill set is exactly planning/refining/implementing, each skill has
valid frontmatter, and local links stay inside the package.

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
$ExpectedSkills = @('implementing', 'planning', 'refining')
$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure([string]$Message) { $script:failures.Add($Message) }

function Read-Json([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        Add-Failure "Missing file: $Path"
        return $null
    }
    try {
        return Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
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

# 1. Plugin manifests: name and version alignment.
$claudeManifest = Read-Json (Join-Path $pluginDir '.claude-plugin/plugin.json')
$codexManifest = Read-Json (Join-Path $pluginDir '.codex-plugin/plugin.json')
foreach ($entry in @(@('Claude', $claudeManifest), @('Codex', $codexManifest))) {
    $manifest = $entry[1]
    if ($null -eq $manifest) { continue }
    if ($manifest.name -ne $PluginName) { Add-Failure "$($entry[0]) manifest name is '$($manifest.name)', expected '$PluginName'." }
    if ([string]::IsNullOrWhiteSpace($manifest.version)) { Add-Failure "$($entry[0]) manifest has no version." }
}
if ($claudeManifest -and $codexManifest -and $claudeManifest.version -ne $codexManifest.version) {
    Add-Failure "Manifest versions differ: Claude '$($claudeManifest.version)' vs Codex '$($codexManifest.version)'."
}

# 2. Catalogs: plugin entry named almont, source resolving to the plugin package.
$claudeCatalog = Read-Json (Join-Path $RepoRoot '.claude-plugin/marketplace.json')
$codexCatalog = Read-Json (Join-Path $RepoRoot '.agents/plugins/marketplace.json')
$catalogs = @(
    @{ Label = 'Claude catalog'; Data = $claudeCatalog; Source = { param($p) $p.source } },
    @{ Label = 'Codex catalog'; Data = $codexCatalog; Source = { param($p) $p.source.path } }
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
        $nameMatch = [regex]::Match($frontmatter, '(?m)^name:\s*(.+?)\s*$')
        $descMatch = [regex]::Match($frontmatter, '(?m)^description:\s*(.+?)\s*$')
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
                Add-Failure "$doc newest version note is $newest, but the manifests are $($claudeManifest.version)."
            }
        }
    }
}

# 5. Engineering reference: key principles must stay present in CLAUDE.md and in the package copy.
# This guards against a principle disappearing from either side; it does not compare meaning.
# Acronyms match case-sensitively; other terms ignore case. Both match whole words with an
# optional plural "s", and spaces in a phrase match any whitespace so a Markdown line wrap
# does not break the match.
$principleAcronyms = @('DDD', 'SOLID', 'DRY', 'TDD', 'SSRF')
$principlePhrases = @(
    'Senior Staff Engineer', 'idempotency', 'unsafe file handling', 'authorization',
    'backward compatibility', 'trade-off', 'secrets', 'browser'
)
$principleTerms = @($principleAcronyms) + @($principlePhrases)
$principleSources = @(
    @{ Label = 'CLAUDE.md'; Path = (Join-Path $RepoRoot 'CLAUDE.md') },
    @{ Label = 'plugins/almont/references/engineering.md'; Path = (Join-Path $pluginDir 'references/engineering.md') }
)
foreach ($source in $principleSources) {
    if (-not (Test-Path -LiteralPath $source.Path -PathType Leaf)) {
        Add-Failure "Missing file: $($source.Label)"
        continue
    }
    $sourceText = Get-Content -LiteralPath $source.Path -Raw -Encoding UTF8
    foreach ($term in $principleTerms) {
        $pattern = '\b' + ([regex]::Escape($term) -replace '\\ ', '\s+') + 's?\b'
        $options = if ($principleAcronyms -contains $term) { [System.Text.RegularExpressions.RegexOptions]::None } else { [System.Text.RegularExpressions.RegexOptions]::IgnoreCase }
        if (-not [regex]::IsMatch($sourceText, $pattern, $options)) {
            Add-Failure "$($source.Label) no longer mentions '$term'; keep the engineering principles aligned."
        }
    }
}

if ($failures.Count -gt 0) {
    Write-Host "Plugin validation FAILED ($($failures.Count) problem(s)):"
    $failures | ForEach-Object { Write-Host " - $_" }
    exit 1
}

Write-Host "Plugin validation passed: $PluginName $($claudeManifest.version), skills [$($skillNames -join ', ')]."
exit 0
