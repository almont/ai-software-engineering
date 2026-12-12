#!/usr/bin/env bash
# Behavior tests for validate-plugin.sh on macOS and Linux; test-validate-plugin.ps1 is the Windows
# version. Both run every row of plugin-test-cases.tsv: copy the files the validator reads into a
# temporary directory, apply one mutation, and check the exit code and message. The repository
# itself is never modified. Works with Bash 3.2 and with BSD or GNU tools.
set -uo pipefail
export LC_ALL=C
unset CDPATH

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
repo_root=$(cd "$script_dir/.." && pwd)
cases_file="$script_dir/plugin-test-cases.tsv"
tracked='plugins .claude-plugin .claude/agents .claude/settings.json CLAUDE.md README.md docs/usage.md docs/project-overview.md scripts/plugin-rules.tsv'

[ -r "$cases_file" ] || { echo "Cannot read $cases_file."; exit 1; }
cases=$(tr -d '\r' <"$cases_file" | grep -v -e '^#' -e '^[[:space:]]*$')
[ -n "$cases" ] || { echo "No cases in $cases_file."; exit 1; }
malformed=$(printf '%s\n' "$cases" | awk -F '\t' '
    { bad = NF != 7; for (i = 1; i <= NF; i++) if ($i == "") bad = 1; if (bad) print }')
[ -z "$malformed" ] || { printf 'Malformed case rows:\n%s\n' "$malformed"; exit 1; }
expected_count=$(printf '%s\n' "$cases" | awk 'END { print NR }')

work=$(mktemp -d "${TMPDIR:-/tmp}/validate-plugin-tests.XXXXXX") || exit 1
trap 'rm -rf "$work"' EXIT

# Replaces the first literal occurrence of $2 with $3; fails when it is absent.
replace_text() {
    OLD="$2" NEW="$3" awk '
        !done && (at = index($0, ENVIRON["OLD"])) {
            $0 = substr($0, 1, at - 1) ENVIRON["NEW"] substr($0, at + length(ENVIRON["OLD"]))
            done = 1
        }
        { print }
        END { exit done ? 0 : 1 }' "$1" >"$work/edited" && mv "$work/edited" "$1"
}

mutate() {
    local root=$1 action=$2 path="$1/$3" old=$4 new=$5
    case "$action" in
        none) ;;
        replace) replace_text "$path" "$old" "$new" ;;
        append) [ -f "$path" ] && printf '\n%s\n' "$new" >>"$path" ;;
        mkdir) mkdir "$path" ;;
        write) printf '%s\n' "$new" >"$path" ;;
        remove) [ -e "$path" ] && rm -r "$path" ;;
        custom)
            case "$new" in
                stale-readme-note)
                    replace_text "$path" "Version $(jq -r .version "$root/plugins/almont/.claude-plugin/plugin.json")" 'Version 0.0.1' ;;
                remove-usage-notes)
                    sed 's/^Version /Release /' "$path" >"$work/edited" && mv "$work/edited" "$path" ;;
                drop-deny-rules)
                    grep -v '^deny' "$path" >"$work/edited" && mv "$work/edited" "$path" ;;
                add-wrapped-link)
                    printf '\n[x](\n./missing.md)\n' >>"$path" ;;
                add-unknown-kind)
                    printf 'other\tCLAUDE.md\ttext\n' >>"$path" ;;
                *) return 1 ;;
            esac ;;
        *) return 1 ;;
    esac
}

run=0
failed=0
while IFS=$'\t' read -r name exit_code match action file old new; do
    run=$((run + 1))
    copy="$work/case-$run"
    mkdir -p "$copy/docs" "$copy/.claude" "$copy/scripts"
    for item in $tracked; do cp -R "$repo_root/$item" "$copy/$item" || exit 1; done
    if ! mutate "$copy" "$action" "$file" "$old" "$new"; then
        echo "FAIL  $name (mutation '$action' could not be applied to $file)"
        failed=$((failed + 1))
        continue
    fi
    output=$("$BASH" "$script_dir/validate-plugin.sh" "$copy" 2>&1)
    code=$?
    if [ "$code" -eq "$exit_code" ] && printf '%s\n' "$output" | grep -ciF -e "$match" >/dev/null; then
        echo "PASS  $name"
    else
        echo "FAIL  $name (exit $code, expected $exit_code, expected message '$match')"
        failed=$((failed + 1))
    fi
    rm -rf "$copy"
done <<<"$cases"

if [ "$run" -ne "$expected_count" ]; then
    echo "Ran $run of $expected_count case(s)."
    exit 1
fi
if [ "$failed" -gt 0 ]; then
    echo "$failed of $run case(s) failed."
    exit 1
fi
echo "All $run cases passed."
