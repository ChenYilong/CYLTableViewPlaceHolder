#!/bin/bash
# Usage (in a workflow's `changes` job): scripts/ci-changes.sh <workflow file>
#   env: GH_TOKEN, GITHUB_REPOSITORY, HEAD_SHA (pull_request.head.sha || sha), BEFORE (github.event.before, optional),
#        BASE_SHA (github.event.pull_request.base.sha, empty on push)
# Prints `code=true` or `code=false` (append it to $GITHUB_OUTPUT).
#
# Decides whether the CI jobs run, as CYLDeallocBlockExecutor's `changes` job does (docs/instructions/ci.md,
#      "Documents-only pushes skip the CI jobs"): `code=false` only when every file changed since a reference commit is a
#      document (scripts/ci-docs-only.sh) and that reference has a successful completed run of the same workflow, so a
#      documents commit never turns a red or unknown state green. The reference is the nearest commit before the head, in
#      its first-parent history (the previous push `before` and a pull request's base included), whose run of this workflow
#      succeeded: several sessions push within minutes and macOS queues take hours, so the immediate `before`
#      rarely has a finished run. No such commit within the last REFERENCE_DEPTH commits, or code changed since it: CI runs.
set -uo pipefail

WORKFLOW="${1:?usage: scripts/ci-changes.sh <workflow file>}"
REFERENCE_DEPTH="${REFERENCE_DEPTH:-50}"
cd "$(dirname "$0")/.." || exit 1
# A manual run (workflow_dispatch) always runs the CI: someone asked for it.
if [ "${GITHUB_EVENT_NAME:-}" = "workflow_dispatch" ]; then
    echo "Run the CI jobs: true (manual run)" >&2
    echo "code=true"
    exit 0
fi
HEAD_SHA="$(git rev-parse "${HEAD_SHA:-HEAD}^{commit}" 2> /dev/null)" || { echo "Run the CI jobs: true (head not found)" >&2; echo "code=true"; exit 0; }

# Commits with a successful completed run of this workflow (the newest 100 such runs).
GREEN="$(gh api "repos/$GITHUB_REPOSITORY/actions/workflows/$WORKFLOW/runs?status=success&per_page=100" \
    --jq '.workflow_runs[].head_sha' 2> /dev/null | sort -u)"

# Candidates, nearest first: `before`, the pull request's base, then the head's first-parent history.
CANDIDATES="$( { for c in "${BEFORE:-}" "${BASE_SHA:-}"; do
        [ -n "$c" ] && git cat-file -e "$c^{commit}" 2> /dev/null && git merge-base --is-ancestor "$c" "$HEAD_SHA" 2> /dev/null && echo "$c"
    done
    git rev-list --first-parent --max-count="$REFERENCE_DEPTH" "$HEAD_SHA^" 2> /dev/null; } | awk '!seen[$0]++')"
if [ -n "${BASE_SHA:-}" ] && git cat-file -e "$BASE_SHA^{commit}" 2> /dev/null && ! git merge-base --is-ancestor "$BASE_SHA" "$HEAD_SHA" 2> /dev/null; then
    # The base moved on since the branch started: compare from the merge base, but require the base's own run to be green.
    MERGE_BASE="$(git merge-base "$BASE_SHA" "$HEAD_SHA" 2> /dev/null || true)"
else
    MERGE_BASE=""
fi

REF=""
if [ -n "$MERGE_BASE" ] && printf '%s\n' "$GREEN" | grep -qx "$BASE_SHA"; then
    REF="$MERGE_BASE"; RUN_SHA="$BASE_SHA"
else
    for c in $CANDIDATES; do
        if printf '%s\n' "$GREEN" | grep -qx "$c"; then REF="$c"; RUN_SHA="$c"; break; fi
    done
fi

CODE=true
if [ -z "$REF" ]; then
    REASON="no commit with a successful $WORKFLOW run among the last $REFERENCE_DEPTH"
elif [ "$(bash scripts/ci-docs-only.sh "$REF" "$HEAD_SHA")" = "docs_only=true" ]; then
    CODE=false
    REASON="documents only since $REF, whose $WORKFLOW run (on $RUN_SHA) succeeded"
else
    REASON="code changed since $REF, the nearest commit with a successful $WORKFLOW run"
fi
echo "Run the CI jobs: $CODE ($REASON; head $HEAD_SHA)" >&2
echo "code=$CODE"
