#!/usr/bin/env bash
# Publishes the Android modules of CYLTableViewPlaceHolder (android/: `:placeholder` and `:merged`) with Gradle, to a Maven
# repository. Ported from CYLTabBarController's scripts/publish-android.sh (2026-12-07), same targets and secrets:
#   local    ~/.m2 (Maven Local), to try the artifacts in another project. Default.
#   staging  android/build/staging-deploy and a Maven Central bundle (zip), checked; nothing is uploaded.
#   central  staging, then uploads the bundle to Maven Central (the Central Portal) and waits for its validation.
# Artifacts: io.github.chenyilong:cyl-table-view-place-holder and io.github.chenyilong:cyl-table-view-place-holder-refresh (aar),
# with sources, javadoc and the POM. Version 1.101.2 (the owner's decision of 2026-12-23: the version floor of CYLTabBarController master, docs/Publishing-Platforms.md).
# The POM depends on CYLTabBarController's cyl-animated-item and -badge at the version of the tab bar build
# (its podspec) or -PcylAnimatedItemVersion (--tabbar-version); scripts/publish-platforms.sh checks they are on Central.
#
# Usage:
#   scripts/publish-android.sh [local|staging|central] [options]
#     --version X          version to publish (default 1.101.2, the modules' own)
#     --tabbar-version X   the CYLTabBarController version the POM names (default: the tab bar checkout's podspec)
#     --skip-tests         do not run the unit tests first
#     --automatic          central: publish right after validation (default: "Publish" on central.sonatype.com by hand)
#     --dry-run            print the Gradle and upload commands only
#
# Environment (central): MAVEN_CENTRAL_USERNAME, MAVEN_CENTRAL_PASSWORD (a Central Portal user token); SIGNING_KEY
# (ASCII-armored private key) and SIGNING_PASSWORD, or gpg with signing.gnupg.keyName in ~/.gradle/gradle.properties.
# Maven Central needs every artifact signed: `central` stops before uploading when a signature is missing.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
PROJECT="$ROOT/android"
STAGING="$PROJECT/build/staging-deploy"
BUNDLE="$PROJECT/build/cyl-table-view-place-holder-central-bundle.zip"
CENTRAL_API="https://central.sonatype.com/api/v1/publisher"

TARGET=local
VERSION=""
TABBAR_VERSION=""
SKIP_TESTS=0
PUBLISHING_TYPE=USER_MANAGED
DRY_RUN=0

die() { echo "publish-android: $*" >&2; exit 1; }
step() { echo "== $*"; }

while [[ $# -gt 0 ]]; do
    case "$1" in
        local|staging|central) TARGET=$1 ;;
        --version) VERSION=${2:?--version needs a value}; shift ;;
        --tabbar-version) TABBAR_VERSION=${2:?--tabbar-version needs a value}; shift ;;
        --skip-tests) SKIP_TESTS=1 ;;
        --automatic) PUBLISHING_TYPE=AUTOMATIC ;;
        --dry-run) DRY_RUN=1 ;;
        -h|--help) sed -n '2,22p' "$0"; exit 0 ;;
        *) die "unknown argument: $1 (see --help)" ;;
    esac
    shift
done

# Gradle: the project's wrapper when there is one, else gradle on the PATH. A UTF-8 locale is needed by the example
#      modules' asset names.
# The wrapper runs through bash: a checkout on a file system without the executable bit (exFAT) still works.
if [[ -f "$PROJECT/gradlew" ]]; then GRADLE=(bash "$PROJECT/gradlew"); else GRADLE=("$(command -v gradle)") || die "gradle not found (install Gradle 8.9+ or add a wrapper)"; fi
export LC_ALL=${LC_ALL:-C.UTF-8}
GRADLE_ARGS=(-p "$PROJECT" --console=plain)
VERSION=${VERSION:-1.101.2}
GRADLE_ARGS+=("-PcylPlaceholderVersion=$VERSION")
[[ -n "$TABBAR_VERSION" ]] && GRADLE_ARGS+=("-PcylAnimatedItemVersion=$TABBAR_VERSION")
MODULES=(:placeholder :merged)

run() {
    echo "+ $*"
    [[ "$DRY_RUN" = 1 ]] || "$@"
}

gradle_tasks() {
    local tasks=()
    for module in "${MODULES[@]}"; do tasks+=("$module:$1"); done
    run "${GRADLE[@]}" "${GRADLE_ARGS[@]}" "${tasks[@]}"  # ast-grep-ignore: bash-empty-array-nounset -- tasks is filled from MODULES, which always has two entries
}

GROUP_PATH=io/github/chenyilong
step "CYLTableViewPlaceHolder for Android $VERSION -> $TARGET"
case "$VERSION" in
    *SNAPSHOT*) [[ "$TARGET" = central ]] && die "Maven Central does not take SNAPSHOT versions" ;;
    *) ;;
esac

if [[ "$SKIP_TESTS" = 0 ]]; then
    step "Unit tests"
    run "${GRADLE[@]}" "${GRADLE_ARGS[@]}" :placeholder:testDebugUnitTest :merged:testDebugUnitTest
fi

if [[ "$TARGET" = central ]] && [[ "$DRY_RUN" = 0 ]]; then
    if [[ -z "${MAVEN_CENTRAL_USERNAME:-}" ]] || [[ -z "${MAVEN_CENTRAL_PASSWORD:-}" ]]; then
        die "set MAVEN_CENTRAL_USERNAME and MAVEN_CENTRAL_PASSWORD (a Central Portal user token)"
    fi
    [[ -n "${SIGNING_KEY:-}" ]] || grep -qs '^signing.gnupg.keyName' "${GRADLE_USER_HOME:-$HOME/.gradle}/gradle.properties" || die "set SIGNING_KEY (and SIGNING_PASSWORD), or signing.gnupg.keyName in ~/.gradle/gradle.properties"
fi
case "$TARGET" in
    local)
        step "Maven Local (~/.m2)"
        gradle_tasks publishToMavenLocal
        echo "Use it with: repositories { mavenLocal() }  dependencies { implementation(\"io.github.chenyilong:cyl-table-view-place-holder-refresh:$VERSION\") }"
        exit 0 ;;
    *) ;;
esac

step "Staging repository $STAGING"
run rm -rf "$STAGING" "$BUNDLE"
gradle_tasks publishAllPublicationsToStagingRepository
[[ "$DRY_RUN" = 1 ]] && { echo "+ (check the bundle, zip it, upload it to $CENTRAL_API/upload)"; exit 0; }

step "Checking the bundle"
problems=0
for artifact in cyl-table-view-place-holder cyl-table-view-place-holder-refresh; do
    folder="$STAGING/$GROUP_PATH/$artifact/$VERSION"
    main=aar
    for file in "$artifact-$VERSION.$main" "$artifact-$VERSION.pom" "$artifact-$VERSION-sources.jar" "$artifact-$VERSION-javadoc.jar"; do
        [[ -f "$folder/$file" ]] || { echo "missing: $artifact/$VERSION/$file"; problems=$((problems + 1)); continue; }
        for checksum in md5 sha1; do
            [[ -f "$folder/$file.$checksum" ]] || { echo "missing: $file.$checksum"; problems=$((problems + 1)); }
        done
        if [[ ! -f "$folder/$file.asc" ]]; then
            if [[ "$TARGET" = central ]]; then echo "not signed: $file"; problems=$((problems + 1)); else echo "not signed (fine for staging): $file"; fi
        fi
    done
    for tag in "<name>" "<description>" "<url>" "<license>" "<developer>" "<scm>"; do
        grep -q "$tag" "$folder/$artifact-$VERSION.pom" 2>/dev/null || { echo "POM without $tag: $artifact"; problems=$((problems + 1)); }
    done
done
[[ "$problems" = 0 ]] || die "$problems problem(s) in the bundle"

# The bundle: the repository layout, without maven-metadata.xml (the Central Portal makes its own).
python3 - "$STAGING" "$BUNDLE" <<'PY'
import os, sys, zipfile
staging, bundle = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(bundle, 'w', zipfile.ZIP_DEFLATED) as archive:
    for folder, _, files in os.walk(staging):
        for name in sorted(files):
            if name.startswith('maven-metadata.xml'):
                continue
            path = os.path.join(folder, name)
            archive.write(path, os.path.relpath(path, staging))
print('bundle: %s (%d files)' % (bundle, len(zipfile.ZipFile(bundle).namelist())))
PY
[[ "$TARGET" = staging ]] && exit 0

step "Uploading to Maven Central ($PUBLISHING_TYPE)"
TOKEN=$(printf '%s:%s' "$MAVEN_CENTRAL_USERNAME" "$MAVEN_CENTRAL_PASSWORD" | base64 | tr -d '\n')
DEPLOYMENT=$(curl --fail-with-body -sS -X POST -H "Authorization: Bearer $TOKEN" \
    -F "bundle=@$BUNDLE" "$CENTRAL_API/upload?name=cyl-table-view-place-holder-$VERSION&publishingType=$PUBLISHING_TYPE") || die "upload failed: $DEPLOYMENT"
echo "deployment: $DEPLOYMENT"
for attempt in $(seq 1 60); do
    sleep 10
    STATUS=$(curl --fail-with-body -sS -X POST -H "Authorization: Bearer $TOKEN" "$CENTRAL_API/status?id=$DEPLOYMENT") || die "status check failed: $STATUS"
    STATE=$(printf '%s' "$STATUS" | python3 -c 'import json, sys; print(json.load(sys.stdin).get("deploymentState", ""))')
    echo "[$attempt] $STATE"
    case "$STATE" in
        VALIDATED) echo "Validated: publish it on https://central.sonatype.com/publishing/deployments"; exit 0 ;;
        PUBLISHING|PUBLISHED) echo "Published: https://central.sonatype.com/artifact/io.github.chenyilong/cyl-table-view-place-holder/$VERSION"; exit 0 ;;
        FAILED) printf '%s\n' "$STATUS" >&2; die "Maven Central rejected the deployment" ;;
        *) ;;
    esac
done
die "still not validated after 10 minutes: check https://central.sonatype.com/publishing/deployments"
