# 刷新库对齐 / Refresh library parity

<!-- bound-classes: CYLRefreshComponent, CYLRefreshHeader, CYLRefreshFooter -->

<!-- docs-navigation:start -->

| 中文 | English |
| --- | --- |
| [现状](#现状--current-state) | [Current state](#现状--current-state) |
| [任务](#任务--tasks) | [Tasks](#任务--tasks) |
| [Android CYLRefreshLayout 对齐（iOS）](#android-cylrefreshlayout-对齐ios--matching-androids-cylrefreshlayout-ios) | [Matching Android's CYLRefreshLayout (iOS)](#android-cylrefreshlayout-对齐ios--matching-androids-cylrefreshlayout-ios) |
| [CYLRefresh styles 对照表](#cylrefresh-styles-对照表--cylrefresh-styles-comparison) | [CYLRefresh styles comparison](#cylrefresh-styles-对照表--cylrefresh-styles-comparison) |
| [CYLRefresh styles 示例截图](#cylrefresh-styles-示例截图--cylrefresh-styles-demo-screenshots) | [CYLRefresh styles demo screenshots](#cylrefresh-styles-示例截图--cylrefresh-styles-demo-screenshots) |
| [flutter_easy_refresh 对照表](#flutter_easy_refresh-对照表--flutter_easy_refresh-comparison) | [flutter_easy_refresh comparison](#flutter_easy_refresh-对照表--flutter_easy_refresh-comparison) |
| [flutter_easy_refresh to Flutter package (CYL API)](#flutter_easy_refresh-to-flutter-package-cyl-api--flutter-package-score-table) | [Flutter package score table](#flutter_easy_refresh-to-flutter-package-cyl-api--flutter-package-score-table) |
| [React Native package score table (react-native-cylplaceholder)](#react-native-package-score-table-react-native-cylplaceholder) | [React Native package score table (react-native-cylplaceholder)](#react-native-package-score-table-react-native-cylplaceholder) |
| [Flutter example screenshots](#flutter-example-screenshots) | [Flutter example screenshots](#flutter-example-screenshots) |
| [flutter_easy_refresh 示例复刻](#flutter_easy_refresh-示例复刻--flutter_easy_refresh-demo-port) | [flutter_easy_refresh demo port](#flutter_easy_refresh-示例复刻--flutter_easy_refresh-demo-port) |
| [flutter_easy_refresh 示例截图](#flutter_easy_refresh-示例截图--flutter_easy_refresh-demo-screenshots) | [flutter_easy_refresh demo screenshots](#flutter_easy_refresh-示例截图--flutter_easy_refresh-demo-screenshots) |
| [flutter_easy_refresh 刷新尾截图](#flutter_easy_refresh-刷新尾截图--flutter_easy_refresh-footer-screenshots) | [flutter_easy_refresh footer screenshots](#flutter_easy_refresh-刷新尾截图--flutter_easy_refresh-footer-screenshots) |
| [flutter_easy_refresh Rive 样式截图](#flutter_easy_refresh-rive-样式截图--flutter_easy_refresh-rive-style-screenshots) | [flutter_easy_refresh Rive style screenshots](#flutter_easy_refresh-rive-样式截图--flutter_easy_refresh-rive-style-screenshots) |
| [外部项目的 open PR 与 issue](#外部项目的-open-pr-与-issue--open-pull-requests-and-issues-of-the-source-projects) | [Open pull requests and issues of the source projects](#外部项目的-open-pr-与-issue--open-pull-requests-and-issues-of-the-source-projects) |

<!-- docs-navigation:end -->

<!-- docs-binding:start -->

| 类 / Class | 头文件 / Header |
| --- | --- |
| `CYLRefreshComponent` | [`CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshComponent.h`](../CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshComponent.h) |
| `CYLRefreshHeader` | [`CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshHeader.h`](../CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshHeader.h) |
| `CYLRefreshFooter` | [`CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshFooter.h`](../CYLTableViewPlaceHolder/CYLRefresh/Base/CYLRefreshFooter.h) |

<!-- docs-binding:end -->

## 现状 / Current state

| 中文 | English |
| --- | --- |
| CYLRefresh 是每个平台唯一的刷新库与刷新内核（`instructions.md` “One refresh library: CYLRefresh”）。iOS：全部刷新代码在 `CYLTableViewPlaceHolder/CYLRefresh/`（Rive 刷新头在 `CYLRefresh/Custom/Rive/`，由 Rive 子 spec 编译），所有控件继承 `CYLRefreshComponent`；多个控件共用的逻辑只实现一次：状态文字（`setTitle:forState:` / `titleForState:`，基于 `cyl_setStateTitle:forState:` / `cyl_stateTitleForState:`）、动画图片（`setAnimationImages:forState:`，基于 `cyl_setAnimationImages:duration:forState:`）、Normal 尾部的无更多数据图片（`CYLRefreshFooter` 的 `cyl_updateNoMoreDataImage:`）。Android：CYLRefresh 在 `android/merged/library`（容器 `CYLRefreshLayout`，包名 `com.cyl.refresh.*`），`CYLRefreshHeader(context)` 是不绘制的监听刷新头，`cyl_header = null` / `cyl_footer = null` 关闭对应拉动。微信小程序：`cyl-refresh` 与尾随组件 `cyl-refresh/trailer`。下方各表把其他库的 API 对应到 CYLRefresh，记录 CYLRefresh 覆盖的功能。 | CYLRefresh is the only refresh library and refresh kernel on every platform ("One refresh library: CYLRefresh" in `instructions.md`). iOS: all refresh code is in `CYLTableViewPlaceHolder/CYLRefresh/` (the Rive refresh header in `CYLRefresh/Custom/Rive/`, compiled by the Rive subspec), and every control subclasses `CYLRefreshComponent`; logic shared by several controls is implemented once: the state texts (`setTitle:forState:` / `titleForState:`, on `cyl_setStateTitle:forState:` / `cyl_stateTitleForState:`), the animation images (`setAnimationImages:forState:`, on `cyl_setAnimationImages:duration:forState:`) and the normal footers' no-more-data image (`CYLRefreshFooter` `cyl_updateNoMoreDataImage:`). Android: CYLRefresh is in `android/merged/library` (the container `CYLRefreshLayout`, packages `com.cyl.refresh.*`); `CYLRefreshHeader(context)` is a listener header that draws nothing, and `cyl_header = null` / `cyl_footer = null` turn that pull off. WeChat mini program: `cyl-refresh` and the trailer component `cyl-refresh/trailer`. The tables below map other libraries' APIs to CYLRefresh, recording what CYLRefresh covers. |

## 任务 / Tasks

### 已完成 / Done：对齐 CYLRefresh styles 并复刻其示例 / Match CYLRefresh styles and port its demo

| 中文 | English |
| --- | --- |
| 状态：已完成（2026-11-13）。开始于 2026-11-12，分支 `an earlier parity branch`，来源分支 `claude/docs-todo-completion-xoef38`。CYLRefresh styles：对照表 100/100、示例已复刻并截图；flutter_easy_refresh：对照表 100/100（48/48）、外部 issue 100/100、示例 8 个页面已复刻并在模拟器上核对（`7e9a9ef`、`8758fb1`）；单元测试 171 个全部通过。 | Status: done (2026-11-13). Started 2026-11-12, branch `an earlier parity branch`, source branch `claude/docs-todo-completion-xoef38`. CYLRefresh styles: table 100/100, demo ported with screenshots; flutter_easy_refresh: table 100/100 (48 of 48), source issues 100/100, 8 demo pages ported and checked on the simulator (`7e9a9ef`, `8758fb1`); 171 unit tests pass. |
| 用户原始提示词：“注意本任务主要针对 CYLRefresh文件夹代码修改 ：阅读该项目代码 以及readme <https://github.com/scwang90/SmartRefreshControl>  加入我们缺失的功能。第二步对齐api ，学习该项目的初始化方式，新增我们原有api。保证我们得功能要比这个项目更多，绝对不能少。docs中写个表格，第一列为SmartRefreshControl的公开api，第二列为我们的api。如果能找到对应的，就列出，最后查看我们少了什么API。如果SmartRefreshControl API 完全存在对应版本，那么就满分，持续更新我们的API，一直到100分 。满分后的，将SmartRefreshControl 里面的example完全复刻为swift版本 加入我们的example 。包括截图里的两个场景。优先更新core层面代码，example仅仅负责数据传入以及样式参数输入，点击事件实现。” | The user's original prompt (Chinese, verbatim on the left): mainly change the code in the CYLRefresh folder. Read SmartRefreshControl's code and README and add the features we lack. Then align the API: learn its way of initializing and add it next to our existing API. Our features must be a superset, never fewer. Write a table in docs: column 1 SmartRefreshControl's public API, column 2 ours; list the match where one exists, then see which API we lack. Full marks when every SmartRefreshControl API has a counterpart; keep adding API until 100. After full marks, port SmartRefreshControl's example completely to Swift into our example, including the two scenarios in the screenshot. Core code first; the example only passes data and style parameters and handles taps. |
| 追加提示词（同一任务中）：“同样要求处理： <https://github.com/xuelongqy/flutter_easy_refresh> 新建表格打分 复刻demo” | Added prompt (same task): treat <https://github.com/xuelongqy/flutter_easy_refresh> the same way: a new scored table, and port its demo. |
| 要求：①只改 `CYLTableViewPlaceHolder/CYLRefresh`（核心优先），示例只传数据、样式参数和点击处理；②补齐缺失功能，学习 `attach` 式初始化并新增到现有 API 旁；③表格：CYLRefresh styles 公开 API → 我们的 API，算分，补到 100；④满分后用 Swift 完整复刻其 demo（含截图中的两个场景）；⑤flutter_easy_refresh 同样处理：新表格、打分、复刻 demo；⑥功能只能比对方多。 | Requirements: (1) change only `CYLTableViewPlaceHolder/CYLRefresh` (core first); the example only passes data and style parameters and handles taps; (2) add the missing features, learn the `attach`-style initialization and add it next to the existing API; (3) table: CYLRefresh styles's public API → ours, scored, raised to 100; (4) after 100, port its demo completely to Swift (including the two scenarios in the screenshot); (5) the same for flutter_easy_refresh: a new table, a score, a demo port; (6) we may only have more features, never fewer. |
| 上下文：CYLRefresh styles（MIT，`9319448`，2022-07-07）是 Objective-C，约 9,300 行：基类 `UIRefreshComponent`（UIControl）/ `UIRefreshHeader` / `UIRefreshFooter`，经典样式 `UIRefreshClassicsHeader/Footer`，以及 12 个手绘矢量动画头（Delivery、Material、BezierRadar、BezierCircle、Fly、DropBox、Phoenix、Taurus、BattleCity、HitBlock、StoreHouse、WaveSwipe）与 Original；demo 是 Swift（每个样式一个控制器）。flutter_easy_refresh（MIT，`dcdbb81`，2026-10-23）是 Dart：核心包约 10,700 行（`EasyRefresh`、`EasyRefreshController`、`IndicatorMode`、Classic/Bezier/Material/Cupertino/Phoenix/Taurus/Delivery 等样式、二楼、多种触发模式），另有 6 个 Rive 样式包和 `easy_paging`；示例 49 个 Dart 文件（样式页、聊天、轮播、PageView、嵌套、二楼、主题切换、分页等）。用户提到的“截图里的两个场景”：本条消息未附截图，待确认。待用户决定：手绘矢量动画头需要自定义绘制视图，而 “Reuse CYLPlaceholderView in the core” 规定自定义视图需明确同意。 | Context: CYLRefresh styles (MIT, `9319448`, 2022-07-07) is Objective-C, about 9,300 lines: base classes `UIRefreshComponent` (a UIControl) / `UIRefreshHeader` / `UIRefreshFooter`, the classic `UIRefreshClassicsHeader/Footer`, and 12 hand-drawn vector headers (Delivery, Material, BezierRadar, BezierCircle, Fly, DropBox, Phoenix, Taurus, BattleCity, HitBlock, StoreHouse, WaveSwipe) plus Original; its demo is Swift (one controller per style). flutter_easy_refresh (MIT, `dcdbb81`, 2026-10-23) is Dart: the core package is about 10,700 lines (`EasyRefresh`, `EasyRefreshController`, `IndicatorMode`, Classic/Bezier/Material/Cupertino/Phoenix/Taurus/Delivery styles, a second floor, several trigger modes), plus 6 Rive style packages and `easy_paging`; its example has 49 Dart files (style pages, chat, carousel, PageView, nesting, second floor, theme switch, paging…). The "two scenarios in the screenshot": no screenshot came with this message; to confirm. For the user to decide: the hand-drawn vector headers need custom drawing views, and "Reuse CYLPlaceholderView in the core" requires explicit approval for a custom view. |
| 进度：①分支与 PR（#25）✅；②CYLRefresh styles 表格与评分 ✅（77/100）；③核心补齐基类 API ✅：`attach` 系列、`addTarget:action:`、`refreshingHandler`、`triggerRate`、`finishDuration` 与 `endRefreshingWithSuccess:`（含七种语言的完成 / 失败文字）、`scrollMode`、`colorAccent` / `colorPrimary`、`phase` 与 `isInPhases:`、`expandHeight` / `dragOffset`、可写 `lastUpdatedTime`、`lastUpdatedTimeFormatter`、`titleTimeSpacing`、`isNoMoreData` 与 7 个子类钩子；新增 `Tests/CYLRefreshStylesAPITests.m`（5 个测试），150 个测试在 iOS 27.2 通过；④手绘样式 ✅（100/100）：13 个样式与支撑代码移植到 `CYLRefresh/Custom/Drawn/`（54 个文件，MIT 署名在 `LICENSE.third-party`），新增基类 `CYLRefreshDrawnHeader`、`CYLRefreshHeader.setExpandHeight:` 与 `addsRefreshingInset`；滚动模式按 CYLRefresh styles 调整（拉伸从 0 开始，前置不推动内容）；Fly 的常驻 inset 与游戏头刷新中切换模式都能恢复 inset；新增 `Tests/CYLRefreshDrawnHeaderTests.m`（3 个测试：13 个样式各跑一次完整刷新并绘制、状态顺序、模式切换后的 inset），153 个测试在 iOS 27.2 通过，framework 目标编译通过；⑤示例复刻 ✅（`dc8e90b`）：“刷新”Tab 新增 “CYLRefresh styles” 一节（14 个刷新头 + 经典刷新尾），`CYLRefreshStylesDemoViewController` 复刻主题切换、测试数据、刷新与加载更多；模拟器截图进行中；⑥flutter_easy_refresh：对照表 **72/100**（36/50；4 行只属于 Flutter 不计分）：新增 `refreshEnabled`、`triggersWhenReached`、`hapticFeedback`、`maxPullDistance`、`notifiesWhenHidden`、`addPhaseObserver:` / `removePhaseObserver:`、`resetsFooterAfterRefresh`、`loadsAfterNoMoreData`，156 个测试通过；继续补齐剩余 14 行。 | Progress: (1) branch and PR (#25) ✅; (2) CYLRefresh styles table and score ✅ (77/100); (3) the base-class API in the core ✅: the `attach` family, `addTarget:action:`, `refreshingHandler`, `triggerRate`, `finishDuration` with `endRefreshingWithSuccess:` (done / failed texts in seven languages), `scrollMode`, `colorAccent` / `colorPrimary`, `phase` and `isInPhases:`, `expandHeight` / `dragOffset`, writable `lastUpdatedTime`, `lastUpdatedTimeFormatter`, `titleTimeSpacing`, `isNoMoreData` and 7 subclass hooks; new `Tests/CYLRefreshStylesAPITests.m` (5 tests), 150 tests pass on iOS 27.2; (4) the hand-drawn styles ✅ (100/100): 13 styles and their support code ported to `CYLRefresh/Custom/Drawn/` (54 files, MIT notice in `LICENSE.third-party`), with the new base `CYLRefreshDrawnHeader`, `CYLRefreshHeader.setExpandHeight:` and `addsRefreshingInset`; the scroll modes now follow CYLRefresh styles (stretch grows from 0, front never moves the content); Fly's permanent inset and the game headers' mid-refresh mode switch both restore the inset; new `Tests/CYLRefreshDrawnHeaderTests.m` (3 tests: each of the 13 styles runs a whole refresh and draws, the status order, the inset after a mode switch); 153 tests pass on iOS 27.2 and the framework target builds;  (5) the demo port ✅ (`dc8e90b`): the Refresh tab has a "CYLRefresh styles" section (14 headers and the classic footer), and `CYLRefreshStylesDemoViewController` ports the theme switch, test data, refresh and load more; simulator screenshots in progress; (6) flutter_easy_refresh: table at **72/100** (36 of 50; 4 Flutter-only rows not scored): new `refreshEnabled`, `triggersWhenReached`, `hapticFeedback`, `maxPullDistance`, `notifiesWhenHidden`, `addPhaseObserver:` / `removePhaseObserver:`, `resetsFooterAfterRefresh` and `loadsAfterNoMoreData`; 156 tests pass; the remaining 14 rows next. |

### TODO：SVPullToRefresh、CYLRefreshLayout、android-Ultra-Pull-To-Refresh 对照与 Swift 示例；合并所有开放分支 / TODO: SVPullToRefresh, CYLRefreshLayout and android-Ultra-Pull-To-Refresh tables and Swift demos; merge every open branch

| 中文 | English |
| --- | --- |
| 状态：进行中（2026-11-12 记录，分支 `an earlier parity branch`）。 | Status: in progress (recorded 2026-11-12, branch `an earlier parity branch`). |
| 进度（2026-11-12）：②已完成：#20、#24、#23 的 base 改为本分支后合并（`51a8a7d`、`8d451a0`、`878844a`；#23 的 `AGENTS.md`、`instructions.md` 冲突保留本分支更完整的规则），三个 PR 显示为已合并；已删除完全包含在本分支中的远端分支 `claude/docs-todo-completion-xoef38`、`fix/rive-loading-placeholder-background`、`docs/auto-pr-for-new-branches`、`fix/rive-refresh-icon-background`、`ci/github-actions`；#25 的 base 改为 `master`（原 base 已并入并删除）。保留：`master`、`ci-screenshots`、`ci/ios12-runtime`（PR #19 已关闭，不是开放分支）。①③未开始。 | Progress (2026-11-12): (2) done: #20, #24 and #23 were retargeted to this branch and merged (`51a8a7d`, `8d451a0`, `878844a`; #23's conflicts in `AGENTS.md` and `instructions.md` kept this branch's fuller rules), and the three pull requests show as merged; the remote branches fully contained in this branch were deleted: `claude/docs-todo-completion-xoef38`, `fix/rive-loading-placeholder-background`, `docs/auto-pr-for-new-branches`, `fix/rive-refresh-icon-background`, `ci/github-actions`; #25 now targets `master` (its old base was merged in and deleted). Kept: `master`, `ci-screenshots`, `ci/ios12-runtime` (PR #19 is closed, so it is not an open branch). (1) and (3) not started. |
| 用户原始提示词：“同样要求处理 <https://github.com/samvermette/SVPullToRefresh> 新建表格 打分 复刻demo” “同样要求处理 <https://github.com/scwang90/SmartRefreshLayout>    <https://github.com/liaohuqiu/android-Ultra-Pull-To-Refresh>   新建表格 打分 复刻swift demo” “将所有处于open状态的分支的target branch指向本分支，当前分支，全部合并仅仅保留当前分支，处理冲突后合并，继续以上未完成的任务。” “按指令顺序执行，以commit时间戳为准。参考指令发出时间戳，没完成的任务继续完成。” | The user's original prompts (Chinese, verbatim on the left): treat SVPullToRefresh the same way (a new table, a score, a demo port); treat SmartRefreshLayout and android-Ultra-Pull-To-Refresh the same way (a new table, a score, a Swift demo port); point every open branch's pull request at this (the current) branch, merge them all so only the current branch remains, resolve conflicts, then continue the unfinished tasks; run the tasks in the order they were given, by commit timestamp, and finish what is unfinished. |
| 要求：①SVPullToRefresh（iOS，Objective-C）、CYLRefreshLayout（Android，Java/Kotlin）、android-Ultra-Pull-To-Refresh（Android，Java）各一张表：对方公开 API → CYLRefresh API，打分，补到 100，再用 Swift 复刻其 demo；②开放 PR 的 base 改为 `an earlier parity branch`，处理冲突后全部合并进来，合并后删除这些 PR 的分支；③之后按 TODO 记录的提交时间顺序继续：CYLRefresh styles → flutter_easy_refresh →（`docs/Android-Port.md`）Android →（`docs/Swift-Migration.md`）Swift 转写 → 本条的三个库。 | Requirements: (1) one table each for SVPullToRefresh (iOS, Objective-C), CYLRefreshLayout (Android, Java/Kotlin) and android-Ultra-Pull-To-Refresh (Android, Java): their public API → CYLRefresh API, scored, raised to 100, then their demos ported to Swift; (2) retarget the open pull requests to `an earlier parity branch`, resolve conflicts, merge them all, and delete their branches afterwards; (3) then continue in the order of the TODO records' commit times: CYLRefresh styles → flutter_easy_refresh → Android (`docs/Android-Port.md`) → the Swift migration (`docs/Swift-Migration.md`) → the three libraries in this entry. |
| 上下文：开放 PR（2026-11-12）：#25 本分支 → `claude/docs-todo-completion-xoef38`；#24 `fix/rive-loading-placeholder-background`（比本分支多 1 个提交）；#23 `docs/auto-pr-for-new-branches`（多 2 个，有冲突）；#20 `claude/docs-todo-completion-xoef38` → `master`（多 1 个）。不删除：`master`（默认分支）、`ci-screenshots`（CI 截图发布分支，`scripts/ci-publish-screenshots.sh` 写入）。无开放 PR 的旧分支：`ci/ios12-runtime`（4 个未合并提交，保留并报告）、`ci/github-actions`（已合并进 master）、`fix/rive-refresh-icon-background`（PR #22 已合并）。“继续以上未完成的任务”视为同意移植 CYLRefresh styles 的手绘样式（自定义绘制视图）。 | Context: open pull requests (2026-11-12): #25 this branch → `claude/docs-todo-completion-xoef38`; #24 `fix/rive-loading-placeholder-background` (1 commit ahead of this branch); #23 `docs/auto-pr-for-new-branches` (2 ahead, conflicting); #20 `claude/docs-todo-completion-xoef38` → `master` (1 ahead). Not deleted: `master` (default branch) and `ci-screenshots` (the CI screenshot branch written by `scripts/ci-publish-screenshots.sh`). Old branches without an open pull request: `ci/ios12-runtime` (4 unmerged commits, kept and reported), `ci/github-actions` (merged into master), `fix/rive-refresh-icon-background` (PR #22 merged). "Continue the unfinished tasks" is taken as approval to port CYLRefresh styles's hand-drawn styles (custom drawing views). |

## Android CYLRefreshLayout 对齐（iOS） / Matching Android's CYLRefreshLayout (iOS)

| 中文 | English |
| --- | --- |
| Android 的刷新内核来自 CYLRefreshLayout；iOS 按 [iOS-API-Map.md](iOS-API-Map.md)（Android → iOS 表，评分循环）补齐缺少的 API（2026-11-17，第一批）。均在 core（`CYLRefreshComponent` / `CYLRefreshHeader` / `UIScrollView+CYLRefresh` / `CYLRefreshConfig`），单元测试在 `Tests/CYLRefreshStylesAPITests.m`。在 Windows 上编写（没有 Xcode）；2026-11-17 在 Mac 上验证（macOS 27、Xcode 27.2）：单元测试 190 个、0 失败（含 `CYLRefreshStylesAPITests`），Example-Scenarios 在 iPhone 17 Pro 模拟器（iOS 26.4）上运行，Phoenix 尾部的上拉与加载见截图（`1d070cb`）。 | Android's refresh kernel comes from CYLRefreshLayout; iOS adds the APIs it lacked, following [iOS-API-Map.md](iOS-API-Map.md) (the Android → iOS table and its scoring loop), 2026-11-17, first batch. All are in the core (`CYLRefreshComponent` / `CYLRefreshHeader` / `UIScrollView+CYLRefresh` / `CYLRefreshConfig`), with unit tests in `Tests/CYLRefreshStylesAPITests.m`. Written on Windows with no Xcode; checked on a Mac on 2026-11-17 (macOS 27, Xcode 27.2): unit tests 190, 0 failures (`CYLRefreshStylesAPITests` included); Example-Scenarios runs on an iPhone 17 Pro simulator (iOS 26.4), the Phoenix footer's pull and load are in the screenshot (`1d070cb`).<br>![iOS, iPhone 17 Pro simulator, iOS 26.4, Xcode 27.2 / iOS SDK 27.2, commit 1d070cb, 2026-11-17 22:52 NZDT: the Phoenix footer page, the pull, the loaded rows](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/ios-cylrefresh-styles-phoenix-footer-iphone17pro-ios26.4-1d070cb.png) |
| `isAutoRefresh` 与钩子 `-autoRefreshDidChange:`：区分代码开始的刷新与拉动（`isAutoRefresh`、`onAutoRefresh`）。 | `isAutoRefresh` and the hook `-autoRefreshDidChange:`: tell a refresh started in code from a pull (`isAutoRefresh`, `onAutoRefresh`). |
| `-beginRefreshingAfterDelay:`、`-beginRefreshingAnimationOnly`、`-endRefreshingAfterDelay:success:`：延迟开始、只显示动画不回调、延迟结束（`autoRefresh(delayed)`、`autoRefreshAnimationOnly`、`finishRefresh(delayed, success)`，尾部同理）。 | `-beginRefreshingAfterDelay:`, `-beginRefreshingAnimationOnly`, `-endRefreshingAfterDelay:success:`: a delayed start, the animation without the callbacks, a delayed end (`autoRefresh(delayed)`, `autoRefreshAnimationOnly`, `finishRefresh(delayed, success)`, and the same for the footer). |
| `UIScrollView` 的 `-cyl_endRefreshingAfterDelay:success:noMoreData:` 与 `-cyl_endLoadingMoreAfterDelay:success:noMoreData:`：结束时一并设置“没有更多数据”。 | `UIScrollView`'s `-cyl_endRefreshingAfterDelay:success:noMoreData:` and `-cyl_endLoadingMoreAfterDelay:success:noMoreData:`: end and set "no more data" together. |
| `-addScrollObserver:`：外部监听拉动偏移（`OnMultiListener.onHeaderMoving` / `onFooterMoving`）。`canTriggerBlock`：自定义能否触发（`ScrollBoundaryDecider`）。`disablesContentWhileRefreshing`：刷新期间忽略内容触摸。 | `-addScrollObserver:`: observe the pull offset from outside (`OnMultiListener.onHeaderMoving` / `onFooterMoving`). `canTriggerBlock`: decide whether a pull may trigger (`ScrollBoundaryDecider`). `disablesContentWhileRefreshing`: ignore touches on the content while refreshing. |
| 二楼：`secondaryShouldOpenBlock`（打开前可拒绝，`OnTwoLevelListener`）与 `secondaryAnimationDuration`（`requestFloorDuration`）。 | Second floor: `secondaryShouldOpenBlock` (a veto before it opens, `OnTwoLevelListener`) and `secondaryAnimationDuration` (`requestFloorDuration`). |
| 全局默认：`CYLRefreshConfig` 的 `defaultHeaderCreator`、`defaultFooterCreator`（由 `-cyl_installDefaultRefreshControls` 安装）与 `defaultInitializer`。 | App-wide defaults: `CYLRefreshConfig`'s `defaultHeaderCreator`, `defaultFooterCreator` (installed by `-cyl_installDefaultRefreshControls`) and `defaultInitializer`. |
| 样式（第二批）：`CYLRefreshBallPulseFooter`（三个跳动小球的自动加载尾部，`normalColor` / `animatingColor`）；`CYLRefreshMaterialHeader` 的 `colorSchemeColors` 与 `progressSize`（`CYLRefreshMaterialSizeDefault` / `Large`）；`CYLRefreshWaveSwipeHeader` 的 `waveShadowRadius` / `waveShadowColor`。 | Styles (second batch): `CYLRefreshBallPulseFooter` (an auto footer with three pulsing balls, `normalColor` / `animatingColor`); `CYLRefreshMaterialHeader`'s `colorSchemeColors` and `progressSize` (`CYLRefreshMaterialSizeDefault` / `Large`); `CYLRefreshWaveSwipeHeader`'s `waveShadowRadius` / `waveShadowColor`. |
| 布局选项（第三批）：`dragRate`、`reboundAnimationOptions`、`insetStart`、`pinnedView`、`translationView`、`supportsHorizontalDrag` 与 `-didDragHorizontallyWithOffset:percent:`、`-openForAutoRefreshWithDuration:`（`autoOpen`）；刷新头 `clipsWhenBehind`；返回式尾部 `followsContentWhenNoMoreData`、`scrollsContentAfterLoading`；自动尾部 `loadsWhenContentNotFull`。Android → iOS 与 iOS → Android 两张表均为 100 / 100（2026-11-17）。 | Layout options (third batch): `dragRate`, `reboundAnimationOptions`, `insetStart`, `pinnedView`, `translationView`, `supportsHorizontalDrag` with `-didDragHorizontallyWithOffset:percent:`, `-openForAutoRefreshWithDuration:` (`autoOpen`); the header's `clipsWhenBehind`; the back footer's `followsContentWhenNoMoreData` and `scrollsContentAfterLoading`; the auto footer's `loadsWhenContentNotFull`. The Android → iOS and the iOS → Android tables are both 100 / 100 (2026-11-17). |

## CYLRefresh styles 对照表 / CYLRefresh styles comparison

| 中文 | English |
| --- | --- |
| 评分：**100/100**（56/56 行有对应 API，2026-11-12，`an earlier parity branch`；此前 77/100，`a30557c`）。每行是一组相关的公开 API（按 CYLRefresh styles 头文件 `UIRefreshComponent.h`、`UIRefreshHeader.h`、`UIRefreshFooter.h`、`UIRefreshClassics*.h` 及各样式头文件分组）；一行全部有对应才算对齐。手绘样式（最后 13 行）移植在 `CYLRefresh/Custom/Drawn/`，基类 `CYLRefreshDrawnHeader` 提供 CYLRefresh styles 的子类接口（`setUpComponent`、`onStatus:changed:`、`onScrollingWithOffset:percent:drag:` 等）。 | Score: **100/100** (56 of 56 rows have a counterpart, 2026-11-12, `an earlier parity branch`; 77/100 before, `a30557c`). Each row is one group of related public API (grouped by CYLRefresh styles's headers `UIRefreshComponent.h`, `UIRefreshHeader.h`, `UIRefreshFooter.h`, `UIRefreshClassics*.h` and the style headers); a row counts only when all of it has a counterpart. The hand-drawn styles (the last 13 rows) are ported in `CYLRefresh/Custom/Drawn/`; their base `CYLRefreshDrawnHeader` offers CYLRefresh styles's subclass API (`setUpComponent`, `onStatus:changed:`, `onScrollingWithOffset:percent:drag:` and the rest). |
| 我们多出的功能（对方没有）：trailer（左拉）、`autoHideRefresh`、`exclusiveWithOtherRefresh`、`noMoreDataDisplayDuration`、`autoTriggerTimes`、GIF / Lottie / PAG / Rive 图标动画、`setAnimationImages:`、七种语言本地化与语言切换、完成 / 失败的本地化文字、`isCollectionViewAnimationBug`、RTL 翻转、链式写法、`cyl_scrollDistance` / `cyl_scrollDirection`、`beginRefreshingWithCompletionBlock:` 等回调。 | Features we have that it lacks: the trailer (pull left), `autoHideRefresh`, `exclusiveWithOtherRefresh`, `noMoreDataDisplayDuration`, `autoTriggerTimes`, GIF / Lottie / PAG / Rive icon animations, `setAnimationImages:`, seven languages with a language switch, localized done / failed texts, `isCollectionViewAnimationBug`, RTL flipping, chaining, `cyl_scrollDistance` / `cyl_scrollDirection`, completion callbacks such as `beginRefreshingWithCompletionBlock:`. |

| CYLRefresh styles 公开 API / public API | CYLRefresh API | 对齐 / Aligned |
| --- | --- | --- |
| `UIScrollMode`（Move / Stretch / Front） | `CYLRefreshScrollMode`（Move / Stretch / Front） | ✅ |
| `width` / `height` | `cyl_w` / `cyl_h`（UIView+CYLExtension） | ✅ |
| `triggerRate` | `triggerRate`（刷新头、返回式尾、trailer / header, back footer, trailer） | ✅ |
| `finishDuration` | `finishDuration` | ✅ |
| `durationFast` / `durationNormal` | `fastAnimationDuration` / `slowAnimationDuration` | ✅ |
| `scrollMode` | `scrollMode` | ✅ |
| `colorAccent` / `colorPrimary` | `colorAccent` / `colorPrimary` | ✅ |
| `isAttached` / `isExpanded` | `isAttached` / `isExpanded` | ✅ |
| `dragOffset` / `dragPercent` | `dragOffset` / `pullingPercent` | ✅ |
| `expandHeight` | `expandHeight` | ✅ |
| `target` / `scrollView` | `refreshingTarget` / `scrollView` | ✅ |
| `setUpComponent` | `prepare` | ✅ |
| `addObservers:` / `removeObservers:` | `addObservers` / `removeObservers` | ✅ |
| `scrollView:attached:` / `scrollView:detached:` | `didAttachToScrollView:` / `willDetachFromScrollView:` | ✅ |
| `scrollView:didChange:contentOffset:` / `…contentInset:` | `scrollViewContentOffsetDidChange:` / `scrollViewContentInsetDidChange:` | ✅ |
| `scrollView:didScroll:percent:drag:` | `didScrollWithOffset:percent:dragging:` | ✅ |
| `adjustFrameWithHeight:inset:expand:offset:` | `placeSubviews` + `scrollMode` | ✅ |
| `finalyContentInsetsFrom:` | `scrollViewOriginalInset` | ✅ |
| `+attach:` / `+attach:target:action:` / `-attach:` | `+attach:` / `+attach:target:action:` / `-attach:` | ✅ |
| `-addTarget:action:`（UIControl） | `-addTarget:action:` / `-removeTarget:action:`（可多个 / several） | ✅ |
| `UIRefreshStatus`（7 种 / 7 cases） | `CYLRefreshPhase`（8 种 / 8 cases） | ✅ |
| `RefreshBlock` / `refreshBlock` | `CYLRefreshComponentHandler` / `refreshingHandler`（另有 / also `refreshingBlock`） | ✅ |
| `keyForLastRefreshTime` / `nameForLastRefreshTime` | `lastUpdatedTimeKey` / `lastUpdatedTimeText` | ✅ |
| `lastRefreshTime`（可写 / writable） | `lastUpdatedTime`（可写 / writable） | ✅ |
| `lastRefreshTimeFormatter` | `lastUpdatedTimeFormatter` | ✅ |
| `isRefreshing` / `status` / `textLastRefreshTime` | `isRefreshing` / `phase` / `lastUpdatedTimeString` | ✅ |
| `inStatus:…` | `isInPhases:…` / `isInAnyPhase:` | ✅ |
| `beginRefresh` / `finishRefresh` / `finishRefreshWithSuccess:` | `beginRefreshing` / `endRefreshing` / `endRefreshingWithSuccess:` | ✅ |
| `performRefreshEvent` | `executeRefreshingCallback` | ✅ |
| `onStartAnimationWhenRealeasing` / `…WhenRefreshing` / `onStatus:changed:` | `phaseDidChangeFrom:to:`（Releasing / Refreshing） | ✅ |
| `onScrollingWithOffset:percent:drag:` | `didScrollWithOffset:percent:dragging:` | ✅ |
| `onRefreshFinished:` / `onRefreshFinishing:` | `refreshDidFinishWithSuccess:` / `finishingDurationWithSuccess:` | ✅ |
| `UIFooterStatus`（8 种 / 8 cases） | `CYLRefreshPhase`（含 / with `NoMoreData`） | ✅ |
| `UIFooterBlock` / `loadMoreBlock` | `refreshingHandler` / `refreshingBlock` | ✅ |
| `isAutoLoadMore` | `CYLRefreshAutoFooter.automaticallyRefresh` | ✅ |
| `isLoading` / `isNoMoreData` / `status` / `inStatus:` | `isRefreshing` / `isNoMoreData` / `phase` / `isInPhases:` | ✅ |
| `finishLoadMore` / `…WithNoMoreData` / `…WithSuccess:` | `endRefreshing` / `endRefreshingWithNoMoreData` / `endRefreshingWithSuccess:` | ✅ |
| `performLoadMoreEvent` / `resetNoMoreData` | `executeRefreshingCallback` / `resetNoMoreData` | ✅ |
| `onStartAnimationWhenLoading` / `…WhenRealeasing` / `onStatus:changed:` | `phaseDidChangeFrom:to:` | ✅ |
| `onScrollingWithOffset:…` / `onLoadMoreFinished:` / `onLoadMoreFinishing:` | `didScrollWithOffset:…` / `refreshDidFinishWithSuccess:` / `finishingDurationWithSuccess:` | ✅ |
| `UIRefreshClassicsHeader`：`spaceOfTitleAndTime` / `spaceOfLoadingAndText` | `CYLRefreshNormalHeader`：`titleTimeSpacing` / `labelLeftInset` | ✅ |
| `UIRefreshClassicsHeader`：`labelTitle` / `labelLastTime` / `viewArrow` / `viewLoading` | `stateLabel` / `lastUpdatedTimeLabel` / `arrowView` / `loadingView` | ✅ |
| `UIRefreshClassicsFooter`：`spaceOfLoadingAndText` / `labelTitle` / `viewArrow` / `viewLoading` | `CYLRefreshBackNormalFooter`：`labelLeftInset` / `stateLabel` / `arrowView` / `loadingView` | ✅ |
| `UIRefreshBezierCircleHeader` | `CYLRefreshBezierCircleHeader` | ✅ |
| `UIRefreshBezierRadarHeader` | `CYLRefreshBezierRadarHeader` | ✅ |
| `UIRefreshDeliveryHeader` | `CYLRefreshDeliveryHeader` | ✅ |
| `UIRefreshDropBoxHeader` | `CYLRefreshDropBoxHeader` | ✅ |
| `UIRefreshFlyHeader`（含 / with `FlyView`、`MountainView`） | `CYLRefreshFlyHeader`（内部 / internal `CYLRefreshFlyView`、`CYLRefreshMountainView`） | ✅ |
| `UIRefreshGameBattleCityHeader` | `CYLRefreshGameBattleCityHeader` | ✅ |
| `UIRefreshGameHitBlockHeader` | `CYLRefreshGameHitBlockHeader` | ✅ |
| `UIRefreshMaterialHeader` | `CYLRefreshMaterialHeader` | ✅ |
| `UIRefreshOriginalHeader`（`enableAutoRefresh`） | `CYLRefreshOriginalHeader`（`enableAutoRefresh`） | ✅ |
| `UIRefreshPhoenixHeader` | `CYLRefreshPhoenixHeader` | ✅ |
| `UIRefreshStoreHouseHeader`（`lineWidth`、`enableReverseFlash`、`enableFadeAnimation`、`newWithString:…`、`initLinesWith…`） | `CYLRefreshStoreHouseHeader`（`lineWidth`、`enableReverseFlash`、`enableFadeAnimation`、`newWithString:…`、`initLinesWith…`；Swift：`init(string:…)`、`setLines(…)`） | ✅ |
| `UIRefreshTaurusHeader` | `CYLRefreshTaurusHeader` | ✅ |
| `UIRefreshWaveSwipeHeader` | `CYLRefreshWaveSwipeHeader` | ✅ |

## CYLRefresh styles 示例截图 / CYLRefresh styles demo screenshots

| 中文 | English |
| --- | --- |
| 运行平台：iOS。环境：macOS 27.3（26C5035r）、Xcode 27.2（27B5028f）、iOS SDK 27.2、iPhone 17 Pro 模拟器 iOS 27.2（24B5089g）。版本：分支 `an earlier parity branch`，截图基于 `b9420c8` 的工作区（<https://github.com/ChenYilong/CYLTableViewPlaceHolder/commit/b9420c8>，含本次修复）。时间：2026-11-12 16:50–18:15（NZDT）。页面：Example-Scenarios › 刷新 › CYLRefresh styles。截图方式：按住下拉（axe 连续按下事件）后截取下拉状态，或松手后截取刷新中状态；从左到右、从上到下（与示例列表顺序相同）：Delivery、Classics（刷新中）、DropBox、Phoenix、Taurus、BezierRadar、BezierCircle（刷新中）、StoreHouse（刷新中）、WaveSwipe、Original、Material、GameHitBlock（刷新中）、GameBattleCity（刷新中）、Fly、Classics 刷新尾（加载中）。 | Platform: iOS. Environment: macOS 27.3 (26C5035r), Xcode 27.2 (27B5028f), iOS SDK 27.2, iPhone 17 Pro simulator, iOS 27.2 (24B5089g). Version: branch `an earlier parity branch`, working tree on `b9420c8` (<https://github.com/ChenYilong/CYLTableViewPlaceHolder/commit/b9420c8>, with this round's fixes). Time: 2026-11-12 16:50–18:15 (NZDT). Page: Example-Scenarios › Refresh › CYLRefresh styles. Method: a held pull (repeated axe touch-down events) for the pull state, or right after the release for the refreshing state; left to right, top to bottom (the demo list's order): Delivery, Classics (refreshing), DropBox, Phoenix, Taurus, BezierRadar, BezierCircle (refreshing), StoreHouse (refreshing), WaveSwipe, Original, Material, GameHitBlock (refreshing), GameBattleCity (refreshing), Fly, the Classics footer (loading). |
| 已修复（2026-11-12）：三个样式此前在模拟器上不正确。①StoreHouse 比屏幕窄：CYLRefresh styles 原代码在进度为 0 时设置了 `self.transform`（整个刷新头按最后一条线段的偏移横移），应为 `line.transform`，已修正并注释；②Material、WaveSwipe 什么都不显示：这两个样式关闭了用户交互以让触摸穿透，而 CYLRefresh（与 MJRefresh 相同）在交互关闭时不再跟随滚动视图，`CYLRefreshDrawnHeader` 改为保持交互开启、用 `hitTest:` 让触摸穿透；③CYLRefresh styles 的 `colorPrimary` 只是绘制颜色，不是背景，`CYLRefreshDrawnHeader` 现在保持背景透明（否则纯色背景盖住绘制）。158 个测试通过（新增前置模式样式的显示与触摸穿透测试）。截图方式说明：主机负载很高时 `simctl` 截图会延迟数秒，因此用按住下拉截图。 | Fixed (2026-11-12): three styles were wrong on the simulator. (1) StoreHouse was narrower than the screen: CYLRefresh styles set `self.transform` at progress 0 (moving the whole header by the last segment's offset) where `line.transform` was meant; fixed, with a comment. (2) Material and WaveSwipe showed nothing: they turn user interaction off so touches pass through, and CYLRefresh (like MJRefresh) stops following the scroll view when it is off; `CYLRefreshDrawnHeader` now keeps it on and passes touches through in `hitTest:`. (3) CYLRefresh styles's `colorPrimary` is a drawing color, not a background; `CYLRefreshDrawnHeader` keeps the background clear (a solid background covered the drawing). 158 tests pass (new: front-mode styles show and pass touches through). Capture method: with the host heavily loaded, `simctl` screenshots lag by seconds, so the captures use held pulls. |

![CYLRefresh 样式示例：全部 14 个刷新头与经典刷新尾（iOS 27.2 模拟器） / CYLRefresh styles demo: all 14 headers and the classic footer (iOS 27.2 simulator)](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/cylrefresh-styles-ios.png)

| 中文 | English |
| --- | --- |
| 核对（2026-11-12，用户询问 Material 刷新后为何不消失）：不是缺陷。上图中 Material 的“刷新中”截图是在松手后 0.35 秒、2.5 秒的刷新期间拍的，Material 的圆圈按设计（与 Android SwipeRefreshLayout 相同）在刷新期间浮在列表顶部。刷新结束后圆圈消失，刷新头被 `autoHideRefresh` 隐藏：下图从上到下为打开页面的首次刷新结束后、手动下拉刷新结束后约 6–8 秒（iOS 27.2 模拟器）。`testFrontModeStylesDrawWhilePulled` 也断言刷新结束后刷新头被隐藏。 | Checked (2026-11-12, the user asked why Material does not go away after refreshing): not a defect. The Material "refreshing" shot above was taken 0.35 seconds after the release, during the 2.5-second refresh, and by design (as in Android's SwipeRefreshLayout) Material's circle floats over the top of the list while refreshing. When the refresh ends the circle goes away and `autoHideRefresh` hides the header: below, top to bottom, about 6–8 seconds after the opening refresh and after a manual pull (iOS 27.2 simulator). `testFrontModeStylesDrawWhilePulled` also asserts that the header hides after the refresh. |

![Material 刷新结束后：刷新头已隐藏 / Material after the refresh: the header is hidden](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/material-after-refresh-ios.png)

## flutter_easy_refresh 对照表 / flutter_easy_refresh comparison

| 中文 | English |
| --- | --- |
| 评分：**100/100**（48/48 行有对应 API；二楼一行拆成刷新头与刷新尾两行；阻尼、弹簧与嵌套滚动 3 行改判为不适用；此前 96（`3c4ec11`）、94（`a890e12`）、92（`d29c511`）、84（`af17600`）、82（`2ca3af5`）、72（`2ea8d2b`）、54（`08150a2`）；另有 7 行只属于 Flutter 或 UIKit 无对应概念，不计分；2026-11-12，`an earlier parity branch`，对照 flutter_easy_refresh `dcdbb81`）。每行是一组相关的公开 API（`EasyRefresh`、`EasyRefreshController`、`Indicator` 及其枚举、各类 Header / Footer、各样式、样式扩展包与 `easy_paging`）。对照表已全部对齐；剩下的是外部项目 issue（#752、#631）与 Swift 示例复刻。 | Score: **100/100** (48 of 48 rows have a counterpart; the second-floor row is split into header and footer; friction, springs and nested scrolling are now judged not applicable; before: 96 (`3c4ec11`), 94 (`a890e12`), 92 (`d29c511`), 84 (`af17600`), 82 (`2ca3af5`), 72 (`2ea8d2b`), 54 (`08150a2`); 7 rows belong to Flutter only or have no UIKit concept and are not scored; 4 more rows belong to Flutter only and are not scored; 2026-11-12, `an earlier parity branch`, against flutter_easy_refresh `dcdbb81`). Each row is one group of related public API (`EasyRefresh`, `EasyRefreshController`, `Indicator` and its enums, the Header / Footer kinds, the styles, the style packages and `easy_paging`). Every row has a counterpart; left: the source project's issues (#752, #631) and the Swift demo port. |

| flutter_easy_refresh 公开 API / public API | CYLRefresh API | 对齐 / Aligned |
| --- | --- | --- |
| `EasyRefresh(child:)`：包住滚动视图 / wraps the scroll view | `UIScrollView.cyl_header` / `cyl_footer` / `cyl_trailer`、`+attach:` | ✅ |
| `header` / `footer` | `cyl_header` / `cyl_footer` | ✅ |
| `onRefresh` / `onLoad`（返回 `IndicatorResult`） | `refreshingBlock` / `refreshingHandler` / target-action；结果用 `endRefreshingWithSuccess:` / `endRefreshingWithNoMoreData` | ✅ |
| `EasyRefreshController.callRefresh` / `callLoad` | `[header beginRefreshing]` / `[footer beginRefreshing]` | ✅ |
| `finishRefresh([result])` / `finishLoad([result])` | `endRefreshingWithSuccess:` / `endRefreshingWithNoMoreData` | ✅ |
| `resetHeader` / `resetFooter` | `endRefreshing` / `resetNoMoreData` | ✅ |
| `controlFinishRefresh` / `controlFinishLoad` | 总是由调用方结束 / always ended by the caller | ✅ |
| `headerState` / `footerState`（`IndicatorState`：mode、result、offset） | `phase`、`dragOffset`、`pullingPercent`、`lastRefreshSucceeded` | ✅ |
| `IndicatorResult`（none / success / fail / noMore） | `lastRefreshSucceeded` + `endRefreshingWithNoMoreData` / `isNoMoreData` | ✅ |
| `simultaneously` | `exclusiveWithOtherRefresh`（默认允许同时 / both allowed by default） | ✅ |
| `refreshOnStart` | 页面加载时调用 `beginRefreshing` / call `beginRefreshing` on load | ✅ |
| `scrollController` / `triggerAxis` | `scrollView`；纵向 header / footer，横向 `CYLRefreshTrailer` | ✅ |
| `triggerOffset` | `expandHeight` × `triggerRate` | ✅ |
| `processedDuration` | `finishDuration` | ✅ |
| `clamping`（内容不动，指示器浮在上面） | `CYLRefreshScrollModeFront` / `addsRefreshingInset = NO` | ✅ |
| `safeArea` | `ignoredScrollViewContentInsetTop`、UIKit `adjustedContentInset` | ✅ |
| `infiniteOffset`（自动加载） | `CYLRefreshAutoFooter.automaticallyRefresh` / `triggerAutomaticallyRefreshPercent` / `autoTriggerTimes` | ✅ |
| `BuilderHeader` / `BuilderFooter`（自定义外观） | 子类化 `CYLRefreshComponent` / `CYLRefreshDrawnHeader`；图标动画 `setIconAnimation…` | ✅ |
| `ClassicHeader` / `ClassicFooter` 的各状态文字（drag / armed / ready / processing / processed / noMore / failed） | `setTitle:forState:` + 完成 / 失败文字（`finishDuration`） | ✅ |
| `ClassicHeader` 的时间信息 `messageText` / `showMessage` | `lastUpdatedTimeLabel` / `lastUpdatedTimeText` / `lastUpdatedTimeFormatter` | ✅ |
| `BezierHeader` | `CYLRefreshBezierRadarHeader` | ✅ |
| `BezierCircleHeader` | `CYLRefreshBezierCircleHeader` | ✅ |
| `MaterialHeader` | `CYLRefreshMaterialHeader` | ✅ |
| `DeliveryHeader` | `CYLRefreshDeliveryHeader` | ✅ |
| `PhoenixHeader` | `CYLRefreshPhoenixHeader` | ✅ |
| `TaurusHeader` | `CYLRefreshTaurusHeader` | ✅ |
| `IndicatorMode`（inactive / drag / armed / ready / processing / processed / done） | `CYLRefreshPhase`（Idle / PullToRefresh / ReleaseToRefresh / Releasing / Refreshing / Finishing） | ✅ |
| 刷新头二楼：`openHeaderSecondary` / `closeHeaderSecondary`、`SecondaryHeader` / `SecondaryBuilderHeader`、`secondaryTriggerOffset` / `secondaryDimension` / `secondaryCloseTriggerOffset`、`IndicatorMode.secondary*` | `openSecondary` / `closeSecondary`、`secondaryView`、`secondaryTriggerOffset` / `secondaryDimension` / `secondaryCloseTriggerOffset`、`secondaryOpenedBlock` / `secondaryClosedBlock`、`CYLRefreshPhaseSecondaryArmed` / `SecondaryOpen` / `SecondaryClosing`；`secondaryVelocity` | ✅ |
| 刷新尾二楼：`openFooterSecondary` / `closeFooterSecondary`、`SecondaryBuilderFooter` | `CYLRefreshBackFooter`：`openSecondary` / `closeSecondary`、`secondaryView`、`secondaryTriggerOffset` / `secondaryDimension` / `secondaryCloseTriggerOffset`、`secondaryOpenedBlock` / `secondaryClosedBlock` | ✅ |
| `IndicatorTriggerMode`（anywhere / onEdge） | `CYLRefreshTriggerMode` / `triggerMode`（刷新头、返回式尾） | ✅ |
| `IndicatorPosition.behind`（指示器固定在内容后面） | `CYLRefreshScrollModeBehind` | ✅ |
| `triggerWhenReach` / `triggerWhenRelease` / `triggerWhenReleaseNoWait` | `triggersWhenReached`；松手即刷新是默认行为 / refreshing on release is the default | ✅ |
| `frictionFactor` / `horizontalFrictionFactor`（拖动阻尼） | 不适用：UIScrollView 的越界阻尼由系统决定，不能替换；限制拉动距离用 `maxPullDistance` / not applicable: UIScrollView's overscroll resistance is the system's and cannot be replaced; `maxPullDistance` limits the pull | 不适用 / N/A |
| `readySpringBuilder` / `horizontalReadySpringBuilder` / `springRebound`（弹簧回弹） | 不适用：回弹动画由 UIScrollView 自身完成；进入刷新位置的时长用 `fastAnimationDuration` / not applicable: UIScrollView runs its own rebound; `fastAnimationDuration` sets the move to the refreshing position | 不适用 / N/A |
| `maxOverOffset` / `hitOver` / `infiniteHitOver` | `maxPullDistance`（刷新头、返回式尾）；越过触发点继续拉动、无限加载重复触发是默认行为（`autoTriggerTimes`） / pulling past the trigger point and repeated infinite loading are the default (`autoTriggerTimes`) | ✅ |
| `hapticFeedback` | `hapticFeedback` | ✅ |
| `notifyWhenInvisible` | `notifiesWhenHidden` | ✅ |
| `listenable`（`IndicatorStateListenable`，外部监听状态） | `addPhaseObserver:` / `removePhaseObserver:`（另有子类钩子 / also the subclass hook `phaseDidChangeFrom:to:`） | ✅ |
| `ListenerHeader` / `ListenerFooter`（不可见、只监听） | 不绘制内容的 `CYLRefreshHeader` / `CYLRefreshBackFooter` + `addPhaseObserver:` / a drawing-free `CYLRefreshHeader` / `CYLRefreshBackFooter` with `addPhaseObserver:` | ✅ |
| `NotRefreshHeader` / `NotLoadFooter`（不刷新但保留回弹配置） | `refreshEnabled = NO` | ✅ |
| `OverrideHeader` / `OverrideFooter`（覆盖已有指示器的属性） | 直接修改控件实例的属性（UIKit 不需要包装类） / set the properties on the control instance (UIKit needs no wrapper) | ✅ |
| `refreshOnStartHeader`（首次刷新用另一个刷新头） | `-[UIScrollView cyl_beginRefreshingWithStartHeader:]` | ✅ |
| `callRefreshOverOffset` / `callLoadOverOffset`；`callRefresh(overOffset:duration:curve:force:)` 的参数 | `beginRefreshingWithDuration:overOffset:force:`（`curve` 用 UIKit 默认曲线 / `curve` uses UIKit's default curve） | ✅ |
| `canRefreshAfterNoMore` / `canLoadAfterNoMore` | 无更多数据时仍可下拉刷新（默认） / `loadsAfterNoMoreData` / refreshing is always allowed after no more data (default); `loadsAfterNoMoreData` | ✅ |
| `resetAfterRefresh`（刷新后自动重置无更多数据） | `resetsFooterAfterRefresh` | ✅ |
| `isNested` / `nestedOuterController` / `nestedInnerController`（嵌套滚动） | 不适用：UIKit 没有 NestedScrollView；嵌套的滚动视图把控件挂在需要的那个滚动视图上即可 / not applicable: UIKit has no NestedScrollView; attach the control to the scroll view that should refresh | 不适用 / N/A |
| `ClassicHeader` 的结果图标 `succeededIcon` / `failedIcon` / `noMoreIcon`、`pullIconBuilder`、`reverse`、`textBuilder` / `messageBuilder`、`spacing` / `iconDimension` | `succeededImage` / `failedImage`、经典刷新尾的 `noMoreDataImage`、`iconOnTrailingSide`、`iconSize`；`pullIconBuilder` → `arrowView.image`；`textBuilder` → `setTitle:forState:`；`messageBuilder` → `lastUpdatedTimeText`；`spacing` → `labelLeftInset` / the classic footers' `noMoreDataImage`, and the mappings listed | ✅ |
| `CupertinoHeader` / `CupertinoFooter` | `CYLRefreshCupertinoHeader` / `CYLRefreshCupertinoFooter` | ✅ |
| `BezierFooter` / `MaterialFooter` / `DeliveryFooter` / `PhoenixFooter` / `TaurusFooter` | `CYLRefreshBezierRadarFooter` / `CYLRefreshMaterialFooter` / `CYLRefreshDeliveryFooter` / `CYLRefreshPhoenixFooter` / `CYLRefreshTaurusFooter`（`CYLRefreshDrawnFooter` 内嵌对应的手绘刷新头并驱动它；任何手绘刷新头都可用 `initWithStyle:` 变成刷新尾 / `CYLRefreshDrawnFooter` hosts and drives the matching drawn header; `initWithStyle:` turns any drawn header into a footer） | ✅ |
| Rive 样式包 / Rive style packages：`easy_refresh_bow` / `bubbles` / `halloween` / `skating` / `space` / `squats` | 核心 `CYLRefreshRiveHeader` + `CYLRefreshRiveStyle`（状态机输入与线性动画两种驱动方式；刷新尾用 `CYLRefreshDrawnFooter(style:)`）；6 个 .riv 放在示例自己的 bundle（MIT / CC BY 4.0，来源、作者与 SHA-256 记录在 `NOTICE.animations`），示例 7 行（6 个刷新头 + Space 刷新尾），已在模拟器上目测（见下方截图） / the core `CYLRefreshRiveHeader` + `CYLRefreshRiveStyle` (state machine inputs or linear animations; footers through `CYLRefreshDrawnFooter(style:)`); the 6 .riv files in the example's own bundle (MIT / CC BY 4.0, sources, authors and SHA-256 in `NOTICE.animations`); 7 example rows (6 headers + the Space footer), checked on the simulator (screenshots below) | ✅ |
| `easy_paging`（`EasyPaging`：分页加载、空数据、错误状态） | `CYLRefreshPaging`：`items` / `count` / `page` / `total` / `totalPage`、`isEmpty` / `isNoMore`（先看 total，再看页数）、刷新替换 / 加载追加、只在成功后提交（失败重试同一页）、`resetsFooterAfterRefresh`、`start`（refreshOnStart）、`itemsDidChange`；空数据用本库的占位图 / empty data uses this library's placeholder | ✅ |
| `childBuilder`（把 physics 交给子组件） | 不适用：Flutter 组件树 / not applicable: Flutter widget tree | 不适用 / N/A |
| `fit` / `clipBehavior` | 不适用：Flutter 布局 / not applicable: Flutter layout | 不适用 / N/A |
| `scrollBehaviorBuilder` / `ERScrollBehavior` / `_ERScrollPhysics` | 不适用：UIKit 没有可替换的滚动物理 / not applicable: UIKit has no replaceable scroll physics | 不适用 / N/A |
| `HeaderLocator` / `FooterLocator`（`IndicatorPosition.locator`，放进 sliver） | 不适用：Flutter slivers / not applicable: Flutter slivers | 不适用 / N/A |

## flutter_easy_refresh to Flutter package (CYL API) / Flutter package score table

Task: `CrossPlatform/flutter_cylplaceholder` (planned), structured like CYLTabBarController's `flutter_cyltabbar`. The reference API is the CYLRefresh already ported to iOS Swift and Android (Kotlin names, lowerCamelCase; the iOS selector is named in column 2). flutter_easy_refresh (`dcdbb81`, MIT) is only the behavior reference: the package is a complete rewrite named `cyl_refresh` (no vendored copy, no adapter layer, no `EasyRefresh` names; owner decision 2026-11-23: more customization, simpler architecture), with the MIT attribution kept in `NOTICE`. Component objects are long-lived `ChangeNotifier`s that hold both configuration and state, like iOS and Android. Design by the advisor, 2026-11-23.

**Score** = rows whose column 3 is not `TODO` divided by all rows, times 100. All `TODO` is 0; no `TODO` is 100. A row may be `N/A: <reason>` only when the feature cannot exist in Flutter. Loop: (1) search existing code and match TODO rows; (2) score; (3) work TODO rows one by one and replace `TODO` with the implementation (file and symbol); (4) score again; repeat to 100. Sonnet writes the code.

**Current score: 75 / 100 (49 of 65 rows).** The package exists at `CrossPlatform/flutter_cylplaceholder` (updated 2026-11-23).

| flutter_easy_refresh feature | Description (iOS / Android reference) | Flutter API (this package) |
| --- | --- | --- |
| `EasyRefresh(child:)` | Wrap a scrollable; iOS `cyl_header` / `cyl_footer` / `cyl_trailer`, `+attach:` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh.dart` `CYLRefresh` (tests: `test/refresh_widget_test.dart`, header group) |
| `header` / `footer` | Attach a header and a footer component | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh.dart` `CYLRefresh.header` / `CYLRefresh.footer` (`test/refresh_widget_test.dart`, header and footer groups) |
| Component as a long-lived object | iOS / Android components hold config and state; Flutter `CYLRefreshComponent extends ChangeNotifier`, created in `initState`, disposed in `dispose` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent extends ChangeNotifier` (`test/refresh_component_test.dart`, component state group) |
| `onRefresh` / `onLoad` returning `IndicatorResult` | `refreshingHandler`; the caller always ends refreshing (`endRefreshing`) | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent.refreshingHandler` (`test/refresh_component_test.dart`) |
| `EasyRefreshController.callRefresh` / `callLoad` | `beginRefreshing()` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent.beginRefreshing` (`test/refresh_widget_test.dart`, beginRefreshing group) |
| `callRefresh(overOffset, duration, curve, force)` | `beginRefreshing(duration, overOffset, force)` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `beginRefreshing({duration, overOffset, force})` (`test/refresh_widget_test.dart`) |
| `callRefreshOverOffset` / `callLoadOverOffset` | Default over-offset of `beginRefreshing` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent.defaultOverOffset`, used by `beginRefreshing()` (`test/refresh_widget_test.dart`) |
| `finishRefresh([result])` / `finishLoad([result])` | `endRefreshing(success)`, `endRefreshingWithNoMoreData()` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `endRefreshing({success})`, `CYLRefreshFooter.endRefreshingWithNoMoreData` (`test/refresh_component_test.dart`, footer group) |
| `resetHeader` / `resetFooter` | `endRefreshing()` / `resetNoMoreData()` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `endRefreshing()`, `CYLRefreshFooter.resetNoMoreData` (`test/refresh_component_test.dart`) |
| `controlFinishRefresh` / `controlFinishLoad` | Always ended by the caller; documented, no switch | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` no switch: the component stays in `refreshing` until the caller's `endRefreshing` (`test/refresh_component_test.dart`, 'the caller always ends refreshing') |
| `headerState` / `footerState` (`IndicatorState`) | `phase`, `state`, `dragOffset`, `pullingPercent`, `lastRefreshSucceeded` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `phase`, `state`, `dragOffset`, `pullingPercent`, `lastRefreshSucceeded` (`test/refresh_component_test.dart`) |
| `IndicatorMode` | `CYLRefreshPhase` (idle, pullToRefresh, releaseToRefresh, releasing, refreshing, finishing) | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh_types.dart` `CYLRefreshPhase` (`test/refresh_component_test.dart`) |
| `IndicatorResult` (none, success, fail, noMore) | `lastRefreshSucceeded`, `isNoMoreData` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `lastRefreshSucceeded`, `CYLRefreshFooter.isNoMoreData` (`test/refresh_component_test.dart`) |
| `simultaneously` | `exclusiveWithOtherRefresh` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `exclusiveWithOtherRefresh`; `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh.dart` `CYLRefresh.exclusiveWithOtherRefresh` (`test/refresh_widget_test.dart`, exclusive test) |
| `refreshOnStart` | `CYLRefresh(refreshOnStart:)` / call `beginRefreshing` after the first frame | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh.dart` `CYLRefresh.refreshOnStart` (`test/refresh_widget_test.dart`) |
| `refreshOnStartHeader` | iOS `cyl_beginRefreshingWithStartHeader:`; a header used only for the first refresh | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh.dart` `CYLRefresh.refreshOnStartHeader` (`test/refresh_widget_test.dart`) |
| `scrollController` / `triggerAxis` | Pass-through `scrollController`; vertical header / footer, horizontal `CYLRefreshTrailer` | TODO |
| `triggerOffset` | `expandHeight` times `triggerRate` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent.triggerOffset` = `expandHeight * triggerRate` (`test/refresh_component_test.dart`) |
| `processedDuration` | `finishDuration` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent.finishDuration` (`test/refresh_component_test.dart`) |
| `clamping` | `scrollMode = front`; indicator floats over the content | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh_types.dart` `CYLRefreshScrollMode.front` (`test/refresh_widget_test.dart`, scroll modes group) |
| `IndicatorPosition.behind` | `scrollMode = behind` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh_types.dart` `CYLRefreshScrollMode.behind` (`test/refresh_widget_test.dart`) |
| `IndicatorPosition.locator`, `HeaderLocator` / `FooterLocator` | Place an indicator inside a sliver list; Flutter-only, kept | TODO |
| `safeArea` | Respect the safe area / `ignoredScrollViewContentInsetTop` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh.dart` `CYLRefresh.safeArea` (`test/refresh_widget_test.dart`) |
| `infiniteOffset` | `CYLRefreshAutoFooter`: `automaticallyRefresh`, `triggerAutomaticallyRefreshPercent`, `autoTriggerTimes` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshAutoFooter` (`automaticallyRefresh`, `triggerAutomaticallyRefreshPercent`, `autoTriggerTimes`; `test/refresh_widget_test.dart`, auto footer group) |
| `IndicatorTriggerMode` (anywhere, onEdge) | `triggerMode` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent.triggerMode` (`test/refresh_component_test.dart`) |
| `triggerWhenReach` / `triggerWhenRelease` / `triggerWhenReleaseNoWait` | `triggersWhenReached`; refreshing on release is the default | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent.triggersWhenReached` (`test/refresh_component_test.dart`) |
| `frictionFactor` / `horizontalFrictionFactor` | Optional `CYLRefresh` parameters, same names (Flutter-only, kept) | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/physics.dart` `CYLRefreshPhysics` via `CYLRefresh.frictionFactor` / `horizontalFrictionFactor` (`test/refresh_widget_test.dart`) |
| `readySpringBuilder` / `horizontalReadySpringBuilder` / `springRebound` | Optional `CYLRefresh` parameters, same names (Flutter-only, kept) | TODO |
| `maxOverOffset` / `hitOver` / `infiniteHitOver` | `maxPullDistance`; `autoTriggerTimes` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/physics.dart` `CYLRefreshPhysics.maxHeaderPull` / `maxFooterPull` from `maxPullDistance`; `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `autoTriggerTimes` (`test/refresh_widget_test.dart`) |
| `hapticFeedback` | `hapticFeedback` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent.hapticFeedback` (`test/refresh_component_test.dart`) |
| `notifyWhenInvisible` | `notifiesWhenHidden` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent.notifiesWhenHidden` (default false in Flutter, to avoid a rebuild per scroll update; `test/refresh_component_test.dart`) |
| `listenable` (`IndicatorStateListenable`) | `addPhaseObserver` / `removePhaseObserver` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `addPhaseObserver` / `removePhaseObserver` (`test/refresh_component_test.dart`) |
| `ListenerHeader` / `ListenerFooter` | Drawing-free header / footer plus `addPhaseObserver` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshListenerHeader` / `CYLRefreshListenerFooter` (`test/refresh_styles_test.dart`) |
| `NotRefreshHeader` / `NotLoadFooter` | `refreshEnabled = false` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent.refreshEnabled = false` (`test/refresh_component_test.dart`) |
| `OverrideHeader` / `OverrideFooter` | Set properties on the component instance; no wrapper class | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` properties set on the instance, no wrapper class (`test/refresh_component_test.dart`) |
| `canRefreshAfterNoMore` / `canLoadAfterNoMore` | `loadsAfterNoMoreData` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshFooter.loadsAfterNoMoreData` (`test/refresh_component_test.dart`) |
| `resetAfterRefresh` | `resetsFooterAfterRefresh` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshHeader.resetsFooterAfterRefresh`, `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/paging.dart` `CYLRefreshPaging.resetsFooterAfterRefresh` (`test/refresh_widget_test.dart`, `test/refresh_paging_test.dart`) |
| `isNested` / `nestedOuterController` / `nestedInnerController` | Optional `CYLRefresh` parameters, same names (Flutter-only, kept) | TODO |
| `childBuilder` | Optional `CYLRefresh` parameter (Flutter-only, kept) | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh.dart` `CYLRefresh.childBuilder` (`test/refresh_widget_test.dart`) |
| `fit` / `clipBehavior` | Optional `CYLRefresh` parameters (Flutter-only, kept) | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh.dart` `CYLRefresh.fit` / `clipBehavior` (`test/refresh_widget_test.dart`) |
| `scrollBehaviorBuilder`, `ERScrollBehavior` | Optional `CYLRefresh` parameter (Flutter-only, kept) | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh.dart` `CYLRefresh.scrollBehaviorBuilder`, `CYLRefreshPhysics` (`test/refresh_widget_test.dart`) |
| `ClassicHeader` / `ClassicFooter` | `CYLRefreshClassicHeader` / `CYLRefreshClassicFooter` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/styles.dart` `CYLRefreshClassicHeader` / `CYLRefreshClassicFooter` / `CYLRefreshClassicAutoFooter` (`test/refresh_styles_test.dart`) |
| Classic per-state texts (drag, armed, ready, processing, processed, noMore, failed) | `setTitle(text, state)` plus done and failed texts | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/styles.dart` `CYLRefreshClassicStyle.setTitle(text, state)` / `titleForState` with `CYLRefreshTitleState` (`test/refresh_styles_test.dart`) |
| Classic `messageText` / `showMessage` | `lastUpdatedTimeText`, `lastUpdatedTimeFormatter` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/styles.dart` `CYLRefreshClassicHeader.lastUpdatedTimeText` / `lastUpdatedTimeFormatter` / `showsLastUpdatedTime` (`test/refresh_styles_test.dart`) |
| Classic icons (`succeededIcon`, `failedIcon`, `noMoreIcon`, `pullIconBuilder`, `reverse`, `iconDimension`, `spacing`, `textBuilder`, `messageBuilder`) | `succeededImage`, `failedImage`, `noMoreDataImage`, `iconOnTrailingSide`, `iconSize`, builders | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/styles.dart` `succeededImage`, `failedImage`, `noMoreDataImage`, `iconOnTrailingSide`, `iconSize`, `iconSpacing`, `pullIconBuilder`, `textBuilder`, `messageBuilder` (`test/refresh_styles_test.dart`) |
| `BuilderHeader` / `BuilderFooter` | Subclass `CYLRefreshComponent` or pass a `builder` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart` `CYLRefreshComponent.builder` / overridable `buildIndicator` (`test/refresh_widget_test.dart` uses `builder`) |
| `CupertinoHeader` / `CupertinoFooter` | `CYLRefreshCupertinoHeader` / `CYLRefreshCupertinoFooter` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/styles.dart` `CYLRefreshCupertinoHeader` / `CYLRefreshCupertinoFooter` (`test/refresh_styles_test.dart`) |
| `BezierHeader` / `BezierFooter` | `CYLRefreshBezierRadarHeader` / `CYLRefreshBezierRadarFooter` | TODO |
| `BezierCircleHeader` | `CYLRefreshBezierCircleHeader` | TODO |
| `MaterialHeader` / `MaterialFooter` | `CYLRefreshMaterialHeader` / `CYLRefreshMaterialFooter` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/styles.dart` `CYLRefreshMaterialHeader` / `CYLRefreshMaterialFooter` (`test/refresh_styles_test.dart`) |
| `DeliveryHeader` / `DeliveryFooter` | `CYLRefreshDeliveryHeader` / `CYLRefreshDeliveryFooter` | TODO |
| `PhoenixHeader` / `PhoenixFooter` | `CYLRefreshPhoenixHeader` / `CYLRefreshPhoenixFooter` | TODO |
| `TaurusHeader` / `TaurusFooter` | `CYLRefreshTaurusHeader` / `CYLRefreshTaurusFooter` | TODO |
| Header second floor (`openHeaderSecondary`, `closeHeaderSecondary`, `SecondaryHeader`, trigger / dimension fields) | `openSecondary`, `closeSecondary`, `secondaryView`, `secondaryTriggerOffset`, `secondaryDimension`, `secondaryCloseTriggerOffset` | TODO |
| Footer second floor (`openFooterSecondary`, `closeFooterSecondary`, `SecondaryBuilderFooter`) | `CYLRefreshBackFooter`: same secondary API, `secondaryOpenedBlock` / `secondaryClosedBlock` | TODO |
| Rive style packages (`easy_refresh_bow`, `bubbles`, `halloween`, `skating`, `space`, `squats`) | `CYLRefreshRiveHeader(style: CYLRefreshRiveStyle)`; footer through `CYLRefreshDrawnFooter(style:)` | TODO |
| `easy_paging` (`EasyPaging`) | `CYLRefreshPaging<T>`: `items`, `page`, `total`, `isEmpty`, `isNoMore`, `start`, `itemsDidChange` | `CrossPlatform/flutter_cylplaceholder/lib/src/refresh/paging.dart` `CYLRefreshPaging<T>` (`test/refresh_paging_test.dart`) |
| Example pages (49 Dart files in `example/lib`) | Ported pages run in `example/` with the iOS / Android demo's names and data | TODO |
| Placeholder: `CYLPlaceholderView` | Error / empty placeholder widget, same item API as iOS / Android | `CrossPlatform/flutter_cylplaceholder/lib/src/placeholder/cyl_placeholder_view.dart` `CYLPlaceholderView` (`test/placeholder_view_test.dart`) |
| Placeholder: `CYLPlaceholderComponent` and stack | Components, `restartAnimation()`, `animationLoops`, `animationSpeed` | TODO |
| Placeholder: HUD and status bar | `CYLPlaceholderHUD` equivalent | TODO |
| Placeholder animations | Depend on `flutter_cyltabbar`'s `CYLAnimationView`; no duplicate engine | `CYLPlaceholderItem` (`lib/src/cyl_placeholder_item.dart`, 2026-11-23, written statically, not built) re-exports upstream's `CYLAnimationView` and `CYLAnimationController`; names `animationSpeed`, `animationLoops`, `animationRestartToken`, `controller.restart()`; also `CrossPlatform/flutter_cylplaceholder/lib/src/placeholder/cyl_placeholder_view.dart` `CYLPlaceholderView(animationFile:)` builds the same `CYLAnimationView` (`test/placeholder_view_test.dart`) |
| Refresh + error-placeholder example | Example page: pull to refresh, a failed load shows the placeholder, retry refreshes | `CrossPlatform/flutter_cylplaceholder/example/lib/error_placeholder_page.dart` (first load fails, `CYLPlaceholderView` shown, tap retries), `refresh_page.dart`, `paging_page.dart`; run on iOS 27.2 simulator (screenshots below) |
| Example screenshots in `docs/` | Original pixels, labeled per `docs/instructions/testing.md` | `docs/assets/flutter-ios27.2-iphone18pro-cylplaceholder-error-placeholder-0356b56-20261123-sheet.png` and `...-refresh-0356b56-20261123-sheet.png` (originals next to them; `scripts/check_screenshots.py` passes) |
| Unit and widget tests | One test per API group above, `flutter test` green | TODO |

## React Native package score table (react-native-cylplaceholder)

Task: `CrossPlatform/react-native-cylplaceholder`, interface aligned with `flutter_cylplaceholder` (same names, phases, defaults and callback order; the iOS / Android CYLRefresh is the reference). Columns 1 and 2 are copied from the Flutter table above; column 3 is the React Native API, `TODO` until it exists. Score = rows whose column 3 is not `TODO` (an `N/A: <reason>` row counts) divided by all rows, times 100. Claimed 2026-11-23 by session cyltableviewplaceholder-0a (no other session was reachable); the Flutter session owns the Flutter table.

Design (advisor, 2026-11-23): two layers. Pure TypeScript with no React import (types as `as const` objects, `CYLRefreshComponent` and its Header / Footer / AutoFooter / BackFooter subclasses, `CYLRefreshPaging`), long-lived objects holding configuration and state, with a small subscribe / notify base in place of `ChangeNotifier`, tested with `node --test --experimental-strip-types`. React layer: a `useSyncExternalStore` hook, `<CYLRefresh>` with a render-prop child that receives the scroll props, the Classic / Cupertino / Material indicators and `CYLPlaceholderView`. No native code. The pull-down header on Android has no negative overscroll offset and no `contentInset` in `ScrollView`, so the header is driven by a `PanResponder` at the top (JavaScript only, behaves differently from iOS bounce); the limitation stays a `TODO` in the header rows until it is checked on a device.

**Current score: 49 / 100 (32 of 65 rows are not TODO).** The pure TypeScript layer (types, components, paging) exists with 17 `node --test` tests and a clean `tsc`; the React layer (`CYLRefresh`, indicators, `CYLPlaceholderView`) is still TODO.

| flutter_easy_refresh feature | Description (iOS / Android reference) | React Native API (this package) |
| --- | --- | --- |
| `EasyRefresh(child:)` | Wrap a scrollable; iOS `cyl_header` / `cyl_footer` / `cyl_trailer`, `+attach:` | TODO |
| `header` / `footer` | Attach a header and a footer component | TODO |
| Component as a long-lived object | iOS / Android components hold config and state; Flutter `CYLRefreshComponent extends ChangeNotifier`, created in `initState`, disposed in `dispose` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `CYLRefreshComponent extends CYLRefreshNotifier` (subscribe / notify base, `version` snapshot for `useSyncExternalStore`) (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `onRefresh` / `onLoad` returning `IndicatorResult` | `refreshingHandler`; the caller always ends refreshing (`endRefreshing`) | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `refreshingHandler` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `EasyRefreshController.callRefresh` / `callLoad` | `beginRefreshing()` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `beginRefreshing()` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`, footer tests) |
| `callRefresh(overOffset, duration, curve, force)` | `beginRefreshing(duration, overOffset, force)` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `beginRefreshing({duration, overOffset, force})`, durations in milliseconds (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `callRefreshOverOffset` / `callLoadOverOffset` | Default over-offset of `beginRefreshing` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `defaultOverOffset` |
| `finishRefresh([result])` / `finishLoad([result])` | `endRefreshing(success)`, `endRefreshingWithNoMoreData()` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `endRefreshing(success)`, `CYLRefreshFooter.endRefreshingWithNoMoreData()` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `resetHeader` / `resetFooter` | `endRefreshing()` / `resetNoMoreData()` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `endRefreshing()`, `CYLRefreshFooter.resetNoMoreData()` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `controlFinishRefresh` / `controlFinishLoad` | Always ended by the caller; documented, no switch | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` no switch: the component stays in `refreshing` until the caller ends it (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`, 'the caller always ends refreshing') |
| `headerState` / `footerState` (`IndicatorState`) | `phase`, `state`, `dragOffset`, `pullingPercent`, `lastRefreshSucceeded` | TODO |
| `IndicatorMode` | `CYLRefreshPhase` (idle, pullToRefresh, releaseToRefresh, releasing, refreshing, finishing) | `CrossPlatform/react-native-cylplaceholder/src/refresh/refreshTypes.ts` `CYLRefreshPhase` (constant object plus union type) (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `IndicatorResult` (none, success, fail, noMore) | `lastRefreshSucceeded`, `isNoMoreData` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `lastRefreshSucceeded`, `isNoMoreData` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `simultaneously` | `exclusiveWithOtherRefresh` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `exclusiveWithOtherRefresh` and the `CYLRefreshHost.isOtherRefreshing` hook (the view side is TODO with `CYLRefresh`) |
| `refreshOnStart` | `CYLRefresh(refreshOnStart:)` / call `beginRefreshing` after the first frame | TODO |
| `refreshOnStartHeader` | iOS `cyl_beginRefreshingWithStartHeader:`; a header used only for the first refresh | TODO |
| `scrollController` / `triggerAxis` | Pass-through `scrollController`; vertical header / footer, horizontal `CYLRefreshTrailer` | TODO |
| `triggerOffset` | `expandHeight` times `triggerRate` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `triggerOffset` = `expandHeight * triggerRate` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `processedDuration` | `finishDuration` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `finishDuration` in milliseconds (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `clamping` | `scrollMode = front`; indicator floats over the content | TODO |
| `IndicatorPosition.behind` | `scrollMode = behind` | TODO |
| `IndicatorPosition.locator`, `HeaderLocator` / `FooterLocator` | Place an indicator inside a sliver list; Flutter-only, kept | N/A: Flutter-only API (sliver locators, scroll physics objects, nested controllers, `ScrollBehavior`, `Clip`, `childBuilder`); React Native passes `ScrollView` / `FlatList` props straight through the child render prop |
| `safeArea` | Respect the safe area / `ignoredScrollViewContentInsetTop` | TODO |
| `infiniteOffset` | `CYLRefreshAutoFooter`: `automaticallyRefresh`, `triggerAutomaticallyRefreshPercent`, `autoTriggerTimes` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `CYLRefreshAutoFooter` (`automaticallyRefresh`, `triggerAutomaticallyRefreshPercent`, `autoTriggerTimes`, `handleDistanceToEnd`); the scroll hookup is TODO with `CYLRefresh` |
| `IndicatorTriggerMode` (anywhere, onEdge) | `triggerMode` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `triggerMode` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `triggerWhenReach` / `triggerWhenRelease` / `triggerWhenReleaseNoWait` | `triggersWhenReached`; refreshing on release is the default | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `triggersWhenReached` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `frictionFactor` / `horizontalFrictionFactor` | Optional `CYLRefresh` parameters, same names (Flutter-only, kept) | N/A: Flutter-only API (sliver locators, scroll physics objects, nested controllers, `ScrollBehavior`, `Clip`, `childBuilder`); React Native passes `ScrollView` / `FlatList` props straight through the child render prop |
| `readySpringBuilder` / `horizontalReadySpringBuilder` / `springRebound` | Optional `CYLRefresh` parameters, same names (Flutter-only, kept) | N/A: Flutter-only API (sliver locators, scroll physics objects, nested controllers, `ScrollBehavior`, `Clip`, `childBuilder`); React Native passes `ScrollView` / `FlatList` props straight through the child render prop |
| `maxOverOffset` / `hitOver` / `infiniteHitOver` | `maxPullDistance`; `autoTriggerTimes` | TODO |
| `hapticFeedback` | `hapticFeedback` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `hapticFeedback` through `CYLRefreshComponent.hapticImpact` (the React layer sets it) (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `notifyWhenInvisible` | `notifiesWhenHidden` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `notifiesWhenHidden` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `listenable` (`IndicatorStateListenable`) | `addPhaseObserver` / `removePhaseObserver` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `addPhaseObserver` / `removePhaseObserver`, `subscribe` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `ListenerHeader` / `ListenerFooter` | Drawing-free header / footer plus `addPhaseObserver` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `CYLRefreshListenerHeader` / `CYLRefreshListenerFooter` |
| `NotRefreshHeader` / `NotLoadFooter` | `refreshEnabled = false` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `refreshEnabled = false` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `OverrideHeader` / `OverrideFooter` | Set properties on the component instance; no wrapper class | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` properties set on the instance, no wrapper class (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `canRefreshAfterNoMore` / `canLoadAfterNoMore` | `loadsAfterNoMoreData` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `CYLRefreshFooter.loadsAfterNoMoreData` (`CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts`) |
| `resetAfterRefresh` | `resetsFooterAfterRefresh` | `CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts` `CYLRefreshHeader.resetsFooterAfterRefresh`, `CrossPlatform/react-native-cylplaceholder/src/refresh/paging.ts` `CYLRefreshPaging.resetsFooterAfterRefresh` (`CrossPlatform/react-native-cylplaceholder/test/refresh_paging.test.ts`) |
| `isNested` / `nestedOuterController` / `nestedInnerController` | Optional `CYLRefresh` parameters, same names (Flutter-only, kept) | N/A: Flutter-only API (sliver locators, scroll physics objects, nested controllers, `ScrollBehavior`, `Clip`, `childBuilder`); React Native passes `ScrollView` / `FlatList` props straight through the child render prop |
| `childBuilder` | Optional `CYLRefresh` parameter (Flutter-only, kept) | N/A: Flutter-only API (sliver locators, scroll physics objects, nested controllers, `ScrollBehavior`, `Clip`, `childBuilder`); React Native passes `ScrollView` / `FlatList` props straight through the child render prop |
| `fit` / `clipBehavior` | Optional `CYLRefresh` parameters (Flutter-only, kept) | N/A: Flutter-only API (sliver locators, scroll physics objects, nested controllers, `ScrollBehavior`, `Clip`, `childBuilder`); React Native passes `ScrollView` / `FlatList` props straight through the child render prop |
| `scrollBehaviorBuilder`, `ERScrollBehavior` | Optional `CYLRefresh` parameter (Flutter-only, kept) | N/A: Flutter-only API (sliver locators, scroll physics objects, nested controllers, `ScrollBehavior`, `Clip`, `childBuilder`); React Native passes `ScrollView` / `FlatList` props straight through the child render prop |
| `ClassicHeader` / `ClassicFooter` | `CYLRefreshClassicHeader` / `CYLRefreshClassicFooter` | TODO |
| Classic per-state texts (drag, armed, ready, processing, processed, noMore, failed) | `setTitle(text, state)` plus done and failed texts | TODO |
| Classic `messageText` / `showMessage` | `lastUpdatedTimeText`, `lastUpdatedTimeFormatter` | TODO |
| Classic icons (`succeededIcon`, `failedIcon`, `noMoreIcon`, `pullIconBuilder`, `reverse`, `iconDimension`, `spacing`, `textBuilder`, `messageBuilder`) | `succeededImage`, `failedImage`, `noMoreDataImage`, `iconOnTrailingSide`, `iconSize`, builders | TODO |
| `BuilderHeader` / `BuilderFooter` | Subclass `CYLRefreshComponent` or pass a `builder` | TODO |
| `CupertinoHeader` / `CupertinoFooter` | `CYLRefreshCupertinoHeader` / `CYLRefreshCupertinoFooter` | TODO |
| `BezierHeader` / `BezierFooter` | `CYLRefreshBezierRadarHeader` / `CYLRefreshBezierRadarFooter` | TODO |
| `BezierCircleHeader` | `CYLRefreshBezierCircleHeader` | TODO |
| `MaterialHeader` / `MaterialFooter` | `CYLRefreshMaterialHeader` / `CYLRefreshMaterialFooter` | TODO |
| `DeliveryHeader` / `DeliveryFooter` | `CYLRefreshDeliveryHeader` / `CYLRefreshDeliveryFooter` | TODO |
| `PhoenixHeader` / `PhoenixFooter` | `CYLRefreshPhoenixHeader` / `CYLRefreshPhoenixFooter` | TODO |
| `TaurusHeader` / `TaurusFooter` | `CYLRefreshTaurusHeader` / `CYLRefreshTaurusFooter` | TODO |
| Header second floor (`openHeaderSecondary`, `closeHeaderSecondary`, `SecondaryHeader`, trigger / dimension fields) | `openSecondary`, `closeSecondary`, `secondaryView`, `secondaryTriggerOffset`, `secondaryDimension`, `secondaryCloseTriggerOffset` | TODO |
| Footer second floor (`openFooterSecondary`, `closeFooterSecondary`, `SecondaryBuilderFooter`) | `CYLRefreshBackFooter`: same secondary API, `secondaryOpenedBlock` / `secondaryClosedBlock` | TODO |
| Rive style packages (`easy_refresh_bow`, `bubbles`, `halloween`, `skating`, `space`, `squats`) | `CYLRefreshRiveHeader(style: CYLRefreshRiveStyle)`; footer through `CYLRefreshDrawnFooter(style:)` | TODO |
| `easy_paging` (`EasyPaging`) | `CYLRefreshPaging<T>`: `items`, `page`, `total`, `isEmpty`, `isNoMore`, `start`, `itemsDidChange` | `CrossPlatform/react-native-cylplaceholder/src/refresh/paging.ts` `CYLRefreshPaging<T>` (`CrossPlatform/react-native-cylplaceholder/test/refresh_paging.test.ts`) |
| Example pages (49 Dart files in `example/lib`) | Ported pages run in `example/` with the iOS / Android demo's names and data | TODO |
| Placeholder: `CYLPlaceholderView` | Error / empty placeholder widget, same item API as iOS / Android | TODO |
| Placeholder: `CYLPlaceholderComponent` and stack | Components, `restartAnimation()`, `animationLoops`, `animationSpeed` | TODO |
| Placeholder: HUD and status bar | `CYLPlaceholderHUD` equivalent | TODO |
| Placeholder animations | Depend on `flutter_cyltabbar`'s `CYLAnimationView`; no duplicate engine | TODO |
| Refresh + error-placeholder example | Example page: pull to refresh, a failed load shows the placeholder, retry refreshes | TODO |
| Example screenshots in `docs/` | Original pixels, labeled per `docs/instructions/testing.md` | TODO |
| Unit and widget tests | One test per API group above, `flutter test` green | TODO |

## Flutter example screenshots

Flutter 3.47.9 debug build of `CrossPlatform/flutter_cylplaceholder/example` on the iOS 27.2 simulator (iPhone 18 Pro), Xcode 27.2, macOS 27.3, commit `0356b56`, 2026-11-23. The Error placeholder page (a failed load shows `CYLPlaceholderView`, a tap retries) and the Refresh page (pull down, pull up, load, no more data). Originals are next to the sheets in `docs/assets/`.

![Flutter Error placeholder page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/flutter-ios27.2-iphone18pro-cylplaceholder-error-placeholder-0356b56-20261123-sheet.png)

![Flutter Refresh page](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/flutter-ios27.2-iphone18pro-cylplaceholder-refresh-0356b56-20261123-sheet.png)

## flutter_easy_refresh 示例复刻 / flutter_easy_refresh demo port

| 中文 | English |
| --- | --- |
| flutter_easy_refresh 的 `example/lib/page`（`dcdbb81`）移植到 Example-Scenarios（Swift）：样式页并入已有的 CYLRefresh 样式区，其余页面在“刷新 › flutter_easy_refresh 示例”，由 `CYLEasyRefreshDemoViewController` 按方法名实现，示例只传数据、选项与点击，控件都来自核心。 | flutter_easy_refresh's `example/lib/page` (`dcdbb81`) ported to Example-Scenarios (Swift): the style pages joined the existing CYLRefresh styles section; the other pages are under "Refresh › flutter_easy_refresh samples", implemented by `CYLEasyRefreshDemoViewController` per method name; the example passes only data, options and taps, and every control comes from the core. |

| 原页面 / Page | 内容 / Content | 本项目 / Here | 状态 / Status |
| --- | --- | --- | --- |
| `style/classical_page` | 经典样式 / classic | CYLRefresh 样式 › Classics、Classics footer | ✅ |
| `style/material_page` | Material | CYLRefresh 样式 › Material、Material footer | ✅ |
| `style/bezier_page` | Bezier | CYLRefresh 样式 › BezierRadar、BezierRadar footer | ✅ |
| `style/bezier_circle_page` | BezierCircle | CYLRefresh 样式 › BezierCircle | ✅ |
| `style/delivery_page / phoenix_page / taurus_page` | Delivery / Phoenix / Taurus | CYLRefresh 样式 › 对应刷新头与刷新尾 / the matching headers and footers | ✅ |
| `style/bow_page … squats_page（6 页 / 6 pages）` | Rive 样式 / Rive styles | CYLRefresh 样式 › Rive · …（6 个刷新头 + Space 刷新尾） | ✅ |
| `style/cupertino_page` | Cupertino | flutter_easy_refresh 示例 › Cupertino 样式 / Cupertino style | ✅ |
| `sample/secondary_page` | 二楼 / second floor | flutter_easy_refresh 示例 › 二楼 / Second floor | ✅ |
| `sample/trigger_mode_page` | 触发模式 / trigger mode | flutter_easy_refresh 示例 › 触发模式 / Trigger mode。在 App 中验证：刷新头设为只从边缘触发后，从列表中间开始一路拉过顶部不刷新（次数保持 4），从顶部边缘开始的下拉会刷新 / checked in the app: with the header set to the edge only, a drag that starts mid-list and goes past the top does not refresh (the count stays 4); a drag from the top edge does | ✅ |
| `sample/refresh_on_start_page` | 首次刷新专用刷新头 / start header | flutter_easy_refresh 示例 › 启动时刷新 / Refresh on start。修复：用 `attach:target:action:`（`addTarget:action:`）设置回调时，起始刷新头没有复制这类回调，于是一直刷新、常规刷新头无法换回；现在一并复制（`testStartHeaderInPushedTableViewController`） / fixed: callbacks set with `attach:target:action:` (`addTarget:action:`) were not copied to the start header, so it never ended and the regular header never came back; they are copied now | ✅ |
| `sample/paging_page` | easy_paging | flutter_easy_refresh 示例 › 分页 / Paging（`CYLRefreshPaging`） | ✅ |
| `sample/listener_header_page` | 监听式刷新头 / listener header | flutter_easy_refresh 示例 › 监听式刷新头 / Listener header | ✅ |
| `sample/chat_page` | 聊天：顶部加载更早消息 / chat: earlier messages at the top | flutter_easy_refresh 示例 › 聊天 / Chat | ✅ |
| `sample/user_profile_page` | 指示器在内容后面 / indicator behind the content | flutter_easy_refresh 示例 › 个人主页 / User profile（`CYLRefreshScrollModeBehind`） | ✅ |
| `sample/theme_switch_page` | 切换主题 / theme switch | CYLRefresh 样式页的主题行 / the theme rows of the CYLRefresh styles pages | ✅ |
| `sample/carousel_page / page_view_page / tab_bar_view_page` | 横向翻页里的刷新 / refresh inside horizontal pages | 不适用：每页是独立的 UIScrollView，各自挂控件即可；横向拉动用已有的 `CYLRefreshTrailer`（示例 42） / not applicable: each page is its own UIScrollView with its own controls; horizontal pulls use the existing `CYLRefreshTrailer` (example 42) | 不适用 / N/A |
| `sample/nested_scroll_view / easy_refresh_nested_page / nested_secondary_page` | 嵌套滚动 / nested scrolling | 不适用：UIKit 没有 NestedScrollView（对照表同一行） / not applicable: UIKit has no NestedScrollView (same row in the table) | 不适用 / N/A |
| `sample/center_refresh_page` | 空列表居中显示指示器 / indicator centred in an empty list | 不适用：空列表由本库的占位图显示 / not applicable: this library's placeholder shows empty lists | 不适用 / N/A |
| `sample/test_page、more/*` | 开发测试页、关于 / 赞助 / 主题等 App 页面 / developer test page and the app's about, support and theme pages | 不移植：不是刷新功能 / not ported: not refresh features | 不适用 / N/A |

## flutter_easy_refresh 示例截图 / flutter_easy_refresh demo screenshots

| 中文 | English |
| --- | --- |
| 示例 App 实拍（2026-11-13 02:11–04:47，NZDT；iOS 27.2 模拟器 iPhone 17 Pro，24B5089g；macOS 27.3、Xcode 27.2、iOS SDK 27.2；分支 `an earlier parity branch`，基于 `7e9a9ef` 及本次修复）：从上到下依次为 Cupertino 样式、二楼（右：二楼打开，刷新头文字不再盖在上面）、触发模式（左：从边缘下拉后刷新次数 2；右：只从边缘触发时，从列表中间拉过顶部，次数保持 4）、启动时刷新（第一次用 Cupertino 刷新头，之后的下拉换回经典刷新头）、分页、监听式刷新头（列表上方的进度条）、聊天（在顶部加载更早的消息）、个人主页（刷新头在内容后面）。左列为手指按住下拉，右列为松手后（触发模式除外）。原图未缩小，只裁剪到上半屏。 | Example app captures (2026-11-13 02:11–04:47, NZDT; iOS 27.2 simulator, iPhone 17 Pro, 24B5089g; macOS 27.3, Xcode 27.2, iOS SDK 27.2; branch `an earlier parity branch`, on `7e9a9ef` with this change's fixes): top to bottom Cupertino style, second floor (right: open, the header's text no longer over it), trigger mode (left: refresh count 2 after pulls from the edge; right: edge only, a drag from mid-list past the top leaves it at 4), refresh on start (the first refresh uses the Cupertino header, later pulls the classic one), paging, listener header (the bar above the list), chat (earlier messages loaded at the top), user profile (the header behind the content). Left, finger down while pulling; right, after the release (trigger mode aside). Originals, not downscaled, cropped to the top of the screen. |

![flutter_easy_refresh 示例的 8 个页面 / The 8 flutter_easy_refresh demo pages](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/easyrefresh-demo-ios.png)

## flutter_easy_refresh 刷新尾截图 / flutter_easy_refresh footer screenshots

| 中文 | English |
| --- | --- |
| 5 个手绘刷新尾的渲染（2026-11-12 23:05，NZDT）：左列为上拉到展开高度的 80%（手指按住），右列为加载中；从上到下依次为 BezierRadar、Material、Delivery、Phoenix、Taurus。由 `testDrawnFooterSnapshots` 在 iOS 27.2 模拟器（iPhone 17 Pro，24B5089g；macOS 27.3、Xcode 27.2、iOS SDK 27.2）上把窗口图层渲染成 PNG，基于 `a890e12` 的工作区（含本次的 `CYLRefreshDrawnFooter`），原图未缩小，只裁剪了列表底部。机器负载过高（load average 约 700），通过 UI 点击进入示例页截图不稳定，所以用测试渲染；示例页（刷新 › CYLRefresh 样式 › 各 footer 行）使用同一套控件。 | The 5 drawn footers rendered (2026-11-12 23:05, NZDT): left, pulled up to 80 % of the open height (finger down); right, loading; top to bottom BezierRadar, Material, Delivery, Phoenix, Taurus. `testDrawnFooterSnapshots` renders the window's layer to PNG on the iOS 27.2 simulator (iPhone 17 Pro, 24B5089g; macOS 27.3, Xcode 27.2, iOS SDK 27.2), on the `a890e12` working tree with this change's `CYLRefreshDrawnFooter`; originals, not downscaled, cropped to the bottom of the list. The machine was overloaded (load average about 700) and driving the example app through taps was unreliable, so the test renders them; the example page (Refresh › CYLRefresh styles › the footer rows) uses the same controls. |

![5 个手绘刷新尾：上拉与加载中 / The 5 drawn footers: pulled and loading](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/easyrefresh-drawn-footers-ios.png)

| 中文 | English |
| --- | --- |
| 示例 App 实拍（2026-11-12 23:40–23:55，NZDT；同一模拟器与环境；分支 `an earlier parity branch`，基于 `3c4ec11`）：刷新 › CYLRefresh 样式 › 各 footer 页面，手指按住上拉约 600 点时的截图，从上到下依次为 BezierRadar、Material、Delivery、Phoenix、Taurus，五个页面的导航标题都已核对。通过无障碍标签点击（`axe tap --label`）进入页面。加载中的样子以上面的测试渲染为准：机器负载过高，每张模拟器截图要数秒，松手后的 2.5 秒加载在截图前就已结束（只有 Material 拍到了加载中，与渲染一致）。 | Example app captures (2026-11-12 23:40–23:55, NZDT; same simulator and environment; branch `an earlier parity branch`, on `3c4ec11`): Refresh › CYLRefresh styles › each footer page, with the finger down after an upward pull of about 600 points; top to bottom BezierRadar, Material, Delivery, Phoenix, Taurus, each page's navigation title checked. Pages were opened by tapping accessibility labels (`axe tap --label`). For the loading look, the test renders above are the evidence: the machine was overloaded, each simulator screenshot took seconds, and the 2.5-second load after the release ended before the screenshot (only Material was caught loading, matching the render). |

![示例 App 中 5 个手绘刷新尾的上拉 / The 5 drawn footers pulled in the example app](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/easyrefresh-drawn-footers-app-ios.png)

## flutter_easy_refresh Rive 样式截图 / flutter_easy_refresh Rive style screenshots

| 中文 | English |
| --- | --- |
| 示例 App 实拍（2026-11-13 01:00–01:12，NZDT；iOS 27.2 模拟器 iPhone 17 Pro，24B5089g；macOS 27.3、Xcode 27.2、iOS SDK 27.2；分支 `an earlier parity branch`，基于 `f38ce49`）：刷新 › CYLRefresh 样式 › Rive 各行。左列为手指按住下拉时，右列为松手后加载中；从上到下依次为 Bow、Bubbles、Halloween、Skating、Space、Squats，最后一行是 Space 刷新尾（上拉）。每张都核对了导航标题；通过无障碍标签点击进入页面。原图未缩小，只裁剪到刷新区域。 | Example app captures (2026-11-13 01:00–01:12, NZDT; iOS 27.2 simulator, iPhone 17 Pro, 24B5089g; macOS 27.3, Xcode 27.2, iOS SDK 27.2; branch `an earlier parity branch`, on `f38ce49`): Refresh › CYLRefresh styles › the Rive rows. Left, finger down while pulling; right, loading after the release; top to bottom Bow, Bubbles, Halloween, Skating, Space, Squats, and last the Space footer (pulled up). Each navigation title was checked; pages were opened by tapping accessibility labels. Originals, not downscaled, cropped to the refresh area. |

![flutter_easy_refresh 的 6 个 Rive 样式与 Space 刷新尾 / flutter_easy_refresh's 6 Rive styles and the Space footer](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/easyrefresh-rive-styles-ios.png)

## 外部项目的 open PR 与 issue / Open pull requests and issues of the source projects

| 中文 | English |
| --- | --- |
| 规则见 `instructions.md` 的 “Translating or porting another project”（2026-11-12）：移植前后合并来源项目的 open PR，并把 open issue 列成表格、在本项目中修复、逐个打分到 100；未开始翻译时 issue 达到 60 分即可开始。查询时间：2026-11-12。 | The rule is "Translating or porting another project" in `instructions.md` (2026-11-12): bring in the source's open pull requests before or after porting, list its open issues, fix them here and rescore after each until 100; a translation not yet started may start at 60. Checked on 2026-11-12. |
| CYLRefresh styles：0 个 open PR，0 个 open issue，**100/100**。 | CYLRefresh styles: 0 open pull requests, 0 open issues, **100/100**. |
| flutter_easy_refresh：0 个 open PR；4 个 open issue，**100/100**（2 个不适用；#631 已用测试验证；#752 设计上可用，未用真实触控板验证；此前 50/100）。 | flutter_easy_refresh: 0 open pull requests; 4 open issues, **100/100** (2 do not apply; #631 verified by a test; #752 works by design, not tried with a real trackpad; 50/100 before). |
| SVPullToRefresh（43 个 open PR、103 个 open issue）、CYLRefreshLayout（5 个、337 个）、android-Ultra-Pull-To-Refresh（23 个、151 个）：在各自任务开始时建表（按任务顺序排在后面）。 | SVPullToRefresh (43 open pull requests, 103 open issues), CYLRefreshLayout (5, 337) and android-Ultra-Pull-To-Refresh (23, 151): tables when their tasks start (later in the task order). |

| flutter_easy_refresh issue | 描述 / Description | 状态 / Status |
| --- | --- | --- |
| <https://github.com/xuelongqy/flutter_easy_refresh/issues/752> | macOS 上双指滚动在列表中可用，在 EasyRefresh 中不可用。本项目对应：iPad 触控板 / 鼠标与 Mac（Designed for iPad / Catalyst）上的间接指针滚动能否触发刷新与加载。 / Two-finger scrolling works in a list but not in EasyRefresh on macOS. Counterpart here: whether indirect-pointer scrolling (iPad trackpad / mouse, Mac "Designed for iPad" / Catalyst) triggers refresh and loading. | 已处理（设计上可用，未用真实触控板验证） / Handled (works by design, not tried with a real trackpad)：UIKit 把触控板双指滚动交给滚动视图自己的 pan 手势，`isDragging` 为 YES、有越界回弹，与手指拖动走同一条路径，刷新头、返回式尾与自动加载尾都由现有拖动测试覆盖；模拟器自动化（axe）不能发送滚动事件，所以没有用真实触控板试过 / UIKit routes two-finger trackpad scrolling through the scroll view's own pan gesture (`isDragging` YES, rubber-banding), the same path as a finger drag, which the existing drag tests cover for the header, back footer and auto footer; simulator automation (axe) cannot send scroll events, so a real trackpad was not tried |
| <https://github.com/xuelongqy/flutter_easy_refresh/issues/631> | Web 上鼠标滚轮不能触发加载更多，只能拖拽。本项目对应：滚轮 / 触控板滚动到底部时自动加载尾是否触发（自动加载尾按偏移触发、不要求拖动，预计可用，待验证）。 / On the web a mouse wheel does not trigger load more, only a drag does. Counterpart here: whether the auto footer triggers when a wheel or trackpad scrolls to the end (it triggers on the offset without requiring a drag, so it should work; to verify). | ✅ 已验证（`testAutoFooterLoadsWhenWheelReachesBottom`，`afb5735` 之后的提交） / Verified (`testAutoFooterLoadsWhenWheelReachesBottom`, in the commit after `afb5735`)：滚轮只移动偏移、不拖动也不越界；自动加载尾按偏移触发，到底部即加载。返回式尾与下拉刷新头需要越界再松手，滚轮做不到（与系统 `UIRefreshControl` 相同），用鼠标的页面应使用自动加载尾 / a wheel only moves the offset, with no drag and no overscroll; the auto footer triggers on the offset and loads at the bottom. The back footer and the pull-down header need an overscroll and a release, which a wheel cannot give (as with the system `UIRefreshControl`), so pages used with a mouse should use the auto footer |
| <https://github.com/xuelongqy/flutter_easy_refresh/issues/145> | 置顶说明：如何提一条有用的 issue（英文）。 / Pinned note: how to write a useful issue (English). | 不适用（不是缺陷） / Does not apply (not a defect) |
| <https://github.com/xuelongqy/flutter_easy_refresh/issues/144> | 置顶说明：如何提一条有用的 issue（中文）。 / Pinned note: how to write a useful issue (Chinese). | 不适用（不是缺陷） / Does not apply (not a defect) |
