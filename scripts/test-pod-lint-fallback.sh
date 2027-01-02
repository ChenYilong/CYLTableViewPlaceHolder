#!/usr/bin/env bash
# Usage: bash scripts/test-pod-lint-fallback.sh   (SCRIPT_UNDER_TEST=<file> tests another copy of pod-lint.sh)
# Tests `pod-lint.sh xcframework` on a throwaway repository. Carthage, xcodebuild and the CYLTabBarController build are stubs,
# so no real Carthage or Xcode starts. The rsync copy and the tar fallback (rsync forced to fail) must give the same tree:
# symlinks kept, no AppleDouble files, no extended attributes, no Examples/Example-* demos. Exit codes: 0 all pass or skipped locally, 1 a case failed or CI lacks rsync or zip.
# It needs rsync and zip. Without them, on a local machine, it prints SKIP and exits 0; with CI set (GitHub Actions sets it)
# it prints FAIL and exits 1, so the copy paths are never left unchecked in CI.
set -euo pipefail
if ! command -v rsync >/dev/null || ! command -v zip >/dev/null; then
  if [[ -n "${CI:-}" ]]; then
    echo "FAIL: test-pod-lint-fallback.sh needs rsync and zip, and CI is set: the copy paths were not compared." >&2
    exit 1
  fi
  echo "SKIP: test-pod-lint-fallback.sh needs rsync and zip; this machine lacks them, so the copy paths were not compared."
  exit 0
fi
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="${SCRIPT_UNDER_TEST:-$ROOT/scripts/pod-lint.sh}"
REAL_RSYNC=$(command -v rsync)
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
TOY="$WORK/toy"
STUBS="$WORK/stubs"
RSYNC_LOG="$WORK/rsync-calls.txt"
fails=0
rc=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; fails=$((fails + 1)); }
check() { # check <label> <got> <want>
  if [[ "$2" == "$3" ]]; then ok "$1"; else bad "$1: got [$2] want [$3]"; fi
}

mkdir -p "$STUBS"
# Carthage stub: records the tree it is given (files, links, targets, extended attributes), then writes the framework Carthage would write.
cat > "$STUBS/carthage" <<'STUB'
#!/bin/sh
find . \( -type f -o -type l \) | sort > "$PL_RECORD"
find . -type l | sort | while IFS= read -r link; do printf '%s -> %s\n' "$link" "$(readlink "$link")"; done >> "$PL_RECORD"
if command -v xattr >/dev/null; then
  find . \( -type f -o -type l \) | sort | while IFS= read -r file; do
    names=$(xattr "$file" 2>/dev/null | tr '\n' ' ')
    if [ -n "$names" ]; then printf 'xattrs %s: %s\n' "$file" "$names"; fi
  done >> "$PL_RECORD"
fi
mkdir -p Carthage/Build/CYLTableViewPlaceHolder.xcframework
printf '<plist version="1.0"/>\n' > Carthage/Build/CYLTableViewPlaceHolder.xcframework/Info.plist
STUB
# rsync stub: logs each call; FORCE_RSYNC_FAIL=1 makes it fail, so the script takes the tar fallback.
cat > "$STUBS/rsync" <<'STUB'
#!/bin/sh
echo "rsync $*" >> "$PL_LOG"
if [ -n "${FORCE_RSYNC_FAIL:-}" ]; then exit 1; fi
exec "$REAL_RSYNC" "$@"
STUB
# xcodebuild must never run here: fail loudly if anything calls it.
cat > "$STUBS/xcodebuild" <<'STUB'
#!/bin/sh
echo "xcodebuild must not run in this test" >&2
exit 99
STUB
chmod +x "$STUBS"/*

[[ "$(PATH="$STUBS:$PATH" command -v carthage)" == "$STUBS/carthage" ]] || { echo "FAIL carthage is not the stub" >&2; exit 1; }

# The toy repository: tracked files of every kind the filter and the copy have to handle.
git init -q "$TOY"
mkdir -p "$TOY/Examples/Example" "$TOY/Examples/Example-Scenarios" "$TOY/Examples/Example-objc-01" \
  "$TOY/CrossPlatform/flutter" "$TOY/CYLTableViewPlaceHolder"
printf 's.version = "0.0.0"\n' > "$TOY/CYLTableViewPlaceHolder.podspec"
printf '# Toy\n' > "$TOY/README.md"
printf 'print(1)\n' > "$TOY/Examples/Example/App.swift"
printf 'apple double\n' > "$TOY/Examples/Example/._App.swift"
printf 'demo\n' > "$TOY/Examples/Example-Scenarios/Scenario.swift"
printf 'demo\n' > "$TOY/Examples/Example-objc-01/x.m"
printf 'dart\n' > "$TOY/CrossPlatform/flutter/f.dart"
printf 'core\n' > "$TOY/CYLTableViewPlaceHolder/Core.h"
printf 'stray\n' > "$TOY/._Stray.swift"
printf 'github "example/none"\n' > "$TOY/Cartfile"
ln -s README.md "$TOY/docs-link"
if command -v xattr >/dev/null; then xattr -w com.cyl.test 1 "$TOY/Examples/Example/App.swift"; fi
git -C "$TOY" add -A
git -C "$TOY" -c user.name=test -c user.email=test@example.com commit -qm toy
# The script under test and the xcframework stub are untracked, so they are not copied into the build tree.
mkdir -p "$TOY/scripts"
printf '#!/bin/sh\necho "stub: CYLTabBarController is not built in this test"\nmkdir -p Carthage/Build/CYLTabBarController.xcframework\n' > "$TOY/scripts/cyltabbarcontroller-xcframework.sh"
chmod +x "$TOY/scripts/cyltabbarcontroller-xcframework.sh"

# run_pod_lint <record file> [VAR=value ...]: runs the script's xcframework command in the toy repository; sets rc.
run_pod_lint() {
  local record="$1"
  shift
  rc=0
  : > "$RSYNC_LOG"
  cp "$SCRIPT" "$TOY/scripts/pod-lint.sh"
  (cd "$TOY" && env -u FORCE_RSYNC_FAIL PATH="$STUBS:$PATH" TMPDIR="$WORK" PL_RECORD="$record" PL_LOG="$RSYNC_LOG" \
    REAL_RSYNC="$REAL_RSYNC" "$@" "$BASH" scripts/pod-lint.sh xcframework) > "$WORK/out.txt" 2>&1 || rc=$?
  if (( rc != 0 )); then sed 's/^/    | /' "$WORK/out.txt" | tail -n 20; fi
}

run_pod_lint "$WORK/normal.txt"
check "rsync copy exits 0" "$rc" 0
if [[ -s "$RSYNC_LOG" ]]; then ok "rsync copy is the path taken"; else bad "rsync copy is the path taken"; fi

run_pod_lint "$WORK/forced.txt" FORCE_RSYNC_FAIL=1
check "tar fallback exits 0" "$rc" 0
if grep -q '^rsync' "$RSYNC_LOG"; then ok "tar fallback ran after rsync failed"; else bad "tar fallback ran after rsync failed"; fi

if cmp -s "$WORK/normal.txt" "$WORK/forced.txt"; then
  ok "rsync copy and tar fallback give the same tree"
else
  bad "rsync copy and tar fallback differ:"; diff "$WORK/normal.txt" "$WORK/forced.txt" || true
fi
for record in normal forced; do
  file="$WORK/$record.txt"
  if grep -qxF './docs-link -> README.md' "$file"; then ok "$record: symlink kept"; else bad "$record: symlink kept"; fi
  if grep -qxF './Examples/Example/App.swift' "$file"; then ok "$record: app source copied"; else bad "$record: app source copied"; fi
  if grep -q '/\._' "$file"; then bad "$record: AppleDouble file copied"; else ok "$record: no AppleDouble file"; fi
  if grep -q 'com.cyl.test' "$file"; then bad "$record: extended attribute copied"; else ok "$record: no extended attribute"; fi
  if grep -q 'Examples/Example-' "$file"; then bad "$record: Examples/Example-* demo copied"; else ok "$record: no Examples/Example-* demo"; fi
  if grep -q 'CrossPlatform\|^./Cartfile$' "$file"; then bad "$record: CrossPlatform or Cartfile reached Carthage"; else ok "$record: CrossPlatform and Cartfile left out"; fi
done

if (( fails > 0 )); then echo "$fails case(s) failed"; exit 1; fi
echo "all pod-lint copy cases passed"
