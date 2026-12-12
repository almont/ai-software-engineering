#!/usr/bin/env bash
# Validates the structure of the almont plugin package and its marketplace catalog on macOS and
# Linux. Usage: validate-plugin.sh [repository-root]
#
# Implements the same checks and exit codes, with equivalent messages, as validate-plugin.ps1, which is the Windows
# version. Both read the guarded content from plugin-rules.tsv; keep the structural checks aligned.
# It does not prove installation, command discovery, or write boundaries in a live client.
# Requires jq. Works with Bash 3.2 and with BSD or GNU tools.
# In pipelines, use grep -c instead of grep -q: an early exit would fail the pipe under pipefail.
set -uo pipefail
export LC_ALL=C
unset CDPATH

if ! command -v jq >/dev/null 2>&1; then
    echo 'Plugin validation needs jq, which was not found. Install it and run this script again.' >&2
    exit 1
fi

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
repo_root=$(cd "${1:-$script_dir/..}" && pwd) || exit 1
plugin_name=almont
plugin_dir="$repo_root/plugins/$plugin_name"
rules_file=scripts/plugin-rules.tsv
manifest=plugins/almont/.claude-plugin/plugin.json
catalog=.claude-plugin/marketplace.json
failures=''
failure_count=0

# Records a failure once, even when several rules hit the same problem.
fail() {
    case "$failures" in *" - $1"$'\n'*) return ;; esac
    failures="$failures - $1"$'\n'
    failure_count=$((failure_count + 1))
}

# Succeeds when the file, relative to the repository root, exists and holds a JSON object.
check_json() {
    local error
    if [ ! -f "$repo_root/$1" ]; then fail "Missing file: $1"; return 1; fi
    if ! error=$(jq -e 'type == "object"' "$repo_root/$1" 2>&1 >/dev/null); then
        fail "Invalid JSON in $1: ${error:-expected an object}"
        return 1
    fi
}

# Resolves "." and ".." in an absolute path without requiring it to exist.
normalize_path() {
    local rest="$1/" part result=''
    while [ -n "$rest" ]; do
        part=${rest%%/*}
        rest=${rest#*/}
        case "$part" in
            '' | .) ;;
            ..) result=${result%/*} ;;
            *) result="$result/$part" ;;
        esac
    done
    printf '%s\n' "${result:-/}"
}

is_inside() {
    case "$(normalize_path "$1")" in "$(normalize_path "$2")"/*) return 0 ;; *) return 1 ;; esac
}

# Prints the first value of a "field: value" line read from stdin, trimmed.
field_value() {
    sed -n "s/^$1:[[:blank:]]*//p" | head -n 1 | sed 's/[[:blank:]]*$//'
}

# Prints the frontmatter of a Markdown file; fails when there is no closed block at the top.
frontmatter() {
    tr -d '\r' <"$1" | awk '
        NR == 1 { if ($0 != "---") exit 1; next }
        $0 == "---" { closed = 1 }
        !closed { print }
        END { exit closed ? 0 : 1 }'
}

# 0. Shared rules. Any defect in this file is a failure, so it cannot disable a check silently.
rules=''
if [ ! -f "$repo_root/$rules_file" ]; then
    fail "Missing file: $rules_file"
else
    rules=$(tr -d '\r' <"$repo_root/$rules_file" | grep -v -e '^#' -e '^[[:space:]]*$')
    while IFS= read -r problem; do
        [ -n "$problem" ] && fail "$rules_file $problem"
    done < <(printf '%s\n' "$rules" | awk -F '\t' '
        BEGIN {
            count = split("skill principle-exact principle protection parallel delegation deny ask", kinds, " ")
            for (i = 1; i <= count; i++) known[kinds[i]] = 1
        }
        NF != 3 || $1 == "" || $2 == "" || $3 == "" { print "row needs 3 non-empty fields: " $0; next }
        !($1 in known) { print "has an unknown kind \047" $1 "\047."; next }
        ($1 == "deny" || $1 == "ask") && $2 != ".claude/settings.json" { print $1 " rule must name .claude/settings.json: " $3 }
        { seen[$1] = 1 }
        END { for (i = 1; i <= count; i++) if (!(kinds[i] in seen)) print "has no \047" kinds[i] "\047 rule." }')
fi

rules_of() { printf '%s\n' "$rules" | awk -F '\t' -v kind="$1" 'NF == 3 && $1 == kind { print $2 "\t" $3 }'; }

# 1. Plugin manifest: name and version.
version=''
if check_json "$manifest"; then
    name=$(jq -r '.name // ""' "$repo_root/$manifest")
    version=$(jq -r '.version // ""' "$repo_root/$manifest")
    [ "$name" = "$plugin_name" ] || fail "Claude manifest name is '$name', expected '$plugin_name'."
    [ -n "$version" ] || fail 'Claude manifest has no version.'
fi

# 2. Catalog: plugin entry named almont, source resolving to the plugin package.
if check_json "$catalog"; then
    entries=$(jq --arg name "$plugin_name" '[.plugins[]? | select(.name == $name)] | length' "$repo_root/$catalog")
    if [ "$entries" != 1 ]; then
        fail "Claude catalog must list exactly one '$plugin_name' plugin; found ${entries:-0}."
    else
        source_path=$(jq -r --arg name "$plugin_name" '.plugins[] | select(.name == $name) | .source // "" | strings' "$repo_root/$catalog")
        if [ -z "$source_path" ]; then
            fail 'Claude catalog entry has no source path.'
        elif ! is_inside "$repo_root/$source_path" "$repo_root"; then
            fail "Claude catalog source '$source_path' resolves outside the repository."
        elif [ "$(normalize_path "$repo_root/$source_path")" != "$(normalize_path "$plugin_dir")" ]; then
            fail "Claude catalog source '$source_path' does not point to plugins/$plugin_name."
        fi
    fi
fi

# 3. Skills: exact set, valid frontmatter, local links inside the package.
skill_names=''
if [ -d "$plugin_dir/skills" ]; then
    skill_names=$(find "$plugin_dir/skills" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort)
else
    fail "Missing skills directory: plugins/$plugin_name/skills"
fi
join_lines() { awk 'NF { printf "%s%s", sep, $0; sep = ", " }'; }
found_skills=$(printf '%s\n' "$skill_names" | join_lines)
expected_skills=$(rules_of skill | cut -f 2 | sort | join_lines)
[ "$found_skills" = "$expected_skills" ] || fail "Skills are [$found_skills], expected exactly [$expected_skills]."

while IFS= read -r skill; do
    [ -n "$skill" ] || continue
    skill_file="$plugin_dir/skills/$skill/SKILL.md"
    if [ ! -f "$skill_file" ]; then fail "Skill '$skill' has no SKILL.md."; continue; fi
    if ! front=$(frontmatter "$skill_file"); then
        fail "Skill '$skill' has no frontmatter block."
    else
        [ "$(printf '%s\n' "$front" | field_value name)" = "$skill" ] || fail "Skill '$skill' frontmatter name must equal its directory name."
        [ -n "$(printf '%s\n' "$front" | field_value description)" ] || fail "Skill '$skill' frontmatter has no description."
    fi
    # Inline links, with optional <angle brackets> or "title", and reference-style definitions.
    while IFS= read -r target; do
        case "$target" in '' | http:* | https:* | mailto:* | '#'*) continue ;; esac
        resolved="$plugin_dir/skills/$skill/${target%%#*}"
        if ! is_inside "$resolved" "$plugin_dir"; then
            fail "Skill '$skill' link '$target' resolves outside the plugin package."
        elif [ ! -e "$resolved" ]; then
            fail "Skill '$skill' link '$target' does not resolve."
        fi
    done < <(
        tr '\r\n' '  ' <"$skill_file" | grep -oE '\]\([[:space:]]*<?[^)[:space:]>]+>?([[:space:]]+"[^"]*")?[[:space:]]*\)' |
            sed -E 's/^\]\([[:space:]]*<?//; s/[>)[:space:]].*$//'
        tr -d '\r' <"$skill_file" | grep -E '^ {0,3}\[[^]]+\]:[[:space:]]*[^[:space:]]+([[:space:]]+"[^"]*")?[[:space:]]*$' |
            sed -E 's/^ *\[[^]]+\]:[[:space:]]*<?//; s/[>[:space:]].*$//'
    )
done <<<"$skill_names"

# 3b. Claude Code exclusivity: no artifact of another client, and nothing in the package
# outside the allowlist. To add a legitimate package entry, extend the case below.
for relative in .codex .agents AGENTS.md "plugins/$plugin_name/.codex-plugin"; do
    [ ! -e "$repo_root/$relative" ] || fail "Non-Claude Code artifact present: $relative."
done
for relative in "$manifest" "$catalog"; do
    if [ -f "$repo_root/$relative" ] && grep -qi codex "$repo_root/$relative"; then
        fail "$(basename "$relative") mentions another client."
    fi
done
if [ -d "$plugin_dir" ]; then
    while IFS= read -r entry; do
        case "$entry" in
            .claude-plugin | skills | references | LICENSE | .DS_Store) ;;
            *) fail "Package entry '$entry' is outside the plugin package allowlist [.claude-plugin, skills, references, LICENSE]; update the allowlist in both validators if it is intended." ;;
        esac
    done < <(find "$plugin_dir" -mindepth 1 -maxdepth 1 -exec basename {} \;)
fi

# 4. Documentation version notes: the newest "Version X.Y.Z" note must match the manifest.
if [ -n "$version" ]; then
    for doc in README.md docs/usage.md docs/project-overview.md; do
        if [ ! -f "$repo_root/$doc" ]; then fail "Missing documentation file: $doc"; continue; fi
        newest=$(sed -nE 's/^Version ([0-9]+\.[0-9]+\.[0-9]+)([^0-9A-Za-z_].*)?$/\1/p' "$repo_root/$doc" |
            sort -t . -k 1,1n -k 2,2n -k 3,3n | tail -n 1)
        if [ -z "$newest" ]; then
            fail "$doc has no 'Version X.Y.Z' note."
        elif [ "$newest" != "$version" ]; then
            fail "$doc newest version note is $newest, but the manifest is $version."
        fi
    done
fi

# 5. Principles shared by CLAUDE.md and the package copy, and guarded sentences. The plugin carries
# no settings.json, so the sentences in the package are the only safeguards a consumer gets.
check_text() {
    local kind=$1 file text pattern options
    while IFS=$'\t' read -r file text; do
        [ -n "$file" ] || continue
        if [ ! -f "$repo_root/$file" ]; then fail "Missing file: $file"; continue; fi
        case "$kind" in
            principle*)
                # Whole words with an optional plural "s"; a space matches any whitespace, including a line wrap.
                options=-ciE
                [ "$kind" = principle ] || options=-cE
                pattern=$(printf '%s' "$text" | sed -E 's/[][\.*^$+?(){}|]/\\&/g; s/ /[[:space:]]+/g')
                tr '\r\n' '  ' <"$repo_root/$file" | grep "$options" "(^|[^[:alnum:]_])${pattern}s?([^[:alnum:]_]|\$)" >/dev/null ||
                    fail "$file no longer mentions '$text'; keep the engineering principles aligned."
                ;;
            *)
                grep -qiF -e "$text" "$repo_root/$file" || fail "$file no longer contains the $2 '$text'."
                ;;
        esac
    done < <(rules_of "$kind")
}
check_text principle-exact
check_text principle
check_text protection 'protection sentence'
check_text parallel 'parallel delegation sentence'

# 6. Agent configuration: profiles, permission rules, the usage guide table, and the shared
# delegation rule must agree. This catches drift and a silently removed protection.
settings=.claude/settings.json
settings_valid=0
if check_json "$settings"; then
    settings_valid=1
    for kind in deny ask; do
        verb=denies
        [ "$kind" = deny ] || verb='asks before'
        # Case-sensitive: git -C and git -c are different options.
        while IFS=$'\t' read -r _ rule; do
            [ -n "$rule" ] || continue
            jq -e --arg kind "$kind" --arg rule "$rule" '(.permissions[$kind] // []) | index([$rule]) != null' \
                "$repo_root/$settings" >/dev/null || fail "$settings no longer $verb '$rule'."
        done < <(rules_of "$kind")
    done
fi

# Configured and documented roles, one "name<TAB>model/effort" per line.
configured=''
if [ -d "$repo_root/.claude/agents" ]; then
    for path in "$repo_root"/.claude/agents/*.md; do
        [ -f "$path" ] || continue
        file=$(basename "$path")
        if ! front=$(frontmatter "$path"); then fail "Claude profile $file has no frontmatter."; continue; fi
        name=$(printf '%s\n' "$front" | field_value name)
        if [ -z "$name" ]; then fail "Claude profile $file has no name."; continue; fi
        [ -n "$(printf '%s\n' "$front" | field_value tools)" ] || fail "Claude profile $file has no 'tools' allowlist."
        printf '%s\n' "$front" | field_value disallowedTools | grep -ciw Agent >/dev/null || fail "Claude profile $file does not disallow the Agent tool."
        configured="$configured$name"$'\t'"$(printf '%s\n' "$front" | field_value model)/$(printf '%s\n' "$front" | field_value effort)"$'\n'
    done
else
    fail 'Missing directory: .claude/agents'
fi
if [ "$settings_valid" = 1 ]; then
    configured="$configured(primary)"$'\t'"$(jq -r '"\(.model // "")/\(.effortLevel // "")"' "$repo_root/$settings")"$'\n'
fi

if [ ! -f "$repo_root/docs/usage.md" ]; then
    fail 'Missing docs/usage.md.'
else
    documented=$(tr -d '\r' <"$repo_root/docs/usage.md" | sed -nE \
        -e 's/^\|[^|]+\|[[:space:]]*`(project-[a-z-]+)`:[[:space:]]*([[:alnum:]_]+),[[:space:]]*([[:alnum:]_]+)[[:space:]]*\|[[:space:]]*$/\1 \2\/\3/p' \
        -e 's/^\|[^|]+\|[[:space:]]*[[:alnum:]_]+ \(`([[:alnum:]_]+)`\),[[:space:]]*([[:alnum:]_]+)[[:space:]]*\|[[:space:]]*$/(primary) \1\/\2/p' |
        awk '{ print $1 "\t" tolower($2) }')
    [ -n "$documented" ] || fail 'docs/usage.md has no parsable Claude Code role table.'
    setting_of() { printf '%s\n' "$1" | awk -F '\t' -v role="$2" '$1 == role { value = $2 } END { print value }'; }
    while IFS=$'\t' read -r role have; do
        [ -n "$role" ] || continue
        want=$(setting_of "$documented" "$role")
        if [ -z "$want" ]; then
            fail "Claude Code role '$role' is configured but missing from the docs/usage.md table."
        elif [ "$want" != "$(printf '%s' "$have" | tr '[:upper:]' '[:lower:]')" ]; then
            fail "Claude Code role '$role': docs/usage.md says $want but the configuration is $have."
        fi
    done <<<"$configured"
    while IFS=$'\t' read -r role _; do
        [ -n "$role" ] || continue
        [ -n "$(setting_of "$configured" "$role")" ] || fail "Claude Code role '$role' is in the docs/usage.md table but has no configuration."
    done <<<"$documented"
fi

# The shared delegation rule; keep its key sentences in place.
check_text delegation 'delegation rule sentence'

if [ "$failure_count" -gt 0 ]; then
    echo "Plugin validation FAILED ($failure_count problem(s)):"
    printf '%s' "$failures"
    exit 1
fi
echo "Plugin validation passed: $plugin_name $version, skills [$found_skills]."
