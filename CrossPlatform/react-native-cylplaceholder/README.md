# react-native-cylplaceholder

CYLTableViewPlaceHolder for React Native, as a thin layer over CYLTabBarController's `cyl-tab-bar-controller-react-native`:
`CYLPlaceholderItem` is upstream's `CYLAnimationView` plus a title, and the package re-exports `CYLAnimationView`. This widget has
no native code of its own and no engine logic: both native halves of upstream's view wrap `CYLAnimatedItemView`, the parent of this
project's native `CYLPlaceholderView`. The package also contains native refresh, placeholder stack and HUD views for Android and iOS (below).

```tsx
import { CYLPlaceholderItem } from 'cyl-table-view-place-holder-react-native/item';

<CYLPlaceholderItem
  file="CYLPlaceholderEmptyBox.json"
  title={t('emptyTitle')}
  animationSpeed={1.5}
  animationLoops
  animationRestartToken={token} // grows: plays again ("restartAnimation" elsewhere)
/>
```

| Name | Meaning |
|:---|:---|
| `animationSpeed`, `animationLoops` | Upstream's names, applied live. |
| `animationRestartToken`, `ref.restart()` | Restart; there is no separate `restartAnimation()`. |

## Install

```sh
npm install cyl-table-view-place-holder-react-native
npm install cyl-tab-bar-controller-react-native   # only for the /item entry (CYLPlaceholderItem)
```

The animated item lives in its own entry point, `cyl-table-view-place-holder-react-native/item`, so an app that only uses the refresh API
(`import { CYLRefresh } from 'cyl-table-view-place-holder-react-native'`) does not need `cyl-tab-bar-controller-react-native` at all: it is an optional peer
dependency. The `/item` entry needs React Native 0.80 or newer (tested with 0.89.1): Metro resolves package exports by default only from 0.79, and the peer imports `codegenNativeCommands` from `react-native`, which exists from 0.80. The main entry is not affected (Android build tested with 0.76.9 and 0.89.1). The apps add the animation libraries they need (iOS subspec, Android dependency), as upstream documents.

**iOS: the Podfile needs these pods; the iOS half does not build without them.** CocoaPods trunk stops at `CYLTableViewPlaceHolder` 1.1.0, the old
Objective-C pod, and it has no `CYLBadge` at all (trunk has been read-only since 2026-12-02). The podspec of this package asks for
`CYLTableViewPlaceHolder >= 2.0.5`, so `pod install` fails with a clear message instead of taking 1.1.0, until the app takes every pod from Git:

```ruby
use_frameworks! :linkage => :static   # CYLRefresh is Swift: CocoaPods hands over a module only for frameworks

target 'MyApp' do
  config = use_native_modules!   # your template's lines stay as they are; add the pods below

  pod 'CYLTableViewPlaceHolder', :git => 'https://github.com/ChenYilong/CYLTableViewPlaceHolder.git', :tag => '2.0.5'
  # Animation engines are optional subspecs, for example: pod 'CYLTableViewPlaceHolder/Rive', :git => ..., :tag => '2.0.5'
  %w[CYLAnimatedItem CYLBadge CYLUtils].each do |name|
    pod name, :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'b10d47028f4a5e19f3ba60a362534cfe3fa86a4b'
  end
  pod 'CYLDeallocBlockExecutor', :git => 'https://github.com/ChenYilong/CYLDeallocBlockExecutor.git', :commit => '7c636dde08e6d54174a7b58423c1f6002ae5208d'
  # Only for the /item entry (cyl-tab-bar-controller-react-native): CYLTabBarController (its podspec names it without a version, and trunk's newest is 1.99.72)
  # and an animation engine of CYLAnimatedItem, which its Objective-C bridge needs (GIF needs no third-party library; others: Lottie, SVGA, Rive, PAG).
  pod 'CYLTabBarController', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'b10d47028f4a5e19f3ba60a362534cfe3fa86a4b'
  pod 'CYLAnimatedItem/GIF', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'b10d47028f4a5e19f3ba60a362534cfe3fa86a4b'

  # keep your template's use_react_native! call (after the pods) and post_install here
end
```

The commit is the tag 1.101.2 of CYLTabBarController (`cyl-tab-bar-controller-react-native` 1.101.2 needs the iOS sources of that version; every pod taken from that repository must be the same commit, because its podspec pins the others to its own version). `CYLDeallocBlockExecutor` is the commit `CYLUtils` resolves to.

## CYLRefreshPaging on the native container

`CYLRefreshPagingContainer` puts a `CYLRefreshPaging` on the native `CYLRefreshContainer` (Android: header and load-more footer;
iOS: header and the back footer). The pager keeps loading and ending pages through its JavaScript header and footer; the
container only shows their state:

| Container prop | From the pager |
|:---|:---|
| `refreshing` / `enabled` | `header.isRefreshing` / `header.refreshEnabled` |
| `loadingMore` / `noMoreData` / `loadMoreEnabled` | `footer.isRefreshing` / `footer.isNoMoreData` / a footer with `refreshEnabled` |
| `onRefresh` / `onLoadMore` | `paging.refresh()` / `paging.loadMore()` |

```tsx
<CYLRefreshPagingContainer paging={paging}><FlatList data={paging.items ?? []} /* ... */ /></CYLRefreshPagingContainer>
```

Without the native half (`isCYLRefreshContainerAvailable()`; HarmonyOS today) it shows its children as they are, with no pull; use `CYLRefresh` for a pull there. The prop mapping is covered
by `test/refresh_paging_container.test.ts` (`node --test`); the component is only type-checked (`tsc` not run here) and was not
run on a device.

## Tests

`npm ci --ignore-scripts`, then `npm test` (Node 22.6 or newer): the `node --test` unit tests and the `react-test-renderer` tests of `test/renderer` (test-only devDependencies; `react-native` is stubbed).

Type check (manual; `npm run typecheck` alone fails because `typescript` is not a devDependency, and no CI job runs it): `npm ci --ignore-scripts`, then `npm i --no-save --ignore-scripts typescript@5 @types/node@22 @types/react@18`, then `npx tsc`. Without `react-native` and `cyl-tab-bar-controller-react-native` installed it prints 27 errors on 2026-12-25 and no others: `TS2307` (cannot find those two modules) and the `TS7006` / `TS7031` implicit-any errors that follow from them. Any other error is a real one. `test/renderer` is outside the check (`tsconfig.json` `exclude`).

## CYLPlaceholderStack and CYLPlaceholderHUD on the Android native components

`CYLPlaceholderStack` is the Android `CYLPlaceholderStackView` as a view, `CYLPlaceholderHUD` drives the Android
`CYLPlaceholderHUD` over the current activity's content view (both through the core's `CYLPlaceholderBridge` /
`CYLPlaceholderHUDBridge`, registered by `CYLPlaceholderPackage`). The components are the configuration dictionary of
`docs/Placeholder-Scenarios.md`; the `CYLPlaceholderComponent` builders (`icon`, `hint`, `button`, `separator`) make it. iOS has
both too (2026-11-24, built and run on the iOS 27.2 simulator, `docs/Task-Log.md`: `ios/CYLPlaceholderStackHostView.swift`, `CYLPlaceholderHUDController.swift`, the
React-facing `CYLPlaceholderStackManager.swift` / `CYLPlaceholderHUDModule.swift` and `CYLPlaceholderReactBridge.m`, over the core's
`CYLPlaceholderBridge` / `CYLPlaceholderHUDBridge`; the HUD covers the topmost view controller of the foreground window). On iOS
`restartToken` restarts only when it grows (on both platforms; Android restarted on any change until 2026-11-24), and an action given by a catalog name (`"retry"`) comes back
as given. Without the native half (`isCYLPlaceholderStackAvailable()`, `isCYLPlaceholderHUDAvailable()`; HarmonyOS today) the stack is drawn by
`CYLPlaceholderStackFallback` (plain views, glyph icons, no animation, no `scenario` names) and the HUD drives a JavaScript state
machine that `CYLPlaceholderHUDHost` draws over its children: put the host once near the root of the screen that shows a HUD. The host
needs React 18 (`useSyncExternalStore`).

```tsx
const hud = new CYLPlaceholderHUD();
hud.showProgress(0.5, 'Uploading'); hud.showSuccessWithStatus('Saved'); hud.dismissWithDelay(1);
<CYLPlaceholderStack
  components={[CYLPlaceholderComponent.icon({ style: 'cloudOff', title: 'Failed', animationLoops: true }), CYLPlaceholderComponent.button('Retry', 'retry')]}
  restartToken={token} // grows: every animation plays again; ref.restartAnimation() does the same
  onAction={(action) => { /* 'retry' */ }}
/>
```

| Native | Names |
|:---|:---|
| `CYLPlaceholderStack` props | `components`, `scenario`, `backgroundAction`, `restartToken`, event `onAction(action)`, command `restartAnimation` |
| `CYLPlaceholderHUD` methods | `show`, `showWithStatus`, `showProgress`, `setStatus`, `showInfoWithStatus`, `showSuccessWithStatus`, `showErrorWithStatus`, `showComponents` (a component's `action` is a function), `popActivity`, `dismiss`, `dismissWithCompletion`, `dismissWithDelay`, `dispose` |

`CYLPlaceholderHUD` keeps no state of its own (no `visible`, `state`, `style`, `maskType` of the Dart class: the native HUD's
defaults apply; the Dart-only look fields are a TODO). Tests: 9 Robolectric tests in
`android/src/test/.../CYLPlaceholderStackAndHUDTest.kt`, 4 `node --test` tests in `test/placeholder_hud.test.ts`.

## Not covered (TODO)

The native placeholder's repeat count N > 1, its Reduce Motion policy, the scenario catalog and status views are not in
this package. The Android native container (header, footer) builds and runs in `example/` on an emulator (docs/Refresh-Library-Parity.md); the iOS half (`ios/`, header, back footer, `example/ios`) builds and runs on the iOS 27.2 simulator with real gestures (docs/Refresh-Library-Parity.md, row 5); the iOS placeholder stack and HUD run on the iOS 27.2 simulator (see above). MIT, see `LICENSE`.
