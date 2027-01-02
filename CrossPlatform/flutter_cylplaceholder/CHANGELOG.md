# Changelog

## Unreleased

- New: `CYLPlaceholderHUD.progressStyle` (`box`, `topBar`), `topBarHeight` and `topBarLabel`, and `CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed`.
- `graceTimeInterval` now delays `showProgress` too, and is sent to the native HUD.
- Changed looks: the refresh finish marks and the HUD success / error / info marks changed, and the default pull arrow is drawn at 15 x 40 (it was fitted into `iconSize`).
- `titleColor` and `iconColor` now reach the native placeholder view.
- The iOS half needs `CYLTableViewPlaceHolder-Swift` 2.0.5 or later.

## 2.0.5

- 2.0.4 never reached pub.dev (its publish job was refused), so this release carries the 2.0.4 changes below as well.
- `CYLPlaceholderNative` gained `platformViewBuilder`: a host that sets it (HarmonyOS, through `cyl_table_view_place_holder_ohos`) shows its own platform view, and the refresh stays the Dart implementation there.
- The `sdk` constraint of this package is `^3.11.0` (was `^3.13.7`) for the HarmonyOS host. `cyl_tab_bar_controller` 1.101.x still needs Dart 3.13.7, so that stays the effective minimum until upstream lowers it.
- The Android native halves now default to `io.github.chenyilong:cyl-table-view-place-holder(-refresh)` 1.101.2 from Maven Central (was 0.1.1), the version floor of CYLTabBarController master. `-refresh-rive` is from source only and is not published in this release.
- iOS needs Flutter's Swift Package Manager support: `cyl_tab_bar_controller` has no podspec, so there is no CocoaPods route. The pubspec and the release tag are equal (2.0.5).

## 2.0.4

- Depends on `cyl_tab_bar_controller: ^1.101.1` (the renamed `flutter_cyltabbar`) instead of `flutter_cyltabbar`. No code changed; imports `package:flutter_cyltabbar/` became `package:cyl_tab_bar_controller/`.
- Android: the native halves are now `io.github.chenyilong:cyl-table-view-place-holder` and `cyl-table-view-place-holder-refresh` 0.1.1 (renamed from `cyltableviewplaceholder(-refresh)` 0.1.0), which depend on the tab bar's `cyl-animated-item` and `cyl-badge` 1.101.1.

## 2.0.3

- Renamed on pub.dev from `flutter_cylplaceholder` to `cyl_table_view_place_holder` (the iOS pod name in snake_case, the naming rule of all ChenYilong packages). Migrate: replace the dependency `flutter_cylplaceholder` with `cyl_table_view_place_holder` and the imports `package:flutter_cylplaceholder/` with `package:cyl_table_view_place_holder/`. No code changed; channel and platform view names are unchanged. `flutter_cylplaceholder` 2.0.2 is its last version.

## 2.0.2

- Android: the JitPack repository (CYLDeallocBlockExecutor, needed by `cyltableviewplaceholder` 0.1.0 through CYLTabBarController 1.101.0) is added to every project of the app (`rootProject.allprojects`), not only to the plugin, so `flutter build apk` resolves the app's runtime classpath.

## 2.0.1

- The version follows the release tag of the repository (pub.dev automated publishing, tag pattern `{{version}}`); published by `release.yml`.

## 0.0.1

- First version on pub.dev. A placeholder item (animation plus title) over CYLTabBarController's `CYLAnimationView`.
- Depends on `flutter_cyltabbar` ^1.101.0 from pub.dev (before: a git dependency on CYLTabBarController).
