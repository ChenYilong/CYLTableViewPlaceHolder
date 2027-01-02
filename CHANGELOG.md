# Changelog / 更新日志

## Unreleased / 未发布

### Added / 新增

- Swift Package Manager: the `Rive` trait now also builds the `rive` refresh header (`CYLRefreshRiveHeader`). /
  Swift Package Manager：开启 `Rive` trait 后现在也编译 `rive` 刷新头（`CYLRefreshRiveHeader`）。

- Examples: the main example and `Example-Scenarios` use Swift Package Manager; no iOS example (root, `Examples/`) has a `Podfile`. /
  示例：主示例与 `Example-Scenarios` 改用 Swift Package Manager；iOS 示例（根目录示例与 `Examples/`）都不再有 `Podfile`。

### Known issues / 已知问题

- Carthage source builds (a branch or commit pin, or `--no-use-binaries`) may fail with an `xcodebuild -list` timeout:
  Carthage lists every Xcode project in the checkout, and `Example-Scenarios` resolves its animation engine packages
  to be listed. A tagged release with the default binaries is not affected. /
  Carthage 源码构建（按分支或提交固定版本，或 `--no-use-binaries`）可能因 `xcodebuild -list` 超时失败：Carthage 会列出
  检出目录里的每个 Xcode 工程，而 `Example-Scenarios` 需要先解析动画引擎包。带 tag 的发布版本使用默认二进制时不受影响。

### Fixed / 修复

- HarmonyOS: the Rive success placeholder (`CYLPlaceholderSuccess.riv`) now plays its burst and then shows the check,
  and replays with "Loop"; before, the icon stayed empty while playing because the file waits for a trigger input that
  was never sent. Both the bare file name and the bundled rawfile path get it. /
  HarmonyOS：Rive 成功占位图（`CYLPlaceholderSuccess.riv`）现在会先播放礼花再显示对勾，开启“循环”时可重播；
  此前该文件等待的触发输入从未发送，播放时图标一直是空的。传文件名或内置 rawfile 路径都生效。

- iOS: under a bottom tab bar with `contentInsetAdjustmentBehavior = .never`, hiding and showing the tab bar or the
  automatic refresh footer under a keyboard's `+=` no longer leaves a stale bottom inset once the app takes it back. /
  iOS：底部标签栏上方且 `contentInsetAdjustmentBehavior = .never` 时，在键盘 `+=` 之上隐藏再显示标签栏或自动刷新尾，应用撤销后不再残留旧的底部 inset。
- iOS: under a bottom tab bar with `contentInsetAdjustmentBehavior = .never`, a keyboard added with `+=` while a
  spring-back footer is loading now gets the footer's room, and closing it gives the room back at once. /
  iOS：底部标签栏上方且 `contentInsetAdjustmentBehavior = .never` 时，回弹刷新尾加载中用 `+=` 弹出的键盘之上现在留出刷新尾空间，收起时立即归还。
- iOS: in landscape, when UIKit keeps the portrait safe area (83) under a 64 pt tab bar, the footer takes back the extra
  19 pt if the app has no bottom inset of its own, so the last row ends at the bar; `contentInset.bottom` then reads
  -19. /
  iOS：横屏时 UIKit 在 64 pt 标签栏下保留竖屏安全区域（83）的情况下，应用自己没有底部 inset 时刷新尾扣回多出的 19 pt，末行止于标签栏顶部；此时 `contentInset.bottom` 读到 -19。
- iOS: under a bottom tab bar with `contentInsetAdjustmentBehavior = .never`, a bottom inset the app sets to the bar's
  height now stays after the refresh footer is removed. To tell it apart, the footer keeps its own inset 1/1024 pt below
  that height, so compare `contentInset.bottom` with a tolerance. /
  iOS：底部标签栏上方且 `contentInsetAdjustmentBehavior = .never` 时，应用设为标签栏高度的底部 inset 现在在移除刷新尾后保留。为区分二者，刷新尾让自己的 inset 比该高度小 1/1024 pt，因此比较 `contentInset.bottom` 时应带容差。
- iOS: a hidden refresh footer under a bottom tab bar with `contentInsetAdjustmentBehavior = .never` now keeps the bar's area
  reserved in `contentInset.bottom`, also after the app writes the inset, so the last row stays above the bar. /
  iOS：`contentInsetAdjustmentBehavior = .never` 时，底部标签栏上方的隐藏刷新尾现在仍在 `contentInset.bottom` 中保留标签栏区域（应用写入 inset 后也是如此），末行不再被标签栏盖住。
- iOS: with the system tab bar hidden, a custom bar added to the tab controller's view without
  `additionalSafeAreaInsets` is now treated as the tab bar by the refresh footer. /
  iOS：系统标签栏隐藏时，未设置 `additionalSafeAreaInsets`、直接加在标签控制器视图上的自绘标签栏现在也被刷新尾当作标签栏。
- iOS: under a bottom tab bar the refresh footer now uses the tab bar's area instead of adding its own height above it.
  The automatic footer's text is behind the bar (unseen under an opaque bar, so "tap to load" becomes pull only), and a
  spring-back footer's spinner and text are behind the bar while it loads; there is no opt-out. The automatic footer now
  adds its bottom inset when the list is in a window, not when the footer is set; an app inset written before that is kept. With
  `contentInsetAdjustmentBehavior = .never` (and, for a spring-back footer, a safe area shorter than the bar) the footer
  now adds the covered bar height to `contentInset.bottom` at rest; under `.never` an app inset at least as tall as the footer
  and larger than the bar, such as the keyboard, already there when the footer is set keeps the footer above it, also when the footer is hidden then or hidden and shown later.
  A navigation toolbar or an `additionalSafeAreaInsets` input bar above a visible tab bar keeps the footer above it.
  So does the page's own `additionalSafeAreaInsets` input bar under a hidden tab bar, and in the flat style an input
  bar or toolbar of a page inside a navigation tab; an input bar added outside the page's
  view still reads as a drawn tab bar. An input bar pinned to the frame or safe area layout guide of a
  `UITableViewController` page counts as the page's own when it starts above the page's bottom edge. A tab controller that does not reach the window bottom is
  measured against its own view. The Feed and refresh menu examples set `extendedLayoutIncludesOpaqueBars`, as
  a host app with an opaque tab bar has to. Without a tab bar, too, a relative write the app makes while the automatic footer is there can
  differ: after `contentInset.bottom -= 10` and removing the footer 34 is left (it was -10), and after the same write,
  hiding and showing the footer gives 78 (it was 34).
  A list that ends at the top of a translucent bar, or of a drawn flat-style bar (pinned to the safe area), keeps the
  footer inside the list, as before. A spring-back footer loading under a bar follows a list moved off the bar.
  A footer the app hides (`isHidden = true`) reserves only the part of an opaque bar that the safe area leaves out,
  until the safe area covers it; under `.never` it keeps the bar's area (below).
  This covers iOS only; the other platforms are in their own pull requests.
  See `docs/Refresh-Styles.md`, "Footer area under a tab bar". /
  iOS（本项只覆盖 iOS，其他平台在各自的 PR 中）：在底部标签栏之下，刷新尾改用标签栏的区域，不再在其上叠加自身高度。自动刷新尾的文字在标签栏后面（不透明标签栏下看不到，
  “点击加载”只能上拉触发），回弹刷新尾加载时指示器和文字也在标签栏后面；没有关闭开关。自动刷新尾现在在列表进入窗口后才加底部
  inset，而不是设置刷新尾时；此前应用写入的 inset 保持不变。`contentInsetAdjustmentBehavior = .never` 时（回弹刷新尾在安全区域小于标签栏时同样），刷新尾静止时也会把标签栏盖住的高度加到 `contentInset.bottom`；`.never` 下设置刷新尾时已存在、不小于刷新尾高度且大于标签栏的应用 inset（例如键盘）之上仍保留刷新尾，设置时刷新尾隐藏或之后隐藏再显示同样如此。可见标签栏之上的导航工具栏或 `additionalSafeAreaInsets` 输入栏仍让刷新尾位于其上方。隐藏标签栏时页面自己的 `additionalSafeAreaInsets` 输入栏同样如此，扁平样式下导航控制器标签页内页面的输入栏或工具栏亦然；加在页面视图之外的仍被当作自绘标签栏。固定在 `UITableViewController` 页面的 frame 或安全区域布局参考线上、起点高于页面下缘的输入栏算作页面自己的输入栏。底部未到达窗口底部的标签控制器相对它自身的视图判断。示例的 Feed 与刷新菜单设了 `extendedLayoutIncludesOpaqueBars`，标签栏不透明的宿主应用同样需要设置。没有标签栏时，自动刷新尾存在期间应用做的相对写入也可能不同：`contentInset.bottom -= 10` 后移除刷新尾剩 34（以前为 -10）；同样写入后隐藏再显示刷新尾得 78（以前为 34）。见 `docs/Refresh-Styles.md`“标签栏下的刷新尾区域”。止于半透明标签栏或扁平样式自绘标签栏顶部的列表（固定到安全区域）仍像以前一样把刷新尾放在列表内。在标签栏下加载中的回弹刷新尾会跟随移出标签栏区域的列表。应用隐藏的刷新尾（`isHidden = true`）只预留安全区域未包含的不透明标签栏部分，安全区域覆盖后归还；`.never` 下保留标签栏区域（见下文）。
- HarmonyOS: a delayed `dismissWithDelay` that a new presentation supersedes (a result, components or a scenario show, a show that is not a repeat of the state shown or waiting, a top bar over a box progress, or a top bar shown again while it fades) now runs its completion at the delay's own time; before, the dismiss was cancelled and its completion never ran. The new show is not hidden, as on iOS. /
  HarmonyOS：被之后的新显示（结果、组件或场景显示，不是对当前显示或等待中状态重复的显示，覆盖显示中或等待中的方框进度的顶部进度条，或淡出时再次显示的顶部进度条）取代的延迟 `dismissWithDelay` 现在会在延迟结束时执行完成回调；此前该关闭被取消，完成回调从不执行。新显示不会被隐藏，与 iOS 一致。
- HarmonyOS: a later `dismissWithDelay` no longer cancels an earlier one: the earliest delay ends the HUD (or drops a wait still pending), and every completion runs at its own time (before, the earlier completion never ran), except a box fade that a later show or dismiss interrupts: its completion is dropped, as on iOS. /
  HarmonyOS：之后的 `dismissWithDelay` 不再取消之前的延迟关闭：最早的延迟结束 HUD（或丢弃仍在等待的显示），每个完成回调都在自身时间执行（此前之前的完成回调从不执行），被之后的显示或关闭打断的方框淡出除外：它的完成回调被丢弃，与 iOS 一致。
- HarmonyOS: a progress HUD shown again while its box fades out, indeterminate ones too, stays on screen, as on iOS (before, it was lost). / HarmonyOS：在方框淡出过程中再次显示的进度 HUD（包括不确定进度）会保留在屏幕上，与 iOS 一致（此前会丢失）。

- Arrow-style pull-to-refresh: the arrow now turns over at the pull threshold and back, as on iOS and Android. HarmonyOS: it never turned (and after a refresh the old spinner stayed in its place), because the builder that draws it took the control's model as a by-value argument, which ArkUI does not observe (the frame animation the same builders draw follows the state now too; a Lottie view set per state still does not). React Native: it jumped to the turned position without an animation. /
  箭头样式的下拉刷新：箭头现在在达到下拉阈值时翻转、退回时转回，与 iOS 和 Android 一致。HarmonyOS：原来根本不翻转（刷新过一次后，原处还停留着旧的转圈图标），因为绘制它的 builder 按值接收控件模型，ArkUI 不观察这种参数（同一批 builder 绘制的帧动画现在也跟随状态；按状态设置的 Lottie 视图仍不跟随）。React Native：原来没有动画，直接跳到翻转后的位置。
- Android: an app built with R8 (Flutter's `flutter build apk --release` does this) failed at `minifyRelease` with
  "Missing class" `AppBarLayout` when it had no Material library. The libraries now ship consumer ProGuard rules: the
  Material classes, `javax.annotation.Nullable` (from the okio of an app's own Lottie), and a keep rule so R8 does
  not rename the animation engine that the missing-resource hook finds by name. This reaches apps with the next Android release; 1.101.2 on
  Maven Central is unchanged. /
  Android：开启 R8 的 App（Flutter 的 `flutter build apk --release` 默认开启）在没有 Material 库时会在 `minifyRelease`
  报 `AppBarLayout` 缺失类而失败。库现在自带 consumer ProGuard 规则：Material 的类、`javax.annotation.Nullable`
  （来自 App 自己引入的 Lottie 的 okio），以及让 R8 不改名动画引擎（缺失资源回调按名称查找它）的 keep 规则。
  下一个 Android 版本起生效；Maven Central 上的 1.101.2 不变。

### Changed / 变更

- HarmonyOS (breaking): a delayed `dismissWithDelay` now keeps a show that waits for `graceTimeInterval`: a delay that ends after the grace deadline lets the waiting HUD appear at the deadline and hides it at its own time (before, the wait was dropped at once); a delay that ends before the deadline still drops it. A result, components or a scenario show, a show that is not a repeat of the state shown or waiting, a top bar over a box progress (shown or waiting), and a top bar shown again while it fades, supersede a delayed dismiss asked for before it, as on iOS; a repeat of the loading or progress state does not supersede it (a top bar shown again while it fades does) and does not restart the grace wait (a repeat of the loading state through show or showWithStatus while the HUD shows rebuilds its view, a difference from iOS, which updates in place). A later `dismissWithDelay` no longer extends a timed result (`showSuccessWithStatus`, `showInfoWithStatus` and the like): the result hides at its display duration, as on iOS. HarmonyOS `state` is unchanged: it still reads `Hidden` while a show waits. The grace time also applies to result shows (`showInfoWithStatus`, `showSuccessWithStatus`, `showErrorWithStatus`, `showImageStatus`) and to component and scenario shows, as on iOS; a result's hide is counted from its call. While the grace time runs, `visible` is false and `state` is hidden; iOS `isVisible` is already true (`presented || pendingShow`). A result whose grace time is at least its display time never shows, because its hide drops the waiting show. `setStatus` on a waiting result or loading show sets the text drawn at the deadline, the one `hud.status` returns; on a waiting component show it sets only `hud.status` and the accessibility text, because components draw no status text. A top-bar progress of 1 drops only a waiting top bar, and a show made at once (`graceTimeInterval` set to 0 meanwhile) replaces a wait still running (iOS keeps the wait's deadline instead). /
  HarmonyOS（破坏性变更）：延迟的 `dismissWithDelay` 现在会保留等待 `graceTimeInterval` 的显示：延迟在宽限时间到期之后才结束时，等待中的 HUD 会在到期时出现，并在自身的时间隐藏（此前立即取消等待）；延迟在到期前结束时，仍会取消等待。结果、组件与场景显示，不是对当前显示或等待中状态重复的显示，覆盖显示中或等待中的方框进度的顶部进度条，以及淡出时再次显示的顶部进度条，会取代之前的延迟关闭，与 iOS 一致；加载与进度状态的重复显示不会取代它（淡出时再次显示的顶部进度条除外），也不会重新开始宽限等待（HUD 显示时通过 `show`、`showWithStatus` 重复的加载状态会重建加载视图，与 iOS 不同）。之后的 `dismissWithDelay` 不再延长计时结果（`showSuccessWithStatus`、`showInfoWithStatus` 等）的显示：结果在显示时长结束时隐藏，与 iOS 一致。HarmonyOS 的 `state` 未变：等待期间仍为 `Hidden`。宽限时间现在也适用于结果显示（`showInfoWithStatus`、`showSuccessWithStatus`、`showErrorWithStatus`、`showImageStatus`）以及组件与场景显示，与 iOS 相同；结果的关闭从调用时计算。宽限时间等待期间 `visible` 为 false、`state` 为隐藏；iOS 的 `isVisible` 自调用起即为 true（`presented || pendingShow`）。宽限时间不小于结果的显示时长时，结果从不显示，因为它的隐藏会丢弃等待中的显示。`setStatus` 会设置等待中的结果或加载显示到期时显示的文本，即 `hud.status` 返回的文本；等待中的组件显示不绘制状态文字，`setStatus` 只更新 `hud.status` 与无障碍文字。顶部进度条的进度到 1 只取消等待中的顶部进度条，等待中的结果、方框或组件仍会出现；等待期间把 `graceTimeInterval` 设为 0 后的立即显示会取代正在进行的等待（iOS 保留等待的到期时间）。
- Android: `CYLRefreshLayout` ends a `ScrollView` or `NestedScrollView` with bottom padding at its real end: the footer, the pull-up load, the bottom-edge drag start, the release of a held "no more data" footer and a parent's `canScrollVertically(1)` now use the padded end and wait until the padding is scrolled past (the framework's `canScrollVertically(1)` turned false one padding early). A list inside a non-scrolling wrapper is found as the layout's content and gets the same end. The example's Refresh tab lists end at the tab bar's top (owner, 2026-12-25).
  Android：`CYLRefreshLayout` 在带底部 padding 的 `ScrollView` / `NestedScrollView` 上以真正的末尾为准：页脚、上拉加载、底边拖动起点、“没有更多数据”页脚的释放，以及父视图的 `canScrollVertically(1)` 都以带 padding 的末尾为准，要滚过 padding 后才生效（框架的 `canScrollVertically(1)` 会提前一个 padding 返回 false）。包在非滚动容器里的列表同样被找到（作为布局的内容），并以同样的末尾为准。示例的刷新页列表在标签栏顶部结束（owner 2026-12-25）。
- HarmonyOS: `CYLRefreshContainer` samples the scroller after a scroll made by code (`beginRefreshingWithDuration`, the back footer) until it settles, as it does after a fling, so `atEnd` is current when the footer is placed. Not verified on a device.
  HarmonyOS：`CYLRefreshContainer` 在代码滚动（`beginRefreshingWithDuration`、底部页脚）之后像甩动之后一样采样滚动位置直到停止，使页脚放置时 `atEnd` 是最新的。未在真机上验证。
- Versions (owner's decision, 2026-12-26): the React Native package and the Mini Program package are 1.110.0, because CYLTabBarController master's `s.version` is now 1.110.0 and their 1.101.2 publish jobs were refused (nothing of theirs reached npm). Android stays 1.101.2 (the React Native package keeps depending on it), iOS and Flutter stay 2.0.5. /
  版本（owner 2026-12-26 决定）：React Native 包和小程序包为 1.110.0，因为 CYLTabBarController master 的 `s.version` 现在是 1.110.0，它们的 1.101.2 发布任务被拒绝（两个包都没有任何版本到达 npm）。Android 仍是 1.101.2（React Native 包继续依赖它），iOS 和 Flutter 仍是 2.0.5。
- Versions (owner's decision, 2026-12-23): Android (`io.github.chenyilong:cyl-table-view-place-holder` and `-refresh`; `-refresh-rive` is from source only and is not published in this release) and the HarmonyOS packages (`cylplaceholder` and the two adapter packages) are set to 1.101.2, the `s.version` floor of CYLTabBarController master (React Native and the Mini Program too, until the 2026-12-26 entry above); iOS (podspec) and Flutter (pubspec) are 2.0.5. Nothing is uploaded and no tag is created by this change; `scripts/publish-platforms.sh` now passes `--version` to `publish-android.sh`, so the version it checked is the one it uploads. /
  版本（owner 2026-12-23 决定）：Android 和 HarmonyOS 包设为 1.101.2（CYLTabBarController master 的 `s.version` 下限；React Native 和小程序当时也是，见上面 2026-12-26 的条目）；iOS（podspec）与 Flutter（pubspec）为 2.0.5。本改动不上传、不打标签；`scripts/publish-platforms.sh` 现在把 `--version` 传给 `publish-android.sh`，检查的版本就是上传的版本。`-refresh-rive` 本次不发布，只能从源码构建。
- React Native: the Android library applies the Kotlin plugin of the app's build when it has none (all its sources are Kotlin; the React Native template sets `android.builtInKotlin=false` from React Native 0.87; older versions use AGP 8, which has no built-in Kotlin; the opt-out is `react.internal.disableJavaVersionAlignment`), so autolinking finds `CYLPlaceholderPackage`; the iOS podspec asks for `CYLTableViewPlaceHolder >= 2.0.5` and the README gives the complete Podfile (CocoaPods trunk stops at 1.1.0). Flutter: iOS needs Flutter's SwiftPM support (no podspec in `cyl_tab_bar_controller`).
  React Native：Android 库在没有 Kotlin 插件时应用宿主构建的 Kotlin 插件（主源码全是 Kotlin，React Native 模板从 0.87 起设置 `android.builtInKotlin=false`；更早的版本使用没有内置 Kotlin 的 AGP 8；关闭方式是 `react.internal.disableJavaVersionAlignment`），自动链接才找得到 `CYLPlaceholderPackage`；iOS podspec 要求 `CYLTableViewPlaceHolder >= 2.0.5`，README 给出完整 Podfile（CocoaPods trunk 只到 1.1.0）。Flutter：iOS 需要 Flutter 的 SwiftPM 支持（`cyl_tab_bar_controller` 没有 podspec）。


### Added / 新增

- Android: `CYLPlaceholderHUD.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar` shows a progress as a thin bar along
  the top edge of the container (a browser's page progress), with `topBarHeight`; it fills to 100 % and fades when the
  progress reaches 1 or the HUD is dismissed. The other platforms: TODO (docs/Placeholder-HUD.md). /
  Android：`CYLPlaceholderHUD.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar` 把进度显示为容器顶边的细进度条
  （浏览器加载网页的样式），高度为 `topBarHeight`；进度到 1 或关闭 HUD 时先填满再淡出。其他平台：TODO。
- Android: the scenario `CYLPlaceholderScenario.PageLoadFailed` and
  `CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(context, detail)`: a title, the caller's detail text and a
  "Retry" button, for a page that failed to load. The other platforms: TODO (docs/Placeholder-Scenarios.md). /
  Android：场景 `CYLPlaceholderScenario.PageLoadFailed` 与
  `CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(context, detail)`：标题、调用方的说明文字加“重试”按钮，
  用于网页加载失败。其他平台：TODO。

- HarmonyOS: the same two additions in the ohpm package: `CYLPlaceholderHUDProgressStyle`, `CYLPlaceholderHUD.progressStyle`
  and `topBarHeight`, with `CYLPlaceholderHUDTopBarView` to draw the bar at the top edge of a container of the app's own
  (over a `Web` component, for example); `CYLPlaceholderScenario.PageLoadFailed` and
  `CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(detail)`. /
  HarmonyOS：ohpm 包加入同样的两项：`CYLPlaceholderHUDProgressStyle`、`CYLPlaceholderHUD.progressStyle` 与
  `topBarHeight`，并用 `CYLPlaceholderHUDTopBarView` 把进度条画在应用自己容器的顶边（例如盖在 `Web` 组件上）；
  `CYLPlaceholderScenario.PageLoadFailed` 与 `CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(detail)`。

### Fixed / 修复

- **HarmonyOS behaviour change:** `CYLPlaceholderHUD.graceTimeInterval` now delays `showProgress` as well, as on
  Android and iOS. It is 0 by default. /
  **HarmonyOS 行为变化：**`CYLPlaceholderHUD.graceTimeInterval` 现在也延迟 `showProgress`，与 Android、iOS 一致。
  默认值为 0。
- **Android behaviour change:** `CYLPlaceholderHUD.graceTimeInterval` now delays `showProgress` as well (it delayed only
  `showWithStatus`), as on iOS. It is 0 by default. /
  **Android 行为变化：**`CYLPlaceholderHUD.graceTimeInterval` 现在也延迟 `showProgress`（此前只延迟 `showWithStatus`），
  与 iOS 一致。默认值为 0。
- Android: `CYLRefreshTriggerMode.OnEdge` now works with any content view of `CYLRefreshLayout` (a `WebView`, a
  `ScrollView`...), not only a `RecyclerView`. /
  Android：`CYLRefreshTriggerMode.OnEdge` 现在对 `CYLRefreshLayout` 的任何内容视图都生效（`WebView`、`ScrollView` 等），
  不再只支持 `RecyclerView`。

## 2.0.1 (2026-12-03) / 2.0.1（2026-12-03）

The first release of this line. The mirror tag `2.0.0` of CYLTableViewPlaceHolder-Swift (tab bar `from: "1.100.1"`) was made before the main release and is superseded: use `from: "2.0.1"`.
这条线的首个发布。镜像 CYLTableViewPlaceHolder-Swift 的标签 `2.0.0`（tab bar `from: "1.100.1"`）在主仓库发布之前创建，已被取代：请使用 `from: "2.0.1"`。

### Added / 新增

- Swift Package Manager: `CYLTableViewPlaceHolder` is a SwiftPM library. It depends on CYLTabBarController through the
  mirror `https://github.com/ChenYilong/CYLTabBarController-Swift.git` (`from: "1.100.2"`, `traits: []`, no animation engine
  is downloaded). For SwiftPM, use the thin source mirror `https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git`
  (about 1 MB instead of about 1.1 GB; it is tagged with the same version).
  支持 Swift Package Manager：`CYLTableViewPlaceHolder` 是 SwiftPM 库，通过镜像仓库 CYLTabBarController-Swift 依赖
  CYLTabBarController（`from: "1.100.2"`、`traits: []`，不下载动画引擎）。SwiftPM 请使用瘦身源码镜像
  CYLTableViewPlaceHolder-Swift（约 1 MB，而不是约 1.1 GB；使用相同的版本标签）。

### Fixed / 修复

- With Reduce Motion on, an animation that plays a set number of times and then shows its still image
  (`showsImageWhenAnimationEnds`, as the Success scenario's icon) now shows that image. Before, its icon was blank,
  because the animation rested on an empty first frame. iOS only. An explicit stop, last frame or seek still shows the animation.
  开启“减弱动态效果”时，播放有限次数后显示静态图的动画（`showsImageWhenAnimationEnds`，如“成功”场景的图标）现在直接显示该图片；
  此前动画停在空白的第一帧，图标是空的。仅 iOS。显式停止、停在最后一帧或定位时仍显示动画。
- Android: right to left the placeholder badge now sits on the icon's top left corner, with the horizontal offset
  mirrored, as on iOS (it stayed top right). /
  Android：从右到左布局时占位角标现在位于图标左上角，横向偏移随之镜像，与 iOS 一致（此前停在右上角）。
- **Android behaviour change:** a color the app sets now shows on one-color placeholder icons and animations (it was
  ignored); without one an icon is black in light and white in dark appearance, the accent blue when selected (a selected
  icon was almost invisible); built-in line icons take the app's color, else are gray. /
  **Android 行为变更：**应用设置的颜色现在会显示在单色占位图标和动画上（此前不生效）；未设置时浅色下黑、深色下白，
  选中时为强调蓝（此前选中图标几乎看不见）；内置线条图标跟随应用颜色，未设置时为灰色。
- **HarmonyOS behaviour change:** an unset icon color is black in light and white in dark appearance instead of the accent
  blue (selected: the accent blue); built-in line icons take an app color given as a string or number, else are gray (not seen on screen). /
  **鸿蒙行为变更：**未设置的图标颜色由强调蓝改为浅色下黑、深色下白（选中时仍为强调蓝）；内置线条图标跟随以字符串或数值
  设置的应用颜色，否则为灰色。
  The Flutter and React Native wrappers that host these native views are expected to change with them (inferred, not
  run). As reported by the Windows session; the macOS session did not run these platforms. /
  承载这些原生视图的 Flutter 与 React Native 封装预计随之变化（推断，未运行验证）。内容来自 Windows 会话，macOS 会话未运行这些平台。（未在屏幕上查看过）
- The bundled "No content" cactus (`CYLPlaceholderEmpty.json`) is a one-color file now, so automatic tinting applies and
  it is visible in dark mode (only its shadow showed). On iOS it takes the tint color, in light mode too; the same file
  ships to every port (only iOS checked on screen). / 内置的"暂无内容"仙人掌（`CYLPlaceholderEmpty.json`）改为单色文件，
  自动着色因此生效，深色模式下可见（此前只能看到阴影）。iOS 上浅色模式同样使用 tint 颜色；各平台使用同一文件（仅在 iOS 上看过实际画面）。
  Changed by the next entry. / 此处的颜色已由下一条修改。
- **iOS behaviour change:** a placeholder icon with no explicit or appearance color is now the label color (black in
  light, white in dark appearance), not the app's `tintColor`; a selected icon is still the tint color. This covers
  single-color animations and template images. Set `defaultIconColor` to keep a color of your own. /
  **iOS 行为变更：**没有显式颜色或 appearance 颜色的占位图标现在使用 label 颜色（浅色下黑、深色下白），不再使用应用的
  `tintColor`；选中状态仍为 tint 颜色。单色动画与模板图片都受影响。需要自定义颜色请设置 `defaultIconColor`。
- iOS: the built-in line icons (network unavailable, load failed, permissions and so on) now take the icon color an app
  sets (`defaultIconColor`, `defaultSelectedIconColor`, `CYLPlaceholderItemIconColor`), following Dark Mode; without
  one they stay gray. / iOS：内置线条图标（断网、加载失败、权限等）现在跟随应用设置的图标颜色（`defaultIconColor`、
  `defaultSelectedIconColor`、`CYLPlaceholderItemIconColor`）并跟随深色模式；未设置时仍为灰色。
  The gray is the animation's; without an animation engine the still image takes the label color, per the entry above. /
  灰色仅用于动画；没有动画引擎时，静态图按上一条使用 label 颜色。
- iOS CYLRefresh: a paging scroll view whose automatic footer load ends while it is still scrolling is aligned to a page
  once it stops (it could rest a footer's height off, MJRefresh#1610). / iOS CYLRefresh：分页滚动视图在仍滑动时结束自动
  刷新尾加载，停下后会对齐整页（此前可能错开一个刷新尾高度，MJRefresh#1610）。
- iOS CYLRefresh: a trigger rate set while a control prepares is kept, so the Delivery header refreshes at 0.7 and the Fly
  header at 0.5 of their height (both used 1). A subclass that sets `triggerRate` in `prepare` now gets that value. /
  iOS CYLRefresh：控件在准备阶段设置的触发比例会保留，Delivery 刷新头按自身高度的 0.7、Fly 刷新头按 0.5 触发（此前均为 1）。
  在 `prepare` 中设置 `triggerRate` 的子类现在会得到该值。
- iOS CYLRefresh: `loadsAfterNoMoreData` also works while `followsContentWhenNoMoreData` (or
  `noMoreDataDisplayDuration`) holds the footer open. / iOS CYLRefresh：`followsContentWhenNoMoreData`（或
  `noMoreDataDisplayDuration`）让刷新尾保持显示时，`loadsAfterNoMoreData` 现在同样生效。
- iOS CYLPlaceholderHUD: a loading or progress HUD shown again while it fades out stays on screen. / iOS
  CYLPlaceholderHUD：在淡出过程中再次显示的加载或进度 HUD 会保留在屏幕上。
- iOS CYLRefresh: `zh`, `zh-CN` and `zh-SG` show Simplified Chinese (they showed Traditional). / iOS CYLRefresh：
  `zh`、`zh-CN`、`zh-SG` 显示简体中文（此前显示繁体）。

### Breaking changes / 破坏性变更

- HarmonyOS: `CYLPlaceholderViewModel` draws its badge only through CYLBadge (new `cylbadge` and `cylutils` modules; the
  copied modules move to CYLTabBarController `e7bb672e`). The public names stay. A number above 99 shows "99+", 0 shows no
  badge, the badge's center sits at CYLBadge's place by the icon's top right corner (`badgeCenterOffset` moves it from
  there), `contentInsets` is not applied, `cornerRadius` 0 is a capsule, and the pop is CYLBadge's `ScaleOnce` with its own
  timing. / 鸿蒙：占位页角标只由 CYLBadge 绘制（新增 `cylbadge`、`cylutils` 模块，拷贝模块升级到 CYLTabBarController
  `e7bb672e`）。公开名称不变。大于 99 的数字显示 "99+"，0 不显示角标，角标中心位于 CYLBadge 在图标右上角的位置，
  `contentInsets` 不再生效，`cornerRadius` 为 0 时是胶囊形，弹出动画为 CYLBadge 的 `ScaleOnce`。
- All ports now ship the iOS core bundle's images: Flutter draws the iOS placeholder icons and refresh arrow instead of
  Material icons; the mini program draws the iOS refresh arrows instead of text glyphs. / 各端现在使用 iOS 核心 bundle 的图片：
  Flutter 用 iOS 占位图标和刷新箭头替换 Material 图标；小程序用 iOS 刷新箭头替换文字符号。
- Mini program: `cyl-placeholder` gains `badgeValue` / `badgeAttributes`; CYLBadge's `cyl-badge` draws the badge on the
  first icon (not run in the developer tools yet; no right-to-left mirroring). / 小程序：`cyl-placeholder` 新增 `badgeValue` /
  `badgeAttributes`，由 CYLBadge 的 `cyl-badge` 在第一个图标上绘制角标（尚未在开发者工具中运行；不支持从右到左镜像）。
- `CYLPlaceholderView` draws its badge only through CYLBadge (new `CYLBadge` pod dependency). `badgeLabel` is now
  CYLBadge's badge view: optional, read-only, deprecated, and not necessarily a `UILabel`. VoiceOver reads CYLBadge's
  wording ("3 new messages", "New content") instead of the digits alone. A text color set directly on the badge view is
  replaced the next time a value is set; use `CYLPlaceholderBadgeAppearance`. A value of "0" shows no badge. (Owner's
  decision, 2026-11-30.) Migration: `badgeLabel.text` -> `badgeAnchorView.cyl_badge?.text`; a text color or font set on
  `badgeLabel` -> `CYLPlaceholderBadgeAppearance.shared()`. / `CYLPlaceholderView` 的角标只由
  CYLBadge 绘制（新增 pod 依赖 `CYLBadge`）。`badgeLabel` 现为 CYLBadge 的角标视图：可空、只读、已弃用，且不一定是
  `UILabel`。VoiceOver 朗读 CYLBadge 的措辞，而不是仅读数字。直接在角标视图上设置的文字颜色会在下次赋值时被替换，请使用
  `CYLPlaceholderBadgeAppearance`。值为 "0" 时不显示角标。（所有者决定，2026-11-30。）
- `CYLPlaceholderView.badgeValue` is now `placeholderBadgeValue` (iOS, Swift and Objective-C, and Android): the newest
  CYLAnimatedItemView has a `badgeValue` of its own (the item badge drawn by CYLBadge), which cannot be overridden. The
  placeholder's own badge API (`badgeLabel`, `showBadgeWithStyle:value:`) was not changed by this rename (`badgeLabel`
  changed later: see the CYLBadge entry above); `badgeValue` now reaches the engine's badge. (Owner's decision, 2026-11-28.) / `CYLPlaceholderView.badgeValue` 现为 `placeholderBadgeValue`（iOS 的 Swift 与
  Objective-C，以及 Android）：最新的 CYLAnimatedItemView 自带 `badgeValue`（由 CYLBadge 绘制的 item 角标），无法重写。占位视图的
  角标接口（`badgeLabel`、`showBadgeWithStyle:value:`）未因本次改名而改变（`badgeLabel` 其后有变化，见上面的 CYLBadge 条目）；
  `badgeValue` 现在指向引擎的角标。（所有者决定，2026-11-28。）
- The minimum iOS version is now **iOS 15.0** (was 12.0): the podspec says `s.platform = :ios, '15.0'`, the framework
  project's `IPHONEOS_DEPLOYMENT_TARGET` is 15.0, and the Lottie, LottieSwift and Rive subspecs no longer set a lower
  target. Apps that still support iOS 12-14 must stay on the previous release. The reason: the CYLAnimatedItem dependency
  needs iOS 13+, and the Xcode 26/27 SDKs cannot build below iOS 15. (Owner's decision, 2026-11-20.)
- 最低 iOS 版本现为 **iOS 15.0**（原为 12.0）：podspec 为 `s.platform = :ios, '15.0'`，framework 工程的
  `IPHONEOS_DEPLOYMENT_TARGET` 为 15.0，Lottie、LottieSwift、Rive 子 spec 不再设置更低的目标版本。仍需支持 iOS 12-14 的
  App 请停留在上一个版本。原因：依赖 CYLAnimatedItem 需要 iOS 13 及以上，Xcode 26/27 的 SDK 也无法编译 iOS 15 以下。（所有者决定，2026-11-20。）
- Swift names follow SonarCloud S100/S115/S116 (see `docs/Swift-Naming.md`): members of the library's own types lost the
  `cyl_` prefix (`link(to:)`), members of extensions on system types are `cylName` (`scrollView.cylHeader`). Objective-C
  selectors are unchanged. / Swift 名按 SonarCloud S100/S115/S116 调整（见 `docs/Swift-Naming.md`）：本库自有类型的成员去掉
  `cyl_` 前缀（`link(to:)`），系统类型扩展的成员改为 `cylName`（`scrollView.cylHeader`）。Objective-C 选择子不变。
- The Swift migration of the core (see `docs/Swift-Migration.md`): an app can no longer subclass the CYLRefresh classes in
  Objective-C. / 核心迁移到 Swift（见 `docs/Swift-Migration.md`）：App 不能再用 Objective-C 继承 CYLRefresh 的类。

### Internal / 内部

- Removed the unreachable `#available(iOS 13...)` and `@available(iOS 13/14...)` branches and their fallbacks.
  / 删除了不再可达的 `#available(iOS 13...)`、`@available(iOS 13/14...)` 分支及其回退代码。
- CI tests iOS 15 (`iOS 15 deployment build`, `iOS 15 runtime`) instead of iOS 12. / CI 改为测试 iOS 15。
