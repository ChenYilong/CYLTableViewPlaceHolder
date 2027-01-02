#!/usr/bin/env bash
# Usage: bash scripts/test-ci-publish-screenshots.sh   (SCRIPT_UNDER_TEST=<file> tests another copy of the script)
# Tests scripts/ci-publish-screenshots.sh against a throwaway local bare repository: no GitHub, no token, no real gh.
# A partial run (FULL_RUN=false, the value ios.yml sends, or unset) keeps the other pictures, FULL_RUN=true replaces the folder,
# a failed copy pushes nothing and exits 1,
# and the pull request comment links the folder at the image commit. Exit codes: 0 all pass, 1 a case failed.
set -euo pipefail
if (( BASH_VERSINFO[0] < 4 )); then echo "FAIL: needs bash 4 or later (mapfile), this is $BASH" >&2; exit 1; fi
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="${SCRIPT_UNDER_TEST:-$ROOT/scripts/ci-publish-screenshots.sh}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
BRANCH=ci-screenshots-CYLTableViewPlaceHolder
BARE="$WORK/image.git"
SUMMARY="$WORK/summary.md"
GH_CALLS="$WORK/gh-calls.txt"
STUBS="$WORK/stubs"
fails=0
rc=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; fails=$((fails + 1)); }
check() { # check <label> <got> <want>
  if [[ "$2" == "$3" ]]; then ok "$1"; else bad "$1: got [$2] want [$3]"; fi
}

# gh stub: records its arguments; the script calls gh only for a pull request comment.
mkdir -p "$STUBS"
cat > "$STUBS/gh" <<'STUB'
#!/bin/sh
printf '%s\n' "$@" >> "$GH_CALLS"
STUB
chmod +x "$STUBS/gh"

# The image repository is a local bare repository. The URL is rewritten to it and only file transport is allowed,
# so a broken rewrite fails at once instead of reaching GitHub.
git init -q --bare "$BARE"
git init -q "$WORK/seed"
echo seed > "$WORK/seed/README.md"
git -C "$WORK/seed" add README.md
git -C "$WORK/seed" -c user.name=test -c user.email=test@example.com commit -qm seed
git -C "$WORK/seed" push -q "$BARE" HEAD:refs/heads/main
rewrite_refs=$(env GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.$BARE.insteadOf" \
  GIT_CONFIG_VALUE_0="https://github.com/ChenYilong/ChenYilong.git" GIT_ALLOW_PROTOCOL=file GIT_TERMINAL_PROMPT=0 \
  git ls-remote https://github.com/ChenYilong/ChenYilong.git | grep -c 'refs/heads/main' || true)
if [[ "$rewrite_refs" != 1 ]]; then echo "FAIL: the URL rewrite does not reach the local repository" >&2; exit 1; fi

# set_of <name> <file=bytes>...: a source folder of PNG files (the script publishes every PNG under it); prints its path.
set_of() {
  local dir="$WORK/src-$1" pair
  shift
  rm -rf "$dir"
  mkdir -p "$dir"
  for pair in "$@"; do printf '%s' "${pair#*=}" > "$dir/${pair%%=*}.png"; done
  echo "$dir"
}
# run_publish <source folder> [VAR=value ...]: runs the script in the job's environment; sets rc, out.txt and the summary.
run_publish() {
  local source="$1"
  shift
  rc=0
  : > "$SUMMARY"
  env -u PR_NUMBER -u HEAD_SHA -u GITHUB_SHA -u GH_TOKEN -u FULL_RUN PATH="$STUBS:$PATH" \
    GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.$BARE.insteadOf" GIT_CONFIG_VALUE_0="https://github.com/ChenYilong/ChenYilong.git" \
    GIT_ALLOW_PROTOCOL=file GIT_TERMINAL_PROMPT=0 GH_CALLS="$GH_CALLS" \
    GITHUB_SERVER_URL=https://github.com GITHUB_REPOSITORY=ChenYilong/CYLTableViewPlaceHolder GITHUB_RUN_ID=1 \
    GITHUB_REF_NAME=test GITHUB_STEP_SUMMARY="$SUMMARY" SCREENSHOT_TOKEN=test-token TMPDIR="$WORK" \
    "$@" "$BASH" "$SCRIPT" "$source" > "$WORK/out.txt" 2>&1 || rc=$?
}
head_of() { git --git-dir="$BARE" rev-parse -q --verify "refs/heads/$BRANCH" 2>/dev/null || echo none; }
files_on_branch() { git --git-dir="$BARE" ls-tree -r --name-only "refs/heads/$BRANCH" | sort | tr '\n' ' '; }
picture() { git --git-dir="$BARE" show "refs/heads/$BRANCH:test/$1"; }

# Case 1: a complete run publishes A, B and D.
run_publish "$(set_of full1 A=full1-A B=full1-B D=full1-D)" FULL_RUN=true
check "complete run exits 0" "$rc" 0
check "complete run publishes A, B and D" "$(files_on_branch)" "README.md test/A.png test/B.png test/D.png "

# Case 2: a later complete run without D removes D: the pictures of removed screens go.
run_publish "$(set_of full2 A=full2-A B=full2-B)" FULL_RUN=true
check "second complete run exits 0" "$rc" 0
check "complete run removes D" "$(files_on_branch)" "README.md test/A.png test/B.png "

# Case 3: a partial run (FULL_RUN=false, as ios.yml sends it) with A only replaces A and keeps B. A script that
# empties the folder on any non-empty FULL_RUN fails here: the folder loses B.
run_publish "$(set_of partial A=partial-A)" FULL_RUN=false
check "partial run exits 0" "$rc" 0
check "partial run keeps B" "$(files_on_branch)" "README.md test/A.png test/B.png "
check "partial run replaces A" "$(picture A.png)" "partial-A"
check "partial run keeps B's bytes" "$(picture B.png)" "full2-B"

# Case 3b: FULL_RUN unset (the script's default) is a partial run too and keeps B. ios.yml always sets the variable, so
# this guards the default only: a default of true, or a script that empties on an unset variable, fails here.
run_publish "$(set_of unset A=unset-A)"
check "unset FULL_RUN exits 0" "$rc" 0
check "unset FULL_RUN keeps B" "$(files_on_branch)" "README.md test/A.png test/B.png "
check "unset FULL_RUN replaces A" "$(picture A.png)" "unset-A"

# Case 4: a picture that cannot be copied (a dangling link) exits 1 and pushes nothing.
before=$(head_of)
broken=$(set_of broken A=newer-A)
ln -s "$WORK/missing-target.png" "$broken/broken.png"
run_publish "$broken"
check "failed copy exits 1" "$rc" 1
check "failed copy pushes nothing" "$(head_of)" "$before"
check "failed copy reports the push error" "$(grep -c 'Could not push' "$WORK/out.txt" || true)" "1"

# Case 5: a partial pull request run links the folder at the image commit and says it keeps earlier pictures.
: > "$GH_CALLS"
run_publish "$(set_of pr A=pr-A)" FULL_RUN=false PR_NUMBER=999 HEAD_SHA=0123456789abcdef0123456789abcdef01234567
check "pull request run exits 0" "$rc" 0
link="https://github.com/ChenYilong/ChenYilong/tree/$(head_of)/pr-999"
check "comment links the folder at the image commit" "$(grep -c -F "$link" "$GH_CALLS" || true)" "1"
check "summary links the folder at the image commit" "$(grep -c -F "$link" "$SUMMARY" || true)" "1"
check "partial run says it keeps earlier pictures" "$(grep -c -F 'It also keeps pictures of earlier runs' "$SUMMARY" || true)" "1"

# Case 6: a complete pull request run makes no such claim and still links the folder.
: > "$GH_CALLS"
run_publish "$(set_of pr-full A=pr-A B=pr-B)" FULL_RUN=true PR_NUMBER=999 HEAD_SHA=0123456789abcdef0123456789abcdef01234567
check "complete pull request run exits 0" "$rc" 0
check "complete run does not say it keeps pictures" "$(grep -c -F 'It also keeps' "$SUMMARY" || true)" "0"
check "complete run links the folder" "$(grep -c -F "tree/$(head_of)/pr-999" "$SUMMARY" || true)" "1"

if (( fails > 0 )); then echo "$fails case(s) failed"; exit 1; fi
echo "all screenshot publish cases passed"
