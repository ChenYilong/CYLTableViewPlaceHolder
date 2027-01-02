#!/bin/bash
# Usage: scripts/ci-publish-screenshots.sh <folder with <scheme>.png files>
#
# Makes the example screenshots visible without downloading artifacts (instructions.md, "CI example screenshots"):
# commits them to the `ci-screenshots-CYLTableViewPlaceHolder` branch of the image repository ChenYilong/ChenYilong under
# <pr-N or branch name>/, then shows them inline in the job summary and in one pull request comment that is updated in
# place. The run replaces the files of the same names. With FULL_RUN=true (a complete run: every demo succeeded) the folder
# is emptied first, so the pictures of removed screens go; otherwise the folder's other pictures stay, so a partial run
# keeps the pictures of earlier runs. The comment links the folder at this commit, which shows every kept picture.
# SCREENSHOT_TOKEN (the secret SWIFT_MIRROR_TOKEN) pushes there; git gets it through GIT_ASKPASS, never in a URL or an
# argument. Without it (a fork's or Dependabot's pull_request run) only the artifacts are linked; with it, a rejected push fails.
# Needs GH_TOKEN (the comment), GITHUB_REPOSITORY, GITHUB_RUN_ID, GITHUB_SERVER_URL, GITHUB_STEP_SUMMARY;
# SCREENSHOT_TOKEN to publish; PR_NUMBER and HEAD_SHA for pull requests; FULL_RUN=true for a complete run.
# Needs bash 4 or later (mapfile): on macOS run it with Homebrew's bash, not /bin/bash 3.2.
set -euo pipefail
SOURCE=$(cd "${1:?usage: scripts/ci-publish-screenshots.sh <folder>}" && pwd)
IMAGE_REPO=ChenYilong/ChenYilong
BRANCH=ci-screenshots-CYLTableViewPlaceHolder
MARKER="<!-- cyl-example-screenshots -->"
RUN_URL="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
if [[ -n "${PR_NUMBER:-}" ]]; then FOLDER="pr-$PR_NUMBER"; else FOLDER="${GITHUB_REF_NAME:-manual}"; fi
FOLDER=${FOLDER//\//-}
# The pull request's head commit; GITHUB_SHA is the temporary merge commit on pull_request runs.
HEAD=${HEAD_SHA:-${GITHUB_SHA:-unknown}}

# An artifact that also holds logs keeps its PNGs one folder down (screenshots/<scheme>.png), so search a few levels.
mapfile -t SHOT_PATHS < <(find "$SOURCE" -maxdepth 3 -name "*.png" -size +0 | sort)
SHOTS=()
for path in "${SHOT_PATHS[@]}"; do SHOTS+=("$(basename "$path")"); done
echo "Found ${#SHOTS[@]} screenshot(s): ${SHOTS[*]:-none}"

publish() {
  local work attempt found askpass
  work=$(mktemp -d)
  askpass=$(mktemp)
  # git runs this helper for the user name and the password; the token stays in the environment.
  # shellcheck disable=SC2016 # the helper expands them when git runs it, not this script.
  printf '#!/bin/sh\ncase "$1" in Username*) echo x-access-token ;; *) printf "%%s\\n" "$SCREENSHOT_TOKEN" ;; esac\n' > "$askpass"
  chmod 700 "$askpass"
  export GIT_ASKPASS="$askpass" GIT_TERMINAL_PROMPT=0
  git -C "$work" init -q
  git -C "$work" config user.name "github-actions[bot]"
  git -C "$work" config user.email "41898282+github-actions[bot]@users.noreply.github.com"
  git -C "$work" remote add origin "https://github.com/$IMAGE_REPO.git"
  for attempt in 1 2 3 4; do
    # Only this branch, one commit: the image repository is large. Exit 2 of ls-remote means the branch does not exist yet.
    found=0
    git -C "$work" ls-remote --exit-code --heads origin "$BRANCH" >/dev/null || found=$?
    if [[ $found -eq 0 ]]; then
      git -C "$work" fetch -q --depth 1 origin "$BRANCH" || { sleep $((attempt * 2)); continue; }
      git -C "$work" checkout -q -B "$BRANCH" FETCH_HEAD
    elif [[ $found -ne 2 ]]; then
      sleep $((attempt * 2))
      continue
    else
      git -C "$work" checkout -q --orphan "$BRANCH"
      git -C "$work" rm -rq --cached . 2>/dev/null || true
      printf '# CI example screenshots of CYLTableViewPlaceHolder\n\nWritten by its scripts/ci-publish-screenshots.sh; one folder per pull request or branch.\n' \
        > "$work/README.md"
    fi
    # A complete run replaces the folder, so the pictures of removed screens go; a partial run keeps the others.
    if [[ "${FULL_RUN:-}" == true ]]; then rm -rf "${work:?}/$FOLDER"; fi
    mkdir -p "$work/$FOLDER"
    cp "${SHOT_PATHS[@]}" "$work/$FOLDER/" || return 1
    git -C "$work" add -A
    # stdout of publish is the commit hash only: "nothing to commit" goes to stderr, not into the image URLs.
    git -C "$work" commit -q -m "Screenshots of $FOLDER from run $GITHUB_RUN_ID" >&2 || true
    if git -C "$work" push -q origin "$BRANCH" 2>/dev/null; then
      git -C "$work" rev-parse HEAD
      return 0
    fi
    echo "Push attempt $attempt was rejected; retrying on the new branch head" >&2
    sleep $((attempt * 2))
  done
  return 1
}

SHA=""
if [[ ${#SHOTS[@]} -gt 0 && -z "${SCREENSHOT_TOKEN:-}" ]]; then
  echo "::notice::No screenshot token in this run; linking the artifacts only."
elif [[ ${#SHOTS[@]} -gt 0 ]]; then
  SHA=$(publish) || { echo "::error::Could not push the screenshots to $IMAGE_REPO, branch $BRANCH."; exit 1; }
fi

BODY="$MARKER"$'\n'"### Example screenshots"$'\n\n'
if [[ ${#SHOTS[@]} -eq 0 ]]; then
  BODY+="No screenshot was produced for commit ${HEAD:0:7}; see the Demo jobs of [this run]($RUN_URL)."$'\n'
elif [[ -z "$SHA" ]]; then
  BODY+="Screenshots: ${SHOTS[*]}. Download the \`example-screenshot-*\` artifacts from [this run]($RUN_URL)."$'\n'
else
  # The CVCM layout (CollectionViewClassifyMenu PR 121 comment): an HTML table, four screenshots per row, the scheme name
  # under each image. The links point at the image commit $SHA, so a later run cannot break them.
  BODY+="Commit [${HEAD:0:7}]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/commit/$HEAD), [run $GITHUB_RUN_ID]($RUN_URL)."$'\n\n'
  BODY+="<table>"$'\n'
  for i in "${!SHOTS[@]}"; do
    shot=${SHOTS[$i]}
    name=${shot%.png}
    if (( i % 4 == 0 )); then BODY+="<tr>"$'\n'; fi
    BODY+="<td><img src=\"https://raw.githubusercontent.com/$IMAGE_REPO/$SHA/$FOLDER/$shot\" width=\"180\" alt=\"$name\"><br>$name</td>"$'\n'
    if (( i % 4 == 3 || i == ${#SHOTS[@]} - 1 )); then BODY+="</tr>"$'\n'; fi
  done
  BODY+="</table>"$'\n\n'
  BODY+="Images: commit [${SHA:0:7}](https://github.com/$IMAGE_REPO/commit/$SHA) of $IMAGE_REPO. Full size: the \`example-screenshot-*\` artifacts of this run."$'\n'
  if [[ "${FULL_RUN:-}" == true ]]; then kept=""; else kept=" It also keeps pictures of earlier runs that this run did not produce."; fi
  BODY+="All pictures of this pull request: [folder](https://github.com/$IMAGE_REPO/tree/$SHA/$FOLDER).$kept"$'\n'
fi
printf '%s' "$BODY" >> "$GITHUB_STEP_SUMMARY"

# One comment per pull request, updated in place; skipped without a pull request or a pushed screenshot.
if [[ -n "${PR_NUMBER:-}" && -n "$SHA" ]]; then
  existing=$(gh api "repos/$GITHUB_REPOSITORY/issues/$PR_NUMBER/comments" --paginate \
    --jq ".[] | select(.body | startswith(\"$MARKER\")) | .id" | head -1) || existing=""
  if [[ -n "$existing" ]]; then
    gh api -X PATCH "repos/$GITHUB_REPOSITORY/issues/comments/$existing" -f body="$BODY" >/dev/null || echo "warning: could not update the comment" >&2
  else
    gh api "repos/$GITHUB_REPOSITORY/issues/$PR_NUMBER/comments" -f body="$BODY" >/dev/null || echo "warning: could not comment" >&2
  fi
fi
