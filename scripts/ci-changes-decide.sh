#!/bin/bash
# Decides whether a push needs the CI jobs (owner, 2026-12-02), for the `changes` job of every workflow.
#   scripts/ci-changes-decide.sh <before commit or empty> <head commit> <file with the commits of green runs, one SHA per line>
# Prints `code=false` (no CI jobs needed) only when the nearest ancestor of the head that has a successful completed run of the
# workflow (the `before` commit is tried first, then at most 200 ancestors) differs from the head in documents only, per
# scripts/ci-docs-only.sh. Everything else prints `code=true`: no green ancestor, a code change since it, an unknown commit.
# A documents commit on top of a red, cancelled or still queued commit therefore finds the last green commit before it
# instead of running the full CI again, and it never turns a state green that had no green run.
set -euo pipefail
BEFORE="${1:-}"
HEAD_SHA="${2:-HEAD}"
GREEN_FILE="${3:?usage: ci-changes-decide.sh <before> <head> <green shas file>}"
here="$(cd "$(dirname "$0")" && pwd)"
if [ -n "$BEFORE" ] && [ "$BEFORE" != "0000000000000000000000000000000000000000" ]; then
  candidates="$(printf '%s\n' "$BEFORE"; git rev-list -n 200 "$HEAD_SHA" 2> /dev/null || true)"
else
  candidates="$(git rev-list -n 200 "$HEAD_SHA" 2> /dev/null || true)"
fi
while IFS= read -r commit; do
  [ -n "$commit" ] || continue
  full="$(git rev-parse --verify --quiet "$commit^{commit}" 2> /dev/null || true)"
  [ -n "$full" ] || continue
  if grep -qxF "$full" "$GREEN_FILE" 2> /dev/null; then
    if [ "$(bash "$here/ci-docs-only.sh" "$full" "$HEAD_SHA")" = "docs_only=true" ]; then
      echo "code=false"
    else
      echo "code=true"
    fi
    exit 0
  fi
done <<< "$candidates"
echo "code=true"
