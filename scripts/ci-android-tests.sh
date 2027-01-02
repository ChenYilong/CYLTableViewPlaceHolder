#!/bin/bash
# Usage: scripts/ci-android-tests.sh <step>...
#
# The steps of the "Android unit tests" job of .github/workflows/android.yml, in one place, so the workflow and a local run
# do the same thing (docs/instructions/ci.md, "Local dry-run CI before GitHub CI reports, posted on the pull request",
# owner's rule 2026-12-10). The workflow calls one step per workflow step; a local run calls `all`.
#
# Steps, in order:
#   clone-tabbar        CYLTabBarController at its newest commit on any branch (scripts/resolve-cyltabbarcontroller-commit.sh;
#                       "Depending on CYLTabBarController"), the whole commit (its publish step needs scripts/ and
#                       CrossPlatform/harmonyos-cyltabbar/classifymenu.pin)
#   clone-classifymenu  CollectionViewClassifyMenu at the commit in android/classifymenu.commit, retried
#   unit-tests          :placeholder, :merged, :merged-example tests and :merged-rive compile, retried on download errors
#   compile-androidtest :placeholder's instrumented test sources (src/androidTest) compiled, not run: CI has no device
#   build-example       :merged-example:assembleDebug and :merged-r8-check:assembleRelease (a minified app without the optional libraries)
#   publish             this repository's modules and the tab bar's :cylutils, :cylbadge, :cylanimateditem to Maven local
#   rn-tests            the React Native library's unit tests (CrossPlatform/react-native-cylplaceholder/android)
#   miniprogram-tests   the WeChat Mini Program's Node tests (CrossPlatform/wechat-miniprogram-cylplaceholder): `npm run sync-example`
#                       copies the components and the tab bar's players from the clone-tabbar checkout (CYL_TABBAR_DIR), then `npm test`;
#                       needs node 22.6 or newer and clone-tabbar first
#   rn-ts-tests         the React Native library's TypeScript tests (CrossPlatform/react-native-cylplaceholder): `npm ci
#                       --ignore-scripts`, then `npm test` (node --test with --experimental-strip-types, so node 22.6 or newer, and the
#                       renderer tests with the pinned test-only devDependencies react, react-test-renderer and tsx);
#                       `npm run typecheck` needs React Native's types, so it stays a manual check
#   flutter-tests       the Flutter package's tests (CrossPlatform/flutter_cylplaceholder): `flutter test`; needs the Flutter SDK
#                       on PATH (pubspec floor 3.41, not run; known to pass on 3.47.9 and 3.50.3; CI pins 3.50.3 through
#                       subosito/flutter-action in .github/workflows/android.yml: keep the two in step)
#   web-tests           the web element's tests (CrossPlatform/web-cylplaceholder): `npm test` in headless Chrome; needs node 22.6 or
#                       newer and Chrome (CHROME, else google-chrome, chromium or the macOS app), and fails without one
#   all                 every step above, in order (local runs)
#
# Environment:
#   RUNNER_TEMP           where the clones and logs go; on CI the runner's, locally a fresh short folder under TMPDIR
#   CYL_MAVEN_REPO_LOCAL  a private Maven local repository for publish and rn-tests; empty on CI (~/.m2), locally
#                         $RUNNER_TEMP/m2 by default, so stale ~/.m2 artifacts cannot hide a missing version
#   CYL_TABBAR_COMMIT     a CYLTabBarController commit to use instead of the resolver's newest one; unset on CI. Set it to the
#                         commit a failed GitHub run printed ("CYLTabBarController <sha> ...") to repeat that run locally
#   JAVA_HOME             JDK 17 like CI (setup-java 17); a JDK 25 fails Kotlin and Robolectric with false errors
#
# A single step run locally (not `all`) needs RUNNER_TEMP set to the folder of an earlier clone-tabbar and
# clone-classifymenu, as on CI.
# A local run leaves its folder (TMPDIR/cylandroid.*: clones, logs, the private Maven repository) behind for the test
# reports; delete it when done. MAVEN_LOCAL is expanded as ${MAVEN_LOCAL[@]+...} because macOS's /bin/bash 3.2 treats an
# empty array as unbound under set -u (running publish or rn-tests alone with RUNNER_TEMP set).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[[ $# -gt 0 ]] || { sed -n '2,/^set -euo/p' "$0" | sed '$d' >&2; exit 2; }

if [[ -z "${RUNNER_TEMP:-}" ]]; then
  RUNNER_TEMP=$(mktemp -d "${TMPDIR:-/tmp}/cylandroid.XXXXXX")
  : "${CYL_MAVEN_REPO_LOCAL:=$RUNNER_TEMP/m2}"
  echo "Local run: RUNNER_TEMP=$RUNNER_TEMP"
fi
TABBAR="$RUNNER_TEMP/CYLTabBarController"
MENU="$RUNNER_TEMP/CollectionViewClassifyMenu"
GRADLE_DIRS=(-PcylTabBarDir="$TABBAR/Example-Android" -PcylClassifyMenuDir="$MENU")
MAVEN_LOCAL=()
[[ -n "${CYL_MAVEN_REPO_LOCAL:-}" ]] && MAVEN_LOCAL=(-Dmaven.repo.local="$CYL_MAVEN_REPO_LOCAL")
# On a cold cache Robolectric fetches from Google's Maven Central mirror instead of repo1.maven.org, which rate-limits
# GitHub runners (robolectric.dependency.repo.url is read by every JVM that Gradle starts).
ROBOLECTRIC_REPO="-Drobolectric.dependency.repo.url=https://maven-central.storage-download.googleapis.com/maven2"

clone_tabbar() {
  local line sha
  if [[ -n "${CYL_TABBAR_COMMIT:-}" ]]; then
    line="$CYL_TABBAR_COMMIT (CYL_TABBAR_COMMIT, not the resolver)"
  else
    line=$(bash "$ROOT/scripts/resolve-cyltabbarcontroller-commit.sh" | tail -1)
  fi
  sha=${line%% *}
  echo "CYLTabBarController $line"
  rm -rf "$TABBAR"
  git -c core.longpaths=true clone --quiet --filter=blob:none --no-checkout https://github.com/ChenYilong/CYLTabBarController.git "$TABBAR"
  git -C "$TABBAR" cat-file -e "$sha^{commit}" 2>/dev/null || git -C "$TABBAR" fetch --quiet origin "$sha"
  git -C "$TABBAR" -c core.longpaths=true checkout --quiet "$sha"
}

clone_classifymenu() {
  local sha wait
  sha=$(tr -d '[:space:]' < "$ROOT/android/classifymenu.commit")
  echo "CollectionViewClassifyMenu $sha"
  fetch_pinned() {
    rm -rf "$MENU"
    git -c core.longpaths=true clone --quiet --filter=blob:none --no-checkout https://github.com/ChenYilong/CollectionViewClassifyMenu.git "$MENU" &&
      git -C "$MENU" sparse-checkout set android/merged/library &&
      { git -C "$MENU" cat-file -e "$sha^{commit}" 2>/dev/null || git -C "$MENU" fetch --quiet origin "$sha"; } &&
      git -C "$MENU" checkout --quiet "$sha"
  }
  for wait in 0 30 90; do
    sleep "$wait"
    if fetch_pinned; then return 0; fi
    echo "Could not fetch CollectionViewClassifyMenu; retrying."
  done
  return 1
}

# Up to two retries (three attempts), only when Gradle could not download a plugin or dependency (the runner's network,
# seen on CI 2026-11-22 and 2026-11-24); test failures fail at once.
unit_tests() {
  local wait
  run_tests() {
    (cd "$ROOT/android" && JAVA_TOOL_OPTIONS="$ROBOLECTRIC_REPO" bash ./gradlew --no-daemon --continue "$@" "${GRADLE_DIRS[@]}" \
      :placeholder:testDebugUnitTest \
      :merged:testDebugUnitTest \
      :merged-example:testDebugUnitTest \
      :merged-rive:compileDebugKotlin) 2>&1 | tee "$RUNNER_TEMP/gradle-tests.log"
  }
  if run_tests; then return 0; fi
  for wait in 60 180; do
    if ! grep -qE "was not found in any of the following sources|Could not resolve|Could not GET|Could not download|MavenArtifactFetcher" "$RUNNER_TEMP/gradle-tests.log"; then
      return 1
    fi
    echo "Gradle could not download a plugin or dependency; retrying with --refresh-dependencies after ${wait} s."
    sleep "$wait"
    if run_tests --refresh-dependencies; then return 0; fi
  done
  return 1
}

# Compile only, no device: the instrumented test sources (src/androidTest) of :placeholder, the one module that has them
# (:merged and :merged-example have none). The connected tests need an emulator, so CI does not run them.
compile_androidtest() {
  (cd "$ROOT/android" && bash ./gradlew --no-daemon "${GRADLE_DIRS[@]}" :placeholder:compileDebugAndroidTestKotlin)
}

build_example() {
  (cd "$ROOT/android" && bash ./gradlew --no-daemon "${GRADLE_DIRS[@]}" :merged-example:assembleDebug :merged-r8-check:assembleRelease)
}

# The React Native library depends on :merged (io.github.chenyilong:cyl-table-view-place-holder-refresh), which depends on
# :placeholder and the tab bar's :cylanimateditem (with :cylbadge and :cylutils); all of them go to Maven local first.
publish() {
  (cd "$ROOT/android" && bash ./gradlew --no-daemon ${MAVEN_LOCAL[@]+"${MAVEN_LOCAL[@]}"} "${GRADLE_DIRS[@]}" \
    :placeholder:publishToMavenLocal :merged:publishToMavenLocal)
  bash "$ROOT/android/gradlew" --no-daemon ${MAVEN_LOCAL[@]+"${MAVEN_LOCAL[@]}"} -p "$TABBAR/Example-Android" \
    :cylutils:publishToMavenLocal :cylbadge:publishToMavenLocal :cylanimateditem:publishToMavenLocal
}

rn_tests() {
  JAVA_TOOL_OPTIONS="$ROBOLECTRIC_REPO" bash "$ROOT/android/gradlew" --no-daemon ${MAVEN_LOCAL[@]+"${MAVEN_LOCAL[@]}"} \
    -p "$ROOT/CrossPlatform/react-native-cylplaceholder/android" testDebugUnitTest
}

# [EN] The Node tests need node 22.6 or newer (--experimental-strip-types). [CN] Node 测试需要 node 22.6 或更高版本。
need_node22() {
  command -v node > /dev/null || { echo "$1 needs node 22.6 or newer on PATH" >&2; return 1; }
  node -e 'const [a,b]=process.versions.node.split(".").map(Number);process.exit(a>22||(a===22&&b>=6)?0:1)' \
    || { echo "$1 needs node 22.6 or newer, found $(node -v)" >&2; return 1; }
}

miniprogram_tests() {
  need_node22 miniprogram-tests || return 1
  [[ -d "$TABBAR/Example-Android" ]] || { echo "miniprogram-tests needs the clone-tabbar step first ($TABBAR is missing)" >&2; return 1; }
  local dir="$ROOT/CrossPlatform/wechat-miniprogram-cylplaceholder"
  (cd "$dir" && CYL_TABBAR_DIR="$TABBAR" npm run sync-example && npm test)
}

# [EN] The React Native TypeScript tests need node and the package's pinned test-only devDependencies (react, react-test-renderer, tsx; `npm ci --ignore-scripts`). [CN] React Native 的 TypeScript 测试需要 node 和包内固定版本的仅测试 devDependencies（`npm ci --ignore-scripts`）。
rn_ts_tests() {
  need_node22 rn-ts-tests || return 1
  (cd "$ROOT/CrossPlatform/react-native-cylplaceholder" && npm ci --ignore-scripts && npm test)
}

# [EN] `flutter test` runs headless (no device); the Flutter SDK must be on PATH. [CN] `flutter test` 无需设备；需要 Flutter SDK 在 PATH 中。
flutter_tests() {
  command -v flutter > /dev/null || { echo "flutter-tests needs the Flutter SDK on PATH (known to pass on 3.47.9 and 3.50.3; CI pins 3.50.3)" >&2; return 1; }
  (cd "$ROOT/CrossPlatform/flutter_cylplaceholder" && flutter test)
}

# [EN] The test skips without a browser, so this step fails instead. [CN] 没有浏览器时测试会跳过，所以此步骤直接报错。
web_tests() {
  need_node22 web-tests || return 1
  local chrome="${CHROME:-}"
  [[ -n "$chrome" ]] || chrome="$(command -v google-chrome google-chrome-stable chromium chromium-browser 2> /dev/null | head -n 1 || true)"
  [[ -n "$chrome" ]] || chrome='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
  [[ -x "$chrome" ]] || { echo "web-tests needs Chrome: set CHROME to its executable" >&2; return 1; }
  (cd "$ROOT/CrossPlatform/web-cylplaceholder" && CHROME="$chrome" npm test)
}

run_step() {
  case "$1" in
    clone-tabbar) clone_tabbar ;;
    clone-classifymenu) clone_classifymenu ;;
    unit-tests) unit_tests ;;
    compile-androidtest) compile_androidtest ;;
    build-example) build_example ;;
    publish) publish ;;
    rn-tests) rn_tests ;;
    miniprogram-tests) miniprogram_tests ;;
    rn-ts-tests) rn_ts_tests ;;
    flutter-tests) flutter_tests ;;
    web-tests) web_tests ;;
    all) for s in clone-tabbar clone-classifymenu unit-tests compile-androidtest build-example publish rn-tests miniprogram-tests rn-ts-tests flutter-tests web-tests; do
           echo "=== $s"; run_step "$s"; echo "=== $s passed"
         done ;;
    *) echo "unknown step: $1 (see the header of $0)" >&2; return 2 ;;
  esac
}

for step in "$@"; do run_step "$step"; done
