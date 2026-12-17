#!/bin/bash
# Tests scripts/check-min-version.sh with CYL_MIN_VERSION_FILE (no network): equal, higher, lower, shorter and longer
# versions, a numeric (not text) comparison, single quotes, a version line that is not line 3, and every way the floor
# can be unreadable (no s.version line, an empty file, a missing file), which must refuse the release.
# Run: bash scripts/test-check-min-version.sh
set -euo pipefail
SCRIPT="$(cd "$(dirname "$0")" && pwd)/check-min-version.sh"
DIR="$(mktemp -d)"
trap 'rm -rf "$DIR"' EXIT
fail=0
podspec() { printf 'Pod::Spec.new do |s|\n  s.name         = "CYLTabBarController"\n  s.version      = "%s"\nend\n' "$1" > "$DIR/podspec"; }
expect() { # expect <label> <expected exit code> <version> [<podspec path>]
  local label="$1" want="$2" version="$3" file="${4:-$DIR/podspec}" got=0
  CYL_MIN_VERSION_FILE="$file" bash "$SCRIPT" "$version" test > "$DIR/out" 2>&1 || got=$?
  if [[ "$got" == "$want" ]]; then echo "ok   $label -> exit $got"; else echo "FAIL $label -> exit $got (expected $want): $(cat "$DIR/out")"; fail=1; fi
}
podspec 1.101.2
expect "equal to the floor" 0 1.101.2
expect "higher patch" 0 1.101.3
expect "higher minor" 0 1.102.0
expect "higher major" 0 2.0.4
expect "lower (the owner's example: 1.0 against 1.101.2)" 1 1.0
expect "lower patch" 1 1.101.1
expect "lower minor" 1 1.100.9
expect "numeric, not text: 1.9.0 is lower than 1.101.2" 1 1.9.0
expect "numeric, not text: 1.101.10 is higher than 1.101.2" 0 1.101.10
expect "a version that is not a number is refused" 2 1.0.x
expect "a pre-release suffix is refused" 2 2.0.0-beta
printf 'Pod::Spec.new do |s|\n  s.version = '"'"'1.101.2'"'"'\nend\n' > "$DIR/single"
expect "single quotes" 0 1.101.2 "$DIR/single"
printf '# header\n# header\nPod::Spec.new do |s|\n  s.version = "3.0.0"\nend\n' > "$DIR/line4"
expect "version on another line than 3 is still read" 1 2.0.4 "$DIR/line4"
printf 'Pod::Spec.new do |s|\n  s.name = "X"\nend\n' > "$DIR/none"
expect "no s.version line: floor unknown, refused" 1 9.9.9 "$DIR/none"
: > "$DIR/empty"
expect "empty podspec: floor unknown, refused" 1 9.9.9 "$DIR/empty"
expect "missing file: floor unknown, refused" 1 9.9.9 "$DIR/does-not-exist"
exit "$fail"
