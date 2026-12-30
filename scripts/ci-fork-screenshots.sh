#!/bin/bash
# Usage: scripts/ci-fork-screenshots.sh <folder with the downloaded example-screenshot-* artifacts>
#
# Posts the example screenshots of a fork's pull request (.github/workflows/fork-screenshots.yml). In the iOS run a
# fork's token is read-only, so `Example screenshots` cannot comment; this runs afterwards from the default branch with
# a write token. The folder is untrusted: only regular .png files with a plain name, at most 5 MB each and 50 in all,
# are passed on to scripts/ci-publish-screenshots.sh, which commits them and writes or updates the one comment.
# Needs SCREENSHOT_TOKEN, GH_TOKEN, GITHUB_REPOSITORY, GITHUB_SERVER_URL, GITHUB_STEP_SUMMARY and, from the finished iOS
# run, SOURCE_RUN_ID, HEAD_OWNER, HEAD_BRANCH, HEAD_SHA.
# Exit 0 also when there is nothing to post (no screenshot, or no open pull request with that head any more).
set -euo pipefail
SOURCE=${1:?usage: scripts/ci-fork-screenshots.sh <folder>}
: "${SOURCE_RUN_ID:?}" "${HEAD_OWNER:?}" "${HEAD_BRANCH:?}" "${HEAD_SHA:?}"

CLEAN=$(mktemp -d)
trap 'rm -rf "$CLEAN"' EXIT
count=0
while IFS= read -r -d '' path; do
  name=${path##*/}
  # The name goes into the comment's HTML and URLs.
  [[ $name =~ ^[A-Za-z0-9_-][A-Za-z0-9._-]*\.png$ ]] || { echo "skipped a file with an unsafe name" >&2; continue; }
  [[ $count -lt 50 ]] || break
  cp "$path" "$CLEAN/$name"
  count=$((count + 1))
done < <(find "$SOURCE" -maxdepth 3 -type f -name '*.png' -size +0 -size -5121k -print0 2>/dev/null)
if [[ $count -eq 0 ]]; then echo "No screenshot to post."; exit 0; fi

# workflow_run.pull_requests is empty for a fork, so find the open pull request by its head branch and commit.
number=$(gh api -X GET "repos/$GITHUB_REPOSITORY/pulls" -f state=open -f head="$HEAD_OWNER:$HEAD_BRANCH" \
  --jq '.[] | select(.head.sha == env.HEAD_SHA) | .number')
number=${number%%$'\n'*}
if [[ -z "$number" ]]; then echo "No open pull request has head $HEAD_SHA; nothing to post."; exit 0; fi

# The comment links the iOS run, which holds the artifacts, not this one.
PR_NUMBER=$number GITHUB_RUN_ID=$SOURCE_RUN_ID bash "$(dirname "$0")/ci-publish-screenshots.sh" "$CLEAN"
