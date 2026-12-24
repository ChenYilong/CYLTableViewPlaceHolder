# cyl-table-view-place-holder-miniprogram

CYLTableViewPlaceHolder for WeChat Mini Program: the `cyl-placeholder` custom component with the 35 scenarios of
`CYLPlaceholderScenarioCatalog` (load failed, empty, permission, progress and success states), translated from the
Android module `android/placeholder` (itself the Kotlin port of the iOS library). Texts in English, Simplified
Chinese, Traditional Chinese, Japanese, Korean, Russian and Ukrainian.

## Install with npm

```bash
npm install cyl-table-view-place-holder-miniprogram@1.101.2
```

Then run WeChat DevTools' 工具 → 构建 npm (Tools → Build npm). The components land in
`miniprogram_npm/cyl-table-view-place-holder-miniprogram`:

```json
{
  "usingComponents": {
    "cyl-placeholder": "cyl-table-view-place-holder-miniprogram/cyl-placeholder/index",
    "cyl-placeholder-hud": "cyl-table-view-place-holder-miniprogram/cyl-placeholder-hud/index",
    "cyl-placeholder-status": "cyl-table-view-place-holder-miniprogram/cyl-placeholder-status/index",
    "cyl-refresh": "cyl-table-view-place-holder-miniprogram/cyl-refresh/index",
    "cyl-refresh-trailer": "cyl-table-view-place-holder-miniprogram/cyl-refresh/trailer/index"
  }
}
```

Every refresh component lives in `cyl-refresh/` (the trailer in `cyl-refresh/trailer/`).

```js
const { CYLPlaceholderAction, CYLRefresh } = require('cyl-table-view-place-holder-miniprogram')
```

Verified with `npm pack` → `npm install <tarball>` → 构建 npm in WeChat DevTools 2.02.2609250 (base library 3.17.6):
all five components and the `require` entry load with no error.

## Usage (copied components)

```json
{ "usingComponents": { "cyl-placeholder": "/components/cyl-placeholder/index" } }
```

```html
<cyl-placeholder wx:if="{{!rows.length}}" scenario="RetryButton" bind:action="onPlaceholderAction" />
```

```js
const { CYLPlaceholderAction } = require('/components/cyl-placeholder/cyl_placeholder')

Page({
  onPlaceholderAction(e) {
    if (e.detail.action === CYLPlaceholderAction.Retry) this.reload()
  },
})
```

Installed from npm (`npm i cyl-table-view-place-holder-miniprogram`, then DevTools > Tools > Build npm), the components are
`cyl-table-view-place-holder-miniprogram/cyl-placeholder/index` (and `…/cyl-placeholder-hud/index`, `…/cyl-placeholder-status/index`,
`…/cyl-refresh/index`) and the same API is `require('cyl-table-view-place-holder-miniprogram')`.

| Property | Type | Default | Meaning |
| --- | --- | --- | --- |
| `scenario` | String | `''` | A scenario name (`RetryButton` or `CYLPlaceholderScenarioRetryButton`) |
| `components` | Array | `null` | Your own components; replaces the scenario's (same shape as `componentsForScenario`) |
| `language` | String | `''` | `en`, `zh-Hans`, `zh-Hant`, `ja`, `ko`, `ru`, `uk`; empty follows `CYLPlaceholderLocalization.setLanguage`, then the WeChat language |
| `interactive` | Boolean | `true` | `false` ignores every tap |
| `backgroundAction` | String | `''` | Action of a tap on the background; empty uses the scenario's own |
| `imageBase` | String | `'./images/'` | Folder of the icons |
| `badgeValue` | any | `null` | Badge on the first icon: `null` none, `''` a dot, otherwise the text; `0` shows nothing, above 99 shows `99+` |
| `badgeAttributes` | Object | `null` | Badge style, with CYLBadge's keys (`color`, `textColor`, `font`, `radius`, `centerOffset`, `maximumNumber`, `animation`, …) |

Event `action`: `detail = { action, scenario, index }`, `index` is `-1` for a background tap. Actions are the
`CYLPlaceholderAction*` strings of iOS and Android (`CYLPlaceholderActionRetry`, `…ContactSupport`, `…OpenSettings`,
`…GoShopping`, `…Done`, `…ChooseManually`).

The badge is drawn by CYLBadge's `cyl-badge` (CYLTabBarController, copied into `src/cyl-badge`), centered on the top right
corner of the first icon; a screen reader reads it after the icon's title (a dot as "New content", localized). A stack
without an icon shows no badge. The position does not mirror in right-to-left languages.

```html
<cyl-placeholder scenario="NoMessages" badge-value="3" badge-attributes="{{ { centerOffset: { x: -4, y: 4 } } }}" />
```

## Configuration files

`CYLPlaceholderConfiguration` builds a placeholder from a configuration object or JSON file, with the keys of iOS and
Android (see `docs/Placeholder-Scenarios.md`, "Configuration files"):

```js
const { CYLPlaceholderConfiguration } = require('/components/cyl-placeholder/cyl_placeholder')
this.setData({ configuration: CYLPlaceholderConfiguration.readConfigurationFile('/configurations/ctrip.json') })
```

```html
<cyl-placeholder configuration="{{configuration}}" bind:action="onAction" bind:configerror="onConfigError" />
```

```json
{
  "scenario": "RetryOrContactSupport",
  "overrides": [{ "index": 1, "highlightStyle": "shrink" }, { "index": 3, "interactionEnabled": false }]
}
```

Top-level keys: `scenario`, `components`, `overrides`, `backgroundAction` (`""` turns it off),
`accessibilityIdentifier`. Component keys: `type` (`icon`, `hint`, `button`, `separator`, `item`), `title` / `text`
or `titleKey` / `textKey`, `animation`, `style` (an icon name such as `WifiOff`), `size`, `buttonStyle`, `action`,
`interactionEnabled`, `highlightStyle` (`dim`, `shrink`, `none`), `repeatCount` (`"loop"`, `"once"`, N),
`showsImageWhenAnimationEnds` (an icon's still image replaces its play-once animation when it ends; on for Success),
`spacingBefore`, `accessibilityIdentifier` (the element's `id`), `attributes` (`item`: title color, background
color, corner radius, content insets, minimum width). An invalid configuration renders nothing and sends
`configerror` with the reason; `CYLPlaceholderConfiguration.parse` throws it instead.

## Animations

31 scenarios have a Lottie file for their main icon (`CYLPlaceholderScenarioCatalog.lottieFileNameForScenario`),
shipped in `src/cyl-placeholder/animations`.

Every icon and animation of `cyl-placeholder`, `cyl-placeholder-hud`, `cyl-placeholder-status` and `cyl-refresh` is
drawn by `cyl-animated-item`, the CYLAnimatedItem component of
[CYLTabBarController](https://github.com/ChenYilong/CYLTabBarController/blob/feat/cross-platform-components/docs/Animated-Item.md)
(the counterpart of iOS `CYLAnimatedItemView`, which `CYLPlaceholderView` subclasses). It shows the animation once its
engine reports `ready`; until then, and after an `error` (no engine, a corrupt file, a failed download), the static
icon; its placeholder image only without a static icon. The first failure of a type logs once in the developer tools
which package to install. The component is copied unchanged into `src/cyl-animated-item` (with its default engine view
`src/cyl-animation-placeholder`) at the commit the repository's `Cartfile` pins (`src/cyl-animated-item/UPSTREAM_COMMIT`;
`npm run sync-animated-item` copies it again).

The package depends on no animation library. A page passes the engines it installs through the abstract nodes:
`animation` for Lottie (for example `cyl-lottie` from
[cyl-animated-item-lottie-miniprogram](https://github.com/ChenYilong/CYLTabBarController/tree/master/CrossPlatform/lottie-miniprogram)),
`cyl-pag-view`, `cyl-rive-view` and `cyl-svga-view` for PAG, Rive and SVGA files (cyl-animated-item-pag-miniprogram,
cyl-animated-item-rive-miniprogram, cyl-animated-item-svga-miniprogram). GIF needs no engine. A file whose engine is not passed keeps the static
icon.

```json
{ "usingComponents": { "cyl-lottie": "cyl-animated-item-lottie-miniprogram/cyl-lottie/index" } }
```

```html
<cyl-placeholder id="placeholder" scenario="EmptyCart" generic:animation="cyl-lottie"
                 animated loop="{{loop}}" speed="{{speed}}" />
```

`animated` switches between the animation and the static icon; `loop` and `speed` apply live;
`this.selectComponent('#placeholder').playAll()` (also `restartAnimation()`, or a growing `restart-token`) restarts every animation from frame 0. An engine needs the
properties `path`, `loop`, `speed`, `autoplay`, the events `ready` and `error`, and a `cyl_playFromStart()` method
(`cyl_animation()` returning an object with `addEventListener('complete')` for a `repeatCount` above 1), as
cyl-lottie has. `cyl-refresh`'s `headerIcons` / `footerIcons` and the HUD's `loadingAnimationFileName` /
`showImage(path)` take the same file types.

## HUD

`cyl-placeholder-hud` is `CYLPlaceholderHUD` (the SVProgressHUD-style loading box) for mini programs:

```html
<cyl-placeholder-hud id="hud" bind:action="onHUDAction" />
```

```js
onReady() {
  this.hud = this.selectComponent('#hud').hud
},
load() {
  this.hud.showWithStatus('Loading…')
  request().then(() => this.hud.dismiss(), () => this.hud.showErrorWithStatus("Couldn't load"))
},
```

Calls: `show`, `showWithStatus`, `showProgress(progress, status)` (negative = indeterminate), `setStatus`,
`showSuccessWithStatus` / `showErrorWithStatus` / `showInfoWithStatus` / `showImage(path, status)` (dismissed after
`displayDurationForString`), `showScenario(name)` / `showComponents(list)` (their buttons send the `action` event),
`popActivity`, `dismiss(completion)`, `dismissWithDelay(seconds, completion)`. Properties: `style` (`Automatic`,
`Light`, `Dark`), `maskType` (`None`, `Clear`, `Black`, `Gradient`; any but `None` blocks touches and sends `touch`
when tapped), `graceTimeInterval`, `minimumDismissTimeInterval`, `maximumDismissTimeInterval`,
`fadeInAnimationDuration`, `fadeOutAnimationDuration`; read-only `visible`, `state`, `status`, `progress`,
`activityCount`.

## Status bar

`cyl-placeholder-status` is `CYLPlaceholderStatusView`, the red "network unavailable" bar of CYLChatKit. Put it at
the top of the page, above the list:

```html
<cyl-placeholder-status visible="{{showsBar}}" shows-when-offline tappable bind:statustap="onStatusTap" />
<cyl-placeholder wx:if="{{showsPlaceholder}}" scenario="NetworkUnavailable" />
```

```js
const { CYLPlaceholderStatus, CYLPlaceholderStatusDisplay } = require('/components/cyl-placeholder/cyl_placeholder')
const display = CYLPlaceholderStatusDisplay.All // StatusBar, Placeholder, None
this.setData({ showsBar: CYLPlaceholderStatus.showsStatusBar(display), showsPlaceholder: CYLPlaceholderStatus.showsPlaceholder(display) })
```

Properties: `visible`, `showsWhenOffline` (watches `wx.onNetworkStatusChange`, sends `networkchange`), `tappable`
(sends `statustap`), `text`, `image`, `titleColor`, `backgroundColor`, `language`, `configuration` (a `statusBar`
dictionary). `CYLPlaceholderStatus.parseStatusConfiguration` reads `statusBar`, `display` and `showsWhenOffline` of a
configuration file. The bar's icon and design come from CYLChatKit (MIT, `LICENSE.CYLChatKit`).

## Example

Open this folder (`CrossPlatform/wechat-miniprogram-cylplaceholder`) in WeChat DevTools. `project.config.json`
points `miniprogramRoot` at `example/miniprogram/` and its `beforeCompile` hook runs `node scripts/sync-example.js`,
which copies the components (and the `cyl-animated-item` copy they build on) into the example (a mini program cannot
load files outside its root). Run `npm run sync-example` yourself if the hook is disabled. The script also copies the
example's Lottie player from a CYLTabBarController checkout: `CYL_TABBAR_DIR`, else the repository's `Carthage/Checkouts/CYLTabBarController`
(the pinned checkout that `bash scripts/cyltabbarcontroller-checkout.sh` creates), else `../CYLTabBarController` next to this repository. DevTools refuses the committed `touristappid`: put your own
AppID in `project.private.config.json` (git-ignored), for example `{ "appid": "wx…" }`.

## Development

- `npm test`: unit tests (`node --test`; CI uses Node 22; the repository's CI step `scripts/ci-android-tests.sh miniprogram-tests` refuses a Node older than 22.6; run `npm run sync-example` once first, it creates the git-ignored `example/miniprogram/components` that two tests load; without a CYLTabBarController checkout (see above) it exits with code 1 (`scripts/sync-example.js:65`) but still copies the components the tests load), including a check that the scenario list matches the Kotlin enum.
- `npm run import-android`: re-imports the icons and strings from `android/placeholder` after they change.
- `npm run sync-animated-item`: copies CYLTabBarController's `cyl-animated-item` (with `cyl-animation-placeholder`,
  `cyl-dealloc-block-executor`, `cyl-utils`, `cyl-badge` and upstream's model tests as
  `test/cyl_animated_item.test.js`) at the `Cartfile` commit; never edit the copy.
- `npm run check-animated-item`: writes nothing; lists the copied files that differ from that commit and exits 1.

## License

MIT, see `LICENSE`. The refresh arrows in `src/cyl-refresh/images` are the iOS core bundle's, copied unchanged by `scripts/check_resources.py`; `LICENSE.MJRefresh` is CYLRefresh's MJRefresh notice (MIT). The icons in `src/cyl-placeholder/images` are copied unchanged from `android/placeholder` (file names without the `cyl_placeholder_` prefix) and keep their licenses: the Material Design icons listed in `NOTICE.material-design-icons` are Apache 2.0 (`LICENSE.material-design-icons`); `LICENSE.placeholder-third-party` covers the images from KLTableViewAndCollectionViewPlaceholder (MIT). The Lottie
files in `src/cyl-placeholder/animations` come from the iOS bundle; the line icons of iOS' `scenarioLineIcons` are recolored to iOS' middle gray by `scripts/recolor-line-icons.js` (a mini program cannot recolor a Lottie file at run time; `scripts/check_resources.py` expects exactly that recoloring), the other files are unchanged; `NOTICE.animations` there names each
file's source (and the sha256 of the original) (lottie-ios, Apache 2.0, `LICENSE.lottie-ios`; react-useanimations, MIT, `LICENSE.useanimations`).
`src/cyl-animated-item`, `src/cyl-animation-placeholder` (with `cyl_animated_item_placeholder.png`),
`src/cyl-dealloc-block-executor`, `src/cyl-utils` and `src/cyl-badge` are CYLTabBarController's, MIT, copied unchanged with its license as `LICENSE.CYLTabBarController` in each folder.
It also lists the PAG / Rive / GIF files of the iOS bundle, which this package does not ship.

## 2026-12-06 CYLTabBarController 1.100.6（未验证 / unverified）

- 副本已按 `538de076` 重新导入，尚未在设备、模拟器或开发者工具中运行。
- The copies were re-imported at `538de076` and have not been run on a device, a simulator or in the developer tools.
