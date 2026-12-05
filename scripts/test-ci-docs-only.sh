#!/bin/bash
# Tests scripts/ci-docs-only.sh and scripts/ci-changes.sh on a throwaway repository with real commits.
# ci-docs-only.sh: documents only -> true; a workflow, a script, a source, a resource, a lock file, or a mix of documents and
# code -> false; empty, all-zero, unknown and equal before commits -> false.
# ci-changes.sh (GREEN_SHAS replaces the GitHub API): documents on top of a green run skip the CI; a red or missing run, code, a
# manual run and an unknown head run it; a merge is judged through every parent, every green commit is tried, and a head with the
# same files as a green commit needs no run.
# Run: bash scripts/test-ci-docs-only.sh
set -euo pipefail
SCRIPT="$(cd "$(dirname "$0")" && pwd)/ci-docs-only.sh"
DIR="$(mktemp -d)"
trap 'rm -rf "$DIR"' EXIT
cd "$DIR"
git init -q .
git config user.email test@example.com
git config user.name test
mkdir -p docs/sub assets .github/workflows scripts Sources/Core .agents/skills/x
printf 'a\n' > README.md; printf 'a\n' > LICENSE; printf 'a\n' > docs/a.md; printf 'a\n' > assets/readme.png
printf 'a\n' > .github/workflows/ci.yml; printf 'a\n' > scripts/run.sh; printf 'a\n' > Sources/Core/A.swift
git add -A; git commit -q -m base
BASE="$(git rev-parse HEAD)"
fail=0
expect() { # expect <label> <expected> <before> <head>
  local label="$1" want="$2" before="$3" head="$4"
  got="$(bash "$SCRIPT" "$before" "$head")"
  if [[ "$got" = "docs_only=$want" ]]; then echo "ok   $label -> $got"; else echo "FAIL $label -> $got (expected docs_only=$want)"; fail=1; fi
}
commit() { local message="$1"; git add -A; git commit -q -m "$message"; }

printf 'b\n' >> README.md; printf 'b\n' >> docs/a.md; printf 'b\n' > docs/sub/new.png; printf 'b\n' >> LICENSE
printf 'b\n' > assets/readme.png; printf 'b\n' > Notes.base; printf 'b\n' > .agents/skills/x/SKILL.md; printf 'b\n' > AGENTS.md; commit docs
DOCS="$(git rev-parse HEAD)"
expect "documents only (md, docs/, image under docs/ and assets/, LICENSE, .base, SKILL.md)" true "$BASE" "$DOCS"

printf 'b\n' >> .github/workflows/ci.yml; commit workflow
expect "workflow changed" false "$DOCS" "$(git rev-parse HEAD)"
printf 'b\n' >> scripts/run.sh; commit script
expect "script changed" false "$(git rev-parse HEAD~1)" "$(git rev-parse HEAD)"
printf 'b\n' >> Sources/Core/A.swift; commit source
expect "source changed" false "$(git rev-parse HEAD~1)" "$(git rev-parse HEAD)"
printf 'b\n' > Podfile.lock; commit lock
expect "lock file changed" false "$(git rev-parse HEAD~1)" "$(git rev-parse HEAD)"
printf 'b\n' >> README.md; printf 'b\n' >> scripts/run.sh; commit mixed
expect "documents and a script together" false "$(git rev-parse HEAD~1)" "$(git rev-parse HEAD)"
expect "a range with one code commit between documents" false "$BASE" "$(git rev-parse HEAD)"

HEAD_NOW="$(git rev-parse HEAD)"
expect "empty before" false "" "$HEAD_NOW"
expect "all-zero before" false "0000000000000000000000000000000000000000" "$HEAD_NOW"
expect "unknown before" false "1234567890123456789012345678901234567890" "$HEAD_NOW"
expect "equal before and head" false "$HEAD_NOW" "$HEAD_NOW"

# A rename of a script into docs/ still counts as code (git diff --no-renames lists the old path).
RN_BASE="$(git rev-parse HEAD)"
git mv scripts/run.sh docs/run.md; commit rename
expect "a script renamed into docs/" false "$RN_BASE" "$(git rev-parse HEAD)"

# scripts/ci-changes.sh on real commits; GREEN_SHAS replaces the GitHub API (commits with a successful run of the workflow).
mkdir -p scripts; cp "$(dirname "$SCRIPT")/ci-changes.sh" "$(dirname "$SCRIPT")/ci-docs-only.sh" scripts/
commit tools; TB="$(git rev-parse HEAD)"
decide() { # decide <label> <expected code> <env assignments...> (HEAD_SHA, BEFORE, BASE_SHA, GREEN_SHAS, GITHUB_EVENT_NAME)
  local label="$1" want="$2"; shift 2
  got="$(env "$@" bash scripts/ci-changes.sh ios.yml 2> /dev/null)"
  if [[ "$got" = "code=$want" ]]; then echo "ok   $label -> $got"; else echo "FAIL $label -> $got (expected code=$want)"; fail=1; fi
}
git checkout -q -b flow "$TB"
printf 'p\n' >> docs/a.md; commit d1; D1="$(git rev-parse HEAD)"
printf 'p\n' >> README.md; commit d2; D2="$(git rev-parse HEAD)"
printf 'p\n' >> Sources/Core/A.swift; commit c1; C1="$(git rev-parse HEAD)"
printf 'p\n' >> docs/a.md; commit d3; D3="$(git rev-parse HEAD)"
decide "documents on top of a green run" false HEAD_SHA="$D1" BEFORE="$TB" GREEN_SHAS="$TB"
decide "documents on top of documents on top of a green run" false HEAD_SHA="$D2" BEFORE="$D1" GREEN_SHAS="$TB"
decide "documents on top of a green documents-only run" false HEAD_SHA="$D2" BEFORE="$D1" GREEN_SHAS="$D1"
decide "documents on top of a cancelled or failed code run" true HEAD_SHA="$D3" BEFORE="$C1" GREEN_SHAS="$D2"
decide "a code change on top of a green run" true HEAD_SHA="$C1" BEFORE="$D2" GREEN_SHAS="$D2"
decide "no green run at all" true HEAD_SHA="$D1" BEFORE="$TB" GREEN_SHAS=""
decide "a pull request's first run, documents only, green base" false HEAD_SHA="$D2" BASE_SHA="$TB" GREEN_SHAS="$TB"
decide "a pull request's first run, documents only, base without a green run" true HEAD_SHA="$D2" BASE_SHA="$TB" GREEN_SHAS=""
decide "a manual run" true HEAD_SHA="$D1" BEFORE="$TB" GREEN_SHAS="$TB" GITHUB_EVENT_NAME=workflow_dispatch
decide "unknown head" true HEAD_SHA="1234567890123456789012345678901234567890" GREEN_SHAS="$TB"
# The nearest green commit differs in code, an older one does not (the code was changed and changed back): every green commit is
# tried, not only the nearest, and the same files as a green commit need no run.
git checkout -q -b revert "$TB"
printf 'r
' >> Sources/Core/A.swift; commit change-code; RC="$(git rev-parse HEAD)"
git revert --no-edit HEAD > /dev/null; RR="$(git rev-parse HEAD)"
printf 'r
' >> docs/a.md; commit revert-docs; RD="$(git rev-parse HEAD)"
decide "the nearest green commit has other code, an older green commit has the same code" false HEAD_SHA="$RD" GREEN_SHAS="$RC
$TB"
decide "a head with the same files as a green commit" false HEAD_SHA="$RR" GREEN_SHAS="$TB"
decide "the code was changed and the only green commit is the changed one" true HEAD_SHA="$RD" GREEN_SHAS="$RC"
decide "every green commit has other code" true HEAD_SHA="$C1" GREEN_SHAS="$TB
$D1"

# A pull request merged into the base, the merge's own run not green: the green run is on the second parent (first-parent walk missed it).
git checkout -q -b base2 "$TB"; git checkout -q -b pr2
printf 'q\n' >> Sources/Core/A.swift; commit pr-code; PRH="$(git rev-parse HEAD)"
git checkout -q base2; git merge -q --no-ff -m merge-same pr2; MSAME="$(git rev-parse HEAD)"
decide "a merge with the same files as its green pull request head" false HEAD_SHA="$MSAME" BEFORE="$TB" GREEN_SHAS="$PRH
$TB"
git reset -q --hard "$TB"; printf 'q\n' >> README.md; commit base-docs
git merge -q --no-ff -m merge-docs pr2; MDOCS="$(git rev-parse HEAD)"
git checkout -q -b pr3; printf 'q\n' >> docs/a.md; commit pr3-docs; PR3="$(git rev-parse HEAD)"
decide "documents on top of a merge without a run, green second parent" false HEAD_SHA="$PR3" BASE_SHA="$MDOCS" GREEN_SHAS="$PRH
$TB"
git checkout -q -b base3 "$TB"; printf 'q\n' > Sources/Core/B.swift; commit base-code
git merge -q --no-ff -m merge-code pr2; MCODE="$(git rev-parse HEAD)"
decide "a merge that adds base code to the green pull request head" true HEAD_SHA="$MCODE" GREEN_SHAS="$PRH
$TB"
exit "$fail"
