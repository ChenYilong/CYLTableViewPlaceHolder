# Swift Package Manager 支持评估 / Swift Package Manager support assessment

<!-- bound-classes: none -->

<!-- docs-navigation:start -->

| 中文 | English |
| --- | --- |
| [现状](#现状--what-exists) | [What exists](#现状--what-exists) |
| [缺口，按影响从大到小](#缺口按影响从大到小--gaps-biggest-first) | [Gaps, biggest first](#缺口按影响从大到小--gaps-biggest-first) |
| [评分标准（100 分，60 分及格；2026-12-02 定，之后不因结果改动）](#评分标准100-分60-分及格2026-12-02-定之后不因结果改动--scoring-rubric-100-points-60-to-pass-set-2026-12-02-not-changed-after-seeing-results) | [Scoring rubric (100 points, 60 to pass; set 2026-12-02, not changed after seeing results)](#评分标准100-分60-分及格2026-12-02-定之后不因结果改动--scoring-rubric-100-points-60-to-pass-set-2026-12-02-not-changed-after-seeing-results) |
| [验收标准](#验收标准--acceptance-criteria) | [Acceptance criteria](#验收标准--acceptance-criteria) |
| [给 Sonnet 的计划（按顺序，不需要维护者）](#给-sonnet-的计划按顺序不需要维护者--plan-for-sonnet-in-order-no-owner-needed) | [Plan for Sonnet (in order, no owner needed)](#给-sonnet-的计划按顺序不需要维护者--plan-for-sonnet-in-order-no-owner-needed) |
| [步骤 7 结果：`from:` 不可用（2026-12-02 实测）](#步骤-7-结果from-不可用2026-12-02-实测--step-7-result-from-does-not-work-measured-2026-12-02) | [Step 7 result: `from:` does not work (measured 2026-12-02)](#步骤-7-结果from-不可用2026-12-02-实测--step-7-result-from-does-not-work-measured-2026-12-02) |
| [依赖引用 git grep 结果（2026-12-03，主人要求每个项目都写）](#依赖引用-git-grep-结果2026-12-03主人要求每个项目都写--dependency-reference-grep-2026-12-03-owner-rule-every-project-writes-it) | [Dependency reference grep (2026-12-03, owner rule: every project writes it)](#依赖引用-git-grep-结果2026-12-03主人要求每个项目都写--dependency-reference-grep-2026-12-03-owner-rule-every-project-writes-it) |
| [需要维护者的决定（推荐在前，与待定的 `master` 问题合并）](#需要维护者的决定推荐在前与待定的-master-问题合并--decisions-for-the-owner-recommendation-first-merged-with-the-pending-master-question) | [Decisions for the owner (recommendation first, merged with the pending `master` question)](#需要维护者的决定推荐在前与待定的-master-问题合并--decisions-for-the-owner-recommendation-first-merged-with-the-pending-master-question) |

<!-- docs-navigation:end -->

本文档评估本仓库（CYLTableViewPlaceHolder）的 Swift Package Manager（SwiftPM）支持，对照 CYLTabBarController 的 [Swift package slimming](https://github.com/ChenYilong/CYLTabBarController/blob/feat/harmony-animated-item-engines/docs/Swift-Package-Slimming.md) 与 [Swift package: on-demand engines](https://github.com/ChenYilong/CYLTabBarController/blob/feat/harmony-animated-item-engines/docs/Swift-Package-On-Demand-Engines.md)（2026-12-02 读取，分支 `feat/harmony-animated-item-engines`），给出评分标准、验收标准和给 Sonnet 执行的计划。 / This document assesses SwiftPM support for this repository (CYLTableViewPlaceHolder) against CYLTabBarController's [Swift package slimming](https://github.com/ChenYilong/CYLTabBarController/blob/feat/harmony-animated-item-engines/docs/Swift-Package-Slimming.md) and [Swift package: on-demand engines](https://github.com/ChenYilong/CYLTabBarController/blob/feat/harmony-animated-item-engines/docs/Swift-Package-On-Demand-Engines.md) (read 2026-12-02, branch `feat/harmony-animated-item-engines`), and gives the scoring rubric, the acceptance criteria and a plan for Sonnet to execute.

**状态（2026-12-02，分支 `feat/spm-core`，PR #43）：约 21 / 100。** 窄任务“SPM 示例能构建、运行并显示占位图”已完成（95 / 100，见 Task-Log）；对 SwiftPM 与 CocoaPods 对等的目标还很远。数字是按下面的证据重新推导的，不是估计值的照抄。 / **Status (2026-12-02, branch `feat/spm-core`, PR #43): about 21 / 100.** The narrow task "the SPM example builds, runs and shows the placeholder" is done (95 / 100, see Task-Log); the goal of SwiftPM on par with CocoaPods is far off. The numbers are re-derived from the evidence below, not copied from estimates.

## 现状 / What exists

| 中文 | English |
| --- | --- |
| 根目录 `Package.swift`（tools 5.9，iOS 15）：C target `CYLTableViewPlaceHolderObjC`（转发头、`@_cdecl` 桥）+ Swift target `CYLTableViewPlaceHolder`（`.copy` 整个 `CYLTableViewPlaceHolder.bundle`，`.lproj` 留在 bundle 内）。 | Root `Package.swift` (tools 5.9, iOS 15): C target `CYLTableViewPlaceHolderObjC` (forwarding headers, `@_cdecl` bridges) plus Swift target `CYLTableViewPlaceHolder` (the whole `CYLTableViewPlaceHolder.bundle` copied with `.copy`, `.lproj` kept inside). |
| 依赖 CYLTabBarController 产品 `CYLAnimatedItem`、`CYLBadge`、`CYLUtilsKit`，pin 在 revision `09e923ae`（主仓库 URL）。不依赖 `CYLTabBarController` 产品。 | Depends on the CYLTabBarController products `CYLAnimatedItem`, `CYLBadge` and `CYLUtilsKit`, pinned by revision `09e923ae` (main repository URL). Not on the `CYLTabBarController` product. |
| Swift target 定义 `CYL_ANIMATION_ENGINE_AVAILABLE`，与上游 `CYLAnimatedItem` target 相同；缺它时有引擎的占位图会同时隐藏图片和动画（已修，`70976e4e`）。 | The Swift target defines `CYL_ANIMATION_ENGINE_AVAILABLE`, as upstream's `CYLAnimatedItem` target does; without it a placeholder with an engine linked hid both its image and its animation (fixed, `70976e4e`). |
| 测试：`CYLTableViewPlaceHolderTests`（bundle 语言、占位图图片或动画可见且有文字，**不带** tab bar 产品）、`CYLTableViewPlaceHolderObjCTests`（可变参数分类）；Example-SwiftUI 经 SPM 构建，UI 测试 5/5。 | Tests: `CYLTableViewPlaceHolderTests` (bundle languages, a visible image or animation and text, **without** the tab bar product), `CYLTableViewPlaceHolderObjCTests` (the variadic categories); Example-SwiftUI builds through SPM, UI tests 5/5. |
| SPM 下 ObjC 的 `-isInPhases:`、`-inStatus:` 是 `NSObject` 分类（C target 不能扩展 Swift 类）。 | Under SPM the Objective-C `-isInPhases:` and `-inStatus:` are an `NSObject` category (a C target cannot extend Swift classes). |

## 缺口，按影响从大到小 / Gaps, biggest first

| 中文 | English |
| --- | --- |
| 1. **下载体积。** SwiftPM 用 `git clone --mirror`，会取 `refs/pull/*` 和未改写的 `master`，所以消费者仍下载旧截图。就算 `master` 强推，已关闭 PR 的引用仍保留旧对象，GitHub 不清理非敏感数据（上游文档）。对 SPM 只有“瘦源码镜像”能解决本仓库的份额。`master` 强推仍有意义（普通 clone、CocoaPods、PR 可合并），但它不解决 SPM 体积。 | 1. **Download size.** SwiftPM runs `git clone --mirror`, which fetches `refs/pull/*` and the unrewritten `master`, so a consumer still downloads the old screenshots. Even after a `master` force push, closed-PR references keep the old objects, and GitHub does not purge data that is not sensitive (upstream document). For SPM only a thin source mirror fixes this repository's share. The `master` force push still matters (plain clones, CocoaPods, pull requests that can merge) but does not fix SPM size. |
| 2. **上游身份。** 本包依赖主仓库 URL 的 `09e923ae`，那里 Lottie 无条件；每个消费者都下载 291 MB 主仓库、lottie-spm 和 CYLDeallocBlockExecutor，尽管本包不链接 Lottie。上游评分行 4e 要求一个 URL、一个 revision。办法：镜像 `CYLTabBarController-Swift` 的 `b091e8bd`（带 trait）；移动 pin 是维护者的决定。 | 2. **Upstream identity.** This package depends on the main repository URL at `09e923ae`, where Lottie is unconditional; every consumer downloads the 291 MB main repository, lottie-spm and CYLDeallocBlockExecutor although this package links no Lottie. Upstream rubric row 4e wants one URL and one revision. The fix is the `CYLTabBarController-Swift` mirror at `b091e8bd` (with traits); moving a pin is the owner's decision. |
| 3. **按版本号依赖。** 推测 SwiftPM 拒绝对“自己 pin revision 的包”用 `from:`（“required using a stable-version but depends on an unstable-version package”）。未验证；若成立，SemVer tag 是维护者对两个仓库的决定，否则只能文档说明 branch / revision 用法。 | 3. **Version-based consumers.** SwiftPM probably rejects `from:` on a package that itself pins a revision ("required using a stable-version but depends on an unstable-version package"). Not verified; if it holds, SemVer tags are the owner's decision for both repositories, otherwise only branch or revision use is documented. |
| 4. **引擎。** 没有 trait；Lottie 只在 app 同时链接 tab bar 产品时播放；Rive 刷新被排除，PAG、SVGA 缺失。对等需要转发上游的 trait（SE-0450 条件依赖 trait，写法以 6.1 的 PackageDescription 为准）。该行受上游限制，上游自己引擎项 6 / 40。 | 4. **Engines.** No traits; Lottie plays only when the app also links the tab bar product; Rive refresh is excluded, PAG and SVGA are absent. Parity means forwarding upstream's traits (SE-0450 conditional dependency traits; spelling per the 6.1 PackageDescription). This row is gated by upstream, which scores 6 / 40 on engines. |
| 5. **覆盖。** 包测试不在 CI；“带 tab bar 产品”的回归不是常驻测试；refresh、HUD、状态视图、网络监测在 SPM 下没有运行时测试；没有 ObjC Xcode app、API 面检查、generic iOS 或 Release 构建；#43 的 CI 没看；pod lib lint、Carthage、Framework 没跑。 | 5. **Coverage.** Package tests are not in CI; the "with the tab bar product" regression is not a permanent test; refresh, HUD, status view and network monitor have no runtime test under SPM; no Objective-C Xcode app, API-surface check, generic iOS or Release build; #43's CI was not read; pod lib lint, Carthage and Framework were not run. |

## 评分标准（100 分，60 分及格；2026-12-02 定，之后不因结果改动） / Scoring rubric (100 points, 60 to pass; set 2026-12-02, not changed after seeing results)

测量规则照搬上游：冷缓存（新 clone 目录、新 cache 目录、无 `Package.resolved`，不清共享 SwiftPM 缓存）；`repositories/`、`artifacts/`、`checkouts/`、cache 分别 `du -sk`；最终数字来自远程 URL 的消费者；一行只在命令和输出都写进文档后才得分。 / Measurement rules copied from upstream: cold cache (a new clone folder, a new cache folder, no `Package.resolved`, the shared SwiftPM cache not cleared); `du -sk` of `repositories/`, `artifacts/`, `checkouts/` and the cache separately; final numbers from a consumer of a remote URL; a row scores only when its command and output are in the document.

| # | 项目 / Criterion | 分 / Pts | 通过条件 / Pass condition | 现分 / Now |
| --- | --- | --: | --- | --: |
| 1 | **核心对等 / Core parity** | 25 | 模拟器与 generic iOS、Debug 与 Release 都构建；资源、本地化、隐私清单；图标在“带与不带 tab bar 产品”两种配置下可见；refresh、HUD、状态视图、网络监测有运行时测试；目录里每个场景有可见图标和真实文字（不是 key）；ObjC API 经脚本核对。 / Simulator and generic iOS, Debug and Release build; resources, localization, privacy manifest; icon visible with and without the tab bar product; runtime tests for refresh, HUD, status view and network monitor; every catalog scenario shows a visible icon and real text (not a key); the ObjC API checked by a script. | 13 |
| 2 | **引擎 / Engines**（对应 podspec 每个子库 / per podspec subspec） | 20 | 关：不下载、不链接；开：能播放；核心的 `CYL_ANIMATION_ENGINE_AVAILABLE` 在每个 trait 组合下与上游 `CYLAnimatedItem` 一致。 / Off: not fetched, not linked; on: plays; the core's `CYL_ANIMATION_ENGINE_AVAILABLE` equals upstream `CYLAnimatedItem`'s in every trait cell. | 2 |
| 3 | **下载体积 / Download** | 20 | 本仓库冷启动份额；经镜像的上游；`traits: []` 不取 Lottie；与 CYLSearchViewController 共用一个身份和一个 CYLDeallocBlockExecutor revision。 / This repository's cold share; upstream through the mirror; `traits: []` fetches no Lottie; one identity and one CYLDeallocBlockExecutor revision with CYLSearchViewController. | 0 |
| 4 | **消费者 / Consumers** | 15 | SwiftUI 本地路径、远程冷启动、`from:`、ObjC Xcode app、tab bar + 占位图 + CYLSearchViewController 在同一依赖图。 / SwiftUI local path, remote cold, `from:`, an Objective-C Xcode app, tab bar plus placeholder plus CYLSearchViewController in one graph. | 3 |
| 5 | **无回归、CI、文档 / No regression, CI, documents** | 20 | CocoaPods 的 pod lib lint、Carthage、Framework、“Demo .”仍绿；SPM 的 CI 任务含两个测试 target；文档里的数字带条件，已测与未测分开。 / CocoaPods pod lib lint, Carthage, Framework and "Demo ." stay green; an SPM CI job with both test targets; documented numbers carry their conditions, measured and untested apart. | 3 |
| | **合计 / Total** | 100 | | **21** |

没有决定 D1（下面）时，上限大约是 50 分后段：第 2 行引擎和第 3 行体积被上游和主仓库身份卡住。 / Without decision D1 (below) the ceiling is roughly the high 50s: row 2 (engines) and row 3 (size) are held up by upstream and by the main repository's identity.

## 验收标准 / Acceptance criteria

| 中文 | English |
| --- | --- |
| 60（及格）：第 1 行满分；第 4 行的 SwiftUI 本地路径、远程冷启动和 ObjC Xcode app 三项；第 5 行的 SPM CI 任务；第 3 行写出本仓库冷启动份额的实测数字。 | 60 (pass): row 1 in full; in row 4 the SwiftUI local path, the remote cold consumer and the Objective-C Xcode app; the SPM CI job of row 5; the measured cold share of this repository in row 3. |
| 100：上面全部，加上经镜像的上游身份（D1）、trait 转发、`from:` 的结论、CocoaPods 四个任务本机绿、#43 的 CI 全绿。 | 100: all of the above plus the upstream identity through the mirror (D1), trait forwarding, the conclusion on `from:`, the four CocoaPods jobs green locally, #43's CI fully green. |
| **不变量：** 核心的 `CYL_ANIMATION_ENGINE_AVAILABLE` 必须在每个 trait 组合下等于上游 `CYLAnimatedItem` 的值。上游把它绑到 trait（其行 2c）而这里没有完全照做，隐藏图标的 bug 就会回来。 | **Invariant:** the core's `CYL_ANIMATION_ENGINE_AVAILABLE` must equal upstream `CYLAnimatedItem`'s value in every trait cell. If upstream ties it to traits (its row 2c) and this package does not mirror that exactly, the hidden-icon bug returns. |

## 给 Sonnet 的计划（按顺序，不需要维护者） / Plan for Sonnet (in order, no owner needed)

只在 `/tmp/xpr/ph-new` 这类 APFS 工作树里做；用自己的模拟器 UDID；每步的命令和输出写进本文档。 / Work only in an APFS worktree such as `/tmp/xpr/ph-new`; use your own simulator UDID; write each step's command and output into this document.

| 步骤 / Step | 做什么 / What | 验证 / Verify | 约 / About |
| --- | --- | --- | --- |
| 1 | 冷基线：消费者包依赖 `https://github.com/ChenYilong/CYLTableViewPlaceHolder.git` 的 `feat/spm-core`，新 `--scratch-path` 和 `--cache-path`，无 `Package.resolved`；`swift package resolve` 后对每个包 `du -sk`。记录 `master` 尚未改写。 | 表：每个包大小、总下载、用时 | 20 分（后台） / 20 min (background) |
| 2 | 模拟 D1，不应用：在包的临时副本里把依赖改成镜像 `https://github.com/ChenYilong/CYLTabBarController-Swift.git` 的 `feat/harmony-animated-item-engines` 最新头（`e700ee14`），tools 6.1，`traits: []`；构建，跑“带与不带 tab bar 产品”两套测试，量体积。 | 构建通过、两套测试过、体积对比表 | 20 分 / 20 min |
| 3 | 把回归守卫变常驻：给 `CYLTableViewPlaceHolderTests` 再加一个链接 `CYLTabBarController` 产品的 testTarget；写 `scripts/ci-spm-package-tests.sh`（无 `.xcodeproj` 的符号链接目录，独立 derived data）；在 `ios.yml` 加一个**非 required** 的任务。设为 required 是保护设置，归维护者。 | 脚本本机绿；`shellcheck` 过 | 1 小时 / 1 h |
| 4 | SPM 下的运行时测试：refresh 开始与结束、HUD、状态视图、网络监测通知、每个场景的可见图标和真实文字。 | 新测试全过 | 1 小时 / 1 h |
| 5 | API 面检查：对比 podspec 公开头与 `include/` 加 Swift 重声明；加一个触碰每个公开符号的 ObjC 测试；列出可接受差异（`NSObject` 可变参数分类、ObjC 看到两个模块、缺 Rive refresh）。 | 脚本无意外差异 | 1 小时 / 1 h |
| 6 | generic iOS Release 构建；在 `Example-objc-02` 的临时副本上用本地包构建并在自己的模拟器上启动。 | 构建过、启动截图（图片仓库） | 1 小时 / 1 h |
| 7 | `from:` 检查：本地 `file://` 副本加 tag，用 `from:` 依赖，看是否报“stable-version … unstable-version”。 | 结论写进本文档 | 10 分 / 10 min |
| 8 | 更新文档；本机跑 pod lib lint、Carthage、Framework、“Demo .”；读 #43 的 CI。 | 评分表更新，每个数字带命令和输出 | 1 小时 / 1 h |

**Step 3 result (2026-12-02, `feat/spm-core`):** `CYLTableViewPlaceHolderConsumerTests` (a third test target that links the `CYLTabBarController` product and this package) and `scripts/ci-spm-package-tests.sh` (symbolic-link directory without the `.xcodeproj`, own derived data under `build/`) are in; the new job `SPM package tests` of `ios.yml` is not a required check. Local run on an own simulator (`CYL_SIMULATOR_NAME=ph-spm-test`): `Executed` lines show the three test targets, `CYLSwiftPackageTests`, `CYLPhaseListTests` and `CYLTabBarConsumerTests` passed, `** TEST SUCCEEDED **`. `Package.resolved` still pins CYLDeallocBlockExecutor `d8d1470a` while the CocoaPods pins moved to 1.4.0 (`7c636dde`): the tab bar's `Package.swift` decides the SwiftPM revision and was asked to repin.

## 步骤 7 结果：`from:` 不可用（2026-12-02 实测） / Step 7 result: `from:` does not work (measured 2026-12-02)

- 做法 / How: 本包 `feat/spm-core`（`e4a35a27`）的本地 `file://` 副本加 tag `99.0.0`（本地旧 `1.0.0` 标签指向没有 `Package.swift` 的提交，不能用）；消费者包依赖 `.package(url: "file:///tmp/xpr/from-check/pkg", from: "99.0.0")`；`swift package resolve --scratch-path … --cache-path …`。 / A local `file://` copy of this package (`feat/spm-core`, `e4a35a27`) with the tag `99.0.0` (the old local `1.0.0` tag points to a commit without `Package.swift`); a consumer package depends on it with `from: "99.0.0"`.
- 输出 / Output: `error: Dependencies could not be resolved because root depends on 'pkg' 99.0.0..<100.0.0. … package 'pkg' is required using a stable-version but 'pkg' depends on an unstable-version package 'cyltabbarcontroller'.`
- 结论 / Conclusion: 只要本包依赖 CYLTabBarController 用 `revision:`，打 SemVer tag（D3）也不会让消费者用 `from:`；还需要上游先发布带版本号的 tag，本包改用 `from:` 依赖它。所以 D3 单独做没有用。消费者今天只能用 `revision:` 或分支。 / As long as this package depends on CYLTabBarController by `revision:`, SemVer tags on this repository (D3) do not let consumers use `from:`; upstream must first publish a version tag that this package depends on with `from:`. D3 alone is therefore useless today; consumers can only use `revision:` or a branch.

## 依赖引用 git grep 结果（2026-12-03，主人要求每个项目都写） / Dependency reference grep (2026-12-03, owner rule: every project writes it)

- 命令 / Command: `git grep -n -E "ChenYilong/(CYLTabBarController|CYLDeallocBlockExecutor|CollectionViewClassifyMenu|CYLSearchViewController)(-Swift)?\.git|:commit *=>|revision:" -- Package.swift CYLTableViewPlaceHolder.podspec Cartfile 'Examples/*/Podfile' Tests/run-tests.rb Tests/run-animation-tests.rb scripts/pod-lint.sh CrossPlatform/flutter_cylplaceholder/pubspec.yaml CrossPlatform/flutter_cylplaceholder/example/pubspec.yaml`（分支 `feat/spm-mirror`，行末截断到 170 字符 / branch `feat/spm-mirror`, lines cut at 170 characters）

```text
CrossPlatform/flutter_cylplaceholder/example/pubspec.yaml:17:      url: https://github.com/ChenYilong/CYLTabBarController.git
CrossPlatform/flutter_cylplaceholder/pubspec.yaml:20:      url: https://github.com/ChenYilong/CYLTabBarController.git
Examples/Example-Scenarios/Podfile:15:  pod 'CYLAnimatedItem', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'ee8ed37006111ae8be5422730c7194
Examples/Example-Scenarios/Podfile:17:  pod 'CYLTabBarController', :subspecs => ['Core', 'CYLFlatDesignTabBar'], :git => 'https://github.com/ChenYilong/CYLTabBarControlle
Examples/Example-Scenarios/Podfile:20:  pod 'CYLBadge', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'ee8ed37006111ae8be5422730c719463f0fa9
Examples/Example-Scenarios/Podfile:21:  pod 'CYLUtils', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'ee8ed37006111ae8be5422730c719463f0fa9
Examples/Example-Scenarios/Podfile:24:  pod 'CYLDeallocBlockExecutor', :git => 'https://github.com/ChenYilong/CYLDeallocBlockExecutor.git', :commit => '7c636dde08e6d54174
Examples/Example-Scenarios/Podfile:31:  pod 'CollectionViewClassifyMenu', :git => 'https://github.com/ChenYilong/CollectionViewClassifyMenu.git', :commit => 'd0e3f724be1b
Examples/Example-objc-01/Podfile:12:  pod 'CYLAnimatedItem', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'ee8ed37006111ae8be5422730c719463
Examples/Example-objc-01/Podfile:15:  pod 'CYLBadge', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'ee8ed37006111ae8be5422730c719463f0fa9f2
Examples/Example-objc-01/Podfile:16:  pod 'CYLUtils', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'ee8ed37006111ae8be5422730c719463f0fa9f2
Examples/Example-objc-01/Podfile:17:  pod 'CYLDeallocBlockExecutor', :git => 'https://github.com/ChenYilong/CYLDeallocBlockExecutor.git', :commit => '7c636dde08e6d54174a7
Examples/Example-objc-02/Podfile:12:  pod 'CYLAnimatedItem', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'ee8ed37006111ae8be5422730c719463
Examples/Example-objc-02/Podfile:15:  pod 'CYLBadge', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'ee8ed37006111ae8be5422730c719463f0fa9f2
Examples/Example-objc-02/Podfile:16:  pod 'CYLUtils', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => 'ee8ed37006111ae8be5422730c719463f0fa9f2
Examples/Example-objc-02/Podfile:17:  pod 'CYLDeallocBlockExecutor', :git => 'https://github.com/ChenYilong/CYLDeallocBlockExecutor.git', :commit => '7c636dde08e6d54174a7
Package.swift:14:            url: "https://github.com/ChenYilong/CYLTabBarController-Swift.git",
Tests/run-animation-tests.rb:56:      pod 'CYLAnimatedItem', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => '#{tabbar_sha}'
Tests/run-animation-tests.rb:59:      pod 'CYLBadge', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => '#{tabbar_sha}'
Tests/run-animation-tests.rb:60:      pod 'CYLUtils', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => '#{tabbar_sha}'
Tests/run-animation-tests.rb:61:      pod 'CYLDeallocBlockExecutor', :git => 'https://github.com/ChenYilong/CYLDeallocBlockExecutor.git', :commit => '7c636dde08e6d54174a7
Tests/run-tests.rb:110:      pod 'CYLAnimatedItem/Engine', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => '#{tabbar_sha}'
Tests/run-tests.rb:113:      pod 'CYLBadge', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => '#{tabbar_sha}'
Tests/run-tests.rb:114:      pod 'CYLUtils', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :commit => '#{tabbar_sha}'
Tests/run-tests.rb:115:      pod 'CYLDeallocBlockExecutor', :git => 'https://github.com/ChenYilong/CYLDeallocBlockExecutor.git', :commit => '7c636dde08e6d54174a7b58423c1f
scripts/pod-lint.sh:34:    git clone --quiet --filter=blob:none --no-checkout https://github.com/ChenYilong/CYLDeallocBlockExecutor.git "$deps/dealloc"
scripts/pod-lint.sh:36:      sed -E "s|:tag => s\.version\.to_s|:commit => '$dealloc_commit'|" > "$deps/CYLDeallocBlockExecutor.podspec"
scripts/pod-lint.sh:37:    grep -q ":commit => '$dealloc_commit'" "$deps/CYLDeallocBlockExecutor.podspec" || { echo "error: could not pin CYLDeallocBlockExecutor" >&2; ex
```

- 解读 / Reading:
  - **核心 / Core:** `Package.swift` 只有一处 `from: "1.100.1"`（tab bar 镜像 `CYLTabBarController-Swift`，其中包含 Dealloc 镜像 `1.4.0`），没有 `revision:`；`CYLTableViewPlaceHolder.podspec` 没有匹配行，对 `CYLAnimatedItem`、`CYLBadge` 的依赖不带版本。 / `Package.swift` has one `from: "1.100.1"` (the tab bar mirror, which brings the Dealloc mirror `1.4.0`) and no `revision:`; the podspec has no match, its `CYLAnimatedItem` and `CYLBadge` dependencies carry no version.
  - **仍是 commit 引用 / Still commit references:** 示例 Podfile、`Tests/run-*.rb`、`scripts/pod-lint.sh`（CocoaPods 的 `:git/:commit`）、Cartfile 和 Flutter `pubspec.yaml`。原因：CocoaPods trunk 还没有 `CYLUtils`、`CYLBadge`、`CYLAnimatedItem`（404），不带版本的 `pod` 会安装失败；Flutter、Harmony、小程序是 Windows 会话的拷贝。 / Example Podfiles, `Tests/run-*.rb`, `scripts/pod-lint.sh` (CocoaPods `:git/:commit`), Cartfile and the Flutter `pubspec.yaml`. Reason: CocoaPods trunk does not list `CYLUtils`, `CYLBadge`, `CYLAnimatedItem` yet (404), so an unversioned `pod` fails; Flutter, Harmony and the mini program are copies owned by the Windows session.
  - **下一步 / Next:** trunk 出现这些包后，一轮把上面的 commit 引用改成不带版本，并通知 Windows 会话。 / When trunk lists these pods, one round turns the commit references above into unversioned ones and tells the Windows session.

## 需要维护者的决定（推荐在前，与待定的 `master` 问题合并） / Decisions for the owner (recommendation first, merged with the pending `master` question)

| 编号 / ID | 决定 / Decision |
| --- | --- |
| D1（推荐 / recommended） | 依赖改为镜像 URL 的 `feat/harmony-animated-item-engines` 最新提交（2026-12-02 是 `e700ee14`，它带重写后的 CYLDeallocBlockExecutor `1131f555`；`b091e8bd` 仍要求已消失的旧 revision，执行时再查最新头），tools 6.1，与 CYLSearchViewController 同时切换（移动 pin）。 / Move the dependency to the mirror URL at the newest commit of `feat/harmony-animated-item-engines` (`e700ee14` on 2026-12-02, which carries the rewritten CYLDeallocBlockExecutor `1131f555`; `b091e8bd` still requires the old revision, so re-check the newest head when executing), tools 6.1, switching together with CYLSearchViewController (moves a pin). |
| D4（推荐，阻塞 CocoaPods / blocks CocoaPods） | 把所有 Podfile、Podfile.lock 里 CYLDeallocBlockExecutor 的 `:commit 4276a6da` 换成它重写后的 id `1131f555e1d15917b25ce465eaaf35db1f4ed58b`（按 CYLTabBarController 会话的说法；同一提交去掉了截图）。实测：普通 `git clone` 已取不到 `4276a6da`，CocoaPods 的 `:commit` pin 会失败；master 上有 9 处（`Examples/Example-Scenarios`、`Example-SwiftUI`、`Example-objc-01/02` 的 Podfile 与锁文件、Flutter 和 React Native 示例的 Podfile）。 / Replace the CYLDeallocBlockExecutor `:commit 4276a6da` in every Podfile and Podfile.lock by its rewritten id `1131f555e1d15917b25ce465eaaf35db1f4ed58b` (per the CYLTabBarController session; the same commit without the screenshots). Measured: a plain `git clone` no longer has `4276a6da`, so the CocoaPods `:commit` pin fails; master has 9 places (the Podfiles and lock files of `Examples/Example-Scenarios`, `Example-SwiftUI`, `Example-objc-01/02`, and the Flutter and React Native example Podfiles). |
| D2 | 为本仓库建一个瘦源码镜像（新仓库，对外动作）。 / Create a thin source mirror for this repository (a new repository, an outward action). |
| D3 | 步骤 7 已证实上述规则：只给两个仓库加 SemVer tag 不够，上游 CYLTabBarController 也要有版本 tag 且本包用 `from:` 依赖它（对外动作；先决定是否要做）。 / Step 7 confirmed the rule: SemVer tags on the two repositories are not enough, upstream CYLTabBarController also needs a version tag that this package depends on with `from:` (an outward action; decide first whether to do it). |
| `master` | A（推荐）：临时开强推；B：回滚；C：不动。A 解决普通 clone、CocoaPods 和 PR 可合并，不解决 SPM 体积。 / A (recommended): allow force pushes briefly; B: roll back; C: leave it. A fixes plain clones, CocoaPods and mergeable pull requests, not SPM size. |

**时间发现（2026-12-02）：** SwiftPM 的镜像缓存里 `4276a6da` 只在 `refs/pull/*`（15 个引用）下，没有分支或标签包含它，所以按 SwiftPM（mirror clone）解析 `09e923ae` 今天还能成功，但只在 GitHub 保留这些关闭 PR 的引用时成立；普通 clone（CocoaPods）已取不到它。 / **Timing finding (2026-12-02):** in the SwiftPM mirror cache `4276a6da` sits only under `refs/pull/*` (15 references), no branch or tag contains it, so a SwiftPM (mirror clone) resolve of `09e923ae` still works today, but only while GitHub keeps those closed-PR references; a plain clone (CocoaPods) no longer has it.
