# react-native-cylplaceholder example

React Native 0.76.9 app, a demo menu (`App.tsx`) with seven pages in `pages/` (the last two, `PlaceholderStackPage` and `HUDPage`, use the native `CYLPlaceholderStack` and `CYLPlaceholderHUD`; the animated icon needs a Lottie library in the app, which this example does not add): `RefreshPage` (a `FlatList` inside the native `CYLRefreshContainer`: pull down to refresh, pull up to load more, "no more data" after page 3, `CYLPlaceholderView` as the empty state), `PagingPage` (`CYLRefreshPaging` supplies the pages) and `ErrorPlaceholderPage` (a failed first load shows `CYLPlaceholderView`, a tap retries). `RefreshStylesPage` (iOS and Android: chips choose `headerStyle` / `footerStyle`) and `SecondFloorPage` (iOS and Android: `secondaryTriggerOffset`, `secondaryOpen`, the floor child; its footer variant works on iOS only, because the page sets no `footerStyle` and Android's default auto footer has no floor) port the Flutter styles and second floor pages. Android and iOS: `ios/` is the iOS project (`CYLExample`, Swift, old architecture, UIScene lifecycle; the stack and HUD pages render nothing there yet, TODO).

| Step | Command |
|:---|:---|
| Publish the native components | from the repository root: `bash android/gradlew -p android -PcylTabBarDir=<CYLTabBarController checkout>/Example-Android :placeholder:publishToMavenLocal :merged:publishToMavenLocal` |
| Install | `npm install` (here) |
| Build | `cd android && ./gradlew :app:assembleDebug` |
| Run | `npx react-native start`, then install `android/app/build/outputs/apk/debug/app-debug.apk` and `adb reverse tcp:8081 tcp:8081` |

The library's own `android/` build uses a newer Android Gradle plugin than React Native 0.76, so `react-native.config.js` turns autolinking off for Android and `android/cyl-rn` compiles the library's Kotlin sources instead; `MainApplication` adds `CYLPlaceholderPackage` by hand. New architecture is off (the container is an old-architecture view manager).

| iOS | Step | Command |
|:---|:---|:---|
| Install | `npm install`, then in `ios/`: `RCT_NEW_ARCH_ENABLED=0 CYL_TAB_BAR_CONTROLLER_DIR=<CYLTabBarController checkout at the Cartfile commit> pod install` (APFS volume, not exFAT) | |
| Build | | `xcodebuild build -workspace CYLExample.xcworkspace -scheme CYLExample -configuration Debug -destination 'platform=iOS Simulator,id=<UDID>' -derivedDataPath <dir>` |
| Run | | `npx react-native start --port 8099`, install the app, `xcrun simctl spawn <UDID> defaults write org.cyl.placeholder.reactnative.example RCT_jsLocation localhost:8099`, launch it |
