#!/bin/bash
# Usage: scripts/release-tag.sh <x.y.z>            check, then tag the SwiftPM mirror AND this repository
#        scripts/release-tag.sh --check <x.y.z>    exit 1 unless both repositories carry the tag for one source commit
#
# A release tag always goes on BOTH repositories (owner's rule, 2026-12-06): ChenYilong/CYLTableViewPlaceHolder and the
# SwiftPM mirror ChenYilong/CYLTableViewPlaceHolder-Swift. The mirror is tagged first, so this repository never has a tag
# that SwiftPM users cannot resolve. Start a release on a clean checkout of origin/master. The checks run on a copy of
# the committed files (git archive), as the mirror publishes them, so an untracked or ignored file cannot make them pass.
# Safe to run again after a failure: a tag that already names the right commit is kept; a tag on another commit stops the
# script. Nothing is ever forced. When the mirror has the tag and this repository does not, the rerun tags the commit the
# mirror's tag was made from, also after master has moved on (that commit must be on origin/master); when this repository has
# the tag and the mirror does not, it tags the mirror from the commit this repository's tag names, on the same condition.
# The tag push then starts .github/workflows/release.yml, which finds the mirror tag in place and checks the pair.
set -euo pipefail

MODE=release
if [[ "${1:-}" == "--check" ]]; then
  MODE=check
  shift
fi
TAG="${1:-}"
[[ "$TAG" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "usage: $0 [--check] <x.y.z>" >&2; exit 2; }
cd "$(dirname "$0")/.."
MIRROR_URL="${CYL_SPM_MIRROR_URL:-https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git}"
GIT=(git -c http.version=HTTP/1.1)
export GIT_TERMINAL_PROMPT=0

# The commit a remote tag names (peeled for an annotated tag), or nothing. A failed request stops the script.
remote_tag() {
  local refs
  refs=$("${GIT[@]}" ls-remote "$1" "refs/tags/$TAG" "refs/tags/$TAG^{}") || { echo "error: cannot read the tags of $1" >&2; exit 1; }
  printf '%s\n' "$refs" | awk 'NF {sha = $1} END {print sha}'
}

# The source commit the mirror's tag was synced from: sync-spm-mirror.sh writes it into the commit subject.
mirror_source() {
  local work
  work=$(mktemp -d "${TMPDIR:-/tmp}/cyl-release-tag.XXXXXX")
  "${GIT[@]}" clone -q --depth 1 --branch "$TAG" "$MIRROR_URL" "$work/mirror" 2>/dev/null || { rm -rf "$work"; return 1; }
  git -C "$work/mirror" log -1 --format=%s | sed -nE 's/^Sync from .*@([0-9a-f]{40}) .*/\1/p'
  rm -rf "$work"
}

# Both tags exist and the mirror's was made from the commit this repository's tag names.
check_pair() {
  local main mirror source
  main=$(remote_tag origin)
  mirror=$(remote_tag "$MIRROR_URL")
  [[ -n "$main" ]] || { echo "error: this repository has no tag $TAG" >&2; return 1; }
  [[ -n "$mirror" ]] || { echo "error: the SwiftPM mirror has no tag $TAG" >&2; return 1; }
  source=$(mirror_source) || { echo "error: cannot read the mirror's tag $TAG" >&2; return 1; }
  [[ "$source" == "$main" ]] || { echo "error: the mirror's tag $TAG was made from '$source', this repository's tag names $main" >&2; return 1; }
  echo "Tag $TAG: this repository $main, SwiftPM mirror $mirror."
}

if [[ "$MODE" == check ]]; then
  check_pair
  exit
fi

# The version floor (owner's rule, 2026-12-16): a release is never lower than CYLTabBarController master's s.version.
scripts/check-min-version.sh "$TAG" "release $TAG" || exit 1
[[ -z "$(git status --porcelain --untracked-files=no)" ]] || { echo "error: the checkout has uncommitted changes" >&2; exit 1; }
"${GIT[@]}" fetch -q origin master
MASTER=$(git rev-parse FETCH_HEAD)

# Look at both ends before writing anything.
MAIN_TAG=$(remote_tag origin)
MIRROR_TAG=$(remote_tag "$MIRROR_URL")
if [[ -n "$MIRROR_TAG" ]]; then
  # The mirror's tag records the commit it was made from: that commit is the release, wherever master is now.
  SHA=$(mirror_source) || { echo "error: cannot read the mirror's tag $TAG" >&2; exit 1; }
  { [[ "$SHA" =~ ^[0-9a-f]{40}$ ]] && git merge-base --is-ancestor "$SHA" "$MASTER" 2>/dev/null; } ||
    { echo "error: the mirror already has tag $TAG, made from '$SHA', which is not on origin/master" >&2; exit 1; }
elif [[ -n "$MAIN_TAG" ]]; then
  # This repository has the tag and the mirror does not (its job failed): the tagged commit is the release, wherever master is now.
  SHA=$MAIN_TAG
  git merge-base --is-ancestor "$SHA" "$MASTER" 2>/dev/null ||
    { echo "error: this repository already has tag $TAG on $SHA, which is not on origin/master" >&2; exit 1; }
else
  SHA=$(git rev-parse HEAD)
  [[ "$SHA" == "$MASTER" ]] || { echo "error: HEAD is not origin/master" >&2; exit 1; }
fi
[[ -z "$MAIN_TAG" || "$MAIN_TAG" == "$SHA" ]] || { echo "error: this repository already has tag $TAG on $MAIN_TAG" >&2; exit 1; }
LOCAL_TAG=$(git rev-parse -q --verify "refs/tags/$TAG^{commit}" || true)
[[ -z "$LOCAL_TAG" || "$LOCAL_TAG" == "$SHA" ]] || { echo "error: the local tag $TAG is on $LOCAL_TAG" >&2; exit 1; }

# Check what will be published: the committed files at SHA, never the working tree. The logs are copied back to build/.
VALIDATE=$(mktemp -d "${TMPDIR:-/tmp}/cyl-release-check.XXXXXX")
cleanup() {
  mkdir -p build
  cp "$VALIDATE"/build/*.log build/ 2>/dev/null || true
  rm -rf "$VALIDATE"
}
trap cleanup EXIT
git archive "$SHA" Package.swift Package.resolved CYLTableViewPlaceHolder Tests LICENSE CYLTableViewPlaceHolder.podspec scripts |
  tar -x -C "$VALIDATE"
"$VALIDATE/scripts/pod-lint.sh" check-tag "$TAG" || { echo "error: $TAG does not match s.version in the podspec of $SHA" >&2; exit 1; }
"$VALIDATE/scripts/ci-spm-build.sh"
"$VALIDATE/scripts/ci-spm-package-tests.sh"

if [[ -z "$MIRROR_TAG" ]]; then
  CYL_SPM_MIRROR_URL="$MIRROR_URL" CYL_SPM_SOURCE_SHA="$SHA" CYL_SPM_MIRROR_TAG="$TAG" scripts/sync-spm-mirror.sh master
fi
if [[ -z "$MAIN_TAG" ]]; then
  [[ -n "$LOCAL_TAG" ]] || git tag "$TAG" "$SHA"
  "${GIT[@]}" push -q origin "refs/tags/$TAG" || {
    echo "error: the mirror has tag $TAG but pushing it to this repository failed; run $0 $TAG again" >&2
    exit 1
  }
fi
check_pair
