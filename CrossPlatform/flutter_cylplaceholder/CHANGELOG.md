# Changelog

## Unreleased

- The pub.dev package is renamed `flutter_cylplaceholder` -> `cyl_table_view_place_holder` (pub.dev cannot rename a package: the old name stays at 2.0.2 and is to be discontinued with this package as its replacement). Imports change from `package:flutter_cylplaceholder/...` to `package:cyl_table_view_place_holder/...`; `lib/cyl_table_view_place_holder.dart` re-exports the existing library. No code changes: class names, method channels, view types, the Android namespace and the repository folder are unchanged. The iOS pod and SwiftPM package carry the new name (`cyl-table-view-place-holder`).

## 2.0.2

- Android: the JitPack repository (CYLDeallocBlockExecutor, needed by `cyltableviewplaceholder` 0.1.0 through CYLTabBarController 1.101.0) is added to every project of the app (`rootProject.allprojects`), not only to the plugin, so `flutter build apk` resolves the app's runtime classpath.

## 2.0.1

- The version follows the release tag of the repository (pub.dev automated publishing, tag pattern `{{version}}`); published by `release.yml`.

## 0.0.1

- First version on pub.dev. A placeholder item (animation plus title) over CYLTabBarController's `CYLAnimationView`.
- Depends on `flutter_cyltabbar` ^1.101.0 from pub.dev (before: a git dependency on CYLTabBarController).
