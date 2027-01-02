# CYLRefresh 刷新样式与行为参考 / CYLRefresh styles and behavior reference

<!-- bound-classes: CYLRefreshComponent, CYLRefreshHeader, CYLRefreshFooter -->

<!-- docs-navigation:start -->

| 中文 | English |
| --- | --- |
| [内置刷新组件](#内置刷新组件--built-in-refresh-components) | [Built-in refresh components](#内置刷新组件--built-in-refresh-components) |

<!-- docs-navigation:end -->

<!-- docs-binding:start -->

| 类 / Class | 头文件 / Header |
| --- | --- |
| `CYLRefreshComponent` | [`CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshComponent.h`](../CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshComponent.h) |
| `CYLRefreshHeader` | [`CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshHeader.h`](../CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshHeader.h) |
| `CYLRefreshFooter` | [`CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshFooter.h`](../CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshFooter.h) |

<!-- docs-binding:end -->

| 中文 | English |
| --- | --- |
| 自 README 移入（2026-11-20）的 CYLRefresh 参考：全部刷新样式与截图（下拉刷新 01–06、上拉加载 01–11、UICollectionView、WKWebView、刷新图标动画）、动画图片、国际化与资源包、刷新组件的行为。示例代码为 Swift。 | CYLRefresh reference moved from the README (2026-11-20): every refresh style with its screenshot (pull-down refresh 01–06, pull-up loading 01–11, UICollectionView, WKWebView, refresh icon animations), animated images, localization and the resource bundle, and the refresh component behavior. Sample code is Swift. |

## 内置刷新组件 / Built-in refresh components

| 中文 | English |
| --- | --- |
| `CYLRefresh` 源码位于 `CYLTableViewPlaceHolder/CYLRefresh/`，可直接修改，无需安装额外的刷新 Pod。导入 `CYLTableViewPlaceHolder.h` 后： | The `CYLRefresh` source is in `CYLTableViewPlaceHolder/CYLRefresh/` and can be modified directly; no extra refresh pod is needed. After importing `CYLTableViewPlaceHolder.h`: |

```swift
tableView.cylHeader = CYLRefreshNormalHeader { [weak self] in
    // [CN] 加载数据，完成后调用 endRefreshing
    // [EN] Load the data, then call endRefreshing when done
    self?.loadNewData()
}
tableView.cylFooter = CYLRefreshAutoNormalFooter { [weak self] in
    // [CN] 加载更多数据，完成后调用 endRefreshing
    // [EN] Load more data, then call endRefreshing when done
    self?.loadMoreData()
}
```

| 中文 | English |
| --- | --- |
| `CYLRefresh` 的类名使用 `CYL` 前缀，分类属性和方法使用 `cyl_`（如 `cyl_header`、`cyl_footer`）。使用源码手动集成时，除所有 `.h`、`.m` 外，还须将 `CYLRefresh` 目录及其子目录加入 Header Search Paths，并复制 `CYLTableViewPlaceHolder.bundle`、`PrivacyInfo.xcprivacy`、`LICENSE.third-party` 和 `LICENSE.refresh-third-party.txt` 到应用资源。静态库集成需要使用 `-ObjC` 链接分类。 | `CYLRefresh` classes use the `CYL` prefix, and category properties and methods use `cyl_` (such as `cyl_header` and `cyl_footer`). For manual source integration, besides all `.h` and `.m` files, add the `CYLRefresh` directory and its subdirectories to Header Search Paths, and copy `CYLTableViewPlaceHolder.bundle`, `PrivacyInfo.xcprivacy`, `LICENSE.third-party` and `LICENSE.refresh-third-party.txt` into the app's resources. Static library integration needs `-ObjC` to link the categories. |

### 刷新样式一览 / All refresh styles

| 中文 | English |
| --- | --- |
| 本节列出全部样式（顺序与 CYLRefresh 改编自的 [MJRefresh](https://github.com/CoderMJLee/MJRefresh) 的 README 相同）。每个样式都对应 `Examples/Example-Scenarios` 的“刷新”页中的一个示例（`exampleNN`），截图是该示例在 iOS 27 模拟器上运行时、处于刷新中状态的控件。示例代码为 Swift，见 `Sources/CYLRefreshTableViewController.swift`；下文用 Objective-C 写出同样的调用。 | This section lists every style (in the order of the README of [MJRefresh](https://github.com/CoderMJLee/MJRefresh), which CYLRefresh is adapted from). Each style is one example (`exampleNN`) on the "Refresh" page of `Examples/Example-Scenarios`; each screenshot shows that example's control while refreshing, running on an iOS 27 simulator. The examples are Swift (`Sources/CYLRefreshTableViewController.swift`); the calls below are the same in Objective-C. |
| 一览：下拉刷新 01–06、上拉加载 01–11、刷新图标动画（每组从上到下）。 | Overview: pull-down refresh 01–06, pull-up loading 01–11, refresh icon animations (each group from top to bottom). |

![下拉刷新 01–06 / Pull-down refresh 01–06](../assets/cyl-refresh-headers.png)

![上拉加载 01–11 / Pull-up loading 01–11](../assets/cyl-refresh-footers.png)

![刷新图标动画：下拉刷新与上拉加载 / Refresh icon animations: headers and footers](../assets/cyl-refresh-icon-animations.png)

| 中文 | English |
| --- | --- |
| 刷新结束自动隐藏刷新头（`autoHideRefresh`）：iOS 26 起导航栏默认是透明的玻璃效果，收回后的刷新头正好在导航栏下方，会透过导航栏显示在标题上。开启后，刷新头只在有动作时显示（下拉、刷新中、刷新结束后的收回），刷新结束、空闲且完全收回后自动隐藏；刷新尾同样只在上拉、加载、收回时显示，空闲（或显示“无更多数据”）且完全位于底部栏下方时隐藏，避免透过玻璃 tab bar 显示。刷新头与刷新尾各有开关（`header.autoHideRefresh`、`footer.autoHideRefresh`），也可以在滚动视图上分开或一起设置：`cyl_autoHideRefreshHeader`、`cyl_autoHideRefreshFooter`、`cyl_autoHideRefresh`（挂上控件之前设置也会生效）；`hidden`、`alpha` 与 `automaticallyChangeAlpha` 不受影响。在导航栏默认透明的系统上（iOS 26 及以后）默认开启，与 MJRefresh 不同；更早的系统默认关闭，需要时手动设为 YES。下图从上到下：example01、04、11 刷新结束后的导航栏。 | Auto-hide after refreshing (`autoHideRefresh`): since iOS 26 the navigation bar is transparent glass by default, and a retracted header sits right under it, showing through over the title. When on, the header shows only while an action is under way (pulling, refreshing, retracting after the refresh) and hides again once the refresh has ended and it is idle and fully retracted; the footer likewise shows only while pulled, loading or retracting, and hides when it is idle (or shows "no more data") and lies wholly below the bottom bars, so it no longer shows through a glass tab bar. Headers and footers have their own switch (`header.autoHideRefresh`, `footer.autoHideRefresh`), also settable on the scroll view, separately or together: `cyl_autoHideRefreshHeader`, `cyl_autoHideRefreshFooter`, `cyl_autoHideRefresh` (a value set before attaching applies when the control is attached); `hidden`, `alpha` and `automaticallyChangeAlpha` are untouched. On by default where the navigation bar is transparent by default (iOS 26 and later), unlike MJRefresh; off by default on earlier systems, where you set it to YES yourself. Below, top to bottom: the navigation bar of example01, 04 and 11 after the refresh ends. |

```swift
// [CN] iOS 26 之前的系统上手动开启：刷新结束后自动隐藏刷新头
// [EN] Turn it on yourself before iOS 26: the header hides once the refresh ends
tableView.cylHeader?.autoHideRefresh = true
// [CN] 刷新头、刷新尾分开或一起设置（挂上控件之前设置也会生效）
// [EN] Header and footer separately or together (also before the controls are attached)
tableView.cylAutoHideRefreshHeader = true
tableView.cylAutoHideRefreshFooter = false
tableView.cylAutoHideRefresh = true
// [CN] 恢复 MJRefresh 的行为：收回后的刷新头保持可见
// [EN] MJRefresh's behavior: the retracted header stays visible
tableView.cylHeader?.autoHideRefresh = false
```

![刷新结束后导航栏下没有刷新头：example01、04、11 / No header under the navigation bar after the refresh: example01, 04, 11](../assets/cyl-refresh-idle-hidden.png)

#### 下拉刷新 01：默认 / Pull-down refresh 01: Default

```swift
tableView.cylHeader = CYLRefreshNormalHeader { [weak self] in
    // [CN] 进入刷新状态后会自动调用这个闭包
    // [EN] Called automatically once the control enters the refreshing state
    self?.loadNewData()
}
// [CN] 或者：进入刷新状态后调用 target 的 action，即 loadNewData
// [EN] Or: once it enters the refreshing state, call the target's action, that is loadNewData
tableView.cylHeader = CYLRefreshNormalHeader(refreshingTarget: self, refreshingAction: #selector(loadNewData))

// [CN] 马上进入刷新状态
// [EN] Enter the refreshing state right away
tableView.cylHeader?.beginRefreshing()
```

![下拉刷新 01：默认 / Pull-down refresh 01: Default](../assets/cyl-refresh-example01.png)

#### 下拉刷新 02：GIF 帧图片 / Pull-down refresh 02: GIF frame images

| 中文 | English |
| --- | --- |
| 用法与通用名称见下文“[下拉刷新 02：动画图片](#下拉刷新-02动画图片--pull-down-refresh-02-animated-images)”。示例的图片取自本库内置刷新 GIF 的帧。 | For the usage and the general names, see "[Pull-down refresh 02: animated images](#下拉刷新-02动画图片--pull-down-refresh-02-animated-images)" below. The example's images are frames of this library's bundled refresh GIFs. |

```swift
let header = CYLRefreshGifHeader(refreshingTarget: self, refreshingAction: #selector(loadNewData))
header.setImages(idleImages, for: .idle)
header.setImages(pullingImages, for: .pulling)
header.setImages(refreshingImages, for: .refreshing)
tableView.cylHeader = header
```

![下拉刷新 02：GIF 帧图片 / Pull-down refresh 02: GIF frame images](../assets/cyl-refresh-example02.png)

#### 下拉刷新 03：隐藏时间 / Pull-down refresh 03: Hide the time

```swift
// [CN] 隐藏时间
// [EN] Hide the time
header.lastUpdatedTimeLabel.isHidden = true
```

![下拉刷新 03：隐藏时间 / Pull-down refresh 03: Hide the time](../assets/cyl-refresh-example03.png)

#### 下拉刷新 04：隐藏状态和时间 / Pull-down refresh 04: Hide the state and time

```swift
// [CN] 隐藏时间
// [EN] Hide the time
header.lastUpdatedTimeLabel.isHidden = true
// [CN] 隐藏状态
// [EN] Hide the state
header.stateLabel.isHidden = true
```

![下拉刷新 04：隐藏状态和时间 / Pull-down refresh 04: Hide the state and time](../assets/cyl-refresh-example04.png)

#### 下拉刷新 05：自定义文字 / Pull-down refresh 05: Custom text

```swift
// [CN] 设置文字
// [EN] The texts
header.setTitle("Pull down to refresh", for: .idle)
header.setTitle("Release to refresh", for: .pulling)
header.setTitle("Loading ...", for: .refreshing)
// [CN] 设置字体
// [EN] The fonts
header.stateLabel.font = .systemFont(ofSize: 15)
header.lastUpdatedTimeLabel.font = .systemFont(ofSize: 14)
// [CN] 设置颜色
// [EN] The colors
header.stateLabel.textColor = .red
header.lastUpdatedTimeLabel.textColor = .blue
```

![下拉刷新 05：自定义文字 / Pull-down refresh 05: Custom text](../assets/cyl-refresh-example05.png)

#### 下拉刷新 06：自定义刷新控件 / Pull-down refresh 06: Custom refresh control

```swift
tableView.cylHeader = CYLRefreshDIYHeader(refreshingTarget: self, refreshingAction: #selector(loadNewData))
// [CN] 实现见示例中的 CYLRefreshDIYControls.swift（CYLRefreshHeader 的子类）
// [EN] See CYLRefreshDIYControls.swift in the example (a subclass of CYLRefreshHeader)
```

![下拉刷新 06：自定义刷新控件 / Pull-down refresh 06: Custom refresh control](../assets/cyl-refresh-example06.png)

#### 上拉加载 01：默认 / Pull-up loading 01: Default

```swift
tableView.cylFooter = CYLRefreshAutoNormalFooter { [weak self] in
    // [CN] 进入刷新状态后会自动调用这个闭包
    // [EN] Called automatically once the control enters the refreshing state
    self?.loadMoreData()
}
// [CN] 或者：进入刷新状态后调用 loadMoreData
// [EN] Or: call loadMoreData once it enters the refreshing state
tableView.cylFooter = CYLRefreshAutoNormalFooter(refreshingTarget: self, refreshingAction: #selector(loadMoreData))
```

![上拉加载 01：默认 / Pull-up loading 01: Default](../assets/cyl-refresh-example11-footer.png)

#### 上拉加载 02：动画图片 / Pull-up loading 02: Animated images

```swift
let footer = CYLRefreshAutoGifFooter(refreshingTarget: self, refreshingAction: #selector(loadMoreData))
// [CN] 刷新中状态的动画图片
// [EN] The animated images of the refreshing state
footer.setImages(refreshingImages, for: .refreshing)
tableView.cylFooter = footer
```

![上拉加载 02：动画图片 / Pull-up loading 02: Animated images](../assets/cyl-refresh-example12-footer.png)

#### 上拉加载 03：隐藏刷新状态的文字 / Pull-up loading 03: Hide the refreshing text

```swift
// [CN] 隐藏刷新中状态的文字
// [EN] Hide the text of the refreshing state
footer.isRefreshingTitleHidden = true
```

![上拉加载 03：隐藏刷新状态的文字 / Pull-up loading 03: Hide the refreshing text](../assets/cyl-refresh-example13-footer.png)

#### 上拉加载 04：全部加载完毕 / Pull-up loading 04: Everything loaded

```swift
// [CN] 变为没有更多数据的状态；resetNoMoreData 恢复
// [EN] Switch to the no-more-data state; resetNoMoreData switches back
footer.endRefreshingWithNoMoreData()
```

![上拉加载 04：全部加载完毕 / Pull-up loading 04: Everything loaded](../assets/cyl-refresh-example14-footer.png)

#### 上拉加载 05：禁止自动加载 / Pull-up loading 05: No automatic loading

```swift
// [CN] 只有点击或拉动才加载
// [EN] Loads only on a tap or a pull
footer.isAutomaticallyRefresh = false
```

![上拉加载 05：禁止自动加载 / Pull-up loading 05: No automatic loading](../assets/cyl-refresh-example15-footer.png)

#### 上拉加载 06：自定义文字 / Pull-up loading 06: Custom text

```swift
footer.setTitle("Tap or pull up to load more", for: .idle)
footer.setTitle("Loading more ...", for: .refreshing)
footer.setTitle("No more data", for: .noMoreData)
footer.stateLabel.font = .systemFont(ofSize: 17)
footer.stateLabel.textColor = .blue
```

![上拉加载 06：自定义文字 / Pull-up loading 06: Custom text](../assets/cyl-refresh-example16-footer.png)

#### 上拉加载 07：加载后隐藏 / Pull-up loading 07: Hide after loading

```swift
// [CN] 隐藏上拉加载控件
// [EN] Hide the pull-up control
tableView.cylFooter?.isHidden = true
```

![上拉加载 07：加载后隐藏 / Pull-up loading 07: Hide after loading](../assets/cyl-refresh-example17-footer.png)

#### 上拉加载 08：自动回弹 01 / Pull-up loading 08: Springing back 01

```swift
tableView.cylFooter = CYLRefreshBackNormalFooter(refreshingTarget: self, refreshingAction: #selector(loadMoreData))
// [CN] 底部 inset 不计入控件位置
// [EN] A bottom inset that the footer ignores
tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 30, right: 0)
tableView.cylFooter?.ignoredScrollViewContentInsetBottom = 30
```

![上拉加载 08：自动回弹 01 / Pull-up loading 08: Springing back 01](../assets/cyl-refresh-example18-footer.png)

#### 上拉加载 09：自动回弹 02 / Pull-up loading 09: Springing back 02

```swift
let footer = CYLRefreshBackGifFooter(refreshingTarget: self, refreshingAction: #selector(loadMoreData))
footer.setImages(idleImages, for: .idle)
footer.setImages(pullingImages, for: .pulling)
footer.setImages(refreshingImages, for: .refreshing)
tableView.cylFooter = footer
```

![上拉加载 09：自动回弹 02 / Pull-up loading 09: Springing back 02](../assets/cyl-refresh-example19-footer.png)

#### 上拉加载 10：自定义控件（自动加载） / Pull-up loading 10: Custom control (loads automatically)

```swift
tableView.cylFooter = CYLRefreshDIYAutoFooter(refreshingTarget: self, refreshingAction: #selector(loadMoreData))
// [CN] CYLRefreshAutoFooter 的子类，见 CYLRefreshDIYControls.swift
// [EN] A subclass of CYLRefreshAutoFooter; see CYLRefreshDIYControls.swift
```

![上拉加载 10：自定义控件（自动加载） / Pull-up loading 10: Custom control (loads automatically)](../assets/cyl-refresh-example20-footer.png)

#### 上拉加载 11：自定义控件（自动回弹） / Pull-up loading 11: Custom control (springs back)

```swift
tableView.cylFooter = CYLRefreshDIYBackFooter(refreshingTarget: self, refreshingAction: #selector(loadMoreData))
// [CN] CYLRefreshBackFooter 的子类，见 CYLRefreshDIYControls.swift
// [EN] A subclass of CYLRefreshBackFooter; see CYLRefreshDIYControls.swift
```

![上拉加载 11：自定义控件（自动回弹） / Pull-up loading 11: Custom control (springs back)](../assets/cyl-refresh-example21-footer.png)

#### UICollectionView 01：上下拉刷新 / UICollectionView 01: Pull down and up

```swift
collectionView.cylHeader = CYLRefreshNormalHeader {
    // [CN] 下拉刷新
    // [EN] Pull down
}
collectionView.cylFooter = CYLRefreshBackNormalFooter {
    // [CN] 上拉加载
    // [EN] Pull up
}
```

![UICollectionView 01：上下拉刷新 / UICollectionView 01: Pull down and up](../assets/cyl-refresh-example31.png)

![UICollectionView 01：上拉加载 / UICollectionView 01: Pull up](../assets/cyl-refresh-example31-footer.png)

#### UICollectionView 02：左拉刷新 / UICollectionView 02: Pull left

```swift
collectionView.cylTrailer = CYLRefreshNormalTrailer {
    // [CN] 拉过最后一页后松手
    // [EN] Pull past the last page and release
}
```

| 中文 | English |
| --- | --- |
| 状态文字是箭头右侧的竖列，任何语言都完整、可读：中日韩文字放得下时与 MJRefresh 一样逐字竖排、保持正立；英文、俄文等文字（或放不下的中日韩文字）顺时针旋转 90° 从上往下读，过长时换行而不是截断（MJRefresh 一个字宽的竖列会把英文单词逐字母拆开并截断）。自定义 trailer 可调用 `-cyl_placeStateLabelAtCenterX:` 使用同样的排版。下图：拉过最后一页时显示完整的 “Release to see details”。 | The state text is a vertical column right of the arrow, complete and readable in every language: CJK text stands upright one character per line, as in MJRefresh, when it fits; English, Russian and other text (or CJK text that does not fit) is rotated 90° clockwise to read top to bottom, and wraps instead of being cut off (MJRefresh's one-character-wide column splits English words letter by letter and cuts them off). Custom trailers get the same layout from `-cyl_placeStateLabelAtCenterX:`. Below: the full "Release to see details" past the last page. |

![左拉刷新：拉过最后一页时完整显示旋转后的 “Release to see details” / Pull left: the full, rotated “Release to see details” past the last page](../assets/cyl-refresh-example42.png)

#### WKWebView 01：下拉刷新 / WKWebView 01: Pull-down refresh

```swift
webView.scrollView.cylHeader = CYLRefreshNormalHeader { [weak self] in
    self?.webView.reload()
}
```

![WKWebView 01：下拉刷新 / WKWebView 01: Pull-down refresh](../assets/cyl-refresh-example40.png)

#### 刷新图标动画：GIF、Lottie、PAG、Rive / Refresh icon animations: GIF, Lottie, PAG, Rive

| 中文 | English |
| --- | --- |
| MJRefresh 没有这一组。动画图片控件（`CYLRefreshAnimationHeader`、`CYLRefreshAutoAnimationFooter`、`CYLRefreshBackAnimationFooter`，即 GIF 类控件，不是箭头样式的 `CYLRefreshNormalHeader`）可以显示本库内置的 GIF、Lottie、PAG、Rive 动画。图标和状态文字放在同一个 `CYLPlaceholderView` 中，作为一个整体居中，所以图标和文字不会错位。用法见下文“[下拉刷新 02：动画图片](#下拉刷新-02动画图片--pull-down-refresh-02-animated-images)”和 [Refresh-Icon-Animation.md](Refresh-Icon-Animation.md)。 | MJRefresh has no such group. The animated-image controls (`CYLRefreshAnimationHeader`, `CYLRefreshAutoAnimationFooter`, `CYLRefreshBackAnimationFooter`: the GIF controls, not the arrow `CYLRefreshNormalHeader`) can show the library's bundled GIF, Lottie, PAG and Rive animations. The icon and the state text are in one `CYLPlaceholderView` and centered as one, so they cannot drift apart. For the usage, see "[Pull-down refresh 02: animated images](#下拉刷新-02动画图片--pull-down-refresh-02-animated-images)" below and [Refresh-Icon-Animation.md](Refresh-Icon-Animation.md). |

| 示例 | 下拉刷新 | 上拉加载 |
| --- | --- | --- |
| example51：GIF 图标 | ![example51 下拉刷新](../assets/cyl-refresh-example51.png) | ![example51 上拉加载](../assets/cyl-refresh-example51-footer.png) |
| example52：每个状态一个 Lottie 图标 | ![example52 下拉刷新](../assets/cyl-refresh-example52.png) | ![example52 上拉加载](../assets/cyl-refresh-example52-footer.png) |
| example53：PAG 进度环 | ![example53 下拉刷新](../assets/cyl-refresh-example53.png) | ![example53 上拉加载](../assets/cyl-refresh-example53-footer.png) |
| example54：Rive 刷新图标 | ![example54 下拉刷新](../assets/cyl-refresh-example54.png) | ![example54 上拉加载](../assets/cyl-refresh-example54-footer.png) |
| example55：`setImages` 使用 GIF 帧 | ![example55 下拉刷新](../assets/cyl-refresh-example55.png) | ![example55 上拉加载](../assets/cyl-refresh-example55-footer.png) |
| example56：每个状态换一种引擎 | ![example56 下拉刷新](../assets/cyl-refresh-example56.png) | ![example56 上拉加载](../assets/cyl-refresh-example56-footer.png) |

| Example | Pull-down refresh | Pull-up loading |
| --- | --- | --- |
| example51: a GIF icon | ![example51 header](../assets/cyl-refresh-example51.png) | ![example51 footer](../assets/cyl-refresh-example51-footer.png) |
| example52: a Lottie icon for each state | ![example52 header](../assets/cyl-refresh-example52.png) | ![example52 footer](../assets/cyl-refresh-example52-footer.png) |
| example53: the PAG progress ring | ![example53 header](../assets/cyl-refresh-example53.png) | ![example53 footer](../assets/cyl-refresh-example53-footer.png) |
| example54: the Rive refresh icon | ![example54 header](../assets/cyl-refresh-example54.png) | ![example54 footer](../assets/cyl-refresh-example54-footer.png) |
| example55: `setImages` with GIF frames | ![example55 header](../assets/cyl-refresh-example55.png) | ![example55 footer](../assets/cyl-refresh-example55-footer.png) |
| example56: a different engine for each state | ![example56 header](../assets/cyl-refresh-example56.png) | ![example56 footer](../assets/cyl-refresh-example56-footer.png) |

| 中文 | English |
| --- | --- |
| example54 的 Rive 图标（`CYLRefreshIcon.riv`）在透明背景上旋转：来源与许可证见 `Animations/NOTICE.animations`。example52 的 Lottie 加载圈第一帧几乎是空的，所以截图中图标只有一个点。example55 用 `setImages`：图片序列与其他图标一样由图标的 `CYLPlaceholderView` 绘制，与状态文字合为一个整体居中。 | example54's Rive icon (`CYLRefreshIcon.riv`) turns on a transparent background: its source and license are in `Animations/NOTICE.animations`. The first frame of example52's Lottie spinner is almost empty, so its icon shows only a dot in the screenshot. example55 uses `setImages`: like every other icon, the image sequence is drawn by the icon's `CYLPlaceholderView`, centered as one with the state text. |

### 下拉刷新 02：动画图片 / Pull-down refresh 02: animated images

| 中文 | English |
| --- | --- |
| 动画图片：`CYLRefreshAnimationHeader`、`CYLRefreshBackAnimationFooter`、`CYLRefreshAutoAnimationFooter` 用 `setAnimationImages:forState:` / `setAnimationImages:duration:forState:` 显示各状态的动画图片（`animationView`）；`CYLRefreshGifHeader`、`CYLRefreshBackGifFooter`、`CYLRefreshAutoGifFooter` 是它们的子类，提供 `gifView` 与 `setImages:forState:` / `setImages:duration:forState:`。 | Animation images: `CYLRefreshAnimationHeader`, `CYLRefreshBackAnimationFooter` and `CYLRefreshAutoAnimationFooter` show each state's images with `setAnimationImages:forState:` / `setAnimationImages:duration:forState:` (`animationView`); `CYLRefreshGifHeader`, `CYLRefreshBackGifFooter` and `CYLRefreshAutoGifFooter` are their subclasses with `gifView` and `setImages:forState:` / `setImages:duration:forState:`. |

```swift
let header = CYLRefreshGifHeader(refreshingTarget: self, refreshingAction: #selector(loadNewData))
// [CN] 普通、松开即刷新、刷新中三种状态的动画图片
// [EN] The animated images of the idle, pulling and refreshing states
header.setImages(idleImages, for: .idle)
header.setImages(pullingImages, for: .pulling)
header.setImages(refreshingImages, for: .refreshing)
tableView.cylHeader = header

// [CN] 通用名称，效果相同 / [EN] The general names, with the same result
let animationHeader = CYLRefreshAnimationHeader(refreshingTarget: self, refreshingAction: #selector(loadNewData))
animationHeader.setAnimationImages(refreshingImages, for: .refreshing)
```

| 中文 | English |
| --- | --- |
| 同一个控件也可以用本库已有的 GIF、Lottie、PAG、Rive 动画代替这些图片（`CYLRefreshIconAnimating`），布局与显示时机不变；Lottie、PAG、Rive 需要对应的子规格（`LottieSwift` 或 `Lottie`、`PAG`、`Rive`），GIF 由 Core 播放。通用名称与 `CYLRefreshBackGifFooter`、`CYLRefreshAutoGifFooter` 用法相同。箭头样式的 `CYLRefreshNormalHeader` 等保持不变。 | The same control can draw the library's existing GIF, Lottie, PAG and Rive animations instead of the images (`CYLRefreshIconAnimating`), with the same layout and show/hide timing; Lottie, PAG and Rive need their subspec (`LottieSwift` or `Lottie`, `PAG`, `Rive`), and Core plays GIF. The general names, `CYLRefreshBackGifFooter` and `CYLRefreshAutoGifFooter` work the same way. The arrow controls such as `CYLRefreshNormalHeader` are unchanged. |

```swift
let size = CGSize(width: 32, height: 32)
// [CN] GIF：所有状态使用同一个图标（未单独设置的状态使用空闲状态的图标）
// [EN] GIF: one icon for every state (a state without its own uses the idle icon)
header.setIconAnimation(bundled: "CYLRefreshArrows.gif", size: size, for: .idle)
// [CN] Lottie：刷新中换成渐变加载圈
// [EN] Lottie: a gradient spinner while refreshing
header.setIconAnimation(bundled: "CYLRefreshGradientSpinner.json", size: size, for: .refreshing)
// [CN] PAG、Rive：同样传入内置文件名，或用 setIconAnimation(filePath:size:for:) 传入任意本地文件
// [EN] PAG and Rive: pass a bundled name the same way, or any local file with setIconAnimation(filePath:size:for:)
footer.setIconAnimation(bundled: "CYLPlaceholderProgress.pag", size: size, for: .refreshing)
otherHeader.setIconAnimation(bundled: "CYLRefreshIcon.riv", size: size, for: .idle)
// [CN] 所有可用的内置文件 / [EN] Every bundled file you can use
let names = CYLRefreshAnimationHeader.bundledIconAnimationFileNames
```

| 中文 | English |
| --- | --- |
| Swift：`header.setIconAnimation(bundled: "CYLRefreshArrows.gif", size: CGSize(width: 32, height: 32), for: .idle)`。`Examples/Example-Scenarios` 的“刷新图标”页按 GIF、Lottie、PAG、Rive 分组列出每个内置文件。详见 [Refresh-Icon-Animation.md](Refresh-Icon-Animation.md)。 | Swift: `header.setIconAnimation(bundled: "CYLRefreshArrows.gif", size: CGSize(width: 32, height: 32), for: .idle)`. The "Refresh icons" page of `Examples/Example-Scenarios` lists every bundled file, grouped by GIF, Lottie, PAG and Rive. See [Refresh-Icon-Animation.md](Refresh-Icon-Animation.md). |

### 国际化与资源包 / Localization and the resource bundle

| 中文 | English |
| --- | --- |
| 本库的全部本地化文件和图片统一放在一个资源包 `CYLTableViewPlaceHolder.bundle` 中： | All localization files and images of this library are in one resource bundle, `CYLTableViewPlaceHolder.bundle`: |

| 内容 | 位置 |
| --- | --- |
| 占位文案（`CYLPlaceholder…` key） | `<语言>.lproj/Localizable.strings` |
| 刷新控件文案（`CYLRefresh…` key） | `<语言>.lproj/CYLRefresh.strings` |
| 占位图标、刷新箭头（`CYLRefreshArrow@2x.png`、`CYLRefreshTrailArrow@2x.png`） | 资源包根目录 |

| Content | Location |
| --- | --- |
| Placeholder text (`CYLPlaceholder…` keys) | `<language>.lproj/Localizable.strings` |
| Refresh control text (`CYLRefresh…` keys) | `<language>.lproj/CYLRefresh.strings` |
| Placeholder icons and refresh arrows (`CYLRefreshArrow@2x.png`, `CYLRefreshTrailArrow@2x.png`) | The bundle root |

| 中文 | English |
| --- | --- |
| 两张字符串表都提供 `en`、`zh-Hans`、`zh-Hant`、`ja`、`ko`、`ru`、`uk` 七种语言，key 完全一致（单元测试逐项检查）；其他语言回退英文。`[NSBundle cyl_refreshBundle]` 返回该资源包。刷新文案可用 `CYLRefreshConfig` 的 `languageCode` 指定语言，或用 `i18nBundle` / `i18nFilename` 在应用自己的 bundle 中覆盖。 | Both strings tables provide seven languages, `en`, `zh-Hans`, `zh-Hant`, `ja`, `ko`, `ru` and `uk`, with exactly the same keys (checked one by one by the unit tests); other languages fall back to English. `[NSBundle cyl_refreshBundle]` returns this resource bundle. Refresh text can still be set to a language with `languageCode` of `CYLRefreshConfig`, or overridden in the app's own bundle with `i18nBundle` / `i18nFilename`. |
| 刷新组件的资源通过 `cyl_refreshBundle`、`cyl_arrowImage`、`cyl_trailArrowImage` 读取。 | The refresh component reads its resources through `cyl_refreshBundle`, `cyl_arrowImage` and `cyl_trailArrowImage`. |

### 刷新组件的行为 / Refresh component behavior

| 中文 | English |
| --- | --- |
| `endRefreshing`、`endRefreshingWithNoMoreData` 和 `resetNoMoreData` 在主线程立即更新状态；从后台线程调用时仍异步提交到主队列。自动 footer 在 header 正在刷新时不会自动触发；其余组合默认互不影响，可各自刷新。 | `endRefreshing`, `endRefreshingWithNoMoreData` and `resetNoMoreData` update the state immediately on the main thread; when called from a background thread they are still submitted to the main queue asynchronously. The automatic footer does not trigger automatically while the header is refreshing; the other combinations do not affect each other by default and can refresh independently. |
| 需要“下拉刷新与上拉加载互斥”（上游 #1587）时，在 header、footer（或 trailer）上设置 `exclusiveWithOtherRefresh = YES`（默认 NO，行为不变）：同一个滚动视图上的另一个组件正在刷新时，该组件不会开始刷新，被中断的拉动会回到空闲状态，并在主线程调用 `blockedByOtherRefreshBlock`，可用来提示“正在刷新数据，请稍候”。两个组件都设置才是双向互斥；只给一个设置，则只有它自己会被另一个挡住。这是开始刷新的互斥，不改变刷新控件的外观，也没有内置提示文字。 | To make pull-down refresh and pull-up loading mutually exclusive (upstream #1587), set `exclusiveWithOtherRefresh = YES` on the header, footer (or trailer) (default NO, behavior unchanged): while another component of the same scroll view is refreshing, this component does not start; the interrupted pull returns to idle, and `blockedByOtherRefreshBlock` is called on the main thread, which you can use to show "Refreshing, please wait". Both components must set it for a two-way exclusion; if only one sets it, only that one is blocked by the other. This is exclusion of starting a refresh; it does not change the look of the refresh controls, and there is no built-in message text. |
| Android（2026-12-12；底边 2026-12-28）：`triggerMode = CYLRefreshTriggerMode.OnEdge`（只有从边缘开始的拖动才能下拉）现在对 `CYLRefreshLayout` 支持的任何内容视图都生效，包括 `WebView`、`ScrollView`、`ListView`：手指按下（`ACTION_DOWN`）时，从手指下方的滚动视图读取 `canScrollVertically(-1)`；底边则对原生 `ScrollView` / `NestedScrollView` 以真正的末尾为准（计入底部 padding，以及 `NestedScrollView` 子视图的 margin，与页脚和上拉加载一致），其他视图仍用 `canScrollVertically(1)`。此前只有 `RecyclerView` 会记录拖动的起点，其他内容视图上 `OnEdge` 与 `Anywhere` 没有区别。单元测试：`CYLRefreshComponentTest.triggerModeOnEdgeRecordsTheDragStartOfAWebView`（Robolectric，真实的触摸事件）。TODO：未在模拟器上用真实网页验证；底边改动（原生滚动视图的拖动起点）没有单元测试；滚动的是网页内部元素（不是文档本身）时 `canScrollVertically(-1)` 为 false，拖动仍会被当作从顶部开始。其他平台未改动。 | Android (2026-12-12; bottom edge 2026-12-28): `triggerMode = CYLRefreshTriggerMode.OnEdge` (only a drag that started at the edge pulls) now works with any content view `CYLRefreshLayout` supports, a `WebView`, a `ScrollView` or a `ListView` included: at the touch down (`ACTION_DOWN`) it reads `canScrollVertically(-1)` from the scrolling view under the finger; the bottom edge of a native `ScrollView` / `NestedScrollView` uses the real end (bottom padding and a `NestedScrollView` child's margin counted, as the footer and the pull-up load do), other views still use `canScrollVertically(1)`. Before, only a `RecyclerView` recorded where a drag started, so with any other content `OnEdge` behaved as `Anywhere`. Unit test: `CYLRefreshComponentTest.triggerModeOnEdgeRecordsTheDragStartOfAWebView` (Robolectric, real touch events). TODO: not verified on an emulator with a real page; the bottom-edge change (a native scroll view's drag start) has no unit test; a page that scrolls an inner element (not the document) reports `canScrollVertically(-1)` false, so a drag there still counts as started at the top. The other platforms are unchanged. |
| 表格有 section index 时，默认的 `scrollMode = .move` 会让 index 在刷新时随内容下移（上游 #920）；`.stretch` 与 `.behind` 同样加入刷新 inset 并移动 index（读自代码，未测试）。需要 index 不动时，设置 `header.scrollMode = .front`：此时不加刷新 inset，刷新头浮在内容前面，内容不会被推下。前置的刷新头空闲时也固定在列表顶部；iOS 15 到 25 上 `autoHideRefresh` 默认关闭，需同时设置 `header.autoHideRefresh = true`，否则它会一直盖住列表顶部（iOS 26 起默认开启）。 | When a table has a section index, the default `scrollMode = .move` moves the index down with the content while refreshing (upstream #920); `.stretch` and `.behind` add the same refreshing inset and move the index too (read from the code, not tested). To keep the index still, set `header.scrollMode = .front`: no refreshing inset is added, and the header floats in front of the content instead of pushing it down. A front header also stays pinned over the top of the list while idle. On iOS 15 to 25, where `autoHideRefresh` is off by default, set `header.autoHideRefresh = true` as well, or the header keeps covering the top of the list (on by default from iOS 26). |

```swift
let notify = {
    // [CN] 例如 Toast：正在刷新数据
    // [EN] For example, a toast: "Refreshing data"
}
header.isExclusiveWithOtherRefresh = true
header.blockedByOtherRefreshBlock = notify
footer.isExclusiveWithOtherRefresh = true
footer.blockedByOtherRefreshBlock = notify
```

| 中文 | English |
| --- | --- |
| 上拉加载到最后一页时，`endRefreshingWithNoMoreData` 默认让滚动视图立即回弹。给 back footer 设置 `noMoreDataDisplayDuration`（秒，默认 0，行为不变；上游 #1585 场景二）后，该次加载以“无更多数据”结束时，footer 保持展开并显示提示文字这么久再回弹；在此期间调用 `resetNoMoreData`、开始新的加载或移除 footer，会立即归还展开的底部 inset。它只作用于“刚结束一次加载”的无更多数据；进入页面时就已处于无更多数据、再上拉显示 N 秒的场景一尚未实现。 | When pull-up loading reaches the last page, `endRefreshingWithNoMoreData` makes the scroll view rebound immediately by default. After you set `noMoreDataDisplayDuration` on a back footer (seconds, default 0, behavior unchanged; upstream #1585, scenario 2), a load that ends with "no more data" keeps the footer open and shows the message for that long before rebounding; calling `resetNoMoreData`, starting a new load, or removing the footer during that time gives the opened bottom inset back at once. It applies only to no-more-data right after a load ends; scenario 1, where the page is already in the no-more-data state on entry and a pull-up should show the message for N seconds, is not implemented yet. |

```swift
let footer = CYLRefreshBackNormalFooter {
    // [CN] 加载下一页
    // [EN] Load the next page
}
footer.noMoreDataDisplayDuration = 3
// [CN] 加载完最后一页后：footer.endRefreshingWithNoMoreData()；提示显示 3 秒后回弹
// [EN] After the last page loads: footer.endRefreshingWithNoMoreData(); the message shows for 3 seconds, then it rebounds
```

| 中文 | English |
| --- | --- |
| 开启分页时，自动 footer 结束刷新后，静止时只将超出正常内容范围的 offset 限制回边界；拖拽或减速期间不改写 offset，由滚动视图完成回弹。 | With paging enabled, when the automatic footer ends refreshing, at rest it only clamps an offset beyond the normal content range back to the boundary; during dragging or deceleration it does not rewrite the offset and leaves the rebound to the scroll view. |
| `Examples/Example-SwiftUI/` 是改编自上游 #1628 报告者示例的 SwiftUI 调查工程，也包含 #1589 的 `UIViewRepresentable` footer 生命周期页面。`Examples/Example-objc-01/` 是改编自上游 #1575 报告者示例的 UIKit collection 工程；虽然目录名为 objc，原示例使用 Swift。两个工程直接打开即可，都通过 Swift Package Manager 以本地包 `../..` 使用本库。SwiftUI 示例默认避免重复安装刷新控件；以启动参数 `-reproduce-1628` 可运行原始重复配置场景。真实下拉时的刷新可见性仍在调查，不能将默认示例视为完整修复。 | `Examples/Example-SwiftUI/` is a SwiftUI investigation project adapted from the example of the reporter of upstream #1628, and it also contains the `UIViewRepresentable` footer lifecycle page for #1589. `Examples/Example-objc-01/` is a UIKit collection project adapted from the example of the reporter of upstream #1575; although the directory name says objc, the original example uses Swift. Open either project directly; both use the library as the local package `../..` through Swift Package Manager. The SwiftUI example avoids installing the refresh control repeatedly by default; the launch argument `-reproduce-1628` runs the original repeated configuration. The visibility of the refresh control during a real pull-down is still under investigation, so the default example must not be taken as a complete fix. |
| `Examples/Example-objc-02/` 目前移植了 #1523 原工程的 collection 控制器，而非原工程全部页面；增加 back footer 用于检查 #1506，并支持连续下拉检查 #1483。直接打开该目录下的工程（Swift Package Manager，无需 `pod install`）；手势完成及静止位置测试不能替代对动画闪烁或漂移的逐帧验证。 | `Examples/Example-objc-02/` currently ports the collection controller of the original #1523 project, not all of its pages; it adds a back footer to check #1506 and supports repeated pull-downs to check #1483. Open the project in that directory (Swift Package Manager, no `pod install`); gesture-completion and resting-position tests cannot replace a frame-by-frame check of animation flicker or drift. |
| 从横向刷新切换到纵向刷新时，应先设置 `scrollView.cyl_trailer = nil`，再配置纵向 footer。移除正在刷新的 trailer 会先结束刷新，撤回它增加的右侧 inset，并恢复之前的横向弹性滚动设置；同时保留调用方之后对 inset 所做的修改。如果在开始动画完成前结束或移除 trailer，该次刷新回调和开始完成回调不会执行，结束完成回调仍会执行。复用 trailer 时，旧动画不会触发新一轮刷新回调或重置新一轮的拉动进度；重叠的结束动画分别调用各自开始时的完成回调。 | When switching from horizontal to vertical refresh, first set `scrollView.cyl_trailer = nil`, then configure the vertical footer. Removing a trailer that is refreshing first ends the refresh, takes back the right inset it added, and restores the earlier horizontal bounce setting, while keeping the inset changes the caller made afterwards. If the trailer is ended or removed before its start animation completes, that refresh callback and the begin-completion callback do not run, while the end-completion callback still does. When a trailer is reused, an old animation does not trigger a new refresh callback or reset the new pull progress; overlapping end animations call the completion callbacks they each started with. |
| trailer 默认需要拉出后松手才刷新。设置 `automaticallyRefresh = YES` 后，内容宽于滚动视图时，向末端滚动到 trailer 露出 `triggerAutomaticallyRefreshPercent`（默认 1.0，即完全露出）即自动刷新，与自动 footer 的属性同名同义；每次拖拽最多自动触发 `autoTriggerTimes` 次（默认 1，-1 为不限），非拖拽滚动不受次数限制。回弹（向起点方向移动）、header 或 footer 正在刷新时不会自动触发；内容不足一屏宽时仍为拉出松手刷新。 | By default a trailer refreshes only after it is pulled out and released. After you set `automaticallyRefresh = YES`, when the content is wider than the scroll view, scrolling toward the end until the trailer shows `triggerAutomaticallyRefreshPercent` of itself (default 1.0, fully visible) refreshes automatically; the properties have the same names and meanings as on the automatic footer; each drag triggers at most `autoTriggerTimes` automatic refreshes (default 1, -1 for unlimited), and scrolling without a drag is not limited. It does not trigger on rebound (movement toward the start) or while the header or footer is refreshing; when the content is narrower than one screen, it is still pull-and-release. |

```swift
let trailer = CYLRefreshNormalTrailer {
    // [CN] 加载更多数据，完成后调用 endRefreshing
    // [EN] Load more data, then call endRefreshing when done
}
trailer.isAutomaticallyRefresh = true
collectionView.cylTrailer = trailer
```

| 中文 | English |
| --- | --- |
| 需要跟踪滚动方向时，先调用一次 `[scrollView cyl_updateScrollMetrics]` 建立基准，再在每次 `scrollViewDidScroll:` 中调用一次；`cyl_scrollDistance` 和 `cyl_scrollDirection` 可重复读取同一次采样。距离为主导轴上的带符号点数，方向表示 content offset 的变化方向；首次采样距离为零，方向为 `CYLScrollDirectionNone`。 | To track the scroll direction, call `[scrollView cyl_updateScrollMetrics]` once to establish a baseline, then call it once in every `scrollViewDidScroll:`; `cyl_scrollDistance` and `cyl_scrollDirection` can be read repeatedly for the same sample. The distance is the signed number of points along the dominant axis, and the direction is the direction in which the content offset changed; for the first sample the distance is zero and the direction is `CYLScrollDirectionNone`. |
| 刷新组件依据本地源码中声明的 3.7.9 版本改造，适用第三方 MIT 许可证；原版权声明、许可证及来源说明保留在源码和 `CYLRefresh/LICENSE.third-party` 中。 | The refresh component is adapted from version 3.7.9, as declared in the local source, and the third-party MIT license applies; the original copyright notice, license and source notes are kept in the source and in `CYLRefresh/LICENSE.third-party`. |

### 标签栏下的刷新尾区域 / Footer area under a tab bar

| 中文 | English |
| --- | --- |
| **验收标准（所有者 2026-12-25；本 PR 只覆盖 iOS，其他平台在各自的 PR 中）：** 标签栏的显示区域就是 CYLRefresh 刷新尾区域。无论液态玻璃还是扁平样式、标签栏透明或不透明，刷新尾区域都与标签栏显示区域相同：位置、高度（含安全区域）一致。止于半透明标签栏顶部、或扁平样式自绘标签栏顶部的列表（固定到安全区域）不算位于标签栏之下：两种刷新尾都与没有标签栏时一样：在列表内、标签栏上方，与改动前相同（所有者 2026-12-31）。除下列记录在案的限制外，内容最后一行止于标签栏顶部；被标签栏遮住的只能是刷新尾区域。刷新头、刷新尾自动隐藏时该区域仍然保留。**记录在案的限制（以上要求在这些情况下不成立）：** (a) 无标签栏：应用对自动刷新尾执行 `contentInset.bottom -= 10` 后隐藏再显示刷新尾，inset 得 78（master 为 34）；同样写入后移除刷新尾剩 34（master 为 -10）；自动刷新尾只在列表进入窗口后才加底部 inset，因此设置 `cylFooter` 后立即读取的 `contentInset` 与 master 不同。(b) 扁平样式且系统标签栏不透明：宿主页面须设 `extendedLayoutIncludesOpaqueBars = true`，否则刷新尾位于标签栏上方（iPhone SE 第三代上刷新尾顶 Feed 540、刷新菜单 584，标签栏顶 618）。(c) 自绘标签栏若既没有 `additionalSafeAreaInsets`，也不是标签控制器视图的直接子视图（例如加在窗口上），则不会被识别。(d) 系统标签栏隐藏时，页面之外的输入栏被当作标签栏，刷新尾位于其后面。(e) 已接受（所有者，item 76）：画出来的标签栏若由页面的 `additionalSafeAreaInsets` 声明，无论位于何处都会被识别。没有该 inset、也不是标签控制器视图直接子视图（例如嵌在另一个容器视图里）的画出来的标签栏不会被识别：内容与刷新尾按没有这条标签栏处理（所有者决定：不改识别方式）。 | **Acceptance criterion (owner, 2026-12-25; this pull request covers iOS only, the other platforms are in their own pull requests):** the tab bar's display area is the CYLRefresh footer area. In the Liquid Glass or flat style, with a transparent or an opaque bar, the footer area is the same as the bar's display area: same position and height, safe area included. A list that ends at the top of a translucent bar, or of a drawn flat-style bar (pinned to the safe area), does not count as under the bar: both footers behave as without a bar: inside the list, above the bar, as before this change (owner, 2026-12-31). Apart from the documented limits below, the content's last row ends at the bar's top; only the footer area may be covered by the bar. The area stays reserved when header and footer hide automatically. **Documented limits (the requirement above does not hold in these cases):** (a) no tab bar: after `contentInset.bottom -= 10` under an automatic footer, hiding and showing the footer gives an inset of 78 (master: 34); after the same write, removing the footer leaves 34 (master: -10); and the automatic footer adds its inset only once the list is in a window, so `contentInset` read right after setting `cylFooter` differs from master. (b) Flat style with an opaque system bar: the host page has to set `extendedLayoutIncludesOpaqueBars = true`, or the footer sits above the bar (on iPhone SE 3rd generation the footer top was 540 on Feed and 584 on the refresh menu, bar top 618). (c) A drawn bar that has no `additionalSafeAreaInsets` and is not a direct subview of the tab controller's view (one added to the window, for example) is not recognized. (d) With the system bar hidden, an input bar outside the page reads as a tab bar, so the footer goes behind it. (e) Accepted (owner, item 76): a drawn tab bar is recognized when its page declares it with `additionalSafeAreaInsets`, wherever it sits. A drawn tab bar with no such inset that is not a direct subview of the tab controller's view (one nested in another container view, for example) is not recognized: the content and the footer behave as if that bar were not there (owner's decision: detection stays as it is). |
| “刷新尾区域”指列表末尾之后保留的空间。刷新尾视图从该区域顶部开始绘制，自身高度不变（默认 44 pt）。后果：列表停在末尾时，“上拉加载”“无更多数据”文字和加载指示器位于标签栏后面，不透明标签栏下看不到，也点不到；`isAutomaticallyRefresh = false` 的自动刷新尾需靠上拉加载。 | "Footer area" means the space reserved after the list's end. The footer view is drawn from the top of that area and keeps its own height (44 pt by default). Consequence: while the list rests at its end, the "load more" and "no more data" text and the spinner are behind the bar; under an opaque bar they cannot be seen or tapped, and an automatic footer with `isAutomaticallyRefresh = false` loads by pulling up. |

#### 检查清单 / Checklist

| 检查项（列表滚到末尾） | Check (list scrolled to its end) | 通过条件 / Pass when |
| --- | --- | --- |
| 液态玻璃样式 | Liquid Glass style | 最后一行底边 = 标签栏顶边 / last row's bottom = bar's top |
| 扁平样式 | Flat style | 同上 / the same |
| 透明标签栏 | Transparent bar | 刷新尾从标签栏顶边开始，在标签栏后面 / footer starts at the bar's top, behind the bar |
| 列表固定到安全区域、透明标签栏 | List pinned to the safe area, transparent bar | 刷新尾在列表内可见，与没有标签栏时相同 / footer visible inside the list, as without a bar |
| 不透明标签栏 | Opaque bar | 最后一行止于标签栏顶边，下方无多余空白 / last row ends at the bar, no extra gap |
| 刷新尾显示（加载中） | Footer shown (loading) | 最后一行不被遮住 / last row not covered |
| 刷新尾自动隐藏 | Footer hidden automatically | 区域仍保留，最后一行位置不变 / area kept, last row does not move |
| 无更多数据 | No more data | 同上 / the same |
| 安全区域（有无 Home 指示条） | Safe area (with and without home indicator) | 区域高度 = 标签栏实际高度 / area height = the bar's real height |
| 旋转 | Rotation | 横竖屏切换后仍满足以上各项 / all of the above after rotating both ways |
| 凸起的 plus 按钮 | Raised plus button | 不增加 inset，允许盖住内容或刷新尾 / adds no inset, may overlap |
| 无标签栏 | No tab bar | 刷新尾预留自身高度，同改动前；刷新尾存在时应用做的相对写入可能与改动前不同（见下面的限制） / the footer reserves its own height, as before; a relative write the app makes while the footer is there can differ from before (see the limits below) |

#### iOS 审计与已知限制 / iOS audit and known limits

| 中文 | English |
| --- | --- |
| 实现：`CYLRefreshAutoFooter` 在底部标签栏之上时只补标签栏尚未覆盖的 inset；回弹刷新尾静止时本就不占 inset（两种情况除外：`contentInsetAdjustmentBehavior = .never`，或系统报告的底部安全区域小于标签栏（iOS 26.5 模拟器转回竖屏后 83 报成 65）；这时只补标签栏尚未覆盖的部分，加载和“无更多数据”保持期间旋转也同样更新），加载时在标签栏下也不再增加（应用自己的底部 inset 不小于刷新尾高度且高出标签栏覆盖范围时除外：仍增加自身高度）。在标签栏下开始的回弹加载，在外层视图把列表移出标签栏区域后恢复刷新尾自身高度。容器隐藏系统标签栏并自绘时（扁平样式），依靠选中页面的 `additionalSafeAreaInsets.bottom` 识别；没有该值时，标签控制器视图的直接子视图若起点位于下半部、到达下缘、宽度不小于一半（且不含列表），也算标签栏；只隐藏系统标签栏（`setTabBarHidden` 或 `isHidden`）不算标签栏，即使列表恰好止于其原起点（页面自己的输入栏）。`CYLRefreshDrivenLayout` 的自有滚动视图不适用这些规则。**页面自己的输入栏：** 页面用 `additionalSafeAreaInsets.bottom` 让位、且输入栏是页面视图内整体位于安全区域下方、起点高于页面下缘、宽度不小于页面一半的视图时，隐藏标签栏之下它不算标签栏，刷新尾在其上方占自身高度。页面视图本身是滚动视图时（`UITableViewController` 作为标签页），输入栏须是它的直接子视图，并把自身顶部或底部约束到表格 `frameLayoutGuide` 或 `safeAreaLayoutGuide` 的底部、且起点高于页面下缘；用其他方式摆放或嵌套更深的输入栏不被识别。扁平样式且标签页为导航控制器时，自绘栏是该导航控制器的 inset，内层页面另加的 `additionalSafeAreaInsets.bottom` 或显示中的导航工具栏在自绘栏之上，刷新尾同样在其上方占自身高度。**限制：** 加在窗口或标签控制器视图上（页面之外）的输入栏仍与自绘标签栏无法区分，刷新尾位于其后面；这时用约束把列表接在输入栏上方，不要增大 `additionalSafeAreaInsets`。页面在安全区域下方另放了同样宽的装饰视图时也按输入栏处理：刷新尾不进入标签栏区域，在安全区域上方占自身高度。**旋转与加载（已修复）：** 转回竖屏后系统报告的安全区域可能小于标签栏（iOS 26.5 iPhone Air 模拟器上 83 报成 65），两种刷新尾都补上这 18，静止、加载中、“无更多数据”保持期间以及这些状态下旋转时都成立。加载或保持期间应用写入的底部 inset：未盖住标签栏的部分按静止规则补足（`.never` 下写 0 补到 83）。刷新尾打开的加载部分在结束时照常归还，增量写入（`+=`、`-=`）保持原义；小于该部分的值视为覆盖了它，不再扣减（与自动刷新尾规则一致）。仍无法区分：不小于该部分的绝对值同样被扣减（见“重复写入”限制，与 master 相同）。横屏时系统可能仍把 64 pt 标签栏的安全区域报成 83：刷新尾扣回多出的 19 pt，末行止于标签栏顶部（应用自己没有底部 inset、也没有标签栏附属视图时）；应用自己有底部 inset 时不扣回，末行高出标签栏 29 pt（inset 为 10 时，代码推演，未运行；横屏缺口，见下面的限制）。测试：`Tests/CYLRefreshTabBarAreaTests.swift`、`Tests/CYLRefreshFooterInsetTableTests.swift`（inset 归属表）、`Tests/Rotation/`（真实旋转）。 | Implementation: above a bottom tab bar `CYLRefreshAutoFooter` adds only the inset the bar does not already cover; a spring-back footer adds none at rest (except in two cases: `contentInsetAdjustmentBehavior = .never`, or a system bottom safe area shorter than the bar, as the iOS 26.5 simulator reports after rotating back, 65 under 83; it then adds what the bar covers and the inset does not, and keeps that up to date when the device rotates during a load or a "no more data" hold), and none while loading under a bar (except when the app's own bottom inset is at least as tall as the footer and reaches above what the bar covers: it then still adds its height). A spring-back load started under a bar gets the footer's height back when an outer view moves the list off the bar. A container that hides the system bar and draws its own (the flat style) is recognized by the bottom `additionalSafeAreaInsets` of the selected page; without it, a direct subview of the tab controller's view that starts in the lower half, reaches the bottom edge, is at least half as wide and does not hold the list counts as the bar; a hidden system bar alone (`setTabBarHidden` or `isHidden`) is no bar, also when the list ends where it would start (an input bar of the page's own). The scroll view of a `CYLRefreshDrivenLayout` is outside these rules. **The page's own input bar:** when the page makes room with `additionalSafeAreaInsets.bottom` and shows a view of its own wholly below its safe area, starting above the bottom edge of the page, at least half the page wide, that is no tab bar under a hidden system bar: the footer keeps its own height above it. When the page's view is itself a scroll view (a `UITableViewController` as the tab), the input bar has to be its direct subview, with its top or bottom constrained to the bottom of the table's `frameLayoutGuide` or `safeAreaLayoutGuide`, and it starts above the page's bottom edge; a bar placed any other way or nested deeper is not recognized. In the flat style with a navigation controller as the tab, the drawn bar is that controller's inset; a further `additionalSafeAreaInsets.bottom` of the inner page, or a shown navigation toolbar, is above the bar and the footer keeps its own height above it too. **Limit:** an input bar added to the window or to the tab controller's view (outside the page) still reads the same as a drawn tab bar and the footer lies behind it; end the list at the input bar's top with a constraint and do not raise `additionalSafeAreaInsets` then. A decorative view that wide below the safe area is treated as an input bar too: the footer does not go into the bar's area but keeps its own height above the safe area. **Rotation and loading (fixed):** after rotating back to portrait the system can report a safe area shorter than the bar (65 for 83 on the iOS 26.5 iPhone Air simulator); both footers add the 18 at rest, while loading, during a "no more data" hold, and when the device rotates in any of these. For a bottom inset the app writes during a load or a hold, what the bar covers and the value does not is topped up by the rule of a footer at rest (0 under `.never` becomes 83). The loading part the footer opened is still given back at the end, so relative writes (`+=`, `-=`) keep their meaning; a value smaller than that part replaced it and nothing is taken (the automatic footer's rule). Still ambiguous: an absolute value at least as large as that part has it subtracted too (the "Repeated write" limit, as on master). In landscape the system can still report 83 under a 64 pt bar: the footer then takes the extra 19 pt back, so the last row ends at the bar's top (when the app has no bottom inset of its own and no tab accessory); with a bottom inset of the app's own nothing is taken back and, for an inset of 10, the last row ends 29 pt above the bar (code trace, not run; a landscape gap, see the limits below). Tests: `Tests/CYLRefreshTabBarAreaTests.swift`, `Tests/CYLRefreshFooterInsetTableTests.swift` (who owns the inset), `Tests/Rotation/` (a real rotation). |
| **已接受的设计（所有者 2026-12-26）：** 在任何底部标签栏之下，自动刷新尾的文字在标签栏后面（2026-12-31 所有者另定：止于半透明标签栏顶部的列表除外，见上面）；不透明标签栏下看不到，“点击加载”因此只能上拉触发。回弹刷新尾加载时指示器在半透明标签栏后面。没有关闭开关。 | **Accepted design (owner, 2026-12-26):** under any bottom tab bar the automatic footer's text is behind the bar (exception decided by the owner on 2026-12-31: a list ending at a translucent bar's top, see above); under an opaque bar it cannot be seen, so "tap to load" becomes pull only. A spring-back footer's spinner is behind a translucent bar while it loads. There is no opt-out. |
| 限制：内容不足一屏时，自动刷新尾仍紧跟内容；回弹刷新尾从安全区域底部开始，也就是正好落在标签栏区域内（在标签栏后面）。标签栏按标签控制器自身视图的底部判断，因此底部未到达窗口底部的标签控制器（嵌在其他内容上方）同样适用；sheet 按同一规则判断，但未单独测试。回弹刷新尾加载时（以及 `noMoreDataDisplayDuration`、`followsContentWhenNoMoreData` 保持期间）同样留在标签栏区域内：指示器和文字在标签栏后面，不透明标签栏下看不到。应用主动设置 `isHidden = true` 的刷新尾不为自身预留。安全区域小于标签栏时（不透明标签栏下延伸的页面、CYLTabBarController 的修正尚未运行或没有该修正；iOS 26 转回竖屏后），它仍补上缺少的部分，安全区域覆盖标签栏后在下次滚动时归还。`.never` 下它同样保留应用 inset 未覆盖的标签栏部分（隐藏期间应用写入后也是如此），末行因此仍在标签栏之上。应用自己设置的底部 inset 不小于刷新尾高度（键盘、工具栏）并叠加在标签栏之上时，自动刷新尾按自身高度预留，位于该 inset 之上（判断条件：去掉刷新尾部分后的 inset 不小于 44，且比标签栏覆盖范围高出 0.5 pt 以上；`.never` 下只适用于设置刷新尾时已存在的 inset，见下文）；更小的 inset 视为间距。**安全区域里的内容：** 可见标签栏之上的导航工具栏或 `additionalSafeAreaInsets` 输入栏让安全区域高于标签栏覆盖范围时，两种刷新尾都在其上方占自身高度（静止与加载时；`.never` 除外）。页面自己没有这两者时，仅安全区域更高不算：iPhone 横屏时 UIKit 可能保留竖屏的 83（标签栏 64 pt），应用自己没有底部 inset、也没有标签栏附属视图时，刷新尾把多出的 19 pt 扣回，末行止于标签栏顶部，此时 `contentInset.bottom` 读到 -19。应用自己有底部 inset 时不扣回。隐藏标签栏时页面自己的输入栏同样如此（见上面）。iOS 26.5 模拟器上工具栏按钮画在标签栏区域内，刷新尾仍按安全区域放在其上方。标签栏上方且 `.never` 时：应用在设置刷新尾之后写入的值保持原样（127 仍为 127，300 仍为 300），自动刷新尾不在其上另加高度，因此这样写入的键盘高度会盖住刷新尾（末行仍在其上方）。**接受的限制（所有者决定）：** `.never` 下刷新尾可能位于键盘后面，恢复键盘高度时不为刷新尾另加空间（`+=` 写入的键盘同样如此）；较小的值补到标签栏高度。回弹刷新尾在没有键盘时开始的加载中，用 `+=` 弹出的键盘之上另留刷新尾高度；加载中写入的绝对值保持原样。回弹刷新尾加载时的空间在应用写入后若标签栏上方不再有内容（键盘收起）立即撤掉，再次出现时恢复。其他情况下，自动刷新尾把小于自身已加部分的应用值视为覆盖了该部分（无标签栏时 `-= 10` 后移除刷新尾会留下 34，改动前为 -10；同样写入后先隐藏再显示刷新尾得 78，改动前为 34。刷新尾只能看到结果值，无法区分 `-= 10` 与 `= 34`，因此保留应用的值）。自动刷新尾只在表格进入窗口后才加自己的部分，之前写入的值保持原样，该部分加在其上。**重复写入：** 刷新尾持有自身部分时（无标签栏时的 44，或大的应用 inset 之上），应用再写一个不小于该部分的绝对值，无法与增量修改区分：无标签栏时写 49，移除刷新尾后剩 5；设置刷新尾时已有的应用值 300 显示 344，再次写 300 仍显示 344，隐藏后为 300。**等于标签栏高度：** 标签栏上方且 `.never` 时，刷新尾让自己的 inset 比其预留高度小 1/1024 pt，因此 83 pt 标签栏下 `contentInset.bottom` 读到约 82.999，而不是恰好 83。应用写入 83 即与刷新尾区分开：该值属于应用，移除刷新尾后仍为 83。原样写回现有 inset（`contentInset = contentInset`、`contentInset.top = contentInset.top`）仍算刷新尾的部分，移除与隐藏标签栏后的结果与不写时相同。同样在 `.never` 下，进入窗口后的相对写入按含刷新尾部分的当前值计算，例如 `-= 10` 得 73、补回 83，移除后剩 73；`+= 20` 得 103，移除后剩 103。应用的写入叠加在刷新尾部分之上时经过无标签栏的回合（旋转、隐藏标签栏）：刷新尾在该回合于应用的值之上占自身高度，标签栏恢复后归还；应用撤销其写入后，原来的部分仍算刷新尾的。`.never` 下设置时已存在的键盘类 inset 被原样撤销后（`-=`），刷新尾只补到标签栏高度，移除后剩 0。凸起的 plus 按钮不算（所有者 2026-12-25：“No, only the bar; the button may overlap”）：刷新尾区域只等于标签栏本身（含安全区域），凸起部分可以盖住内容或刷新尾，不为它增加 inset。**记录在案的限制（横屏，本头未修复）：** (1) 接受的限制（所有者，item 76，2027-01-02；横屏缺口，维持现有规则）：应用自己有底部 inset 时不扣回，例如 inset 为 10 时末行高出标签栏 29 pt（64 pt 标签栏、83 pt 安全区域；代码推演，未运行）。修复不在本 pull request 中；见 docs/Task-Log.md 的 2027-01-02 条目。(2) 接受的限制（所有者，item 76，2027-01-02；维持现有规则）：横屏时 `+= 300` 再 `-= 300`，`contentInset.bottom` 结束于 25、末行高出标签栏 44 pt（代码推演，未运行），不回到 -19：刷新尾无法区分相对写入与绝对写入，修正它会让绝对写入 0 读到 19。(3) TODO（已发现，未修复）：可见的自动刷新尾在应用自己的底部 inset 不小于刷新尾高度（44 pt）时，悬在该 inset 上方 19 pt。 | Limits: with content shorter than the screen the automatic footer still follows the content; a spring-back footer starts at the safe area's bottom, so it lands exactly in the bar's area (behind the bar). The bar is measured against the bottom of the tab controller's own view, so a tab controller that does not reach the window bottom (embedded above other content) is covered too; a sheet goes through the same rule but was not tested. A spring-back footer also stays in the bar's area while it loads (and while `noMoreDataDisplayDuration` or `followsContentWhenNoMoreData` holds it): the spinner and text are behind the bar, unseen under an opaque bar. A footer the app hides itself (`isHidden = true`) reserves nothing of its own. When the safe area is shorter than the bar (a page extending under an opaque bar before CYLTabBarController's fix has run, or without that fix; iOS 26 after rotating back) it still adds the missing part, and gives it back at the next scroll once the safe area covers the bar. With `.never` it also reserves what the app's inset leaves of the bar uncovered, also after writes made while it is hidden, so the last row stays above the bar. When the app's own bottom inset is at least as tall as the footer (keyboard, a toolbar) and comes on top of the bar, the automatic footer reserves its own height above that inset (the test: the inset without the footer's part is at least 44 and more than 0.5 pt above what the bar covers; under `.never` only for an inset already there when the footer is set, see below); a smaller one counts as spacing. **Content in the safe area:** when a navigation toolbar or an `additionalSafeAreaInsets` input bar above a visible tab bar makes the safe area taller than what the bar covers, both footers keep their own height above it (at rest and while loading; not under `.never`). A taller safe area on a page with neither does not count: in landscape on an iPhone UIKit can keep the portrait 83 under a 64 pt bar, and when the app has no bottom inset of its own and no tab accessory, the footer takes the extra 19 pt back, so the last row ends at the bar's top and `contentInset.bottom` reads -19. With a bottom inset of the app's own it takes nothing back. The page's own input bar under a hidden tab bar is treated the same way (see above). On the iOS 26.5 simulators the toolbar button is drawn inside the bar's area; the footer still sits above the safe area. Under a bar with `.never`, a value the app writes after the footer is set stays as written (127 stays 127, 300 stays 300): the automatic footer adds no height above it, so a keyboard height written this way covers the footer (the last row stays above it). **Accepted limit (owner's decision):** under `.never` the footer may sit behind the keyboard, and a keyboard restore adds no footer room (a keyboard added with `+=` included); a smaller value is topped up to the bar. During a spring-back load that started without a keyboard, a keyboard added with `+=` gets the footer's height above it; an absolute value written during a load stays as written. The room a loading spring-back footer holds goes at once when, after an app write, nothing is above the bar any more (a keyboard taken back), and comes back when something is; elsewhere the automatic footer treats an app value smaller than its part as having replaced it (without a bar, `-= 10` then removing the footer leaves 34; before this change it left -10; after the same write, hiding and showing the footer gives 78, where it gave 34 before. The footer sees only the value, so it cannot tell `-= 10` from `= 34`, and it keeps the app's value). The automatic footer adds its part only once the table is in a window; a value written before that stays, with the part on top. **Repeated write:** while the footer holds a part of its own (44 without a bar, or above a large app inset), a new absolute app value at least as large as that part cannot be told from a relative change: without a bar, writing 49 and removing the footer leaves 5; above a bar, an app value of 300 that was there when the footer was set shows 344, writing 300 again shows 344 again, and hiding then leaves 300. **Equal to the bar height:** under a bar with `.never` the footer keeps its own inset 1/1024 pt below the height it reserves, so `contentInset.bottom` reads about 82.999 for an 83 pt bar, not exactly 83. An app that writes 83 is therefore told apart from the footer: the value is the app's, and removing the footer leaves 83. Writing back the inset that is there (`contentInset = contentInset`, `contentInset.top = contentInset.top`) keeps it the footer's, so removal and hiding the bar leave what they leave without the write. Also under `.never`, a relative write in the window starts from the current value, footer part included: `-= 10` gives 73, is topped up to 83, and removal leaves 73; `+= 20` gives 103 and removal leaves 103. A turn without a bar (rotation, a hidden bar) while the app's write sits on the footer's part: the footer takes its own height on top of the app's value for that turn and gives it back with the bar; once the app takes its write back, the earlier part counts as the footer's again. Under `.never`, when a keyboard-like inset that was there when the footer was set is taken back exactly (`-=`), the footer tops up to the bar only, and removing it leaves 0. The raised plus button does not count (owner, 2026-12-25: "No, only the bar; the button may overlap"): the footer area is the tab bar itself, safe area included; the bulge may overlap the content or the footer and no inset is added for it. **Documented limits (landscape, not fixed at this head):** (1) Accepted limit (owner, item 76, 2027-01-02; landscape gap, current rule kept): with a bottom inset of the app's own, for example 10, nothing is taken back and the last row ends 29 pt above the bar (64 pt bar, 83 pt safe area; code trace, not run). The fix is not in this pull request; see docs/Task-Log.md, the 2027-01-02 entry. (2) Accepted limit (owner, item 76, 2027-01-02; current rule kept): in landscape `+= 300` then `-= 300` ends with `contentInset.bottom` at 25 and the last row 44 pt above the bar (code trace, not run), not at -19: the footer cannot tell a relative write from an absolute one, and a fix would make an absolute 0 read 19. (3) TODO (found, not fixed): a visible automatic footer with an app bottom inset of at least 44 pt (the footer's height) floats 19 pt above that inset. |

#### 示例层写法（其他仓库照抄） / Example-level pattern (copy it in other repositories)

| 中文 | English |
| --- | --- |
| **所有者 2026-12-25 补充：** 所有使用 CYLTabBar 的示例层都必须在示例层引入 CYLTableViewPlaceHolder，并按上面的验收标准测试刷新尾与标签栏对齐。库本身不依赖标签栏。 | **Owner's addition, 2026-12-25:** "All Example layers that use CYLTabBar must incorporate CYLTableViewPlaceHolder at the Example layer level; based on this convention, all Examples must be tested to ensure that the position of the footer aligns correctly with that of the tab bar, in accordance with the acceptance criteria we have just established above." The library itself never depends on a tab bar. |
| 1. 在示例工程（不是库）里同时依赖 CYLTableViewPlaceHolder 与 CYLTabBarController。2. 每个标签页的列表铺满整个页面，保持系统默认的安全区域 inset；不要缩短列表，也不要为标签栏手动加底部 inset。扁平样式且系统标签栏不透明的页面必须设 `extendedLayoutIncludesOpaqueBars = true`（宿主要求；否则页面止于自绘标签栏之上，刷新尾位于标签栏上方）。3. 设置刷新尾（下面两行）。4. 逐个标签页滚到末尾，按检查清单验证两种样式、透明与不透明、自动隐藏、无更多数据、旋转。 | 1. In the example project (not the library) depend on both CYLTableViewPlaceHolder and CYLTabBarController. 2. Make each tab's list fill the whole page and keep the system's safe area insets; do not shorten the list or add a bottom inset for the bar yourself. A page that uses the flat style with an opaque system bar must set `extendedLayoutIncludesOpaqueBars = true` (a host requirement; without it the page ends above the drawn bar and the footer sits above the bar). 3. Set the footer (below). 4. Scroll each tab to its end and check the checklist: both styles, transparent and opaque, auto-hide, no more data, rotation. |

```swift
import CYLTableViewPlaceHolder

tableView.cylFooter = CYLRefreshAutoNormalFooter { [weak self] in
    // [CN] 加载下一页后结束；没有更多数据时改用 endRefreshingWithNoMoreData()
    // [EN] End after loading the next page; use endRefreshingWithNoMoreData() when there is no more
    self?.loadMore { self?.tableView.cylFooter?.endRefreshing() }
}
```

| 中文 | English |
| --- | --- |
| 端口到其他平台时只需满足同一个结果：列表末尾保留的高度 = 标签栏实际盖住的高度（含安全区域），刷新尾画在这块区域里，且不在其上再叠加自身高度。 | A port to another platform only has to give the same result: the space reserved after the list's end equals the height the bar actually covers (safe area included), the footer is drawn in that space, and its own height is not added on top of it. |

#### 逐屏结果（iOS，2026-12-31） / Per-screen results (iOS, 2026-12-31)

| 中文 | English |
| --- | --- |
| 代码提交 `4555d76b`，2026-12-31，iOS 26.5 模拟器 iPhone Air 与 iPhone SE（第三代），Feed 与刷新菜单，竖屏、横屏与转回竖屏（横屏只在临时副本里开启，示例本身只支持竖屏），液态玻璃与扁平、系统标签栏透明与不透明；48 种组合，临时探针记录帧（未提交），关闭了自动加载。每行含三种刷新尾：显示（`autoHideRefresh` 为默认值，即开启）、应用设 `isHidden = true`、`isAutomaticallyHidden = true`（已废弃、无效果）；三者数值相同。刷新菜单的末行高出标签栏约 37.5，是 inset grouped 分组自身的底部留白。 | Code commit `4555d76b`, 2026-12-31, iOS 26.5 simulators iPhone Air and iPhone SE (3rd generation), Feed and the refresh menu, portrait, landscape and back to portrait (landscape enabled in a scratch copy only; the example itself is portrait only), Liquid Glass and flat, translucent and opaque system tab bar; 48 variants, a temporary probe recorded frames (not committed), automatic loading off. Each row covers three footers: shown (`autoHideRefresh` at its default, on), hidden by the app with `isHidden = true`, and `isAutomaticallyHidden = true` (deprecated, no effect); the three measured the same. The refresh menu's last row ends about 37.5 above the bar: that is the inset grouped section's own bottom padding. |

| 设备 / Device | 页面 / Screen | 样式，系统标签栏 / Style, system bar | 竖屏 / Portrait | 横屏 / Landscape | 转回竖屏 / Rotated back |
| --- | --- | --- | --- | --- | --- |
| iPhone Air | Feed | 液态玻璃 / liquid, 透明与不透明 / translucent and opaque | 829 / 829 / 829 | 356 / 356 / 356 | 829 / 829 / 829 |
| iPhone Air | Feed | 扁平 / flat, 透明与不透明 / translucent and opaque | 829 / 829 / 829 | 351 / 351 / 351 | 829 / 829 / 829 |
| iPhone Air | Refresh menu | 液态玻璃 / liquid, 透明与不透明 / translucent and opaque | 829 / 791.7 / 829 | 356 / 318.7 / 356 | 829 / 791.7 / 829 |
| iPhone Air | Refresh menu | 扁平 / flat, 透明与不透明 / translucent and opaque | 829 / 791.7 / 829 | 351 / 313.7 / 351 | 829 / 791.7 / 829 |
| iPhone SE (3rd) | Feed | 液态玻璃 / liquid, 透明与不透明 / translucent and opaque | 584 / 584 / 584 | 311 / 311 / 311 | 584 / 584 / 584 |
| iPhone SE (3rd) | Feed | 扁平 / flat, 透明与不透明 / translucent and opaque | 618 / 618 / 618 | 326 / 326 / 326 | 618 / 618 / 618 |
| iPhone SE (3rd) | Refresh menu | 液态玻璃 / liquid, 透明与不透明 / translucent and opaque | 584 / 546.5 / 584 | 311 / 273.5 / 311 | 584 / 546.5 / 584 |
| iPhone SE (3rd) | Refresh menu | 扁平 / flat, 透明与不透明 / translucent and opaque | 618 / 580.5 / 618 | 326 / 288.5 / 326 | 618 / 580.5 / 618 |

| 中文 | English |
| --- | --- |
| 每格依次为：标签栏顶 / 末行底部 / 刷新尾顶（pt）。Feed 上显示的刷新尾（`autoHideRefresh` 开启）在 8 种设备、样式、标签栏组合的三个方向都带遮罩（读自图层，并非按像素判断）。测试（同一代码）：iOS 26.5 上 484 项单元测试与 5 项旋转测试 0 失败，标签栏测试类 42 项在 iOS 26.5 与 17.5 上 0 失败。2027-01-01 的隐藏刷新尾与自绘标签栏改动之后（未重测各屏）：iOS 26.5 上 496 项单元测试（其中标签栏测试类 54 项）与 5 项旋转测试 0 失败。提交 `ae891d30` 的 CI 任务 `iOS 15 runtime`（运行 53004922631）：490 项单元测试（其中标签栏测试类 48 项）与 5 项旋转测试 0 失败。当前 head（未运行；按源码计数）：单元测试 502 项（Swift 498 项，其中标签栏测试类 59 项；Objective-C 4 项），旋转测试 6 项；Mac 负载过高，未在本机运行，CI 是唯一检查。 | Each cell is bar top / last row end / footer top (pt). On Feed the shown footer (`autoHideRefresh` on) is masked in all three orientations of the 8 combinations of device, style and bar (read from the layer, not judged from pixels). Tests (same code): 484 unit tests and 5 rotation tests on iOS 26.5, 0 failures; the 42 tab bar class tests on iOS 26.5 and 17.5, 0 failures. After the hidden-footer and custom-bar changes of 2027-01-01 (screens not measured again): 496 unit tests (54 of them the tab bar class) and 5 rotation tests on iOS 26.5, 0 failures. The CI job `iOS 15 runtime` on `ae891d30` (run 53004922631): 490 unit tests (48 of them the tab bar class) and 5 rotation tests, 0 failures. Current head (not run; counted from the source): 502 unit tests (498 Swift, 59 of them the tab bar class; 4 Objective-C) and 6 rotation tests; the Mac load was too high for a local run, so CI is the only check. |

| 中文 | English |
| --- | --- |
| **示例页面：** Feed 与刷新菜单设了 `extendedLayoutIncludesOpaqueBars = true`。不透明标签栏的宿主应用需要在自己的页面上设置它；页面止于标签栏之上时刷新尾仍保持自身 44 pt。自绘标签栏靠选中页面的 `additionalSafeAreaInsets.bottom > 0` 识别；没有该值时靠标签控制器视图上的底部子视图识别（见上面限制 (c)）。页面之外的输入栏见上面“iOS 审计与已知限制”。 | **Example pages:** Feed and the refresh menu set `extendedLayoutIncludesOpaqueBars = true`. A host app with an opaque tab bar has to set it on its own pages; on a page that ends above the bar the footer keeps its own 44 pt. A custom bar is recognized by `additionalSafeAreaInsets.bottom > 0` on the selected page, or else as a bottom subview of the tab controller's view (see limit (c) above). For an input bar outside the page see "iOS audit and known limits" above. |

| 示例 / Example | CYLTabBar | 使用本库 / Uses this library |
| --- | --- | --- |
| `Examples/Example-Scenarios` | 是 / yes | 是 / yes |
| `Examples/Example`, `Example-objc-01`, `Example-objc-02`, `Example-SwiftUI` | 否 / no | 是 / yes |

| 中文 | English |
| --- | --- |
| 本节只测了 Feed 与刷新菜单；其他带刷新尾的页面 push 时隐藏标签栏（`hidesBottomBarWhenPushed`），Scenarios、Animations、Flows 没有刷新尾，Publish 没有列表。未测：真机、其他无 Home 指示条的设备、iOS 15–18 的逐屏结果、iPad 顶部标签栏。 | Only Feed and the refresh menu were measured for this section; the other screens with a footer hide the tab bar when pushed (`hidesBottomBarWhenPushed`), Scenarios, Animations and Flows have no footer and Publish has no list. Not tested: a real device, other devices without a home indicator, the per-screen results on iOS 15 to 18, iPad's top tab bar. |
