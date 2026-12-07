# Changelog

## 2.0.2

- Android: the JitPack repository (CYLDeallocBlockExecutor, needed by `cyltableviewplaceholder` 0.1.0 through CYLTabBarController 1.101.0) is added to every project of the app (`rootProject.allprojects`), not only to the plugin, so `flutter build apk` resolves the app's runtime classpath.

## 2.0.1

- The version follows the release tag of the repository (pub.dev automated publishing, tag pattern `{{version}}`); published by `release.yml`.

## 0.0.1

- First version on pub.dev. A placeholder item (animation plus title) over CYLTabBarController's `CYLAnimationView`.
- Depends on `flutter_cyltabbar` ^1.101.0 from pub.dev (before: a git dependency on CYLTabBarController).
