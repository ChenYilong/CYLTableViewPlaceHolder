#!/bin/bash
# Usage: scripts/ci-spm-package-tests.sh [simulator name]
#
# Runs the Swift Package Manager tests (the three test targets of Package.swift) on an iOS simulator, in a directory that
# holds only symbolic links to the package files, so xcodebuild picks the package and not CYLTableViewPlaceHolder.xcodeproj.
# Own derived data under build/. CYL_SIMULATOR_NAME picks the simulator (see scripts/ci-destination.sh). Log: build/spm-package-tests.log.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$(pwd)"
mkdir -p build
WORK="$(mktemp -d "${TMPDIR:-/tmp}/cylph-spm.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
for item in Package.swift Package.resolved CYLTableViewPlaceHolder Tests; do
  [ -e "$ROOT/$item" ] && ln -s "$ROOT/$item" "$WORK/$item"
done
DESTINATION=$(scripts/ci-destination.sh "${1:-}" 15)
echo "Destination: $DESTINATION"
xcodebuild -version
set +e
(cd "$WORK" && xcodebuild test -scheme CYLTableViewPlaceHolder -destination "$DESTINATION" \
  -derivedDataPath "$ROOT/build/spm-derived-data" CODE_SIGNING_ALLOWED=NO) 2>&1 | tee build/spm-package-tests.log
STATUS=${PIPESTATUS[0]}
set -e
grep -E 'Executed [0-9]+ tests' build/spm-package-tests.log | tail -1 || true
exit "$STATUS"
