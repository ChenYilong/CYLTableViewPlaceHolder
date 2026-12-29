#!/usr/bin/env bash
# Usage: bash scripts/codegraph-rebuild.sh [repo root]
#
# Full CodeGraph rebuild of the repository root and of every platform project folder, then a summary table.
# Argument: repo root; default: the owner's main checkout (DEFAULT_ROOT below).
# Folders: the root, plus each folder of <root>/* and <root>/CrossPlatform/* that has its own build file at its
# top level. Carthage/ and Pods/ (vendored code) and Examples/* (example apps, in the root index) are left out.
# A folder without an index gets `codegraph init -y` first; every folder gets `codegraph index` and `status`.
# A folder with parse failures in .h files containing @class gets {"extensions": {".h": "objc"}} in its
# codegraph.json (only when it has no codegraph.json) and one more rebuild.
# Exit codes: 0 every folder rebuilt (parse failures are only reported), non-zero on the first hard error.
# Never edits .gitignore and never runs `codegraph unlock`.
set -euo pipefail

DEFAULT_ROOT=/Volumes/obsidian/chenyilong/chenyilong/CYLTableViewPlaceHolder
ROOT=$(cd "${1:-$DEFAULT_ROOT}" && pwd)

has_build_file() {
    local dir="$1" f
    for f in "$dir"/Package.swift "$dir"/*.podspec "$dir"/*.xcodeproj "$dir"/Podfile "$dir"/build.gradle "$dir"/build.gradle.kts \
        "$dir"/settings.gradle "$dir"/settings.gradle.kts "$dir"/package.json "$dir"/pubspec.yaml "$dir"/oh-package.json5 \
        "$dir"/project.config.json "$dir"/CMakeLists.txt; do
        [[ -e "$f" ]] && return 0
    done
    return 1
}

# Prints one number from `codegraph status --json`: status_field <folder> <python expression on d>
status_field() {
    local folder="$1" expression="$2"
    codegraph status --json "$folder" | python3 -I -c "import json,sys; d=json.load(sys.stdin); print($expression)"
}

# Prints the indexed files that have errors, one path per line.
failed_files() {
    local folder="$1"
    python3 -I - "$folder/.codegraph/codegraph.db" <<'PY'
import pathlib, sqlite3, sys
db = sqlite3.connect(pathlib.Path(sys.argv[1]).as_uri() + "?mode=ro", uri=True)
for (path,) in db.execute("SELECT path FROM files WHERE errors IS NOT NULL AND errors NOT IN ('', '[]') ORDER BY path"):
    print(path)
PY
}

# True when a failed file is a .h header with @class (parsed as C without the mapping).
needs_objc_mapping() {
    local folder="$1" failed="$2" file
    while IFS= read -r file; do
        case "$file" in
        *.h) grep -q '@class' "$folder/$file" && return 0 ;;
        *) ;;
        esac
    done <<<"$failed"
    return 1
}

FOLDERS=("$ROOT")
for dir in "$ROOT"/* "$ROOT"/CrossPlatform/*; do
    [[ -d "$dir" ]] || continue
    case "${dir#"$ROOT"/}" in
    Carthage | Pods | Examples | CrossPlatform) continue ;;
    *) ;;
    esac
    if has_build_file "$dir"; then FOLDERS+=("$dir"); fi
done

ROWS=()
FAILURES=""
for dir in "${FOLDERS[@]}"; do
    name=${dir#"$ROOT"}
    name=${name#/}
    name=${name:-.}
    echo "=== $name"
    [[ -d "$dir/.codegraph" ]] || codegraph init -y "$dir"
    codegraph index "$dir"
    codegraph status "$dir"
    errors=$(status_field "$dir" "d['index']['filesWithParseErrors']")
    mapping=no
    [[ -f "$dir/codegraph.json" ]] && grep -q '"\.h"' "$dir/codegraph.json" && mapping="already there"
    if [[ "$errors" -gt 0 ]]; then
        failed=$(failed_files "$dir")
        if [[ ! -e "$dir/codegraph.json" ]] && needs_objc_mapping "$dir" "$failed"; then
            printf '{\n  "extensions": {\n    ".h": "objc"\n  }\n}\n' >"$dir/codegraph.json"
            mapping=added
            codegraph index "$dir"
            codegraph status "$dir"
            errors=$(status_field "$dir" "d['index']['filesWithParseErrors']")
        fi
    fi
    if [[ "$errors" -gt 0 ]]; then
        FAILURES+="$name:"$'\n'"$(failed_files "$dir")"$'\n'
    fi
    counts=$(status_field "$dir" "'%s | %s | %s' % (d['fileCount'], d['nodeCount'], d['edgeCount'])")
    ROWS+=("| $name | $counts | $errors | $mapping |")
done

echo
echo "| Folder | Files | Nodes | Edges | Parse failures | .h to objc mapping |"
echo "|:---|---:|---:|---:|---:|:---|"
printf '%s\n' ${ROWS[@]+"${ROWS[@]}"}
if [[ -n "$FAILURES" ]]; then
    echo
    echo "Files with parse failures:"
    printf '%s' "$FAILURES"
fi
