#!/usr/bin/env bash
# Usage: bash scripts/conflict-gate.sh <base branch>
# Merge conflict gate (docs/instructions/ci.md, "Merge conflict gate"): merges origin/<base branch> into the checked-out
# head without committing, so run it on a throwaway checkout (the CI job). A conflict is reported only when a file is
# unmerged; any other failure of git merge keeps git's exit code and message.
# Exit codes: 0 merges, 1 conflicting files (listed), otherwise git merge's own exit code.
set -uo pipefail
base="${1:?usage: bash scripts/conflict-gate.sh <base branch>}"
rc=0
git -c user.name=ci -c user.email=ci@localhost merge --no-commit --no-ff "origin/$base" || rc=$?
if [ "$rc" = 0 ]; then
  exit 0
fi
if [ -n "$(git diff --name-only --diff-filter=U)" ]; then
  echo "::error::Cannot merge $base into this pull request head. Resolve the merge conflicts; no CI job runs until then."
  git diff --name-only --diff-filter=U
  exit 1
fi
echo "::error::git merge of $base failed (exit $rc), with no conflicting file; see the git output above. No CI job runs."
exit "$rc"
