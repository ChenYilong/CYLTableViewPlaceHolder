---
name: cyl-xcode-compat
description: Maintain Xcode project format, deployment targets, schemes, and CocoaPods compatibility for this repository.
---

# Xcode compatibility

Use this skill when changing an Xcode project, scheme, build configuration,
deployment target, or podspec.

- The library podspec minimum is iOS 15.0 (raised from 12.0 on 2026-11-20; CI builds and tests 15.0). Availability-check
  newer APIs.
- The iOS examples (the root example and `Examples/`) use Swift Package Manager only: no `Podfile`, `Podfile.lock`
  or `pod install` (`docs/instructions/examples.md`). CYLTabBarController comes from the mirror
  `CYLTabBarController-Swift`, by version.
- A Podfile that remains (the Flutter and React Native iOS examples, the ones `Tests/run-tests.rb` and
  `run-animation-tests.rb` generate) pins CYLTabBarController by commit
  (`instructions.md`, "Depending on CYLTabBarController") and follows the iOS 15.0 `post_install` check there.
- Examples use no refresh library besides CYLRefresh (`instructions.md`, "One refresh library: CYLRefresh").
- `CYLTableViewPlaceHolder.xcodeproj/project.pbxproj` uses object version 46
  and compatibility version `Xcode 3.2`. Keep explicit file references; do not
  silently switch to synchronized groups or a newer project format.
- Keep the example's shared scheme and all source, bundle, privacy manifest,
  and license target memberships intact. Do not add a dependency on generated
  `Pods/` for the example. The main example app (target `CYLTableViewPlaceHolder-App`,
  product and scheme `CYLTableViewPlaceHolder`) is Swift: it links the `CYLTableViewPlaceHolder` product of the root
  `Package.swift` (local package reference `.`); the app's own Swift module is `CYLTableViewPlaceHolderExample`. The
  `CYLTableViewPlaceHolderFramework` target stays for Carthage. The core bundle, privacy manifest and licenses stay in both
  targets' Copy Bundle Resources.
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

- **CocoaPods** (`CYLTableViewPlaceHolder.podspec:3,15,16`): version `2.0.5`, iOS 15.0 minimum, static framework, default subspec `Core`. `Core` depends on `CYLAnimatedItem/Core` and `CYLBadge` from the CYLTabBarController repository, so a CocoaPods app's Podfile must pin them (`:git` plus `:commit`; see `docs/instructions/code.md`, "Depending on CYLTabBarController"). This pod itself must come from Git too (`:git` and `:tag`, since trunk stops at 1.1.0); `CYLUtils` needs the same pin, and the complete block pins `CYLDeallocBlockExecutor` too: <https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Placeholder-Usage.md>.
- **Animation needs an animation subspec** of this pod (`Lottie`, `LottieSwift`, `PAG`, `PAGEnterprise`, `Rive`, `SVGA`, `GIF`); adding `CYLAnimatedItem/<Type>` alone shows still images only. `PAG` and `PAGEnterprise` exclude each other (`CYLTableViewPlaceHolder.podspec:62-117`).
- **Swift Package Manager** (`Package.swift:1,15-30`): swift-tools-version 6.1 (Xcode 16.3 or later), iOS 15, product `CYLTableViewPlaceHolder`. The traits `Lottie`, `Rive`, `PAG` and `SVGA` are off by default; with none enabled, animations show their still image. Depend on the mirror `CYLTableViewPlaceHolder-Swift` with `from: "2.0.5"` (it works; `revision:` only pins one exact commit).
- **Carthage:** `Cartfile` pins CYLTabBarController (`ca4caa27` at this commit); the XCFramework zip contains `CYLTableViewPlaceHolder.bundle`. An app that embeds only some of the dependency frameworks crashes in dyld with "Library not loaded" (`scripts/cyltabbarcontroller-xcframework.sh:98-100`).
- **React Native iOS example:** `use_frameworks! :linkage => :static`, deployment target 15.1 for RN 0.76 (`CrossPlatform/react-native-cylplaceholder/example/ios/Podfile`).
- **Android:** the core modules use minSdk 23, compileSdk 35, JVM 17 (`android/placeholder/build.gradle.kts:15-18`); the Flutter plugin's own Android module uses minSdk 24, compileSdk 36 (`CrossPlatform/flutter_cylplaceholder/android/build.gradle.kts:35,49`). Maven group `io.github.chenyilong`.
- **Unverified:** whether every path resolves to the same native version; the SwiftPM tests were never built (their own comments say so).
