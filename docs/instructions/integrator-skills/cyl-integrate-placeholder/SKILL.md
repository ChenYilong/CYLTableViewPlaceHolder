---
name: cyl-integrate-placeholder
description: Integrate CYLTableViewPlaceHolder (empty-list placeholders, CYLPlaceholderHUD, CYLRefresh) into an iOS app that may also use CYLTabBarController, CollectionViewClassifyMenu or CYLSearchViewController. Use when adding the library through SwiftPM or CocoaPods, wiring a placeholder or pull-to-refresh to a UITableView / UICollectionView, or fixing a clash with the tab bar package.
---

# 集成 CYLTableViewPlaceHolder（第三方）/ Integrating CYLTableViewPlaceHolder (third parties)

| 中文 | English |
| --- | --- |
| 这是给**使用本库的 App 或库**的 skill：把本文件交给你的编码助手（Claude Code、Codex、Cursor 等），它会按下面的步骤集成。本库自己的开发规则在 `AGENTS.md`，与你无关。内容来自本仓库的 `Package.swift`、podspec、示例与测试，没有在 Mac 上逐条编译验证的部分标了“未验证”。 | This skill is for **an app or library that uses this library**: hand this file to your coding assistant (Claude Code, Codex, Cursor and others) and it integrates by the steps below. The library's own development rules live in `AGENTS.md` and do not concern you. It is drawn from this repository's `Package.swift`, podspec, examples and tests; parts not built on a Mac one by one are marked "unverified". |

## 1. 先判断 / Decide first

| 中文 | English |
| --- | --- |
| 最低 iOS 15。核心用 Swift 写成，Objective-C 调用方可用（接口 `@objc`），但 Objective-C 不能继承 `CYLPlaceholderView`、`CYLPlaceholderStackView` 和 CYLRefresh 控件。 | Minimum iOS 15. The core is Swift and Objective-C callers work (the API is `@objc`), but Objective-C cannot subclass `CYLPlaceholderView`, `CYLPlaceholderStackView` or the CYLRefresh controls. |
| 只要占位图、HUD、刷新：用 **SwiftPM**（第 2 节）。要 Lottie / PAG / Rive / SVGA / GIF 动画：**CocoaPods** 用子规格（第 3 节），**SwiftPM** 打开对应 trait（第 2 节；转发尚未在 Xcode 构建验证），不打开时显示静态图。 | Placeholders, HUD and refresh only: use **SwiftPM** (section 2). Lottie / PAG / Rive / SVGA / GIF animations: **CocoaPods** uses subspecs (section 3), **SwiftPM** turns the matching trait on (section 2; the forwarding is not yet verified by an Xcode build); with none on, icons show their static image. |
| 刷新只用内置的 `CYLRefresh`，不要再引入 MJRefresh、SVPullToRefresh 等；HUD 只用 `CYLPlaceholderHUD`。 | Use only the built-in `CYLRefresh` for refresh (no MJRefresh, SVPullToRefresh and the like) and only `CYLPlaceholderHUD` for the HUD. |

## 2. SwiftPM

```swift
// [CN] Package.swift，产品名 CYLTableViewPlaceHolder / [EN] Package.swift, product CYLTableViewPlaceHolder
dependencies: [
    // [CN] 固定版本；动画需要时加 traits: ["Lottie"] 等 / [EN] A pinned version; add traits: ["Lottie"] and the like for animations
    .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git", from: "2.0.5")
],
targets: [
    .target(name: "YourApp", dependencies: [
        .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder-Swift")
    ])
]
```

| 中文 | English |
| --- | --- |
| Xcode：File > Add Package Dependencies，填同一个地址（本库的瘦源码镜像），选产品 `CYLTableViewPlaceHolder`。镜像有 tag `2.0.1` 到 `2.0.5`，它们的 `Package.swift` 都声明了四个 trait（`2.0.5` 于 2026-12-26 查过），所以可以用 `from: "2.0.5"` 固定版本；没有在 Xcode 里用这些 tag 构建验证过，集成后请自己编译一次。想跟随最新改动用 `branch: "master"`。 | Xcode: File > Add Package Dependencies, the same URL (the slim source mirror of this library), pick the product `CYLTableViewPlaceHolder`. The mirror has the tags `2.0.1` to `2.0.5`; their `Package.swift` declares the four traits (`2.0.5` checked on 2026-12-26), so `from: "2.0.5"` pins a version; I did not build with these tags in Xcode, so build once after integrating. Use `branch: "master"` to follow the latest changes. |
| 本库经镜像包 `https://github.com/ChenYilong/CYLTabBarController-Swift.git`（`from: "1.100.6"`）依赖 `CYLAnimatedItem`、`CYLBadge`、`CYLUtilsKit`，CYLDeallocBlockExecutor 也由它带入。`Package.swift` 的注释说明 CYLTabBarController、CollectionViewClassifyMenu、CYLSearchViewController 与本库共用**同一个镜像地址和版本**，所以 App 里只会有一份。 | The library depends on `CYLAnimatedItem`, `CYLBadge` and `CYLUtilsKit` through the mirror `https://github.com/ChenYilong/CYLTabBarController-Swift.git` (`from: "1.100.6"`), which also brings in CYLDeallocBlockExecutor. The comment in `Package.swift` says CYLTabBarController, CollectionViewClassifyMenu and CYLSearchViewController share **the same mirror URL and version** with this library, so the app ends up with one copy. |
| 你的 App 同时用 CYLTabBarController：写**同一个镜像地址**，不要同时引用原仓库 `CYLTabBarController` 与镜像（会出现两份同名包）。本仓库的 `CYLTableViewPlaceHolderConsumerTests` 用来防止这类图冲突。 | Your app also uses CYLTabBarController: write **the same mirror URL**; do not reference both the original `CYLTabBarController` repository and the mirror (two same-named packages). This repository's `CYLTableViewPlaceHolderConsumerTests` guards against such a graph clash. |
| 动画（SwiftPM）：`Package.swift` 声明了 trait `Lottie`、`Rive`、`PAG`、`SVGA`，默认全部关闭，转发给镜像包的同名 trait；要播放就在你的依赖里打开，例如 `.package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git", from: "2.0.5", traits: ["Lottie"])`。README 原文：“CI 构建并启动 `Examples/Example-Scenarios`，其本地包 `CYLScenarioEngines` 打开全部四个 trait（`Lottie`、`Rive`、`PAG`、`SVGA`）；单元测试不打开 trait。”GIF 没有 trait。不打开 trait 时占位图显示静态图。 | Animations (SwiftPM): `Package.swift` declares the traits `Lottie`, `Rive`, `PAG` and `SVGA`, all off by default and forwarded to the same-named traits of the mirror; turn one on in your dependency to play, for example `.package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git", from: "2.0.5", traits: ["Lottie"])`. The README says: “CI builds and launches `Examples/Example-Scenarios` with all four traits turned on (its local package `CYLScenarioEngines` declares them); the unit tests run without traits.” GIF has no trait. With no trait on, the placeholder shows its static image. |
| 下载体积：关闭全部 trait 时能否不下载动画引擎取决于工具链。仓库里的实测：Swift 6.1.3 仍会拉取 Lottie 与 Rive（约 0.7 GB 制品），Swift 6.2.4 只拉取镜像包；可靠的下限是 Swift 6.3 / Xcode 27（实测基于旧的 `traits: []` 清单，当前清单未重测）。详见 [Swift-Package-Support.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Swift-Package-Support.md)。 | Download size: whether all traits off avoids the animation engines depends on the toolchain. Measured in this repository: Swift 6.1.3 still fetches Lottie and Rive (about 0.7 GB of artifacts), Swift 6.2.4 fetches only the mirror; the dependable floor is Swift 6.3 / Xcode 27 (measured on the older `traits: []` manifest, not re-measured on the current one). See [Swift-Package-Support.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Swift-Package-Support.md). |

## 3. CocoaPods

```ruby
# [CN] CocoaPods trunk 自 2026-12-02 只读，停在 1.1.0（旧的、只含 Objective-C 的 pod）：每个 pod 都按 tag 或 commit 从 Git 取。commit 是 CYLTabBarController 的 1.101.2。
# [EN] CocoaPods trunk has been read-only since 2026-12-02 and stops at 1.1.0 (the old Objective-C-only pod): take every pod from Git by tag or commit. The commit is CYLTabBarController 1.101.2.
# [CN] 默认子规格 Core：静态图，不含动画引擎；动画子规格：Lottie(=LottieSwift)、PAG 或 PAGEnterprise（二选一）、Rive、SVGA、GIF
# [EN] The default subspec Core: static images, no animation engine; animation subspecs: Lottie (= LottieSwift), PAG or PAGEnterprise (pick one), Rive, SVGA, GIF
pod 'CYLTableViewPlaceHolder', :git => 'https://github.com/ChenYilong/CYLTableViewPlaceHolder.git', :tag => '2.0.5', :subspecs => ['Core', 'LottieSwift', 'GIF']
%w[CYLAnimatedItem CYLBadge CYLUtils].each do |name|
  pod name, :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'b10d47028f4a5e19f3ba60a362534cfe3fa86a4b'
end
pod 'CYLDeallocBlockExecutor', :git => 'https://github.com/ChenYilong/CYLDeallocBlockExecutor.git', :commit => '7c636dde08e6d54174a7b58423c1f6002ae5208d'
# [CN] Xcode 27 拒绝低于 iOS 15 的 pod target（lottie-ios 13.0、RiveRuntime 14.0、libpag 9.0）。下面这段写在 target 块之外；一个 Podfile 只能有一个 post_install，已有时把循环并进去。
# [EN] Xcode 27 refuses pod targets below iOS 15 (lottie-ios 13.0, RiveRuntime 14.0, libpag 9.0). Put this outside the target block; a Podfile can have only one post_install, so merge the loop into yours if you have one.
post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
    end
  end
end
```

| 中文 | English |
| --- | --- |
| 不要直接加 `CYLAnimatedItem/<Type>`：`CYLPlaceholderView` 是 Swift，读不到引擎的 C 宏，只有本 pod 的动画子规格会设置 `CYL_ANIMATION_ENGINE_AVAILABLE`，否则占位图仍显示静态图。本 pod、`CYLAnimatedItem`、`CYLBadge`、`CYLUtils` 和 `CYLDeallocBlockExecutor` 都要从 Git 引入，写法见上面的块和 [Placeholder-Usage.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Placeholder-Usage.md)。 | Do not add `CYLAnimatedItem/<Type>` directly: `CYLPlaceholderView` is Swift and cannot read the engine's C macro; only this pod's animation subspecs set `CYL_ANIMATION_ENGINE_AVAILABLE`, otherwise the placeholder still shows its static image. This pod, `CYLAnimatedItem`, `CYLBadge`, `CYLUtils` and `CYLDeallocBlockExecutor` are all taken from Git, as written in the block above and in [Placeholder-Usage.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Placeholder-Usage.md). |

## 4. 写法 / Code

```swift
import CYLTableViewPlaceHolder

// [CN] 占位图：列表为空时显示，有数据时调用 backToNormalBlock；UITableView 与 UICollectionView 通用
// [EN] Placeholder: shown while the list is empty, backToNormalBlock runs when data returns; works for both list types
tableView.cylPlaceholderViewBlock({ _ in
    CYLPlaceholderView(style: .noInternet, message: .noInternet)
}, backToNormalBlock: { tableView in tableView.isScrollEnabled = true })

// [CN] 场景占位（iOS 的 35 个场景，见 Placeholder-Scenarios.md）/ [EN] Scenario placeholder (35 scenarios on iOS)
let placeholder = CYLPlaceholderStackView(scenario: .retryOrContactSupport, actions: [
    .retry: { [weak self] _, _ in self?.reload() }
])
tableView.cylPlaceholderViewBlock({ _ in placeholder })

// [CN] 刷新 / [EN] Refresh
tableView.cylHeader = CYLRefreshNormalHeader { [weak self] in self?.loadNewData() }
tableView.cylFooter = CYLRefreshAutoNormalFooter { [weak self] in self?.loadMoreData() }
```

| 中文 | English |
| --- | --- |
| 闭包若引用控制器，用 `[weak self]`。`tableView.cylPlaceholderViewBlock(nil)` 取消自动占位。 | A closure that references the controller uses `[weak self]`. `tableView.cylPlaceholderViewBlock(nil)` cancels the automatic placeholder. |
| 旧的 delegate 写法（`CYLTableViewPlaceHolderDelegate` + `cylReloadData()`，Objective-C 里是 `cyl_reloadData`）只管 `UITableView`；`cylReloadData()` 内部已调用 `reloadData`，不要再调一次。已用自动占位的表格，旧路径不会再处理它。 | The legacy delegate API (`CYLTableViewPlaceHolderDelegate` + `cylReloadData()`, `cyl_reloadData` in Objective-C) manages only `UITableView`; `cylReloadData()` already calls `reloadData`, so do not call it again. A table that uses the automatic placeholder is left alone by the legacy path. |
| Objective-C 工程：新增的类用 `CYL` 前缀、分类方法用 `cyl_` 前缀的习惯与本库一致；Swift 写法对照表见 [Swift-Guide.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Swift-Guide.md)。 | Objective-C projects: the library's own habits are the `CYL` class prefix and `cyl_` category methods; the Swift spelling table is [Swift-Guide.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Swift-Guide.md). |

## 5. 与其他项目一起用时 / Using it with the sibling projects

| 项目 / Project | 中文 | English |
| --- | --- | --- |
| CYLTabBarController | 本库的 `CYLPlaceholderView` 是它的 `CYLAnimatedItemView` 的子类，图标 + 标题的视图都走这条路，所以动画引擎、图标与角标（`CYLBadge`）由它提供；一个 App 里 `CYLTabBarController` 与 `CYLDeallocBlockExecutor` 只应各有一份（见第 2 节）。 | `CYLPlaceholderView` subclasses its `CYLAnimatedItemView`, so every icon-and-title view goes through it and the animation engine, icons and badge (`CYLBadge`) come from there; an app should have one `CYLTabBarController` and one `CYLDeallocBlockExecutor` (section 2). |
| CollectionViewClassifyMenu (cvcm) | 只在本库的示例（`Examples/Example-Scenarios`，通过 SwiftPM 镜像 `CollectionViewClassifyMenu-Swift` 引入）里画分组标签列表；**核心库不依赖它**，你不需要为占位图安装它。CollectionViewClassifyMenu 与 CYLSearchViewController 若以源码构建本库的 Android 模块，需加入 `:cylanimateditem`（[Animated-Item-Migration.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Animated-Item-Migration.md) 的 TODO 7）。 | Used only in this library's examples (`Examples/Example-Scenarios`, the SwiftPM mirror `CollectionViewClassifyMenu-Swift`) to draw the sectioned tag list; **the core does not depend on it**, and you do not need it for placeholders. Where CollectionViewClassifyMenu and CYLSearchViewController build this library's Android module from source, `:cylanimateditem` must be added (TODO 7 of [Animated-Item-Migration.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Animated-Item-Migration.md)). |
| CYLSearchViewController | 搜索页的常见情形：键盘已弹出时第一次出现空结果。本库会跟踪键盘，把占位图放在键盘上方居中（`UIScrollView+CYLPlaceholder.swift`，测试 `PlaceholderTests`、`CYLAutomaticPlaceholderTests`），你不用自己改 `contentInset`。 | The common search case: the first empty result appears while the keyboard is already up. The library tracks the keyboard and centers the placeholder above it (`UIScrollView+CYLPlaceholder.swift`, tests `PlaceholderTests` and `CYLAutomaticPlaceholderTests`), so you do not adjust `contentInset` yourself. |
| Android / HarmonyOS / 小程序 | 同一套场景与接口：见 README “平台”一节与 [Android-Port.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Android-Port.md)、[HarmonyOS.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/HarmonyOS.md)、[WeChat-MiniProgram.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/WeChat-MiniProgram.md)。 | The same scenarios and interface: see the README "Platforms" section and [Android-Port.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/Android-Port.md), [HarmonyOS.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/HarmonyOS.md), [WeChat-MiniProgram.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/WeChat-MiniProgram.md). |

## 6. 检查清单 / Checklist

| 中文 | English |
| --- | --- |
| 1. 添加依赖后在 Mac 上真机或模拟器编译（本 skill 的片段在 Linux 上写成，**未验证**）。 | 1. After adding the dependency, build on a Mac (simulator or device); the snippets here were written on Linux and are **unverified**. |
| 2. 空列表出现占位图，有数据后消失，`backToNormalBlock` 恢复滚动。 | 2. An empty list shows the placeholder, data removes it, and `backToNormalBlock` restores scrolling. |
| 3. 搜索页弹出键盘后无结果：占位图在键盘上方。 | 3. A search with the keyboard up and no results: the placeholder sits above the keyboard. |
| 4. 打开 VoiceOver 与最大 Dynamic Type，占位图的图标和文字都可读（本库的规则是每个控件带本地化标签；请自己核对）。 | 4. With VoiceOver and the largest Dynamic Type, the placeholder's icon and text read correctly (the library's rule is a localized label on every control; check it yourself). |
| 5. 依赖解析里只有一份镜像包；发现两份时回到第 2 节。 | 5. The package graph has one mirror package; if there are two, go back to section 2. |
| 6. 出问题先查 [issue-progress.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/issue-progress.md) 的已知限制，再提 issue。 | 6. When something fails, read the known limits in [issue-progress.md](https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/docs/issue-progress.md) first, then open an issue. |
