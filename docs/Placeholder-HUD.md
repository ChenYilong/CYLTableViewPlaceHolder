# 占位图的 HUD 样式 / The HUD style of the placeholder

<!-- bound-classes: CYLPlaceholderHUD, CYLPlaceholderStackView -->

<!-- docs-navigation:start -->

| 中文 | English |
| --- | --- |
| [CYLPlaceholderHUD：唯一的 HUD 内核](#cylplaceholderhud唯一的-hud-内核--cylplaceholderhud-the-only-hud-kernel) | [CYLPlaceholderHUD: the only HUD kernel](#cylplaceholderhud唯一的-hud-内核--cylplaceholderhud-the-only-hud-kernel) |
| [概述](#概述--overview) | [Overview](#概述--overview) |
| [接口](#接口--api) | [API](#接口--api) |
| [行为与无障碍](#行为与无障碍--behavior-and-accessibility) | [Behavior and accessibility](#行为与无障碍--behavior-and-accessibility) |
| [顶部进度条与进度的宽限时间（Android）](#顶部进度条与进度的宽限时间android--top-progress-bar-and-the-grace-time-for-progress-android) | [Top progress bar and the grace time for progress (Android)](#顶部进度条与进度的宽限时间android--top-progress-bar-and-the-grace-time-for-progress-android) |
| [顶部进度条（HarmonyOS）](#顶部进度条harmonyos--top-progress-bar-harmonyos) | [Top progress bar (HarmonyOS)](#顶部进度条harmonyos--top-progress-bar-harmonyos) |
| [顶部进度条（iOS）](#顶部进度条ios--top-progress-bar-ios) | [Top progress bar (iOS)](#顶部进度条ios--top-progress-bar-ios) |
| [演示与限制](#演示与限制--demo-and-limits) | [Demo and limits](#演示与限制--demo-and-limits) |

<!-- docs-navigation:end -->

<!-- docs-binding:start -->

| 类 / Class | 头文件 / Header |
| --- | --- |
| `CYLPlaceholderHUD` | [`CYLTableViewPlaceHolder/CYLPlaceholderHUD/CYLPlaceholderHUD.h`](../CYLTableViewPlaceHolder/CYLPlaceholderHUD/CYLPlaceholderHUD.h) |
| `CYLPlaceholderStackView` | [`CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderStackView.h`](../CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderStackView.h) |

<!-- docs-binding:end -->

## CYLPlaceholderHUD：唯一的 HUD 内核 / CYLPlaceholderHUD: the only HUD kernel

| 中文 | English |
| --- | --- |
| HUD 代码在每个平台都集中在一个文件夹，`CYLPlaceholderHUD` 是唯一的 HUD 内核，示例不依赖其他 HUD 库。iOS：`CYLTableViewPlaceHolder/CYLPlaceholderHUD/`（`CYLPlaceholderHUD.h/.m`，由 Core 子 spec 与框架目标编译）；Android：`android/placeholder/src/main/kotlin/com/cyl/placeholder/hud/`（包名 `com.cyl.placeholder`）；鸿蒙：`cylplaceholder/src/main/ets/hud/`（由 `Index.ets` 导出）；微信小程序：`src/cyl-placeholder-hud/`（组件与 `cyl_placeholder_hud.js`）。 | The HUD code lives in one folder on every platform, `CYLPlaceholderHUD` is the only HUD kernel, and the examples depend on no other HUD library. iOS: `CYLTableViewPlaceHolder/CYLPlaceholderHUD/` (`CYLPlaceholderHUD.h/.m`, compiled by the Core subspec and the framework target); Android: `android/placeholder/src/main/kotlin/com/cyl/placeholder/hud/` (package `com.cyl.placeholder`); HarmonyOS: `cylplaceholder/src/main/ets/hud/` (exported by `Index.ets`); WeChat mini program: `src/cyl-placeholder-hud/` (the component and `cyl_placeholder_hud.js`). |

## 概述 / Overview

| 中文 | English |
| --- | --- |
| 场景 `CYLPlaceholderScenarioHUD`（Swift `.hud`）与类 `CYLPlaceholderHUD`：页面加载进度，也是空白页占位图的一种，更适合动效。场景本身是一个循环播放的刷新加载圈（核心资源包的 `CYLRefreshActivity.gif`，Core 即可播放）加“加载中…”，可以像其他场景一样作为全屏占位图使用。`CYLPlaceholderHUD` 把它放进页面上方的小方框，接口参考 [SVProgressHUD](https://github.com/SVProgressHUD/SVProgressHUD)（MIT，commit `ece669b`）的 README 与头文件：显示、带文字显示、显示进度、成功/错误/提示/图片、按次数抵消的 `popActivity`、延迟关闭、样式、遮罩、通知、触感反馈与宽限时间。 | New: the scenario `CYLPlaceholderScenarioHUD` (Swift `.hud`) and the class `CYLPlaceholderHUD`: a page's loading progress, also a kind of empty-page placeholder, and one that suits animation best. The scenario itself is a looping refresh spinner (the core bundle's `CYLRefreshActivity.gif`, which Core plays) and "Loading…", usable as a full-screen placeholder like every scenario. `CYLPlaceholderHUD` puts it in a small box over the page, with an API modeled on the README and header of [SVProgressHUD](https://github.com/SVProgressHUD/SVProgressHUD) (MIT, commit `ece669b`): show, show with a status, show a progress, success / error / info / image, `popActivity` balancing each show, delayed dismissal, styles, masks, notifications, haptics and a grace time. |
| 方框的内容是 `CYLPlaceholderStackView`，所以占位图的全部接口都可使用：组件、组件堆叠、每个组件自己的点击动作（`actions`、`showComponents:actions:`、`placeholderView.performAction:`）、内置 GIF/Lottie/PAG/Rive 动画（`loadingAnimationFileName` 可设为任意内置动画，`CYLPlaceholderScenarioCatalog animationFileNamesForScenario:CYLPlaceholderScenarioHUD` 列出每种格式各一个合适的刷新动画）。与刷新图标不同（刷新图标跟随下拉进度），HUD 的加载动画默认循环播放（`animationRepeatCount` 为 0）；成功动画播放一次。 | The box's content is a `CYLPlaceholderStackView`, so every placeholder API works: components, stacks of them, each component's own tap action (`actions`, `showComponents:actions:`, `placeholderView.performAction:`), bundled GIF / Lottie / PAG / Rive animations (`loadingAnimationFileName` takes any bundled animation; `CYLPlaceholderScenarioCatalog animationFileNamesForScenario:CYLPlaceholderScenarioHUD` lists a suitable refresh animation in every format). Unlike a refresh icon, which follows the pull, the HUD's loading animation loops by default (`animationRepeatCount` 0); the success animation plays once. |
| 这样本库的组件覆盖了页面的整个生命周期：加载中（HUD）、加载失败与空（占位图）、加载成功后下拉刷新与上拉加载更多（CYLRefresh）。 | So the library's components cover a page's whole life cycle: loading (the HUD), failed and empty (the placeholder), and after loading, refreshing and loading more (CYLRefresh). |

## 接口 / API

| SVProgressHUD | CYLPlaceholderHUD | Swift |
| --- | --- | --- |
| `+show`, `+showWithStatus:` | 同名类方法与实例方法 / class and instance methods of the same names | `show()`, `show(status:)` |
| `+showProgress:`, `+showProgress:status:` | 同上；负数为不确定进度 / the same; negative is indeterminate | `show(progress:)`, `show(progress:status:)` |
| `+setStatus:` | 同上，不重启动画 / the same, without restarting the animation | `setStatus(_:)` |
| `+showInfoWithStatus:`, `+showSuccessWithStatus:`, `+showErrorWithStatus:`, `+showImage:status:` | 同上，`displayDurationForString:` 后自动关闭 / the same, dismissed after `displayDurationForString:` | `showInfo(status:)`, `showSuccess(status:)`, `showError(status:)`, `show(image:status:)` |
| — | `-showComponents:actions:`, `-showScenario:actions:` | `show(components:actions:)`, `show(scenario:actions:)` |
| `+popActivity`, `+dismiss`, `+dismissWithCompletion:`, `+dismissWithDelay:`, `+dismissWithDelay:completion:` | 同名 / same | `popActivity()`, `dismiss()`, `dismiss(completion:)`, `dismiss(withDelay:)`, `dismiss(withDelay:completion:)` |
| `+isVisible`, `+displayDurationForString:` | 同名，另有实例属性 `visible` / same, plus the instance property `visible` | `isVisible`, `displayDuration(for:)` |
| `SVProgressHUDStyle`（Light/Dark/Custom/Automatic） | `CYLPlaceholderHUDStyle`（Automatic 为默认 / Automatic is the default） | `.automatic`, `.light`, `.dark`, `.custom` |
| `SVProgressHUDMaskType`（None/Clear/Black/Gradient/Custom） | `CYLPlaceholderHUDMaskType` | `.none`, `.clear`, `.black`, `.gradient`, `.custom` |
| `foregroundColor`, `backgroundColor`, `backgroundLayerColor`, `font`, `cornerRadius`, `minimumSize`, `imageViewSize`, `offsetFromCenter`, `containerView` | `foregroundColor`, `hudBackgroundColor`, `backgroundLayerColor`, `font`, `cornerRadius`, `minimumSize`, `animationSize`, `offsetFromCenter`, `containerView` | 同名 / same |
| `successImage`, `errorImage`, `infoImage` | 同名，另有 `loadingAnimationFileName`、`progressAnimationFileName`、`successAnimationFileName` / same, plus the three animation names | 同名 / same |
| `graceTimeInterval`, `minimumDismissTimeInterval`, `maximumDismissTimeInterval`, `fadeIn/OutAnimationDuration`, `hapticsEnabled` | 同名 / same | `isHapticsEnabled` |
| `SVProgressHUDWillAppear/DidAppear/WillDisappear/DidDisappear/DidReceiveTouchEvent/DidTouchDownInsideNotification`, `SVProgressHUDStatusUserInfoKey` | `CYLPlaceholderHUD…Notification`, `CYLPlaceholderHUDStatusUserInfoKey` | `NSNotification.Name` |
| — | `state`（Hidden/Loading/Progress/Success/Error/Info/Image/Custom）、`status`、`progress`、`activityCount`、`placeholderView`、`hudView`、`actions`、`sharedHUD`（Swift `shared`）、`-initWithContainerView:` | 同名 / same |

```swift
// [CN] 与 SVProgressHUD 相同的用法 / [EN] Used as SVProgressHUD is
CYLPlaceholderHUD.shared.show(status: "Loading…")
loadData { ok in
    ok ? CYLPlaceholderHUD.shared.dismiss() : CYLPlaceholderHUD.shared.showError(status: "Couldn't load")
}
// [CN] 方框里的组件可以有自己的点击动作 / [EN] Components in the box keep their tap actions
let cancel = CYLPlaceholderAction(rawValue: "cancel")
hud.show(components: CYLPlaceholderScenarioCatalog.components(for: .hud) +
         [.button(title: "Cancel", style: .outlined, action: cancel)],
         actions: [cancel: { _, _ in task.cancel() }])
```

## 行为与无障碍 / Behavior and accessibility

| 中文 | English |
| --- | --- |
| 进度：设置 `progressAnimationFileName` 时按进度定位该动画；未设置时图标循环播放加载动画，标题显示百分比（如 “Downloading… 65%”），VoiceOver 读出百分比（`accessibilityValue`）。同一种状态再次显示时原地更新文字与进度，动画不重启。 | Progress: with `progressAnimationFileName` the animation is scrubbed to the progress; without it the icon keeps looping the loading animation and the title shows the percentage (for example "Downloading… 65%"), and VoiceOver reads it (`accessibilityValue`). Showing the same state again updates the text and progress in place, without restarting the animation. |
| 方框即 `CYLPlaceholderView`，不用组件栈：加载、进度与结果状态中，方框就是一个 `CYLPlaceholderView`（`contentView`），背景色、圆角和尺寸都在它上面，图标与背景是同一个视图，不会错位，`placeholderView` 为 nil。只有 `showComponents:actions:` 与 `showScenario:actions:` 需要多个组件和点击动作，才使用组件栈（`placeholderView`），栈中只有 `CYLPlaceholderView`，`contentView` 为其第一个组件。不使用模糊视图、绘制的圆环或其他自定义视图（`instructions.md`，“Reuse CYLPlaceholderView in the core”）。 | The box is a `CYLPlaceholderView`, without a stack view: in a loading, progress or result state the box is one `CYLPlaceholderView` (`contentView`) carrying the background color, corner radius and size, so icon and background are one view and cannot drift apart, and `placeholderView` is nil. Only `showComponents:actions:` and `showScenario:actions:`, which need several components and tap actions, use a stack view (`placeholderView`) holding only `CYLPlaceholderView`s, with `contentView` its first component. No blur view, drawn ring or other custom view is used (`instructions.md`, "Reuse CYLPlaceholderView in the core"). |
| 无障碍：显示时朗读状态文字；有遮罩时方框为模态（`accessibilityViewIsModal`），VoiceOver 不会离开它；“减弱动态效果”时只淡入淡出（不缩放，动画由占位组件按系统设置处理）；“降低透明度”时方框为实色；文字随动态字体缩放。 | Accessibility: the status is announced on show; with a mask the box is modal (`accessibilityViewIsModal`) so VoiceOver stays in it; Reduce Motion fades only (no scaling; the component handles the animation per the system setting); Reduce Transparency makes the box solid; text follows Dynamic Type. |
| 容器：默认是应用的 key window（运行时查找，App Extension 中也能链接，但扩展里必须设置 `containerView`）。 | Container: the app's key window by default (looked up at run time, so the library still links in app extensions, where `containerView` must be set). |

## 顶部进度条与进度的宽限时间（Android） / Top progress bar and the grace time for progress (Android)

| 中文 | English |
| --- | --- |
| 2026-12-12 为 CYLWebViewController 新增，仅 Android 核心（`android/placeholder`）：`progressStyle = CYLPlaceholderHUDProgressStyle.TopBar` 时，`showProgress` 不显示居中的方框，而是在容器顶边显示一条细进度条（浏览器加载网页时的常见样式）；默认值 `Box` 保持原有外观。高度为 `topBarHeight`（dp，默认 3）；颜色取主题的强调色，`CYLPlaceholderHUDStyle.Custom` 时取 `foregroundColor`；没有轨道底色。这是有意的设计：顶部进度条取主题的强调色（Android 的 `colorAccent`；`Custom` 时取 `foregroundColor`），不另设颜色属性。 | Added on 2026-12-12 for CYLWebViewController, in the Android core only (`android/placeholder`): with `progressStyle = CYLPlaceholderHUDProgressStyle.TopBar`, `showProgress` shows no centred box but a thin bar along the top edge of the container (the usual look of a browser loading a page); the default, `Box`, keeps the look it had. Its height is `topBarHeight` (dp, 3 by default); its color is the theme's accent color, or `foregroundColor` with `CYLPlaceholderHUDStyle.Custom`; there is no track behind it. By design the top bar takes the theme's accent color (`colorAccent` on Android; `foregroundColor` with `Custom`) and has no color property of its own. |
| 结束：进度到 1 时进度条自动填满再淡出；进度未到 1 时调用 `dismiss`（含 `dismissWithDelay`、`dismissWithCompletion`、`popActivity`）也先填满再淡出，完成回调在淡出后调用一次；进度条已在结束过程中时再次关闭不会重新开始，只把它的完成回调加进去。填满或淡出期间又显示新的进度（下一个网页开始加载）时，进度条留在屏幕上并从新的进度开始，被打断的那次关闭的完成回调仍会调用。HUD 未显示时收到进度 1 不显示任何内容。 | The end: when the progress reaches 1 the bar fills to the end and fades out by itself; a `dismiss` before that (`dismissWithDelay`, `dismissWithCompletion` and `popActivity` included) also fills first and then fades, and the completion is called once, after the fade; a dismiss while the bar already ends does not start the end again, it only adds its completion. A progress shown while the bar fills or fades (the next page starts loading) keeps the bar on screen and starts from the new value; the completion of the dismiss it stops is still called. A progress of 1 while the HUD is not shown shows nothing. |
| 宽限时间：`graceTimeInterval` 现在也延迟 `showProgress`（此前只延迟 `showWithStatus`；iOS 的宽限时间本来就作用于每一种显示，见 `CYLPlaceholderHUD.swift`）。等待期间再次调用 `showProgress`（或 `setStatus`）只更新待显示的进度与文字，不会重新计时；等待期间调用 `dismiss`，或顶部进度条在等待期间进度到 1，则什么都不显示。**行为变化**仅限同时设置了 `graceTimeInterval` 并调用 `showProgress` 的应用：方框现在会延迟出现。`graceTimeInterval` 默认为 0，默认行为不变。 | The grace time: `graceTimeInterval` now delays `showProgress` too (it delayed only `showWithStatus`; on iOS the grace time has always applied to every show, see `CYLPlaceholderHUD.swift`). Calling `showProgress` (or `setStatus`) again while waiting only updates the waiting progress and status; the wait does not start again. A `dismiss` while waiting, or a top bar whose progress reaches 1 while waiting, shows nothing. **Behavior change** only for an app that sets `graceTimeInterval` and calls `showProgress`: the box now appears after the wait. `graceTimeInterval` is 0 by default, so the default behavior is unchanged. |
| 触摸与无障碍：`maskType` 为默认的 `None` 时，触摸穿过 HUD 到达页面。进度条是系统的横向 `ProgressBar`，读屏软件把它读作进度条并读出百分比；它的无障碍标签是状态文字，没有状态文字时是本地化的“加载中”（`cyl_placeholder_loading_text`）。顶部进度条不显示状态文字。 | Touches and accessibility: with the default `maskType`, `None`, touches pass through the HUD to the page. The bar is the system's horizontal `ProgressBar`, so a screen reader reads it as a progress bar with its percentage; its accessibility label is the status, or the localized "Loading" (`cyl_placeholder_loading_text`) without one. The top bar shows no status text. |
| 位置：进度条在 HUD 所覆盖视图的顶边。容器是 `LinearLayout` 时 HUD 加到最近的可叠放祖先视图上（见上文），进度条就在那个祖先的顶边；想让进度条贴在网页上方，请把 `FrameLayout` 作为容器包住 WebView。`offsetFromCenter`、`minimumSize`、`cornerRadius` 与三个动画文件名不作用于顶部进度条。 | Position: the bar is at the top edge of the view the HUD covers. When the container is a `LinearLayout` the HUD goes to the nearest overlaying ancestor (see above), so the bar is at that ancestor's top edge; to put the bar right above a web page, use a `FrameLayout` around the WebView as the container. `offsetFromCenter`, `minimumSize`, `cornerRadius` and the three animation file names do not apply to the top bar. |
| 已验证（2026-12-12，本机，JDK 17，Robolectric，SDK 34）：`CYLPlaceholderHUDTest` 的 `theGraceTimeDelaysAProgressAndKeepsItsNewestValue`、`theTopBarIsAThinBarAtTheTopEdgeWithoutTheBox`、`theTopBarFillsThenFadesAt100PercentAndOnDismiss`、`aProgressShownWhileTheTopBarEndsSurvives`（填满阶段）、`aProgressShownWhileTheTopBarFadesSurvives`（淡出阶段）。已在 Android 17（API 37）模拟器上运行并看过截图（2026-12-13，示例 HUD 页的“顶部进度条”行，提交 `a26a5d63`）：进度条贴在页面顶边，宽度 549、854、1021 像素（共 1080）逐步增长，到 1.0 时满宽并开始淡出，下一帧消失；拼图见 https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/android-37-emulator-merged-example-hud-topbar-and-pageloadfailed-a26a5d63-20261213-sheet.png。TODO：真机未运行；在同一次主线程循环里先调用 `dismiss()` 再调用 `showProgress()`，这次关闭仍会生效（`dismiss` 的延迟任务不可取消，原有行为），之后的进度更新会重新显示进度条。 | Verified (2026-12-12, this machine, JDK 17, Robolectric, SDK 34): `theGraceTimeDelaysAProgressAndKeepsItsNewestValue`, `theTopBarIsAThinBarAtTheTopEdgeWithoutTheBox`, `theTopBarFillsThenFadesAt100PercentAndOnDismiss`, `aProgressShownWhileTheTopBarEndsSurvives` (while it fills) and `aProgressShownWhileTheTopBarFadesSurvives` (while it fades) of `CYLPlaceholderHUDTest`. Run on an Android 17 (API 37) emulator and the captures looked at (2026-12-13, the "Progress as a top bar" row of the example HUD page, commit `a26a5d63`): the bar sits at the top edge of the page, grows 549, 854, 1021 px of 1080, reaches full width at 1.0 and starts fading, and is gone one frame later; sheet: https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/android-37-emulator-merged-example-hud-topbar-and-pageloadfailed-a26a5d63-20261213-sheet.png. TODO: not run on a device; a `dismiss()` followed by `showProgress()` in the same turn of the main loop still dismisses (the delayed task of `dismiss` cannot be cancelled, as before), and the next progress update shows the bar again. |

```kotlin
// [CN] 包住 WebView 的 FrameLayout 作为容器
// [EN] The FrameLayout around the WebView is the container
val hud = CYLPlaceholderHUD(context, pageContainer)
hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
// [CN] 0.3 秒内加载完的网页不显示进度条
// [EN] A page that loads within 0.3 s shows no bar
hud.graceTimeInterval = 0.3
// [CN] WebChromeClient.onProgressChanged：到 100 时进度条填满并淡出
// [EN] WebChromeClient.onProgressChanged: at 100 the bar fills and fades
hud.showProgress(newProgress / 100f)
```

| 平台 / Platform | 顶部进度条 / Top bar (`progressStyle`, `topBarHeight`) | `showProgress` 的宽限时间 / Grace time for `showProgress` |
| --- | --- | --- |
| Android | 已完成（单元测试；2026-12-13 模拟器截图已看，见下） / done (unit tests; emulator run looked at on 2026-12-13, see below) | 已完成（单元测试） / done (unit tests) |
| iOS | 已完成（单元测试；模拟器截图 TODO；见下面的 iOS 一节） / done (unit tests; simulator screenshot TODO; the iOS section below) | 代码中已有（未在本任务中运行） / already in the code (not run in this task) |
| HarmonyOS | 已完成（单元测试；模拟器已查看，2026-12-13；见下节） / done (unit tests; seen on the emulator, 2026-12-13; next section) | 已完成（单元测试） / done (unit tests) |
| Flutter | TODO | TODO（未检查 / not checked） |
| React Native | TODO | TODO（未检查 / not checked） |
| 微信小程序 / WeChat mini program | TODO | TODO（未检查 / not checked） |

## 顶部进度条（HarmonyOS） / Top progress bar (HarmonyOS)

| 中文 | English |
| --- | --- |
| 2026-12-13 移植到 HarmonyOS 包（`CrossPlatform/harmonyos-cylplaceholder/cylplaceholder`，`hud/`），名称与 Android 相同：枚举 `CYLPlaceholderHUDProgressStyle`（`Box`、`TopBar`）、`CYLPlaceholderHUD.progressStyle`、`topBarHeight`（vp，默认 3）。进度条是系统的线形 `Progress` 组件，没有轨道底色；颜色为 `CYLPlaceholderAccentColor`（`#007AFF`），`CYLPlaceholderHUDStyle.Custom` 时取 `foregroundColor`；无障碍文字是状态文字，没有状态文字时是本地化的“加载中”（`loading_text`）。结束方式与 Android 相同：进度到 1 或调用 `dismiss` 时先填满（200 毫秒）再淡出（`fadeOutAnimationDuration`），完成回调在淡出后调用一次；结束过程中再次关闭只加入完成回调；填满或淡出期间显示新的进度时进度条留在屏幕上，被打断的那次关闭的完成回调仍会调用；HUD 未显示时收到进度 1 不显示任何内容。负数（不确定）进度仍显示居中的加载方框。 | Ported to the HarmonyOS package on 2026-12-13 (`CrossPlatform/harmonyos-cylplaceholder/cylplaceholder`, `hud/`), with the Android names: the enum `CYLPlaceholderHUDProgressStyle` (`Box`, `TopBar`), `CYLPlaceholderHUD.progressStyle` and `topBarHeight` (vp, 3 by default). The bar is the system's linear `Progress` component with no track behind it; its color is `CYLPlaceholderAccentColor` (`#007AFF`), or `foregroundColor` with `CYLPlaceholderHUDStyle.Custom`; its accessibility text is the status, or the localized "Loading" (`loading_text`) without one. It ends as on Android: at a progress of 1, or on a `dismiss`, it fills first (200 ms) and then fades (`fadeOutAnimationDuration`), and the completion is called once, after the fade; a dismiss while it already ends only adds its completion; a progress shown while it fills or fades keeps the bar on screen, and the completion of the dismiss it stops is still called; a progress of 1 while the HUD is not shown shows nothing. A negative (indeterminate) progress still shows the centred loading box. |
| 放在调用方自己的容器里：把 `CYLPlaceholderHUDTopBarView({ hud: this.hud })` 放进自己的 `Stack`，写在被覆盖的内容（例如 `Web` 组件）之后。它铺满这个 `Stack`，只在 HUD 显示顶部进度条时沿 `Stack` 的顶边画出进度条，其余时候什么都不画，并且从不拦截触摸（`HitTestMode.None`）。`hud` 是普通属性（不是 `@ObjectLink`），页面可以把保存在普通字段里的 HUD 直接传入；省略时使用共享 HUD。只要屏幕上有这样的视图，HUD 的窗口浮层就不再画进度条，并且只用顶部进度条的 HUD 不需要设置 `containerView`。屏幕上没有这样的视图时，进度条画在 `containerView` 窗口浮层的顶边（屏幕的最上方，在状态栏所在的位置）。“屏幕上有”按视图的 `aboutToAppear` / `aboutToDisappear` 计算：被新页面盖住的页面、隐藏的标签页里的视图仍然算数。所以每个页面请使用自己的 HUD（`new CYLPlaceholderHUD(null)`），不要让多个页面的视图共用共享 HUD。 | Inside a container of the caller's own: put `CYLPlaceholderHUDTopBarView({ hud: this.hud })` in your own `Stack`, after the content it covers (a `Web` component, for example). It fills that `Stack`, draws the bar along the `Stack`'s top edge only while the HUD shows a top bar, draws nothing otherwise, and never takes a touch (`HitTestMode.None`). `hud` is a plain property (not an `@ObjectLink`), so a page passes the HUD it keeps in a plain field; left out, it is the shared HUD. While such a view is on screen the HUD's window overlay draws no bar, and a HUD used only for the top bar needs no `containerView`. With no such view on screen the bar is drawn at the top edge of the window overlay of `containerView` (the very top of the display, where the status bar is). "On screen" is counted from the view's `aboutToAppear` / `aboutToDisappear`: the view of a page covered by a pushed page, or of a hidden tab, still counts. So give each page a HUD of its own (`new CYLPlaceholderHUD(null)`) instead of several pages' views on the shared HUD. |
| 宽限时间：`graceTimeInterval` 现在也延迟 `showProgress` / `showProgressStatus`（此前只延迟 `showWithStatus`）。等待期间再次调用 `showProgress` 或 `setStatus` 只更新待显示的进度与文字，不会重新计时；等待期间调用 `dismiss`，或顶部进度条在等待期间进度到 1，则什么都不显示。**行为变化**仅限同时设置了 `graceTimeInterval` 并调用 `showProgress` 的应用；默认值 0 时行为不变。 | The grace time: `graceTimeInterval` now delays `showProgress` / `showProgressStatus` too (it delayed only `showWithStatus`). Calling `showProgress` or `setStatus` again while waiting only updates the waiting progress and status; the wait does not start again. A `dismiss` while waiting, or a top bar whose progress reaches 1 while waiting, shows nothing. **Behavior change** only for an app that sets `graceTimeInterval` and calls `showProgress`; with the default, 0, nothing changes. |
| 已验证（2026-12-13，本机，DevEco Studio 6.0.1 的 hvigor）：`hvigorw test`（`cylplaceholder`）150 个测试全部通过，其中新增 `hudGraceTimeDelaysAProgressAndKeepsItsNewestValue`、`hudTopBarIsABarWithoutTheBox`、`hudTopBarFillsThenFadesAt100PercentAndOnDismiss`、`hudProgressShownWhileTheTopBarEndsSurvives`（`CYLPlaceholderHUDStatus.test.ets`，用假时钟）。模拟器（x86_64，HarmonyOS 6.0.1 API 21，1316 × 2832 像素，`emulator` 目标）：示例 HUD 页新增一行“显示进度 · progressStyle = TopBar”，页面使用自己的 HUD（`new CYLPlaceholderHUD(null)`，没有 `containerView`），进度条由页面自己 `Stack` 里的 `CYLPlaceholderHUDTopBarView` 画出，位于标题栏正下方（y 332 至 341，高 10 像素，即 3 vp），没有方框；连续两张截图中右端分别在 69 与 464 像素处（宽度的 5% 与 35%；此前用带 `containerView` 的共享 HUD 时为 294 与 727 像素），颜色 `rgb(3, 124, 255)`；结束后的截图中没有进度条；进度条视图铺满页面时点击列表行仍然有效。再次运行并看过截图（2026-12-13，提交 `a2013d07`，Mate 70 Pro 模拟器）：进度条在 131、294、440、596 像素（共 1316）处逐帧上升（帧间隔约 120 毫秒），填满时为 1311 像素且颜色已变浅（淡出开始），下一帧消失；示例的“网页加载失败”场景显示图标、标题、网址、错误名和“重试”，点“重试”后先显示加载状态，再显示重新加载的内容；带标注的拼图见 https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-6.0.1-emulator-example-hud-topbar-and-pageloadfailed-a2013d07-20261213-sheet.png。 | Verified (2026-12-13, this machine, hvigor of DevEco Studio 6.0.1): `hvigorw test` (`cylplaceholder`) 150 tests, all passing, with the new `hudGraceTimeDelaysAProgressAndKeepsItsNewestValue`, `hudTopBarIsABarWithoutTheBox`, `hudTopBarFillsThenFadesAt100PercentAndOnDismiss` and `hudProgressShownWhileTheTopBarEndsSurvives` (`CYLPlaceholderHUDStatus.test.ets`, on a fake clock). Emulator (x86_64, HarmonyOS 6.0.1 API 21, 1316 × 2832 px, the `emulator` target): the example's HUD page has a new row "Show a progress · progressStyle = TopBar"; the page uses a HUD of its own (`new CYLPlaceholderHUD(null)`, no `containerView`), and the bar is drawn by the `CYLPlaceholderHUDTopBarView` in the page's own `Stack`, right under the title bar (y 332 to 341, 10 px high, which is 3 vp), with no box; in two captures in a row its right end is at 69 and at 464 px (5% and 35% of the width; 294 and 727 px in the earlier run with the shared HUD, which has a `containerView`), in `rgb(3, 124, 255)`; the capture after the end shows no bar; taps on the list rows still work while the bar's view covers the page. Run again and the captures looked at (2026-12-13, commit `a2013d07`, Mate 70 Pro emulator): the bar rises 131, 294, 440, 596 px of 1316 frame by frame (about 120 ms apart), is 1311 px with a lighter color at the fill (the fade has started), and is gone one frame later; the example's PageLoadFailed scenario shows the icon, title, address, error name and a Retry button, and after a tap on Retry the loading state first and then the reloaded content; labeled sheet: https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-6.0.1-emulator-example-hud-topbar-and-pageloadfailed-a2013d07-20261213-sheet.png. |
| TODO：窗口浮层里的顶部进度条（屏幕上没有 `CYLPlaceholderHUDTopBarView` 时）只经过编译，未在模拟器上查看；它位于屏幕最上方，可能被状态栏遮住。填满与淡出的观感未录屏，只有静态截图。容器内的进度条视图不拦截触摸，所以 `maskType` 不为 `None` 时，只有设置了 `containerView` 的窗口浮层会拦截触摸。iOS、Flutter、React Native、小程序仍为 TODO。CYLSearch 的 HarmonyOS 索引需要重新导出 `CYLPlaceholderHUDProgressStyle` 与 `CYLPlaceholderHUDTopBarView`，CYLWebViewController 才能使用。 | TODO: the top bar in the window overlay (no `CYLPlaceholderHUDTopBarView` on screen) is compiled only and was not looked at on the emulator; it sits at the very top of the display and the status bar may cover it. How the fill and the fade feel was not recorded, there are only still captures.  The bar's view in a container takes no touch, so with a `maskType` other than `None` only the window overlay of a HUD with a `containerView` blocks touches. iOS, Flutter, React Native and the mini program are still TODO. CYLSearch's HarmonyOS index has to re-export `CYLPlaceholderHUDProgressStyle` and `CYLPlaceholderHUDTopBarView` before CYLWebViewController can use them. |

```ts
// [CN] 页面自己的 HUD：只用顶部进度条时不需要 containerView
// [EN] The page's own HUD: for the top bar alone it needs no containerView
private hud: CYLPlaceholderHUD = new CYLPlaceholderHUD(null);

aboutToAppear(): void {
  this.hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
  // [CN] 0.3 秒内加载完的网页不显示进度条
  // [EN] A page that loads within 0.3 s shows no bar
  this.hud.graceTimeInterval = 0.3;
}

build() {
  // [CN] 进度条沿这个 Stack 的顶边显示，盖在 Web 组件上面
  // [EN] The bar runs along the top edge of this Stack, over the Web component
  Stack() {
    Web({ src: this.url, controller: this.controller })
      // [CN] 到 100 时进度条填满并淡出
      // [EN] At 100 the bar fills and fades
      .onProgressChange((event) => this.hud.showProgress(event.newProgress / 100))
    CYLPlaceholderHUDTopBarView({ hud: this.hud })
  }
}
```

## 顶部进度条（iOS） / Top progress bar (iOS)

| 中文 | English |
| --- | --- |
| 2026-12-14 加入 iOS 核心（`CYLTableViewPlaceHolder/CYLPlaceholderHUD`），名称与 Android 相同：枚举 `CYLPlaceholderHUDProgressStyle`（`Box`、`TopBar`，在 `CYLPlaceholderHUD.h`）、`CYLPlaceholderHUD.progressStyle`（默认 `Box`，外观与以前相同）、`topBarHeight`（点，默认 3）。`progressStyle = .topBar` 时，确定进度 `show(progress:)` / `show(progress:status:)` 不显示方框，而是在 HUD 所覆盖容器（`containerView`，nil 时是 key window）的顶边画一条细进度条：宽度 = 进度，没有轨道底色，颜色取 HUD 的 `tintColor`，`foregroundColor`（`.custom` 样式）时取该颜色；不显示状态文字，状态文字是进度条的无障碍标签，无障碍值是百分比。进度到 1，或调用 `dismiss`，进度条先填满（0.2 秒）再淡出整个 HUD；没有显示任何内容时进度 1 什么都不显示；之后更低的进度表示新一轮加载，进度条回退。`graceTimeInterval` 同样延迟顶部进度条，等待期间进度到 1 则什么都不显示；期间再次显示进度会取消正在进行的结束。 | Added to the iOS core (`CYLTableViewPlaceHolder/CYLPlaceholderHUD`) on 2026-12-14 with the Android names: the enum `CYLPlaceholderHUDProgressStyle` (`Box`, `TopBar`, in `CYLPlaceholderHUD.h`), `CYLPlaceholderHUD.progressStyle` (`Box` by default, the look it had) and `topBarHeight` (points, 3 by default). With `progressStyle = .topBar`, a determinate `show(progress:)` / `show(progress:status:)` shows no box but a thin bar along the top edge of the container the HUD covers (`containerView`, or the key window when nil): width = progress, no track behind it, in the HUD's `tintColor` or in `foregroundColor` (the `.custom` style); it shows no status text, the status is its accessibility label and the accessibility value is the percentage. At a progress of 1, or on `dismiss`, the bar fills to the end (0.2 s) and then the whole HUD fades; a progress of 1 while nothing shows shows nothing; a lower progress afterwards is a new load and the bar moves back. `graceTimeInterval` delays the top bar too, and a progress of 1 within it shows nothing; a progress shown during the end cancels it. |
| 无障碍：顶部进度条不播报也不移动 VoiceOver 焦点（结束时不发送 screenChanged）；没有状态文字时标签是本地化的“加载中”。非进度的显示（结果、场景、组件）会替换进度条并显示方框。触摸：`maskType` 为默认的 `.none` 时，所有触摸都传给后面的视图（连进度条上也一样）；设置了遮罩时仍然阻止触摸。不确定进度的 `show()` 仍显示方框并替换顶部进度条。位置：进度条在容器的顶边（y = 0），用 `containerView` 指向包住网页的视图，进度条就在网页上方；容器是 key window 时它在屏幕最上方，可能被状态栏遮住。 | Accessibility: the top bar neither announces nor moves VoiceOver focus (no screenChanged at its end); with no status its label is the localized "Loading". A result, scenario or components shown over it replace the bar and show the box. Touches: with the default `maskType` `.none` every touch reaches the views behind (the bar included); a mask still blocks touches. An indeterminate `show()` still shows the box and replaces the top bar. Position: the bar is at the top edge of the container (y = 0); point `containerView` at the view that wraps the web page and the bar is above the page; with the key window as the container it sits at the very top of the screen, where the status bar may cover it. |
| 已验证（2026-12-14，本机）：`CYLPlaceholderHUDTests` 的新用例（`testTheTopBarIsAThinBarAtTheTopEdgeWithoutTheBox`、`testTheTopBarWidthFollowsTheProgressAndMovesBackForANewRun`、`testTheTopBarLetsTouchesReachTheViewsBehindUnlessAMaskIsSet`、`testAProgressOfOneWhileNothingShowsShowsNothing`、`testTheGraceTimeDelaysTheTopBarAndAProgressOfOneWithinItShowsNothing`、`testTheTopBarFillsThenFadesWhenTheProgressReachesOne`、`testAProgressShownWhileTheBarFillsCancelsTheEnd`、`testABoxProgressOrALoadingAnimationReplacesTheTopBar`、`testTheTopBarUsesTheForegroundColorWithTheCustomStyle`、`testABoxProgressIsTheDefaultAndShowsNoTopBar`）。TODO：模拟器或真机上没有截图，进度条的实际观感（颜色、高度、填满与淡出）未看过；Objective-C 的 `CYLPlaceholderHUDProgressStyle` 常量没有 Objective-C 冒烟测试；iOS 的 `componentsForPageLoadFailed` 仍为 TODO。 | Verified (2026-12-14, this machine): the new cases of `CYLPlaceholderHUDTests` (`testTheTopBarIsAThinBarAtTheTopEdgeWithoutTheBox`, `testTheTopBarWidthFollowsTheProgressAndMovesBackForANewRun`, `testTheTopBarLetsTouchesReachTheViewsBehindUnlessAMaskIsSet`, `testAProgressOfOneWhileNothingShowsShowsNothing`, `testTheGraceTimeDelaysTheTopBarAndAProgressOfOneWithinItShowsNothing`, `testTheTopBarFillsThenFadesWhenTheProgressReachesOne`, `testAProgressShownWhileTheBarFillsCancelsTheEnd`, `testABoxProgressOrALoadingAnimationReplacesTheTopBar`, `testTheTopBarUsesTheForegroundColorWithTheCustomStyle`, `testABoxProgressIsTheDefaultAndShowsNoTopBar`). TODO: no screenshot on a simulator or device, so the bar's real look (color, height, fill and fade) was not looked at; the Objective-C constants of `CYLPlaceholderHUDProgressStyle` have no Objective-C smoke test; the iOS `componentsForPageLoadFailed` is still TODO. |

## 演示与限制 / Demo and limits

| 中文 | English |
| --- | --- |
| `Examples/Example-Scenarios` 的“交互流程”Tab 新增“HUD”分组：逐项演示显示、文字、进度、成功、错误、提示、图片、带“取消”按钮的组件、方框中的场景、三次显示三次抵消、关闭；“外观”行循环切换样式、遮罩、加载动画（每种格式一个刷新动画）与触感反馈；“页面生命周期”页依次展示 HUD 加载、失败占位图与重试、成功后下拉刷新与上拉加载更多。“场景”Tab 也会列出新的 HUD 场景。 | The Flows tab of `Examples/Example-Scenarios` gains a "HUD" section: show, status, progress, success, error, info, image, components with a "Cancel" button, a scenario in the box, three shows balanced by three pops, and dismiss; the "Look" rows cycle the style, the mask, the loading animation (a refresh animation in each format) and haptics; the "Page life cycle" page shows the HUD while loading, the failed placeholder with Retry, then refreshing and loading more. The Scenarios tab lists the new HUD scenario too. |
| 已验证（2026-11-12，本机 Xcode 27、iOS 27.2 模拟器，Example-Scenarios › Flows › HUD）：显示、带文字、进度、成功、错误、提示、图片、带取消按钮的组件、场景（Uploading）与三次显示/三次 pop 都显示图标与文字，图标在方框中居中；142 个单元测试通过。不支持 SVProgressHUD 的 tvOS、`UI_APPEARANCE_SELECTOR` 外观代理、`ringThickness`/`ringRadius`（不绘制圆环）、模糊效果（方框为实色）、`motionEffectEnabled` 与 `maxSupportedWindowLevel`。未验证：PAG / Rive 作为 `loadingAnimationFileName` 时在方框中的画面，VoiceOver 与最大字号下的方框。 | Verified (2026-11-12, local Xcode 27, iOS 27.2 simulator, Example-Scenarios › Flows › HUD): show, with a status, progress, success, error, info, image, components with a Cancel button, a scenario (Uploading) and three shows / three pops all show their icon and text, the icon centered in the box; 142 unit tests pass. Not supported from SVProgressHUD: tvOS, `UI_APPEARANCE_SELECTOR` appearance proxies, `ringThickness` / `ringRadius` (no ring is drawn), a blur (the box is a solid color), `motionEffectEnabled` and `maxSupportedWindowLevel`. Not verified: PAG or Rive as `loadingAnimationFileName` in the box, and the box with VoiceOver and the largest text sizes. |

![HUD 的 10 种状态：方框是一个 CYLPlaceholderView / The 10 HUD states: the box is one CYLPlaceholderView](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/cyl-placeholder-hud-states.png)
