#!/bin/bash
# Usage: scripts/sync-spm-mirror.sh [<branch>]     e.g. scripts/sync-spm-mirror.sh master
#
# Copies Package.swift, CYLTableViewPlaceHolder/, Tests/, Package.resolved and LICENSE of a PUSHED branch of this repository into the same-named
#      branch of the source mirror ChenYilong/CYLTableViewPlaceHolder-Swift (docs/Swift-Package-Support.md). A project that
#      depends on the mirror clones a few megabytes, not this whole repository (about 1.1 GB with its branches and pull request refs).
#      Ported from CollectionViewClassifyMenu's and CYLTabBarController's scripts/sync-spm-mirror.sh (2026-12-03, owner's order). Never forces a push; the
#      branch must already be on origin, so the mirror never holds a commit the source does not. Everything in the mirror is
#      replaced by the archive, and its README.md is written from scripts/spm-mirror-README.md. With CYL_SPM_MIRROR_TAG=<x.y.z>
#      the mirror commit is also tagged (a tag must not exist yet).
set -euo pipefail

BRANCH="${1:-$(git rev-parse --abbrev-ref HEAD)}"
MIRROR_URL="${CYL_SPM_MIRROR_URL:-https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git}"
TAG="${CYL_SPM_MIRROR_TAG:-}"
cd "$(dirname "$0")/.."
SRC="$PWD"
# HTTP/1.1 first (docs/instructions/git.md).
GIT=(git -c http.version=HTTP/1.1)

"${GIT[@]}" fetch -q origin "$BRANCH"
SHA="$(git rev-parse "origin/$BRANCH")"

WORK="$(mktemp -d "${TMPDIR:-/tmp}/cyl-spm-mirror.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/archive" "$WORK/mirror"
git archive "$SHA" Package.swift Package.resolved CYLTableViewPlaceHolder Tests LICENSE | tar -x -C "$WORK/archive"

if "${GIT[@]}" ls-remote --exit-code --heads "$MIRROR_URL" "$BRANCH" > /dev/null 2>&1; then
    "${GIT[@]}" clone -q --depth 1 --branch "$BRANCH" "$MIRROR_URL" "$WORK/mirror"
else
    "${GIT[@]}" clone -q "$MIRROR_URL" "$WORK/mirror" 2> /dev/null || git -C "$WORK/mirror" init -q
    git -C "$WORK/mirror" checkout -q -B "$BRANCH"
fi
# Replace everything but .git (no rsync needed).
find "$WORK/mirror" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -R "$WORK/archive/." "$WORK/mirror/"
sed -e "s|@SHA@|$SHA|g" -e "s|@BRANCH@|$BRANCH|g" "$SRC/scripts/spm-mirror-README.md" > "$WORK/mirror/README.md"
cd "$WORK/mirror"
git add -A
if git diff --cached --quiet; then
    echo "Mirror branch $BRANCH is already at $SHA."
else
    git commit -q -m "Sync from ChenYilong/CYLTableViewPlaceHolder@$SHA ($BRANCH)"
    git remote get-url origin > /dev/null 2>&1 || git remote add origin "$MIRROR_URL"
    "${GIT[@]}" push -q origin "HEAD:refs/heads/$BRANCH"
    echo "Mirror branch $BRANCH is now at $(git rev-parse --short HEAD) (source $SHA)."
fi
if [ -n "$TAG" ]; then
    if "${GIT[@]}" ls-remote --exit-code --tags origin "refs/tags/$TAG" > /dev/null 2>&1; then
        echo "error: the mirror already has tag $TAG" >&2
        exit 1
    fi
    git tag "$TAG"
    "${GIT[@]}" push -q origin "refs/tags/$TAG"
    echo "Mirror tag $TAG is at $(git rev-parse --short HEAD)."
fi
