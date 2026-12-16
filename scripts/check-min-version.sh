#!/bin/bash
# Usage: scripts/check-min-version.sh <version> [<label>]
#
# Release gate (owner's rule, 2026-12-16): the version of every release of this project, on every platform (iOS, Android,
# HarmonyOS, WeChat Mini Program, Flutter, React Native), must be greater than or equal to the version of CYLTabBarController
# on its master branch, that is s.version (line 3) of
#   https://github.com/ChenYilong/CYLTabBarController/blob/master/CYLTabBarController.podspec
# Example: master says s.version = "1.101.2", so a release of 1.0 is refused and the release must be 1.101.2 or higher.
# Exit 0: the version is allowed. Exit 1: it is lower, or the minimum could not be read. Never "unknown means allowed":
# a failed request, an empty answer or an unreadable line stops the release (docs/instructions/ci.md, "Release version floor").
# CYL_MIN_VERSION_FILE=<path> reads a local copy of the podspec instead of GitHub (tests, offline).
set -euo pipefail

VERSION="${1:-}"
LABEL="${2:-release}"
[[ "$VERSION" =~ ^[0-9]+(\.[0-9]+){1,2}$ ]] || { echo "usage: $0 <x.y[.z]> [<label>] (got '$VERSION')" >&2; exit 2; }

URL="https://raw.githubusercontent.com/ChenYilong/CYLTabBarController/master/CYLTabBarController.podspec"
read_podspec() {
  if [[ -n "${CYL_MIN_VERSION_FILE:-}" ]]; then
    cat "$CYL_MIN_VERSION_FILE"
    return
  fi
  local attempt
  for attempt in 1 2 3; do
    # The authenticated API first (docs/instructions/ci.md: no bare unauthenticated loops), the raw file as the fallback.
    if command -v gh > /dev/null 2>&1 &&
      gh api "repos/ChenYilong/CYLTabBarController/contents/CYLTabBarController.podspec?ref=master" -H "Accept: application/vnd.github.raw" 2> /dev/null; then
      return
    fi
    if curl -fsS --max-time 20 "$URL" 2> /dev/null; then
      return
    fi
    sleep $((attempt * 3))
  done
  return 1
}

PODSPEC="$(read_podspec)" || { echo "error: cannot read $URL; the version floor is unknown, so $LABEL $VERSION is not allowed" >&2; exit 1; }
MATCH="$(printf '%s\n' "$PODSPEC" | grep -n -m1 -E "^[[:space:]]*s\.version[[:space:]]*=[[:space:]]*[\"'][0-9]+(\.[0-9]+)+[\"']" || true)"
[[ -n "$MATCH" ]] || { echo "error: no s.version line in the CYLTabBarController podspec; the version floor is unknown, so $LABEL $VERSION is not allowed" >&2; exit 1; }
LINE="${MATCH%%:*}"
MIN="$(printf '%s\n' "$MATCH" | sed -E "s/^[0-9]+:.*[\"']([0-9]+(\.[0-9]+)+)[\"'].*/\1/")"
[[ "$LINE" == 3 ]] || echo "warning: s.version is on line $LINE of the CYLTabBarController podspec (the rule names line 3); using it" >&2

if [[ "$(printf '%s\n%s\n' "$MIN" "$VERSION" | sort -V | head -n1)" == "$MIN" ]]; then
  echo "ok: $LABEL $VERSION >= $MIN (CYLTabBarController master, s.version on line $LINE)"
else
  echo "error: $LABEL $VERSION is lower than $MIN, the s.version of CYLTabBarController master (line $LINE). Release $MIN or higher." >&2
  exit 1
fi
