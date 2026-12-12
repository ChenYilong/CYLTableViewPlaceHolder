#!/bin/bash
# Usage: scripts/ci-spm-build.sh
#
# Builds the root Swift package for the iOS Simulator and for generic iOS, Debug and Release. The package is built from a
# directory that holds only links to its files, so xcodebuild picks the package and not CYLTableViewPlaceHolder.xcodeproj.
# Package.resolved is copied, never linked: a build must not rewrite the tracked file. Logs: build/spm-build-*.log.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$(pwd)"
mkdir -p build
WORK="$(mktemp -d "${TMPDIR:-/tmp}/cylph-spm-build.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/package"
for item in Package.swift CYLTableViewPlaceHolder Tests; do
  ln -s "$ROOT/$item" "$WORK/package/$item"
done
cp "$ROOT/Package.resolved" "$WORK/package/"
cd "$WORK/package"
for configuration in Debug Release; do
  for platform in "iOS Simulator" "iOS"; do
    log="$ROOT/build/spm-build-$configuration-${platform// /-}.log"
    echo "Building $configuration for generic $platform"
    xcodebuild build -scheme CYLTableViewPlaceHolder -configuration "$configuration" \
      -destination "generic/platform=$platform" -derivedDataPath "$WORK/dd-$configuration-${platform// /-}" \
      CODE_SIGNING_ALLOWED=NO > "$log" 2>&1 || { tail -n 80 "$log"; exit 1; }
  done
done
