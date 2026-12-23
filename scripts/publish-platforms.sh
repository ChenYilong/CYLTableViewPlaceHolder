#!/bin/bash
# Publishes the non-iOS packages (iOS is the release tag and its SwiftPM mirror: scripts/release-tag.sh).
#
#   scripts/publish-platforms.sh <platform> [--publish]
#   platform: mini-program | react-native | android | flutter | all | harmonyos (prints the manual steps)
#
# Modeled on CYLDeallocBlockExecutor's scripts/publish-platforms.sh, with the same secret names (docs/Publishing-Platforms.md).
# Every version, on every platform, must be >= the s.version of CYLTabBarController master (scripts/check-min-version.sh, owner's
# rule 2026-12-16) when it is about to be uploaded (after the "already published" and "blocked" checks, before the dry-run return);
# a lower new version is an error (exit 1), never the "blocked" warning below, and a version that is already out is left alone. Each package's version is read from its manifest; the numbers are decided in docs/Publishing-Platforms.md, "Decisions", row 3; a
# release tag of this repository only triggers the workflow. Without --publish nothing is uploaded (a dry run). Registry
# versions can never be replaced, so every platform first asks its registry whether the version exists and then does nothing.
# A package whose upstream dependency is not published yet stops with the name of that dependency, so no package goes out
# that users cannot install. Secrets:
#   npm      NPM_TOKEN until a trusted publisher exists (GitHub OIDC afterwards)
#   android  MAVEN_CENTRAL_USERNAME, MAVEN_CENTRAL_PASSWORD, SIGNING_KEY, SIGNING_PASSWORD
# Nothing here tags, merges, edits tracked files or changes a registry setting.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
PLATFORM="${1:-}"; MODE="${2:-dry-run}"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/cyl-publish.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

usage() { sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
[[ -n "$PLATFORM" ]] || usage
case "$MODE" in dry-run|--publish) ;; *) usage ;; esac
PUBLISH=false; [[ "$MODE" = "--publish" ]] && PUBLISH=true

json_field() {
  local file="$1" key="$2"
  node -e 'const p=require(require("path").resolve(process.argv[1])); console.log(p[process.argv[2]] ?? "")' "$file" "$key"
}
# In GitHub Actions a blocked package is a warning (exit 0), so a release tag does not turn red for a package that waits for
# its upstream; locally it is exit 3.
blocked() {
  if [[ -n "${GITHUB_ACTIONS:-}" ]]; then echo "::warning::not published: $*"; exit 0; fi
  echo "blocked: $*" >&2; exit 3
}

# --- npm (Mini Program, React Native) -------------------------------------------------------------------------------------
publish_npm_dir() { # package directory (its package.json "files" decides the content)
  local dir="$ROOT/$1" name version
  name="$(json_field "$dir/package.json" name)"; version="$(json_field "$dir/package.json" version)"
  echo "== npm $name@$version"
  if npm view "$name@$version" version > /dev/null 2>&1; then echo "already published: $name@$version"; return 0; fi
  # The version floor applies to a version that is about to be uploaded (owner's rule, 2026-12-16); a released one is left alone.
  bash "$ROOT/scripts/check-min-version.sh" "$version" "npm $name" || exit 1
  (cd "$dir" && npm pack --dry-run 2>&1 | grep -E "name:|version:|total files:|package size:")
  $PUBLISH || { echo "dry run: nothing uploaded"; return 0; }
  if [[ -n "${NPM_TOKEN:-}" ]]; then
    # The first publish (no trusted publisher can exist before the package does). Temporary npmrc, never in the repository.
    printf '//registry.npmjs.org/:_authToken=%s\n' "$NPM_TOKEN" > "$WORK/npmrc"
    (cd "$dir" && npm publish --userconfig "$WORK/npmrc" --access public)
  elif [[ -n "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ]]; then
    # npm trusted publishing (GitHub OIDC): id-token: write, npm 11.5.1 or later, no registry-url in setup-node.
    (cd "$dir" && npm publish --access public)
  else
    echo "error: the repository secret NPM_TOKEN is not set. By hand: npm login, then cd $1 && npm publish --access public" >&2
    exit 1
  fi
}

publish_mini_program() {
  # Self-contained: CYLAnimatedItem, CYLBadge, CYLUtils and CYLDeallocBlockExecutor are vendored under src/ (checked against
  # the pinned CYLTabBarController commit by the check below), and package.json has no dependencies.
  # A clean checkout (the runner) has no CYLTabBarController copy yet: fetch the Cartfile's commit first.
  if [[ -z "${CYL_TABBAR_DIR:-}" ]] && [[ ! -d Carthage/Checkouts/CYLTabBarController/.git ]]; then
    bash scripts/cyltabbarcontroller-checkout.sh > /dev/null
  fi
  (cd CrossPlatform/wechat-miniprogram-cylplaceholder && node scripts/sync-cyl-animated-item.js --check)
  publish_npm_dir CrossPlatform/wechat-miniprogram-cylplaceholder
}

publish_react_native() {
  local dir=CrossPlatform/react-native-cylplaceholder version
  version="$(json_field "$dir/package.json" version)"
  npm view cyl-tab-bar-controller-react-native version > /dev/null 2>&1 \
    || blocked "the peer dependency cyl-tab-bar-controller-react-native (CYLTabBarController) is not on npm"
  # The iOS half's podspec takes its source from the tag rn-<version> of this repository.
  git ls-remote --exit-code --tags origin "refs/tags/rn-$version" > /dev/null 2>&1 \
    || blocked "the tag rn-$version (source of react-native-cylplaceholder.podspec) does not exist on origin"
  publish_npm_dir "$dir"
}

# --- Android (Maven Central) ----------------------------------------------------------------------------------------------
publish_android() {
  local base="https://repo1.maven.org/maven2/io/github/chenyilong" version tabbar
  version="$(sed -nE 's/.*cylPlaceholderVersion"\)\.orNull \?: "([^"]+)".*/\1/p' android/placeholder/build.gradle.kts)"
  echo "== Maven Central io.github.chenyilong:cyl-table-view-place-holder, cyl-table-view-place-holder-refresh $version"
  if [[ "$(curl -s -o /dev/null -w '%{http_code}' "$base/cyl-table-view-place-holder-refresh/$version/cyl-table-view-place-holder-refresh-$version.pom")" = "200" ]]; then
    echo "already published: cyl-table-view-place-holder-refresh $version"; return 0
  fi
  bash "$ROOT/scripts/check-min-version.sh" "$version" "android" || exit 1
  # The release pin: android/cyltabbarcontroller.version names the CYLTabBarController release the published POM depends
  # on (its modules must be on Maven Central); the build uses that tag's Example-Android, so the POM tells the truth.
  # CYL_TABBAR_VERSION overrides it. The Cartfile commit pin (examples, CI) is separate.
  CYL_TABBAR_VERSION="${CYL_TABBAR_VERSION:-$(tr -d '[:space:]' < android/cyltabbarcontroller.version)}"
  tabbar="$CYL_TABBAR_VERSION"
  for artifact in cyl-animated-item cyl-badge; do
    [[ "$(curl -s -o /dev/null -w '%{http_code}' "$base/$artifact/$tabbar/$artifact-$tabbar.pom")" = "200" ]] \
      || blocked "the dependency io.github.chenyilong:$artifact:$tabbar (CYLTabBarController) is not on Maven Central"
  done
  local dir="${CYL_TABBAR_RELEASE_DIR:-$WORK/CYLTabBarController-$tabbar}"
  if [[ ! -f "$dir/Example-Android/settings.gradle.kts" ]]; then
    git -c http.version=HTTP/1.1 clone -q --depth 1 --branch "$tabbar" https://github.com/ChenYilong/CYLTabBarController.git "$dir"
  fi
  export ORG_GRADLE_PROJECT_cylTabBarDir="$dir/Example-Android"
  if ! $PUBLISH; then
    bash scripts/publish-android.sh staging --skip-tests --version "$version" --tabbar-version "$tabbar"
    echo "dry run: nothing uploaded"; return 0
  fi
  bash scripts/publish-android.sh central --skip-tests --version "$version" --tabbar-version "$tabbar"
}

# --- Flutter (pub.dev) ----------------------------------------------------------------------------------------------------
publish_flutter() {
  local version
  version="$(sed -n 's/^version: *//p' CrossPlatform/flutter_cylplaceholder/pubspec.yaml)"
  echo "== pub.dev cyl_table_view_place_holder@$version"
  if [[ "$(curl -s -o /dev/null -w '%{http_code}' "https://pub.dev/api/packages/cyl_table_view_place_holder/versions/$version")" = "200" ]]; then
    echo "already published: cyl_table_view_place_holder@$version"; return 0
  fi
  bash "$ROOT/scripts/check-min-version.sh" "$version" "flutter" || exit 1
  grep -q '^ *git:' CrossPlatform/flutter_cylplaceholder/pubspec.yaml \
    && blocked "pubspec.yaml takes cyl_tab_bar_controller by git; pub.dev refuses git dependencies (publish cyl_tab_bar_controller first)"
  grep -q '^publish_to: *none' CrossPlatform/flutter_cylplaceholder/pubspec.yaml \
    && blocked "pubspec.yaml says publish_to: none"
  (cd CrossPlatform/flutter_cylplaceholder && flutter pub publish --dry-run)
  $PUBLISH || { echo "dry run: nothing uploaded"; return 0; }
  [[ -n "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ]] || { echo "error: pub.dev needs the GitHub OIDC token (release.yml, job pub-dev); the first version by hand: dart pub publish" >&2; exit 1; }
  (cd CrossPlatform/flutter_cylplaceholder && flutter pub publish --force)
}

harmonyos() {
  cat << 'T'
HarmonyOS (ohpm) is published by hand from a machine with DevEco Studio (docs/Publishing-Platforms.md).
  Blocked first: CrossPlatform/harmonyos-cylplaceholder/cylplaceholder/oh-package.json5 depends on file:../cylanimateditem
  and file:../cylbadge (ohpm cyl-animated-item, cyl-badge); publish those packages (CYLTabBarController) and name them by version.
  Then: build the HAR of the module `cylplaceholder` (ohpm cyl-table-view-place-holder), set its version, ohpm publish <har> (needs ohpm config key_path and publish_id).
T
}

case "$PLATFORM" in
  mini-program)  publish_mini_program ;;
  react-native)  publish_react_native ;;
  android)       publish_android ;;
  flutter)       publish_flutter ;;
  harmonyos)     harmonyos ;;
  all)           failed=""
                 for p in mini-program react-native android flutter; do bash "$0" "$p" "$MODE" || failed="$failed $p"; done
                 [[ -z "$failed" ]] || { echo "NOT PUBLISHED:$failed" >&2; exit 1; } ;;
  *) usage ;;
esac
