#!/usr/bin/env bash
# Usage: scripts/cyltabbarcontroller-checkout.sh
#
# Checks out the CYLTabBarController commit the Cartfile pins into Carthage/Checkouts/CYLTabBarController (Carthage's
# layout) and prints that folder. Used by scripts/cyltabbarcontroller-xcframework.sh (the framework the Xcode project
# and Tests/run-tests.rb link) and scripts/pod-lint.sh (`pod lib lint --include-podspecs`).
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
clone() {
  # A failed clone can leave a partial folder, which would stop the next attempt.
  rm -rf "$CHECKOUT"
  git clone --quiet --filter=blob:none --no-checkout -c core.longpaths=true "$URL" "$CHECKOUT"
}
if [[ ! -d "$CHECKOUT/.git" ]]; then
  retry clone
fi
# Windows: CYLTabBarController has paths longer than 260 characters (the mini program and HarmonyOS folders); without
# long paths, checkout and `git show <sha>:<path>` fail with "Filename too long". No effect elsewhere.
git -C "$CHECKOUT" config core.longpaths true
git -C "$CHECKOUT" cat-file -e "$SHA^{commit}" 2>/dev/null || retry git -C "$CHECKOUT" fetch --quiet origin "$SHA"
# The clone has no file contents (--filter=blob:none): the checkout downloads them, so it uses the network too.
retry git -C "$CHECKOUT" checkout --quiet --force "$SHA"
ABSOLUTE="$PWD/$CHECKOUT"
if command -v cygpath >/dev/null 2>&1; then ABSOLUTE=$(cygpath -m "$ABSOLUTE"); fi
echo "$ABSOLUTE"
