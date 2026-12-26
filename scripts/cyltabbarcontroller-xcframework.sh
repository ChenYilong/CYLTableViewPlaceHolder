#!/usr/bin/env bash
# Usage: scripts/cyltabbarcontroller-xcframework.sh [simulator|all]
#
# Builds Carthage/Build/CYLTabBarController.xcframework and, for commits that split them out, CYLAnimatedItem.xcframework
# and (since 8f0302d6) CYLBadge.xcframework and CYLUtilsKit.xcframework, which CYLAnimatedItem links:
# the dependency the CYLTableViewPlaceHolderFramework target, the
# main example and Tests/run-tests.rb link (CYLPlaceholderView is a subclass of CYLTabBarController's CYLAnimatedItemView).
# Same layout as `carthage bootstrap --use-xcframeworks --platform iOS`, without needing Carthage: checks out the commit
# the Cartfile pins into Carthage/Checkouts/CYLTabBarController and archives its CYLTabBarController-Framework and CYLAnimatedItem
# schemes.
# "simulator" (CI test jobs) builds only the simulator slice; "all" (default) adds the device slice.
# CYL_TABBARCONTROLLER_URL overrides the repository; XCODE_XCCONFIG_FILE (e.g. scripts/pod-lint.xcconfig) applies.
set -euo pipefail
cd "$(dirname "$0")/.."
SLICES="${1:-all}"
SHA=$(sed -nE 's/^github "ChenYilong\/CYLTabBarController" "([0-9a-f]{40})".*/\1/p' Cartfile)
[[ -n "$SHA" ]] || { echo "error: Cartfile pins no CYLTabBarController commit" >&2; exit 1; }
OUTPUT=Carthage/Build/CYLTabBarController.xcframework
ITEM_OUTPUT=Carthage/Build/CYLAnimatedItem.xcframework
PACKAGE_OUTPUT=Carthage/Build/CYLDeallocBlockExecutor.xcframework
# "pkg" in the stamp name: outputs built before the package framework was exported are rebuilt.
STAMP=Carthage/Build/.CYLTabBarController.pkg.$SLICES.$SHA
if [[ -f "$OUTPUT/Info.plist" && ( -f "$STAMP" || ( "$SLICES" == simulator && -f "Carthage/Build/.CYLTabBarController.pkg.all.$SHA" ) ) ]]; then
  echo "$OUTPUT ($SHA, up to date)"
  exit 0
fi
CHECKOUT=$(scripts/cyltabbarcontroller-checkout.sh --full)
# CYLTabBarController uses iOS 26 SDK APIs (e.g. UITabBarController.MinimizeBehavior), so it needs Xcode 26 or newer.
# Build the dependency with the newest Xcode, whichever Xcode this repository's own build selects.
# Its Objective-C interface is what this repository imports, and a dynamic framework links across Xcode versions.
major=$(xcodebuild -version | sed -nE 's/^Xcode ([0-9]+).*/\1/p')
if [[ "${major:-0}" -lt 26 ]]; then
  newest=$(find /Applications -maxdepth 1 -name 'Xcode*.app' -print0 | while IFS= read -r -d '' app; do
      v=$(defaults read "$app/Contents/Info" CFBundleShortVersionString 2>/dev/null || echo 0)
      echo "$v $app"
    done | sort -V | tail -1 | cut -d' ' -f2-)
  [[ -n "$newest" ]] || { echo "error: CYLTabBarController needs Xcode 26 or newer" >&2; exit 1; }
  echo "Building CYLTabBarController with $newest (the selected Xcode is $major)"
  export DEVELOPER_DIR="$newest/Contents/Developer"
fi
WORK=$(mktemp -d "${TMPDIR:-/tmp}/cyltbc-xcframework.XXXXXX")
trap 'rm -rf "${WORK:?}"' EXIT
# The frameworks depend on a Swift package that Xcode clones from GitHub, and a clone can fail on a runner ("could not
# read Username for 'https://github.com'"): resolve first, up to 4 times; the archives reuse the resolved packages.
for attempt in 1 2 3 4; do
  if xcodebuild -resolvePackageDependencies -project "$CHECKOUT/CYLTabBarController.xcodeproj" \
    -scheme CYLTabBarController-Framework -derivedDataPath "$WORK/DerivedData" -quiet; then
    break
  fi
  [[ "$attempt" -lt 4 ]] || { echo "error: could not resolve CYLTabBarController's package dependencies" >&2; exit 1; }
  echo "Package resolution failed (attempt $attempt), retrying" >&2
  sleep $((attempt * 15))
done
destinations=('generic/platform=iOS Simulator')
[[ "$SLICES" == simulator ]] || destinations+=('generic/platform=iOS')
# Since 720dc360 (2026-11-17) CYLTabBarController-Framework links a separate CYLAnimatedItem.framework (scheme
# CYLAnimatedItem, module CYLAnimatedItem, as in CocoaPods) instead of compiling CYLAnimatedItemView itself; its public
# CYLUtils.h then imports <CYLAnimatedItem/CYLAnimationKeys.h>. Build both xcframeworks when the scheme exists.
schemes_dir="$CHECKOUT/CYLTabBarController.xcodeproj/xcshareddata/xcschemes"
split=0
[[ -f "$schemes_dir/CYLAnimatedItem.xcscheme" ]] && split=1
# CYLAnimatedItem/Core depends on CYLBadge, which depends on CYLUtils (module CYLUtilsKit): frameworks of their own, built the
# same way, only when the commit has their schemes.
lower=()
for scheme in CYLUtilsKit CYLBadge; do
  [[ -f "$schemes_dir/$scheme.xcscheme" ]] && lower+=("$scheme")
done
lower_args=()
tabbar_args=()
item_args=()
package_args=()
for destination in "${destinations[@]}"; do
  name=${destination##*=}
  name=${name// /-}
  xcodebuild archive -project "$CHECKOUT/CYLTabBarController.xcodeproj" -scheme CYLTabBarController-Framework \
    -destination "$destination" -archivePath "$WORK/$name.xcarchive" -derivedDataPath "$WORK/DerivedData" \
    SKIP_INSTALL=NO CODE_SIGNING_ALLOWED=NO BUILD_LIBRARY_FOR_DISTRIBUTION=NO -quiet
  framework="$WORK/$name.xcarchive/Products/Library/Frameworks/CYLTabBarController.framework"
  if [[ "$split" == 1 ]]; then
    xcodebuild archive -project "$CHECKOUT/CYLTabBarController.xcodeproj" -scheme CYLAnimatedItem \
      -destination "$destination" -archivePath "$WORK/$name-item.xcarchive" -derivedDataPath "$WORK/DerivedData" \
      SKIP_INSTALL=NO CODE_SIGNING_ALLOWED=NO BUILD_LIBRARY_FOR_DISTRIBUTION=NO -quiet
    item_args+=(-framework "$WORK/$name-item.xcarchive/Products/Library/Frameworks/CYLAnimatedItem.framework")
    for scheme in "${lower[@]+"${lower[@]}"}"; do
      xcodebuild archive -project "$CHECKOUT/CYLTabBarController.xcodeproj" -scheme "$scheme" \
        -destination "$destination" -archivePath "$WORK/$name-$scheme.xcarchive" -derivedDataPath "$WORK/DerivedData" \
        SKIP_INSTALL=NO CODE_SIGNING_ALLOWED=NO BUILD_LIBRARY_FOR_DISTRIBUTION=NO -quiet
      lower_args+=("$scheme" -framework "$WORK/$name-$scheme.xcarchive/Products/Library/Frameworks/$scheme.framework")
    done
  else
    # Older layout: CYLTabBarController-Framework compiles CYLAnimatedItemView and the animation engine but marks their
    # headers as project headers, so the framework does not ship them (docs/Task-Log.md, TODO for upstream). Copy them
    # in; their quoted imports resolve inside Headers/, and the classes are in the binary.
    for header in "$CHECKOUT"/CYLTabBarController/CYLAnimatedItem/*.h "$CHECKOUT"/CYLTabBarController/CYLTabBarItemAnimation/*.h; do
      [[ -f "$framework/Headers/$(basename "$header")" ]] || cp "$header" "$framework/Headers/"
    done
  fi
  # CYLTabBarController's frameworks link the CYLDeallocBlockExecutor Swift package, which Xcode builds as one more
  # dynamic framework ("..._PackageProduct.framework", beside them in the archive). An app that embeds only the
  # others stops at launch in dyld ("Library not loaded").
  for package in "$WORK/$name.xcarchive/Products/Library/Frameworks"/CYLDeallocBlockExecutor_*_PackageProduct.framework; do
    [[ ! -d "$package" ]] || package_args+=(-framework "$package")
  done
  tabbar_args+=(-framework "$framework")
done
rm -rf "$OUTPUT" "$ITEM_OUTPUT" "$PACKAGE_OUTPUT" Carthage/Build/CYLBadge.xcframework Carthage/Build/CYLUtilsKit.xcframework Carthage/Build/.CYLTabBarController.*
mkdir -p Carthage/Build
# No .swiftinterface: the same Xcode builds this framework and its users, which then load the binary .swiftmodule. Swift 6.2
# (Xcode 26.6) crashed rebuilding CYLTabBarController's module from its interface ("Redundant conformance requirements
# in signature <Self where Self : CYLBadgeTextDisplaying>", Demo . on d214229; docs/Task-Log.md).
xcodebuild -create-xcframework "${tabbar_args[@]}" -allow-internal-distribution -output "$OUTPUT"  # ast-grep-ignore: bash-empty-array-nounset -- destinations has at least one entry, so the loop fills it
if [[ "$split" == 1 ]]; then
  xcodebuild -create-xcframework "${item_args[@]}" -allow-internal-distribution -output "$ITEM_OUTPUT"  # ast-grep-ignore: bash-empty-array-nounset -- filled for every destination when split is 1
fi
if [[ ${#package_args[@]} -gt 0 ]]; then
  xcodebuild -create-xcframework "${package_args[@]}" -allow-internal-distribution -output "$PACKAGE_OUTPUT"  # ast-grep-ignore: bash-empty-array-nounset -- guarded by the count check above
fi
# lower_args holds "<scheme> -framework <path>" triples, one per scheme and destination: create one xcframework per scheme.
for scheme in "${lower[@]+"${lower[@]}"}"; do
  args=()
  i=0
  while [[ $i -lt ${#lower_args[@]} ]]; do
    [[ "${lower_args[$i]}" != "$scheme" ]] || args+=("${lower_args[$((i + 1))]}" "${lower_args[$((i + 2))]}")
    i=$((i + 3))
  done
  xcodebuild -create-xcframework "${args[@]}" -allow-internal-distribution -output "Carthage/Build/$scheme.xcframework"  # ast-grep-ignore: bash-empty-array-nounset -- the lower schemes come with the split layout, which fills lower_args
done
# Diagnostic: what each simulator binary loads at run time, and which Swift package products were built as frameworks.
# Apps that embed only the xcframeworks above stop at launch when one of these needs another dynamic framework.
for binary in Carthage/Build/*.xcframework/*simulator*/*.framework; do
  [[ -d "$binary" ]] || continue
  echo "otool -L $binary"
  otool -L "$binary/$(basename "$binary" .framework)" | grep -E '@rpath|@loader_path|@executable_path' || true
done
echo "Package product frameworks of the archive builds:"
find "$WORK" -type d -name '*.framework' \( -path '*PackageFrameworks*' -o -name '*PackageProduct*' -o -name 'CYLDealloc*' \) 2>/dev/null |
  sed "s|^$WORK/||" || true
touch "$STAMP"
echo "$OUTPUT ($SHA, $SLICES)"
