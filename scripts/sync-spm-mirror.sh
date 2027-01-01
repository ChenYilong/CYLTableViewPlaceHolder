#!/bin/bash
# Usage: scripts/sync-spm-mirror.sh [<branch>]     e.g. scripts/sync-spm-mirror.sh master
#
# Copies Package.swift, CYLTableViewPlaceHolder/, Tests/, Package.resolved, LICENSE, .agents/skills/ and .claude-plugin/ (when the commit has them) of a PUSHED branch of this repository into the same-named
#      branch of the source mirror ChenYilong/CYLTableViewPlaceHolder-Swift (docs/Swift-Package-Support.md). A project that
#      depends on the mirror clones a few megabytes, not this whole repository (about 1.1 GB with its branches and pull request refs).
#      Ported from CollectionViewClassifyMenu's and CYLTabBarController's scripts/sync-spm-mirror.sh (2026-12-03, owner's order). Never forces a push; the
#      branch must already be on origin, so the mirror never holds a commit the source does not. Everything in the mirror is
#      replaced by the archive, and its README.md is written from scripts/spm-mirror-README.md. With CYL_SPM_MIRROR_TAG=<x.y.z>
#      the mirror commit is also tagged. When the mirror already has that tag, nothing is written: exit 0 if it was made from
#      the same source commit (a rerun, also after the mirror's branch has moved on), an error otherwise. A NEW tag on a commit that
#      is not ahead of the source the branch was last synced from only pushes the tag (on a commit of its own), never the branch.
set -euo pipefail

BRANCH="${1:-$(git rev-parse --abbrev-ref HEAD)}"
MIRROR_URL="${CYL_SPM_MIRROR_URL:-https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git}"
TAG="${CYL_SPM_MIRROR_TAG:-}"
cd "$(dirname "$0")/.."
SRC="$PWD"
# HTTP/1.1 first (docs/instructions/git.md).
GIT=(git -c http.version=HTTP/1.1)
# Mirror commands: with CYL_SPM_MIRROR_TOKEN (a fine-grained token with contents: write on the mirror only, the release
# workflow's secret SPM_MIRROR_TOKEN) the token goes into an Authorization header, never into a URL or the log.
MGIT=("${GIT[@]}")
if [[ -n "${CYL_SPM_MIRROR_TOKEN:-}" ]]; then
    MGIT+=(-c "http.extraheader=Authorization: Basic $(printf 'x-access-token:%s' "$CYL_SPM_MIRROR_TOKEN" | base64 | tr -d '\n')")
fi

# CYL_SPM_SOURCE_SHA: sync exactly this commit (the release workflow passes the tagged commit); otherwise the tip of origin/<branch>.
if [[ -n "${CYL_SPM_SOURCE_SHA:-}" ]]; then
    SHA="$(git rev-parse --verify "$CYL_SPM_SOURCE_SHA^{commit}")"
else
    "${GIT[@]}" fetch -q origin "$BRANCH"
    SHA="$(git rev-parse "origin/$BRANCH")"
fi

WORK="$(mktemp -d "${TMPDIR:-/tmp}/cyl-spm-mirror.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/archive" "$WORK/mirror"

# Look at the tag before writing the branch: syncing an already tagged, older commit would put the branch back.
if [[ -n "$TAG" ]]; then
    TAGS="$("${MGIT[@]}" ls-remote "$MIRROR_URL" "refs/tags/$TAG")" || { echo "error: cannot read the mirror's tags" >&2; exit 1; }
    if [[ -n "$TAGS" ]]; then
        "${MGIT[@]}" clone -q --depth 1 --branch "$TAG" "$MIRROR_URL" "$WORK/tagged" 2> /dev/null ||
            { echo "error: cannot read the mirror's tag $TAG" >&2; exit 1; }
        TAGGED="$(git -C "$WORK/tagged" log -1 --format=%s | sed -nE 's/^Sync from .*@([0-9a-f]{40}) .*/\1/p')"
        if [[ "$TAGGED" = "$SHA" ]]; then
            echo "Mirror tag $TAG was already made from $SHA; nothing written."
            exit 0
        fi
        echo "error: the mirror already has tag $TAG, made from '$TAGGED', not from $SHA" >&2
        exit 1
    fi
fi
# The agent skills and their Claude Code plugin manifests travel with the mirror (docs/instructions/learn-codebase/README.md, sections 9 and 10);
# a commit that predates them simply has neither.
PATHS=(Package.swift Package.resolved CYLTableViewPlaceHolder Tests LICENSE)
for extra in .agents/skills docs/instructions/skills .claude-plugin; do
    if git cat-file -e "$SHA:$extra" 2> /dev/null; then PATHS+=("$extra"); fi
done
git archive "$SHA" "${PATHS[@]}" | tar -x -C "$WORK/archive"
# Since 2026-12-28 the skills live in docs/instructions/skills and .agents/skills is a symlink to them. The mirror keeps the old
# layout with real files: its install commands and plugin.json name that path.
if [[ -d "$WORK/archive/docs/instructions/skills" ]]; then
    rm -rf "$WORK/archive/.agents/skills"
    mkdir -p "$WORK/archive/.agents"
    mv "$WORK/archive/docs/instructions/skills" "$WORK/archive/.agents/skills"
    rm -rf "$WORK/archive/docs"
    # plugin.json names the real folder in this repository; in the mirror the skills are at .agents/skills.
    PLUGIN="$WORK/archive/.claude-plugin/plugin.json"
    if [[ -f "$PLUGIN" ]]; then
        sed 's#"\./docs/instructions/skills/#"./.agents/skills/#' "$PLUGIN" > "$WORK/plugin.json"
        mv "$WORK/plugin.json" "$PLUGIN"
    fi
fi

if "${MGIT[@]}" ls-remote --exit-code --heads "$MIRROR_URL" "$BRANCH" > /dev/null 2>&1; then
    "${MGIT[@]}" clone -q --depth 1 --branch "$BRANCH" "$MIRROR_URL" "$WORK/mirror"
else
    "${MGIT[@]}" clone -q "$MIRROR_URL" "$WORK/mirror" 2> /dev/null || git -C "$WORK/mirror" init -q
    git -C "$WORK/mirror" checkout -q -B "$BRANCH"
fi
# A new tag on a commit that is not ahead of what the branch was last synced from (an older commit, or one unknown here) must not
# move the branch back: the tag then goes on its own commit, built on the branch head, and only the tag is pushed.
OLDER=0
if [[ -n "$TAG" ]]; then
    # An empty mirror has no commit to read: the first sync, nothing to protect.
    RECORDED="$( (git -C "$WORK/mirror" log -1 --format=%s 2> /dev/null || true) | sed -nE 's/^Sync from .*@([0-9a-f]{40}) .*/\1/p')"
    if [[ -z "$RECORDED" ]]; then
        ! git -C "$WORK/mirror" rev-parse -q --verify HEAD > /dev/null ||
            echo "warning: the mirror branch $BRANCH records no source commit; syncing it as usual" >&2
    elif [[ "$RECORDED" != "$SHA" ]] && ! git -C "$SRC" merge-base --is-ancestor "$RECORDED" "$SHA" 2> /dev/null; then
        OLDER=1
        echo "Mirror branch $BRANCH was synced from $RECORDED, which is not behind $SHA: the branch stays, only the tag is pushed."
    fi
fi
# Replace everything but .git (no rsync needed).
find "$WORK/mirror" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -R "$WORK/archive/." "$WORK/mirror/"
sed -e "s|@SHA@|$SHA|g" -e "s|@BRANCH@|$BRANCH|g" "$SRC/scripts/spm-mirror-README.md" > "$WORK/mirror/README.md"
cd "$WORK/mirror"
git add -A
if [[ "$OLDER" = 1 ]]; then
    # Allowed to be empty: the tag must name a commit that records this source.
    git commit -q --allow-empty -m "Sync from ChenYilong/CYLTableViewPlaceHolder@$SHA ($BRANCH)"
    git remote get-url origin > /dev/null 2>&1 || git remote add origin "$MIRROR_URL"
elif git diff --cached --quiet; then
    echo "Mirror branch $BRANCH is already at $SHA."
else
    git commit -q -m "Sync from ChenYilong/CYLTableViewPlaceHolder@$SHA ($BRANCH)"
    git remote get-url origin > /dev/null 2>&1 || git remote add origin "$MIRROR_URL"
    "${MGIT[@]}" push -q origin "HEAD:refs/heads/$BRANCH"
    echo "Mirror branch $BRANCH is now at $(git rev-parse --short HEAD) (source $SHA)."
fi
if [[ -n "$TAG" ]]; then
    git tag "$TAG"
    "${MGIT[@]}" push -q origin "refs/tags/$TAG"
    echo "Mirror tag $TAG is at $(git rev-parse --short HEAD)."
fi
