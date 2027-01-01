#!/usr/bin/env bash
# Usage: bash scripts/test-conflict-gate.sh
# Tests scripts/conflict-gate.sh on a throwaway repository: clean merge, conflict, and two failures that are not
# conflicts (missing base, untracked file in the way). Exit codes: 0 all pass, 1 a case failed.
set -euo pipefail
SCRIPT="$(cd "$(dirname "$0")" && pwd)/conflict-gate.sh"
DIR="$(mktemp -d)"
trap 'rm -rf "$DIR"' EXIT
cd "$DIR"
git init -q .
git config user.email test@example.com
git config user.name test
commit() { git add -A; git commit -q -m "$1"; }
printf 'a\n' > a.txt; commit base
git branch -q start
git checkout -q -b clean start; printf 'n\n' > new.txt; commit clean
git checkout -q -b conflict start; printf 'theirs\n' > a.txt; commit theirs
git checkout -q -b ours start; printf 'ours\n' > a.txt; commit ours
for b in clean conflict; do git update-ref "refs/remotes/origin/$b" "$b"; done

fail=0
expect() { # expect <label> <base> <exit code> <text the output must have> <text it must not have, or empty>
  local label="$1" base="$2" want="$3" has="$4" hasnot="$5" got=0 out
  out="$(bash "$SCRIPT" "$base" 2>&1)" || got=$?
  git merge --abort 2> /dev/null || true
  if [[ "$got" = "$want" && "$out" == *"$has"* && ( -z "$hasnot" || "$out" != *"$hasnot"* ) ]]; then
    echo "ok   $label -> $got"
  else
    echo "FAIL $label -> $got (expected $want)"; echo "$out"; fail=1
  fi
}
expect "clean merge" clean 0 "" "::error::"
expect "conflict lists the file" conflict 1 $'Resolve the merge conflicts; no CI job runs until then.\na.txt' ""
expect "missing base is not a conflict" nosuch 1 "failed (exit 1), with no conflicting file" "Resolve the merge conflicts"
printf 'mine\n' > new.txt
expect "untracked file in the way keeps git's exit code" clean 2 "failed (exit 2), with no conflicting file" "Resolve the merge conflicts"
exit "$fail"
