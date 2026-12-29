# CYLTableViewPlaceHolder for Swift Package Manager (source mirror)

This repository is a **source mirror** of [ChenYilong/CYLTableViewPlaceHolder](https://github.com/ChenYilong/CYLTableViewPlaceHolder),
made for Swift Package Manager (SwiftPM). It holds `Package.swift`, the library in `CYLTableViewPlaceHolder/`, its `Tests/`, `Package.resolved`, the `LICENSE` and the agent skills (`.agents/skills/`, `.claude-plugin/`),
so adding it to a project downloads about one megabyte, not the 1.1 GB of the whole repository (its pull request refs and screenshots history stay behind). Do not edit it: every file is replaced when the mirror is
synced (`scripts/sync-spm-mirror.sh` in the source repository). Issues and pull requests belong to the source repository.

This copy: branch `@BRANCH@`, source commit `@SHA@`.

```swift
dependencies: [
    .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git", from: "2.0.5"),
],
targets: [
    .target(name: "YourApp", dependencies: [
        .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder-Swift"),
    ]),
]
```

`from: "2.0.5"` works (the Flutter plugin of this repository resolves the mirror that way); use `revision:` only to pin one exact commit. iOS 15 or later; Swift tools 6.1 (Xcode 16.3) or later.

## Integrate step by step with the agent skills

Everything below was read from the source at the commit shown above and checked in the code; nothing was built or run on a device. Items marked **(unverified)** are the exceptions. Use one release tag for the library **and** the skills; the examples say `<tag>` (for example `2.0.5`, the latest tag when this page was written).

### 0. What you need

- Your app project and **Claude Code** (any agent that reads `.agents/skills` works too; see step 2).
- iOS: iOS 15.0 or later. SwiftPM needs Xcode 16.3 or later (swift-tools-version 6.1); CocoaPods and Carthage need their usual tools.
- Network access to GitHub from your machine (the skills and the packages come from this repository and from CYLTabBarController).

### 1. Pick the release

Choose a tag of this mirror and use it everywhere. The podspec version of the same release is the tag (`CYLTableViewPlaceHolder.podspec`, `s.version`). Do not mix a library tag with the skills of another tag.

### 2. Install the skills

```sh
# add this repository as a plugin marketplace, pinned to the tag (the #<ref> form is in the Claude Code docs; unverified against this mirror)
claude plugin marketplace add ChenYilong/CYLTableViewPlaceHolder-Swift#<tag>
claude plugin install cyltableviewplaceholder-skills@cyltableviewplaceholder
claude plugin list
```

Restart the Claude Code session. The skills now appear as `/cyltableviewplaceholder-skills:<skill>`, and Claude also picks one when your request matches its description. The plugin lists five integrator skills (the others in `.agents/skills/` are this project's maintainer process):

| Skill | Use it to |
| --- | --- |
| `cyl-api-map` | find where each API lives, per platform |
| `cyl-xcode-compat` | check install paths, minimum versions and Xcode project rules |
| `ios-localization` | localize the texts the component shows |
| `ios-accessibility` | make the screens VoiceOver, Dynamic Type and Reduce Motion friendly |
| `accessibility-audit` | audit the result |

Without the plugin: copy `.agents/skills/` from this tag into your project. Update later with `claude plugin marketplace update cyltableviewplaceholder` and `claude plugin update cyltableviewplaceholder-skills@cyltableviewplaceholder`; remove with `claude plugin uninstall cyltableviewplaceholder-skills@cyltableviewplaceholder`.

### 3. Add the library to your app

**iOS with Swift Package Manager** (this repository). In `Package.swift` (`from: "2.0.5"` works; `revision:` only to pin one exact commit) or in Xcode, "Add Package Dependencies", the URL of this repository, rule "Up to Next Major Version", 2.0.5:

```swift
dependencies: [
    .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git", from: "2.0.5"),
],
targets: [
    .target(name: "YourApp", dependencies: [
        .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder-Swift"),
    ]),
]
```

The package has four traits, `Lottie`, `Rive`, `PAG` and `SVGA`, all **off** by default. With none on, animated placeholders show their still image. To play an animation, turn on the engine you use (Xcode 16.3 or later: the package's trait list in the dependency settings; in a manifest: `traits: ["Lottie"]`). Tell the agent which engine you want; do not enable all of them (PAG is a 63 MB binary).

**iOS with CocoaPods** (the source repository's podspec, version = tag): iOS 15.0, static framework, default subspec `Core`. `Core` needs `CYLAnimatedItem/Core` and `CYLBadge` from the CYLTabBarController repository, which are not on the CocoaPods trunk: pin them with `:git` and `:commit`. This pod itself must come from Git too (`:git` and `:tag`, since trunk stops at 1.1.0); `CYLUtils` needs the same pin, and the complete block pins `CYLDeallocBlockExecutor` too: https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Placeholder-Usage.md. For animation add **one of this pod's subspecs** (`Lottie`, `LottieSwift`, `PAG`, `PAGEnterprise`, `Rive`, `SVGA`, `GIF`); adding `CYLAnimatedItem/<Type>` alone shows still images only, and `PAG` and `PAGEnterprise` exclude each other.

**iOS with Carthage:** the release carries `CYLTableViewPlaceHolder.xcframework.zip` with the resource bundle inside. Embed every dependency framework, not some of them, or the app crashes at launch with "Library not loaded".

**Other platforms** (the packages are published from the same source repository; names and versions below are from the source at this tag):

| Platform | Package | Notes |
| --- | --- | --- |
| Android | Maven group `io.github.chenyilong`: `cyl-table-view-place-holder`, `-refresh` (`-refresh-rive`: from source only, not on Maven Central) | minSdk 23, compileSdk 35, JVM 17. Animation engines (Lottie, libpag, rive) are found by reflection: add the libraries you want. A native Android app also needs the JitPack repository, because `cyl-utils` 1.101.1 depends on `com.github.ChenYilong.CYLDeallocBlockExecutor:cyl-dealloc-block-executor-core:1.4.0`, which is not on Maven Central or Google: `maven("https://jitpack.io") { content { includeGroupByRegex("com\\.github\\.ChenYilong(\\..+)?") } }`. Flutter and React Native apps get JitPack automatically. |
| Flutter | pub.dev `cyl_table_view_place_holder` | import `package:cyl_table_view_place_holder/cyl_table_view_place_holder.dart`; the old name `flutter_cylplaceholder` is gone; Dart >= 3.13.7, Flutter >= 3.41.0. |
| WeChat Mini Program | npm `cyl-table-view-place-holder-miniprogram` | dark mode needs `"darkmode": true` in `app.json`. |
| React Native | npm `cyl-table-view-place-holder-react-native` | iOS needs `use_frameworks! :linkage => :static`. |
| HarmonyOS | `cyl-table-view-place-holder`: from source only, not on ohpm in this release | API 21 target; the app calls three startup functions (step 5). |

Registry availability changes with each release: check the registry before you rely on a version **(unverified for this tag)**.

### 4. Let the skills drive the integration

Open your project in Claude Code and work through these requests in order. Replace the bracketed parts; each request names a skill so the right one is loaded.

1. **Check the project.** "Use cyl-xcode-compat to check that my project can take CYLTableViewPlaceHolder <tag> with Swift Package Manager (or CocoaPods): deployment target, Xcode version, linking, and what I must pin."
2. **Choose the API.** "Use cyl-api-map: which API shows an empty-state placeholder on my [table view / collection view / SwiftUI screen], and which shows a loading or error scenario? Give me the file where it is declared."
3. **Implement.** "Add the placeholder to [screen] using that API, with the scenario [empty list / no network / page load failed], and a retry action." Review the diff yourself.
4. **Refresh and HUD (if you use them).** "Use cyl-api-map to add pull-to-refresh and the HUD to [screen]." On Android call `sharedHUD(container)` once before class-level HUD calls; on HarmonyOS set `CYLPlaceholderSharedHUD().containerView` first.
5. **Localize.** "Use ios-localization: the component ships seven languages (en, zh-Hans, zh-Hant, ja, ko, ru, uk); localize the titles and messages I pass in, and check Chinese variants." Your own texts are yours to localize; the library does not translate them.
6. **Accessibility.** "Use ios-accessibility on the placeholder screens, then accessibility-audit." The library respects Reduce Motion for play-once animations, but check your own labels.
7. **Build and run.** Build for a simulator and open the screens yourself. The skills read the source; they do not run your app.

### 5. Platform checklist (what an agent often misses)

- **HarmonyOS startup:** `cyl_updateColorMode(...)` at startup and on configuration change, `CYLPlaceholderAnimationSetDefaultContext(context)`, and the engine registration (`CYLAnimatedItemGIF/SVGA/PAG/Rive.register()` as you need); importing the core registers only the GIF animator. PAG and Rive native libraries are arm64-v8a only.
- **Android:** class-level HUD calls do nothing until `sharedHUD(container)` has been called; the layout throws if `CYLRefreshLayout` is inflated with more than three children.
- **Mini Program:** never edit the vendored `cyl-animated-item`, `cyl-badge` and `cyl-utils` folders; the refresh components need `cyl-animated-item` in their `usingComponents`.
- **React Native:** call `isCYLRefreshContainerAvailable`, `isCYLPlaceholderHUDAvailable` and `isCYLPlaceholderStackAvailable` before use; the list inside the refresh container needs its own background.
- **Badges (iOS):** `placeholderBadgeValue` and `badgeLabel` are deprecated; use `badgeAnchorView.cyl_badge`.

### 6. If something fails

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| Package resolution fails | Xcode older than 16.3 (the package needs Swift tools 6.1) | use Xcode 16.3 or later, and `from: "2.0.5"` |
| Animated placeholder shows a still image | no engine trait (SwiftPM) or no animation subspec (CocoaPods) | enable the trait or add the subspec |
| Crash at launch, "Library not loaded" (Carthage) | not every dependency framework embedded | embed all of them |
| `pod install` cannot find CYLAnimatedItem, CYLBadge or CYLUtils, or installs CYLTableViewPlaceHolder 1.1.0 | the first three are not on the trunk, and the trunk stops at 1.1.0 for this pod | take CYLAnimatedItem, CYLBadge and CYLUtils from the CYLTabBarController repository with `:git` and the same `:commit`, and this pod with `:git` and `:tag` |
| Skills do not show up | session not restarted, or plugin not installed | `claude plugin list`, restart the session |
| Skills describe different APIs than the code | tag mismatch | install the skills of the same tag as the library |

Report problems in the source repository, ChenYilong/CYLTableViewPlaceHolder. This mirror is replaced on every release and is not edited by hand.

The skills are guidance for an agent, written from reading the source (`docs/instructions/learn-codebase/` in the source repository). Check what an agent does against the headers, the source repository's README and your own tests.
