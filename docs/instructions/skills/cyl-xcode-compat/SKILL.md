---
name: cyl-xcode-compat
description: Maintain Xcode project format, deployment targets, schemes, and CocoaPods compatibility for this repository.
---

# Xcode compatibility

Use this skill when changing an Xcode project, scheme, build configuration,
deployment target, or podspec.

- The library podspec minimum is iOS 15.0 (raised from 12.0 on 2026-11-20; CI builds and tests 15.0). Runnable projects' Podfiles follow
  the iOS 15.0 and CocoaPods `post_install` checks in `instructions.md`;
  these settings do not change the library's published minimum. Availability-check
  newer APIs.
- CYLTabBarController is a CocoaPods dependency in every Podfile that uses it: by commit
  (`:git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => '<40 characters>'`), the
  newest commit by committer timestamp on any branch, found before every build with
  `scripts/resolve-cyltabbarcontroller-commit.sh [--write <Podfile>...]`; never a version, tag or branch.
  Only a project named CYLTabBarController uses `:path` (relative, to the folder containing the podspec).
  Run `pod install`, or `pod update CYLTabBarController` when a lock pins an older commit
  (`instructions.md`, "Depending on CYLTabBarController").
- Example Podfiles list no refresh pod besides CYLRefresh (`instructions.md`, "One refresh library: CYLRefresh").
- `CYLTableViewPlaceHolder.xcodeproj/project.pbxproj` uses object version 46
  and compatibility version `Xcode 3.2`. Keep explicit file references; do not
  silently switch to synchronized groups or a newer project format.
- Keep the example's shared scheme and all source, bundle, privacy manifest,
  and license target memberships intact. Do not add a dependency on generated
  `Pods/` for the example. The main example app (target `CYLTableViewPlaceHolder`)
  is Swift: it depends on, links and embeds the `CYLTableViewPlaceHolderFramework`
  target and imports its module `CYLTableViewPlaceHolder` (the app's own Swift module is
  `PRODUCT_MODULE_NAME = CYLTableViewPlaceHolderExample`, because both products are named
  `CYLTableViewPlaceHolder`); it no longer compiles the core sources itself. The core bundle,
  privacy manifest and licenses stay in both targets' Copy Bundle Resources.
- Xcode 27 simulator SDKs require iOS 15 or later during builds. Project
  configurations use a simulator SDK-specific override; if needed, supply
  `IPHONEOS_DEPLOYMENT_TARGET=15.0` to `xcodebuild`, or set
  `XCODE_XCCONFIG_FILE="$PWD/scripts/pod-lint.xcconfig"` when linting with that
  toolchain. This is a validation override, not a change to the library minimum.
- Do not copy simulator UUIDs, signing identities, development teams, or local
  paths from another repository. Select an available simulator at runtime.
- After editing a project, parse it with `xcodeproj`, inspect its build phases,
  and build the example. Report any Xcode version not actually verified.

## Integration paths and minimum versions (for integrators)

Verified in the source at commit `2ee30e88` on 2026-12-16 (learn-codebase run, `docs/instructions/learn-codebase/notes/`); nothing was built or run.

- **CocoaPods** (`CYLTableViewPlaceHolder.podspec:3,15,16`): version `2.0.5`, iOS 15.0 minimum, static framework, default subspec `Core`. `Core` depends on `CYLAnimatedItem/Core` and `CYLBadge` from the CYLTabBarController repository, so the Podfile must pin them (`:git` plus `:commit`; see `Examples/Example-Scenarios/Podfile`). This pod itself must come from Git too (`:git` and `:tag`, since trunk stops at 1.1.0); `CYLUtils` needs the same pin, and the complete block pins `CYLDeallocBlockExecutor` too: https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Placeholder-Usage.md.
- **Animation needs an animation subspec** of this pod (`Lottie`, `LottieSwift`, `PAG`, `PAGEnterprise`, `Rive`, `SVGA`, `GIF`); adding `CYLAnimatedItem/<Type>` alone shows still images only. `PAG` and `PAGEnterprise` exclude each other (`CYLTableViewPlaceHolder.podspec:62-117`).
- **Swift Package Manager** (`Package.swift:1,15-30`): swift-tools-version 6.1 (Xcode 16.3 or later), iOS 15, product `CYLTableViewPlaceHolder`. The traits `Lottie`, `Rive`, `PAG` and `SVGA` are off by default; with none enabled, animations show their still image. Depend on the mirror `CYLTableViewPlaceHolder-Swift` with `from: "2.0.5"` (it works; `revision:` only pins one exact commit).
- **Carthage:** `Cartfile` pins CYLTabBarController (`ca4caa27` at this commit); the XCFramework zip contains `CYLTableViewPlaceHolder.bundle`. An app that embeds only some of the dependency frameworks crashes in dyld with "Library not loaded" (`scripts/cyltabbarcontroller-xcframework.sh:98-100`).
- **React Native iOS example:** `use_frameworks! :linkage => :static`, deployment target 15.1 for RN 0.76 (`CrossPlatform/react-native-cylplaceholder/example/ios/Podfile`).
- **Android:** the core modules use minSdk 23, compileSdk 35, JVM 17 (`android/placeholder/build.gradle.kts:15-18`); the Flutter plugin's own Android module uses minSdk 24, compileSdk 36 (`CrossPlatform/flutter_cylplaceholder/android/build.gradle.kts:35,49`). Maven group `io.github.chenyilong`.
- **Unverified:** whether every path resolves to the same native version; the SwiftPM tests were never built (their own comments say so).
