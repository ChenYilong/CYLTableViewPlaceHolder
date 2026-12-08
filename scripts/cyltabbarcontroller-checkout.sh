#!/usr/bin/env bash
# Usage: scripts/cyltabbarcontroller-checkout.sh [--full]
#
# Checks out the CYLTabBarController commit the Cartfile pins into Carthage/Checkouts/CYLTabBarController (Carthage's
# layout) and prints that folder. It is only for sources the SwiftPM mirror does not carry: the Android example library
# (android/settings.gradle.kts), the mini program and HarmonyOS copies, the example animations. iOS code depends on the
# slim mirror CYLTabBarController-Swift through Package.swift, never on this checkout (docs/instructions/code.md,
# "Depend on the -Swift mirrors"; CYLTabBarController issue #826).
# Fast by default: it fetches only the pinned commit (depth 1, no history; the full repository is about 290 MB) without
# file contents, and checks out everything except docs/ and assets/ (screenshots), so file contents come in one batch.
# --full checks out every file (scripts/cyltabbarcontroller-xcframework.sh and scripts/pod-lint.sh need the Xcode project
# and the podspecs). An existing checkout is reused as it is. A local clone that has the pin is used before the network:
# CYL_TABBARCONTROLLER_LOCAL=<path>, else ../CYLTabBarController next to this repository.
# CYL_TABBARCONTROLLER_URL overrides the repository. The last line is the absolute path; with Git Bash on Windows it is
# the mixed form `C:/...` (`cygpath -m`: bash and Java, so Gradle, both accept it; `/c/...` is invisible to Java).
set -euo pipefail
cd "$(dirname "$0")/.."
URL="${CYL_TABBARCONTROLLER_URL:-https://github.com/ChenYilong/CYLTabBarController.git}"
SHA=$(sed -nE 's/^github "ChenYilong\/CYLTabBarController" "([0-9a-f]{40})".*/\1/p' Cartfile)
[[ -n "$SHA" ]] || { echo "error: Cartfile pins no CYLTabBarController commit" >&2; exit 1; }
CHECKOUT=Carthage/Checkouts/CYLTabBarController
# A request to GitHub can fail on a runner ("could not read Username for 'https://github.com'"): every step that uses the
# network runs up to 4 times. Messages go to stderr; stdout is only the path printed at the end.
retry() {
  local attempt
  for attempt in 1 2 3 4; do
    "$@" >&2 && return 0
    [[ "$attempt" -lt 4 ]] || break
    echo "git failed (attempt $attempt), retrying" >&2
    sleep $((attempt * 15))
  done
  echo "error: could not get CYLTabBarController from $URL" >&2
  return 1
}
FULL=false
[[ "${1:-}" == "--full" ]] && FULL=true
if [[ ! -d "$CHECKOUT/.git" ]]; then
  rm -rf "$CHECKOUT"
  git init --quiet "$CHECKOUT"
  git -C "$CHECKOUT" remote add origin "$URL"
  # Only a new checkout becomes sparse: one made by an older version of this script, or by hand, keeps all its files.
  [[ "$FULL" == true ]] || git -C "$CHECKOUT" sparse-checkout set --no-cone '/*' '!/docs/' '!/assets/'
fi
if [[ "$FULL" == true ]] && [[ "$(git -C "$CHECKOUT" config --bool core.sparseCheckout || true)" == true ]]; then
  git -C "$CHECKOUT" sparse-checkout disable
fi
# Windows: CYLTabBarController has paths longer than 260 characters (the mini program and HarmonyOS folders); without
# long paths, checkout and `git show <sha>:<path>` fail with "Filename too long". No effect elsewhere.
git -C "$CHECKOUT" config core.longpaths true
# Local copy first: on a shared machine several sessions fetch this repository at once and one fetch took more than ten
# minutes (2026-12-09). A local clone that has the pin (CYL_TABBARCONTROLLER_LOCAL, else a sibling ../CYLTabBarController
# of this repository) gives the commit and every file from disk. allowAnySHA1InWant: the pin need not be a branch tip.
if ! git -C "$CHECKOUT" cat-file -e "$SHA^{commit}" 2>/dev/null; then
  for local in "${CYL_TABBARCONTROLLER_LOCAL:-}" ../CYLTabBarController; do
    if [[ -z "$local" ]] || ! git -C "$local" cat-file -e "$SHA^{commit}" 2>/dev/null; then continue; fi
    LOCAL=$(cd "$local" && pwd)
    git -C "$CHECKOUT" -c uploadpack.allowAnySHA1InWant=true fetch --quiet --depth 1 "$LOCAL" "$SHA" >&2 &&
      echo "CYLTabBarController $SHA from the local clone $LOCAL" >&2 && break
  done
fi
# GitHub serves a commit by its SHA, so a depth-1 fetch of the pin replaces a clone of the whole history.
git -C "$CHECKOUT" cat-file -e "$SHA^{commit}" 2>/dev/null ||
  retry git -C "$CHECKOUT" fetch --quiet --depth 1 --filter=blob:none origin "$SHA"
# After a network fetch there are no file contents (--filter=blob:none): the checkout downloads them in one batch.
retry git -C "$CHECKOUT" checkout --quiet --force "$SHA"
ABSOLUTE="$PWD/$CHECKOUT"
if command -v cygpath >/dev/null 2>&1; then ABSOLUTE=$(cygpath -m "$ABSOLUTE"); fi
echo "$ABSOLUTE"
