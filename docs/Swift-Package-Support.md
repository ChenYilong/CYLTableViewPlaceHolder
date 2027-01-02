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
| [功能保留对照：`Package.swift` 与所有 podspec（2026-12-04）](#功能保留对照packageswift-与所有-podspec2026-12-04--feature-retention-packageswift-against-every-podspec-2026-12-04) | [Feature retention: `Package.swift` against every podspec (2026-12-04)](#功能保留对照packageswift-与所有-podspec2026-12-04--feature-retention-packageswift-against-every-podspec-2026-12-04) |
| [迁移任务的提示词（2026-12-04，英文）](#迁移任务的提示词2026-12-04英文--hand-off-prompts-for-the-cocoapods-to-swiftpm-move-2026-12-04-english) | [Hand-off prompts for the CocoaPods to SwiftPM move (2026-12-04, English)](#迁移任务的提示词2026-12-04英文--hand-off-prompts-for-the-cocoapods-to-swiftpm-move-2026-12-04-english) |
| [需要维护者的决定（推荐在前，与待定的 `master` 问题合并）](#需要维护者的决定推荐在前与待定的-master-问题合并--decisions-for-the-owner-recommendation-first-merged-with-the-pending-master-question) | [Decisions for the owner (recommendation first, merged with the pending `master` question)](#需要维护者的决定推荐在前与待定的-master-问题合并--decisions-for-the-owner-recommendation-first-merged-with-the-pending-master-question) |
| [体积实测（2026-12-04，Linux，分支 `feat/spm-mirror`）](#体积实测2026-12-04linux分支-featspm-mirror--size-measured-2026-12-04-linux-branch-featspm-mirror) | [Size measured (2026-12-04, Linux, branch `feat/spm-mirror`)](#体积实测2026-12-04linux分支-featspm-mirror--size-measured-2026-12-04-linux-branch-featspm-mirror) |
| [Linux 上的 SwiftPM 实测（2026-12-04，Swift 6.1.3）](#linux-上的-swiftpm-实测2026-12-04swift-613--measured-with-swiftpm-on-linux-2026-12-04-swift-613) | [Measured with SwiftPM on Linux (2026-12-04, Swift 6.1.3)](#linux-上的-swiftpm-实测2026-12-04swift-613--measured-with-swiftpm-on-linux-2026-12-04-swift-613) |
| [测试条件标准（2026-12-04）](#测试条件标准2026-12-04--test-readiness-standard-2026-12-04) | [Test-readiness standard (2026-12-04)](#测试条件标准2026-12-04--test-readiness-standard-2026-12-04) |
| [Gate A 结果与“Static, not built”（2026-12-04，Linux，Swift 6.2.4）](#gate-a-结果与static-not-built2026-12-04linuxswift-624--gate-a-result-and-static-not-built-2026-12-04-linux-swift-624) | [Gate A result and "Static, not built" (2026-12-04, Linux, Swift 6.2.4)](#gate-a-结果与static-not-built2026-12-04linuxswift-624--gate-a-result-and-static-not-built-2026-12-04-linux-swift-624) |
| [Mac 一次性验证结果与 CI 替换（2026-12-05）](#mac-一次性验证结果与-ci-替换2026-12-05--mac-batch-results-and-ci-replacement-2026-12-05) | [Mac batch results and CI replacement (2026-12-05)](#mac-一次性验证结果与-ci-替换2026-12-05--mac-batch-results-and-ci-replacement-2026-12-05) |
| [Flutter iOS 示例两种方式构建（2026-12-05 至 06）](#flutter-ios-示例两种方式构建2026-12-05-至-06--flutter-ios-example-built-both-ways-2026-12-05-to-06) | [Flutter iOS example built both ways (2026-12-05 to 06)](#flutter-ios-示例两种方式构建2026-12-05-至-06--flutter-ios-example-built-both-ways-2026-12-05-to-06) |
| [Handoff: static items to verify by hand (2026-12-06, written on Windows, UNVERIFIED)](#handoff-static-items-to-verify-by-hand-2026-12-06-written-on-windows-unverified--交接待手动验证的静态改动) | [交接：待手动验证的静态改动](#handoff-static-items-to-verify-by-hand-2026-12-06-written-on-windows-unverified--交接待手动验证的静态改动) |

<!-- docs-navigation:end -->

本文档评估本仓库（CYLTableViewPlaceHolder）的 Swift Package Manager（SwiftPM）支持，对照 CYLTabBarController 的 [Swift package slimming](https://github.com/ChenYilong/CYLTabBarController/blob/feat/harmony-animated-item-engines/docs/Swift-Package-Slimming.md) 与 [Swift package: on-demand engines](https://github.com/ChenYilong/CYLTabBarController/blob/feat/harmony-animated-item-engines/docs/Swift-Package-On-Demand-Engines.md)（2026-12-02 读取，分支 `feat/harmony-animated-item-engines`），给出评分标准、验收标准和给 Sonnet 执行的计划。 / This document assesses SwiftPM support for this repository (CYLTableViewPlaceHolder) against CYLTabBarController's [Swift package slimming](https://github.com/ChenYilong/CYLTabBarController/blob/feat/harmony-animated-item-engines/docs/Swift-Package-Slimming.md) and [Swift package: on-demand engines](https://github.com/ChenYilong/CYLTabBarController/blob/feat/harmony-animated-item-engines/docs/Swift-Package-On-Demand-Engines.md) (read 2026-12-02, branch `feat/harmony-animated-item-engines`), and gives the scoring rubric, the acceptance criteria and a plan for Sonnet to execute.

**状态（2026-12-02，分支 `feat/spm-core`，PR #43）：约 21 / 100。** 窄任务“SPM 示例能构建、运行并显示占位图”已完成（95 / 100，见 Task-Log）；对 SwiftPM 与 CocoaPods 对等的目标还很远。数字是按下面的证据重新推导的，不是估计值的照抄。 / **Status (2026-12-02, branch `feat/spm-core`, PR #43): about 21 / 100.** The narrow task "the SPM example builds, runs and shows the placeholder" is done (95 / 100, see Task-Log); the goal of SwiftPM on par with CocoaPods is far off. The numbers are re-derived from the evidence below, not copied from estimates.

## 现状 / What exists

| 中文 | English |
| --- | --- |
| 根目录 `Package.swift`（tools 6.1，iOS 15）：C target `CYLTableViewPlaceHolderObjC`（转发头、`@_cdecl` 桥）+ Swift target `CYLTableViewPlaceHolder`（`.copy` 整个 `CYLTableViewPlaceHolder.bundle`，`.lproj` 留在 bundle 内）。 | Root `Package.swift` (tools 6.1, iOS 15): C target `CYLTableViewPlaceHolderObjC` (forwarding headers, `@_cdecl` bridges) plus Swift target `CYLTableViewPlaceHolder` (the whole `CYLTableViewPlaceHolder.bundle` copied with `.copy`, `.lproj` kept inside). |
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

## 功能保留对照：`Package.swift` 与所有 podspec（2026-12-04） / Feature retention: `Package.swift` against every podspec (2026-12-04)

范围：根目录 `Package.swift`（tools 6.1，依赖镜像 `CYLTabBarController-Swift` `from: "1.100.2"`，`traits: []`）对照仓库里全部三个 podspec：`CYLTableViewPlaceHolder.podspec`（8 个子库）、`CrossPlatform/flutter_cylplaceholder/ios/cyl_table_view_place_holder.podspec`、`CrossPlatform/react-native-cylplaceholder/react-native-cylplaceholder.podspec`。方法：只读源文件与目录（`git ls-files`），**没有构建、没有运行**；标“未验证”的行需要 Mac 会话或 CI 的证据。 / Scope: the root `Package.swift` (tools 6.1, depends on the mirror `CYLTabBarController-Swift` `from: "1.100.2"`, `traits: []`) against all three podspecs in the repository. Method: read the source files and file lists only (`git ls-files`); **nothing was built or run**; rows marked "unverified" need evidence from the Mac session or CI.

### 对照表 / Comparison table

| # | podspec 的功能 / podspec feature | `Package.swift` 的对应 / Package.swift counterpart | 状态 / Status |
| --- | --- | --- | --- |
| 1 | `s.platform :ios, '15.0'` | `platforms: [.iOS(.v15)]` | 保留 / Kept |
| 2 | `swift_version '5.0'` | `swiftLanguageModes: [.v5]` | 保留 / Kept |
| 3 | `default_subspecs 'Core'` | 单一库产品 `CYLTableViewPlaceHolder`（没有可选子库） / one library product, no optional subspecs | 保留 / Kept |
| 4 | Core 依赖 `CYLAnimatedItem/Core`、`CYLBadge`，头搜索路径指向 `CYLUtils` | 产品 `CYLAnimatedItem`、`CYLBadge`、`CYLUtilsKit`（经镜像）；C target 依赖 `CYLAnimatedItem` / products `CYLAnimatedItem`, `CYLBadge`, `CYLUtilsKit` through the mirror | 保留 / Kept |
| 5 | Core `source_files`：Swift、`.m`、`.h`（Rive 除外） | Swift target 取整个目录并排除 `.m` 垫片与 `Package`；12 个 `.m` 在 C target / the Swift target takes the whole folder minus the `.m` shims and `Package`; 12 `.m` files sit in the C target | 保留（示例与测试能构建，见上文）/ Kept (example and tests build, see above) |
| 6 | `core.resources`：`CYLTableViewPlaceHolder.bundle`（`.lproj`、`Animations/`、图片）、两份第三方许可文件 | `.copy` 同一个 bundle 与许可文件，代码经 `Bundle.module` 读取 | 保留 / Kept |
| 7 | `resource_bundles`：隐私清单放进独立 bundle `CYLTableViewPlaceHolderPrivacy` | `.process("CYLRefresh/PrivacyInfo.xcprivacy")` 进入模块 bundle，不是独立 bundle | 部分：内容在，名称与位置变了；是否与 app 自己的清单冲突未验证 / Partial: content present, name and place changed; no clash with an app's own manifest not verified |
| 8 | `frameworks`：ImageIO、QuartzCore、Network、SpriteKit | 无显式声明，靠 `import` 自动链接 | 未验证：SpriteKit 游戏头只在运行时看得到 / Unverified: the SpriteKit game headers show only at run time |
| 9 | `private_header_files`（Drawn/Support） | Swift 类为 `public` 的原因（供 ObjC 读取）在 SPM 下不再需要，头被排除 | 保留 / Kept |
| 10 | 公开头：63 个 `.h`（去掉 Drawn/Support） | `Package/ObjC/include` 只有 14 个转发头 | 缺口：ObjC 可见 API 面约 22%（按头数）；没有 API 面检查脚本 / Gap: about 22% of the Objective-C visible API by header count; no API-surface check script |
| 11 | `WARNING_CFLAGS`：`-Werror=undeclared-selector`、`-Werror=incomplete-implementation` | 未设置（依赖包不允许 `unsafeFlags`） | 丢失，由 CI 的 podspec 构建继续覆盖 / Lost, still covered by the CocoaPods build in CI |
| 12 | 子库 `Lottie`、`LottieSwift` | 无；只有 app 同时链接 tab bar 产品时才播放 | 缺失（0）/ Missing |
| 13 | 子库 `PAG`、`PAGEnterprise` | 无 | 缺失 / Missing |
| 14 | 子库 `SVGA` | 无 | 缺失 / Missing |
| 15 | 子库 `GIF`（ImageIO 引擎） | 无 | 缺失 / Missing |
| 16 | 子库 `Rive`：`CYLRefresh/Custom/Rive/*.swift`（4 个文件，需要 RiveRuntime） | 与 Core 同一 target；trait `Rive` 开启时才依赖 RiveRuntime（2026-12-27），源码由 `canImport(RiveRuntime)` 保护 / Same target as Core; RiveRuntime is a dependency only with the `Rive` trait (2026-12-27), the sources are guarded by `canImport(RiveRuntime)` | 保留：`Example-Scenarios` 开 trait 构建通过 / Kept: `Example-Scenarios` builds with the trait |
| 17 | 动画子库设置 `CYL_ANIMATION_ENGINE_AVAILABLE` | 无条件定义（注释说明：缺它占位图会同时隐藏图片和动画） | 差异：与上游 trait 的对应关系未做 / Differs: tie to upstream traits not done |
| 18 | `cyl_table_view_place_holder.podspec`（原名 `flutter_cylplaceholder.podspec`）：依赖 `Flutter` 与本 pod | 插件的 `ios/` 下没有 `Package.swift` | 未迁移 / Not migrated |
| 19 | `react-native-cylplaceholder.podspec`：依赖 `React-Core` 与本 pod | 无；React Native 库目前仍走 CocoaPods | 不适用（原因要写进文档）/ Not applicable (reason to be documented) |
| 20 | `s.static_framework`、`DEFINES_MODULE` | SwiftPM 自行决定链接方式与模块 | 不适用 / Not applicable |

### 评分标准（100 分；2026-12-04 先定，之后不因结果改动） / Scoring rubric (100 points; set 2026-12-04 before scoring, not changed after seeing results)

规则：一行只在命令和输出写进本文档后才给满分；只读源文件得到的结论最多给该行一半。 / Rule: a row earns full points only when its command and output are written into this document; a conclusion from reading source alone earns at most half.

| 类 / Class | 分 / Pts | 细则 / Breakdown |
| --- | --: | --- |
| A 核心保留 / Core kept | 30 | 平台 3，语言模式 2，依赖 5，源文件覆盖 8，资源与许可 7，隐私清单 3，框架链接 2 / platform 3, language mode 2, dependencies 5, source coverage 8, resources and licenses 7, privacy manifest 3, framework linking 2 |
| B 动画引擎 / Engines | 25 | 7 个子库（Lottie、LottieSwift 算一个）各约 3.5：关闭时不下载，打开时能播放 / the six engine subspecs plus the Rive refresh header, about 3.5 each: off means not fetched, on means it plays |
| C 公开 API 面 / Public API surface | 20 | 头数覆盖 12，对比脚本 4，可接受差异写成文档 4 / header coverage 12, comparison script 4, acceptable differences documented 4 |
| D 构建安全开关 / Build safety flags | 5 | 有等价检查（CI 或设置）/ an equivalent check exists (CI or setting) |
| E 配套 podspec / Companion podspecs | 10 | Flutter 插件 5，React Native 5（不适用但写明原因也给分）/ Flutter plugin 5, React Native 5 (not applicable but documented earns the points) |
| F 验证证据 / Evidence | 10 | SPM 包测试在 CI 4，refresh/HUD/状态视图/网络监测运行时测试 3，generic iOS 与 Release 构建 3 / SPM package tests in CI 4, runtime tests of refresh, HUD, status view and network monitor 3, generic iOS and Release build 3 |

### 打分 / Scores

| 类 / Class | 得分 / Score | 依据 / Reason |
| --- | --: | --- |
| A | 28 / 30 | 行 1 到 6、9 保留；行 7 隐私清单 2/3；行 8 框架链接 1/2（未验证）。 / Rows 1 to 6 and 9 kept; row 7 privacy 2/3; row 8 framework linking 1/2 (unverified). |
| B | 2 / 25 | 行 12 到 17：只有“app 自己再链接 tab bar 产品时 Lottie 才播放”这一条间接路径。 / Rows 12 to 17: only the indirect path "Lottie plays when the app also links the tab bar product". |
| C | 13 / 20 | 2026-12-04 更新：`scripts/spm-api-surface.py` 已写并运行（命令与输出见下）：63 个头中 12 个转发、48 个有同名 Swift 声明、3 个缺失（两个总头按设计接受，`NSBundle+CYLRefresh.h` 未决）。按名字匹配只是启发式，ObjC 能否真的看到那 48 个未验证，覆盖按只读上限给 6/12；脚本 4/4；差异文档 3/4。 / Updated 2026-12-04: `scripts/spm-api-surface.py` is written and run (command and output below): of 63 headers 12 forwarded, 48 with a Swift declaration of the same name, 3 missing (two umbrella headers accepted by design, `NSBundle+CYLRefresh.h` open). Matching by name is a heuristic and whether Objective-C really sees the 48 is unverified, so coverage is capped at 6/12; script 4/4; differences documented 3/4. |
| D | 1 / 5 | 行 11：无设置，CocoaPods 构建仍有。 / Row 11: no setting; the CocoaPods build still has them. |
| E | 3 / 10 | 行 18 Flutter 0/5；行 19 React Native 3/5（不适用，原因已写在表里，未写进 RN 文档）。 / Row 18 Flutter 0/5; row 19 React Native 3/5 (not applicable, reason in the table but not yet in the RN documents). |
| F | 4 / 10 | 包测试任务 `SPM package tests` 已在 `ios.yml`（4）；运行时测试 0；generic iOS 与 Release 0。 / The `SPM package tests` job is in `ios.yml` (4); runtime tests 0; generic iOS and Release 0. |
| **合计 / Total** | **51 / 100** | 60 分及格。上文“约 21 / 100”是另一把尺（对 CYLTabBarController 瘦身文档对等），本节只衡量“podspec 的功能在 SPM 里还剩多少”，两者不可直接比较。 / 60 to pass. The "about 21 / 100" above is another yardstick (parity with the CYLTabBarController slimming document); this section measures only how much of the podspec's function remains under SPM, so the two cannot be compared directly. |

### API 面脚本的运行结果（2026-12-04，Windows，只读） / API-surface script run (2026-12-04, Windows, read-only)

- 命令 / Command: `python3 scripts/spm-api-surface.py`

```text
headers 63: forwarded 12, swift 48, MISSING 3
MISSING (not accepted): CYLRefresh/NSBundle+CYLRefresh.h
```

- 退出码 1 的原因：`NSBundle+CYLRefresh.h` 没有转发头也没有同名 Swift 声明；要么补转发，要么在 `scripts/spm-api-surface-accepted.txt` 写明原因。这一步 Mac 会话要用 `@import` 的 ObjC 测试验证“swift”那 48 个。 / Exit code 1 because `NSBundle+CYLRefresh.h` has neither a forwarding header nor a Swift declaration of the same name: forward it or record the reason in `scripts/spm-api-surface-accepted.txt`. A Mac session must verify the 48 "swift" ones with an Objective-C test using `@import`.

### 下一步计划与建议（交给 Sonnet；iOS 构建与运行在 Mac 会话，Windows 会话只改文档与脚本） / Next steps and advice (for Sonnet; iOS builds and runs belong to the Mac session, the Windows session edits documents and scripts only)

| 步骤 / Step | 做什么 / What | 验证 / Verify | 预计加分 / Gain |
| --- | --- | --- | --: |
| 1 | API 面对比脚本：列出 63 个 podspec 头的公开符号与 `include/` 加 Swift 重声明的符号，输出差异表；加一个 ObjC 测试 `@import CYLTableViewPlaceHolderObjC` 并触碰每个公开符号。把可接受差异写成表。 | 脚本无意外差异，测试通过 | C +9 |
| 2 | 确认镜像 `CYLTabBarController-Swift` 1.100.2 暴露哪些 trait（读它的 `Package.swift`，不要猜名字），把本包的 trait 转发出去：每个引擎一个 trait，关闭时不取依赖。核心的 `CYL_ANIMATION_ENGINE_AVAILABLE` 改成按 trait 条件定义，与上游 `CYLAnimatedItem` 一致。 | `swift package resolve` 在 `traits: []` 与每个 trait 下：关闭时不下载，打开时测试里能播放 | B +12 到 +18 |
| 3 | Rive 刷新头：把 `CYLRefresh/Custom/Rive` 单独做成 target（依赖 trait 开启后的 RiveRuntime），其余 target 不受影响。 | 开 trait 构建过且 Rive 头能在示例中出现；关时包不下载 RiveRuntime | B +3 |
| 4 | 隐私清单：改成与 podspec 同名的独立 bundle，或写明等价性；用一个带自己 `PrivacyInfo.xcprivacy` 的 app 构建，确认没有 “Multiple commands produce”。 | 构建通过 | A +1 |
| 5 | 框架链接：在 generic iOS 设备构建里确认 ImageIO、Network、SpriteKit 自动链接；游戏头（BattleCity、HitBlock）在模拟器上各启动一次。 | 构建与截图（图片仓库）| A +1，F +3 |
| 6 | 运行时测试：refresh 开始与结束、HUD、状态视图、网络监测通知；generic iOS Release 构建加进 `SPM package tests` 或新任务。 | 新测试与 Release 构建在 CI 绿 | F +6 |
| 7 | Flutter 插件：按 Flutter 官方 SwiftPM 插件写法给 `ios/cyl_table_view_place_holder/` 加 `Package.swift`，保留 podspec；两种路径各构建一次示例。先读 Flutter 当前文档，不要凭记忆。React Native：把“不适用，仍走 CocoaPods”和原因写进 RN 的文档。 | Flutter iOS 示例经 SPM 与经 CocoaPods 都构建；RN 文档有说明 | E +7 |
| 8 | 同步本文档：把现状表里的 “tools 5.9” 和上面评分表的数字用命令与输出更新；评分只在证据写进文档后上调。 | `python scripts/update-docs-navigation.py --check` 通过 | — |

建议顺序 / Suggested order：1 → 2 → 3（引擎是最大缺口，且 2 需要先读上游 trait 名称），4 与 5 可并行，6 → 7 最后；做完 1、2、6 预计到 70 分以上，过 60 分及格线。 / Steps 1, 2 and 3 first (the engines are the biggest gap and step 2 needs the upstream trait names first), 4 and 5 can go in parallel, 6 and 7 last; after steps 1, 2 and 6 the expected score is above 70, past the 60 pass line.

**风险与提醒 / Risks:** (1) 步骤 2 取决于上游镜像是否已暴露每个引擎的 trait；若只有一个总开关，先向 CYLTabBarController 会话提需求，不要在本仓库自造。 / Step 2 depends on the upstream mirror exposing one trait per engine; if it has a single switch only, ask the CYLTabBarController session first, do not invent one here. (2) 本节分数是只读推断，步骤 1 到 6 的证据写进来之前不得对外说“功能已对等”。 / The scores are read-only inferences; do not say "feature parity" outside until the evidence of steps 1 to 6 is in. (3) 改 Package.swift 的 tools 版本或 traits 是对外可见的变更，改动前确认三个消费者（本仓库、CollectionViewClassifyMenu、CYLSearchViewController）不会坏。 / Changing traits or tools in `Package.swift` is visible to the three consumers; check them before changing.

## 迁移任务的提示词（2026-12-04，英文） / Hand-off prompts for the CocoaPods to SwiftPM move (2026-12-04, English)

Owner's rule: [instructions](instructions/examples.md), "iOS examples and CI use SwiftPM, not CocoaPods". Done on Windows (static, unbuilt): the rules and skills, the README install section, the Flutter plugin's Swift Package Manager layout (`CrossPlatform/flutter_cylplaceholder/ios/cyl_table_view_place_holder/Package.swift`, sources moved, podspec and `Tests/run-tests.rb` paths follow). Left for a `Mac…` session (iOS builds, Podfiles, locks, Tests, workflows' macOS jobs, release): the second prompt.

### Prompt for the CYLTabBarController session: the SwiftPM dependencies this repository needs

```text
Context: CYLTableViewPlaceHolder is moving its iOS examples and CI from CocoaPods to Swift Package Manager (owner's decision,
2026-12-04). It depends on the mirror CYLTabBarController-Swift (tag 1.100.2: products CYLTabBarController, CYLAnimatedItem,
CYLUtilsKit, CYLBadge; traits Lottie (default) and Rive; dependencies lottie-spm, rive-ios, CYLDeallocBlockExecutor-Swift).
Its podspec has these animation subspecs that have NO SwiftPM counterpart yet, so the demos would stop animating:

1. SVGA: podspec subspec `SVGA` -> `CYLAnimatedItem/SVGA` -> pod `SVGAPlayerLite`. The mirror has no SVGA trait and no
   SVGAPlayer dependency; find a SwiftPM-capable SVGA player (check the upstream repository for a Package.swift first; read it,
   do not guess). If none exists, create a thin repository that adds a Package.swift for it (name it after the upstream, with
   the "-Swift" suffix as the other mirrors do), and add an `SVGA` trait to CYLTabBarController-Swift.
2. PAG and PAGEnterprise: podspec subspecs `PAG`, `PAGEnterprise` -> `CYLAnimatedItem/PAG`, `/PAGEnterprise` -> Tencent
   libpag (a binary pod, `libpag.xcframework`). Check whether libpag publishes a Package.swift or a binary target; if not, a
   thin SwiftPM repository with a `.binaryTarget`. Add `PAG` and `PAGEnterprise` traits (they ship the same framework: the two
   traits must not be enabled together, say so in the trait description).
3. GIF: podspec subspec `GIF` -> `CYLAnimatedItem/GIF` (ImageIO, no third-party library). In the mirror, the GIF view already
   sits in `CYLAnimatedItemViews`; confirm there is nothing to add, and say which product plays a GIF.
4. Rive: the mirror has the `Rive` trait; this repository's Rive refresh header (`CYLRefresh/Custom/Rive/*.swift`, 4 files)
   needs RiveRuntime. Confirm the exact trait name and the product to depend on.
5. Lottie: confirm that with the default trait `Lottie` the product `CYLAnimatedItem` plays Lottie files, and what
   `CYL_ANIMATION_ENGINE_AVAILABLE` equals in each trait combination (this repository must define the same value per trait).

Deliver: (a) for each engine, the trait name or the new repository URL, the tag, and the product names; (b) a mirror tag that
carries them; (c) the list of traits CYLTableViewPlaceHolder must forward in its Package.swift, one per engine, off by default
so a consumer downloads no engine it does not use. Reply to the Windows/CYLTableViewPlaceHolder session with the tag and the
list. Do not change CYLTableViewPlaceHolder's files; the owner decides when its Package.swift moves to the new tag.
```

### Interim answer of the CYLTabBarController session (2026-12-04, a peer message, not yet published)

Nothing is published; mirror tags stop at 1.100.2. From their local tree: trait `SVGA` (SVGAPlayer-Lite from 1.0.8, upstream has its own Package.swift, no new repository) and trait `PAG` (libpag/pag-ios from 4.5.106, about 365 MB clone), both off by default; `PAGEnterprise` still being checked; Rive trait is `Rive`; GIF has no trait; naming traits replaces the default, so list `Lottie` too. `CYL_ANIMATION_ENGINE_AVAILABLE` is 1 in every trait combination (the manifest defines it unconditionally). **Important:** with the product `CYLAnimatedItem` alone no engine animator is compiled in 1.100.2 (Lottie, Rive, PAG, SVGA and GIF register only through the product `CYLTabBarController`); they are moving the animators into `CYLAnimatedItem`, later than 1.100.3. So step 2 of the plan (forwarding traits) cannot give a playing engine through `CYLAnimatedItem` before that tag; wait for their final tag and product list.

### Answers of the CYLTabBarController session to the ten items (2026-12-04, a peer message; nothing published yet)

- **Tags:** the mirror stops at 1.100.2 (remote head `736b014a`); planned 1.100.3 carries the traits `Lottie` (default on), `Rive`, `PAG`, `SVGA` (off); products unchanged (`CYLTabBarController`, `CYLAnimatedItem`, `CYLUtilsKit`, `CYLBadge`); no existing tag moves. Animators into `CYLAnimatedItem`: not started, proposed 1.100.4, no date, needs the owner. Interim: the product `CYLTabBarController` (it brings the UI code).
- **PAGEnterprise:** not supported under SwiftPM in 1.100.3 (say so in the README). `libpag/pag-enterprise-ios` ships a Package.swift with a binaryTarget, so a later trait is possible; not tried.
- **Consumer line:** `.package(url: "https://github.com/ChenYilong/CYLTabBarController-Swift.git", from: "1.100.3", traits: ["Lottie", "SVGA"])`; none: `traits: []`. SwiftPM enables the union of the traits all dependents ask for (their reading of SwiftPM; not verified in a three-level graph). Naming traits replaces the default only for that requester.
- **Cold clone sizes (dependencies only, the mirror itself not included):** `traits: []` 124 KB; SVGA 10.5 MB; PAG 373 MB repositories plus 196 MB artifacts; default Lottie 93 MB plus 208 MB; Rive 27 MB plus 505 MB. An Xcode project with the traits off did not clone pag-ios, SVGAPlayer-Lite or ZipArchive (it did clone lottie-spm). No thin PAG repository yet.
- **GIF:** plays through the product `CYLTabBarController`, not `CYLAnimatedItem` (the view class is in `CYLAnimatedItemViews`, the animator is registered only by `CYLTabBarController`); verified with `traits: []` through `CYLTabBarController`: GIF registered, view created, 6 simulator tests pass (not a visual "frames advance" test).
- **Rive refresh header:** this package needs its own `rive-ios` dependency (from 6.29.0, product `RiveRuntime`) conditional on its own `Rive` trait, and forwards `Rive` to the mirror: one package, one version.
- **Dealloc:** `CYLDeallocBlockExecutor-Swift`, `from: "1.4.0"`. The CVCM and CYLSearchViewController sessions get the tag from them.
- **Effect on the plan:** step 2 (forward traits) waits for the tag 1.100.3; a playing engine through `CYLAnimatedItem` waits for 1.100.4. Until then the placeholder must either link the product `CYLTabBarController` (UI code included) for engines or show static images.

### Decision of the CYLTabBarController session on moving the animators (2026-12-04, a peer message)

Decision: **move later**, as 1.101.0, the first release after 1.100.3; work starts when 1.100.3 is tagged (about 2 working days with one macOS CI cycle); the 1.101.0 tag waits for the owner of that repository; no existing tag moves; PAGEnterprise is not in 1.101.0. Requirements R1, R3, R4, R5, R6, R7 will be met (planned, not done); R5 stays 1 because the GIF animator is always linked with `CYLAnimatedItem`. R2 partly: the "124 KB" is the dependency repositories only (CYLDeallocBlockExecutor-Swift); the mirror itself adds a 2.6 MB repository and a 5.9 MB checkout (recorded earlier, not re-measured); an Xcode project whose own reference uses the default trait clones lottie-spm (trait union); they will add an Xcode case that reaches the mirror only through a `traits: []` package and report it.

### Trait forwarding, tested by the CYLTabBarController session (2026-12-04, a peer message; Swift 6.4.2 / Xcode 27.2 against a local tagged copy, 1.100.3 not published)

- **Forwarding line** (`swift package dump-package` accepted it): in this package `traits: [.trait(name: "SVGA"), .trait(name: "Lottie"), .default(enabledTraits: [])]`, and on the dependency `traits: [.trait(name: "SVGA", condition: .when(traits: ["SVGA"])), .trait(name: "Lottie", condition: .when(traits: ["Lottie"]))]`. SVGA on: only the SVGA packages (CLI and Xcode); nothing on: no engine, so `Lottie` must be forwarded explicitly. `PAG` and `Rive` follow the same pattern.
- **Union:** two requesters with different sets resolve with the union (7 URL cases, CLI). **Limit:** use the URL; with a path dependency two requesters with different sets failed to resolve (CLI and Xcode).
- **R2 in Xcode:** met: an app that reaches the tab bar only through a `traits: []` package does not clone lottie-spm.
- **Names:** PAG, Rive, SVGA as in the podspec; `Lottie` is Lottie 4 (LottieObjectiveC unsupported); a `LottieSwift` alias trait is planned for 1.101.0; GIF needs no trait; `CYLAnimatedItem`-only playback is 1.101.0. **PAGEnterprise** is now "planned for 1.101.0, pending checks" (module name, no download when off, refusing PAG plus PAGEnterprise together): not checked, do not promise it in the README.
- **Not applied here yet:** the root Package.swift changes only after the tag 1.100.3 exists (we need its sha) and a Mac session builds it. The Flutter plugin is a path dependency in the app graph (the limit above), so its trait union must be tested too.

### Prompt for a Mac session: iOS examples, CI, release (everything iOS)

```text
Owner's rule (2026-12-04), full text docs/instructions/examples.md "iOS examples and CI use SwiftPM, not CocoaPods" and
docs/instructions/ci.md "Cancel runs a commit made useless". Work in an APFS worktree on your own simulator; write all changes
first, then build and test in one batch.

1. Examples: Examples/Example-objc-01, Example-objc-02, Example-Scenarios and Example-SwiftUI use the root Package.swift (a local
   package reference) instead of Pods; delete their Podfile, Podfile.lock, Pods references, .xcworkspace made by pod install;
   keep each example's UI tests green and take the example screenshots again. Example-Scenarios also uses CollectionViewClassifyMenu
   and CYLTabBarController through SwiftPM (mirror tags), not by commit.
2. CI (.github/workflows/ios.yml, ios15-runtime.yml): remove `pod install`, `pod update`, `pod lib lint`, the CocoaPods caches and
   `gem install cocoapods`. Replace `pod lib lint` with SwiftPM checks of the same effect: swift build / xcodebuild for the
   simulator and generic iOS, Debug and Release, with each engine trait off and on once the mirror has them, plus the package
   tests (scripts/ci-spm-package-tests.sh). scripts/pod-lint.sh, Tests/run-tests.rb, Tests/run-animation-tests.rb and
   scripts/ios15-build.sh, framework-build.sh, ci-build-example.sh move to SwiftPM; the podspec files stay (trunk consumers)
   but are no longer a CI gate. Update docs/CI-CD.md and the skill table in docs/instructions/skills/cyl-ci-wait/SKILL.md.
3. Release script (.github/workflows/release.yml and the mirror job, scripts/sync-spm-mirror.sh): after the iOS move works, do
   the same for Flutter: the plugin's Package.swift (CrossPlatform/flutter_cylplaceholder/ios/cyl_table_view_place_holder/, written
   on Windows, unbuilt) uses `branch: "master"` for the native package until the first tag that carries the root Package.swift;
   the release must switch it to `from:` of that tag, run `flutter config --enable-swift-package-manager` and build the example
   on Flutter >= 3.44, then run `flutter pub publish --dry-run`. Check with `flutter build ios --no-codesign` that BOTH paths
   build (SwiftPM and `flutter config --no-enable-swift-package-manager`, CocoaPods) and that `swift package dump-package` shows
   iOS 15 for the plugin. React Native stays as it is (no SwiftPM path yet).
4. Any dependency without a SwiftPM version (SVGA, PAG): wait for the CYLTabBarController session's answer (prompt above); do not
   make the demo silently stop animating; tell the owner which demos are paused.
5. On every commit list the open pull requests' unfinished runs and report or cancel the useless ones (ci.md rule).
Report each result with its command and output; do not merge.
```

## 需要维护者的决定（推荐在前，与待定的 `master` 问题合并） / Decisions for the owner (recommendation first, merged with the pending `master` question)

| 编号 / ID | 决定 / Decision |
| --- | --- |
| D1（推荐 / recommended） | 依赖改为镜像 URL 的 `feat/harmony-animated-item-engines` 最新提交（2026-12-02 是 `e700ee14`，它带重写后的 CYLDeallocBlockExecutor `1131f555`；`b091e8bd` 仍要求已消失的旧 revision，执行时再查最新头），tools 6.1，与 CYLSearchViewController 同时切换（移动 pin）。 / Move the dependency to the mirror URL at the newest commit of `feat/harmony-animated-item-engines` (`e700ee14` on 2026-12-02, which carries the rewritten CYLDeallocBlockExecutor `1131f555`; `b091e8bd` still requires the old revision, so re-check the newest head when executing), tools 6.1, switching together with CYLSearchViewController (moves a pin). |
| D4（推荐，阻塞 CocoaPods / blocks CocoaPods） | 把所有 Podfile、Podfile.lock 里 CYLDeallocBlockExecutor 的 `:commit 4276a6da` 换成它重写后的 id `1131f555e1d15917b25ce465eaaf35db1f4ed58b`（按 CYLTabBarController 会话的说法；同一提交去掉了截图）。实测：普通 `git clone` 已取不到 `4276a6da`，CocoaPods 的 `:commit` pin 会失败；master 上有 9 处（`Examples/Example-Scenarios`、`Example-SwiftUI`、`Example-objc-01/02` 的 Podfile 与锁文件、Flutter 和 React Native 示例的 Podfile）。 / Replace the CYLDeallocBlockExecutor `:commit 4276a6da` in every Podfile and Podfile.lock by its rewritten id `1131f555e1d15917b25ce465eaaf35db1f4ed58b` (per the CYLTabBarController session; the same commit without the screenshots). Measured: a plain `git clone` no longer has `4276a6da`, so the CocoaPods `:commit` pin fails; master has 9 places (the Podfiles and lock files of `Examples/Example-Scenarios`, `Example-SwiftUI`, `Example-objc-01/02`, and the Flutter and React Native example Podfiles). |
| D2 | 为本仓库建一个瘦源码镜像（新仓库，对外动作）。 / Create a thin source mirror for this repository (a new repository, an outward action). |
| D3 | 步骤 7 已证实上述规则：只给两个仓库加 SemVer tag 不够，上游 CYLTabBarController 也要有版本 tag 且本包用 `from:` 依赖它（对外动作；先决定是否要做）。 / Step 7 confirmed the rule: SemVer tags on the two repositories are not enough, upstream CYLTabBarController also needs a version tag that this package depends on with `from:` (an outward action; decide first whether to do it). |
| `master` | A（推荐）：临时开强推；B：回滚；C：不动。A 解决普通 clone、CocoaPods 和 PR 可合并，不解决 SPM 体积。 / A (recommended): allow force pushes briefly; B: roll back; C: leave it. A fixes plain clones, CocoaPods and mergeable pull requests, not SPM size. |

**时间发现（2026-12-02）：** SwiftPM 的镜像缓存里 `4276a6da` 只在 `refs/pull/*`（15 个引用）下，没有分支或标签包含它，所以按 SwiftPM（mirror clone）解析 `09e923ae` 今天还能成功，但只在 GitHub 保留这些关闭 PR 的引用时成立；普通 clone（CocoaPods）已取不到它。 / **Timing finding (2026-12-02):** in the SwiftPM mirror cache `4276a6da` sits only under `refs/pull/*` (15 references), no branch or tag contains it, so a SwiftPM (mirror clone) resolve of `09e923ae` still works today, but only while GitHub keeps those closed-PR references; a plain clone (CocoaPods) no longer has it.

## 体积实测（2026-12-04，Linux，分支 `feat/spm-mirror`） / Size measured (2026-12-04, Linux, branch `feat/spm-mirror`)

| 中文 | English |
| --- | --- |
| 命令：`git count-objects -vH`、`git ls-tree -r -l HEAD`、`git ls-remote origin 'refs/heads/*' 'refs/pull/*' \| wc -l`。结果：浅度未限的 fetch 包 30.15 MiB；`HEAD` 跟踪文件合计约 56 MB；远端 51 个引用。最大的跟踪文件是 HarmonyOS 的 x86_64 调试引擎 `.so`（约 5 MB 一个，三个共约 14 MB），其次是 iOS 示例的启动图（约 3.3 MB、2.6 MB）。SwiftPM 消费者仍会克隆全部这些；只有 D2 的瘦源码镜像能去掉。`ci-screenshots` 分支（约 50 MB）和 HarmonyOS 调试 `.so` 是否迁出，仍是所有者的决定。未测：消费者冷缓存下载量（需要 swift）。 | Commands: `git count-objects -vH`, `git ls-tree -r -l HEAD`, `git ls-remote origin 'refs/heads/*' 'refs/pull/*' \| wc -l`. Result: the fetched pack is 30.15 MiB; the tracked files of `HEAD` total about 56 MB; the remote has 51 refs. The largest tracked files are the HarmonyOS x86_64 debug engine `.so` files (about 5 MB each, about 14 MB for three), then the iOS example's launch images (about 3.3 MB and 2.6 MB). A SwiftPM consumer still clones all of it; only the D2 thin source mirror removes it. Whether `ci-screenshots` (about 50 MB) and the HarmonyOS debug `.so` files move out stays the owner's decision. Not measured: a consumer's cold-cache download (needs swift). |

## Linux 上的 SwiftPM 实测（2026-12-04，Swift 6.1.3） / Measured with SwiftPM on Linux (2026-12-04, Swift 6.1.3)

| 中文 | English |
| --- | --- |
| 工具链：从 Docker Hub 官方镜像 `swift:6.1-noble` 解出（download.swift.org 被代理拒绝），`swift --version` 为 6.1.3，只能解析 manifest 与依赖，不能编译 UIKit。`swift package dump-package` 通过。 | Toolchain: unpacked from the official Docker Hub image `swift:6.1-noble` (download.swift.org is refused by the proxy); `swift --version` says 6.1.3. It parses manifests and resolves dependencies; it cannot compile UIKit. `swift package dump-package` passes. |
| **步骤 7 重做：`from:` 现在可用。** 本包（`feat/spm-mirror`）的本地 `file://` 副本加 tag `99.0.0`，消费者包 `from: "99.0.0"`，`swift package resolve` 解析成功（本包 99.0.0，CYLDeallocBlockExecutor-Swift 1.4.0）。2026-12-02 的“stable-version / unstable-version”错误已不再出现，因为本包现在按版本（`from: "1.100.2"`）依赖镜像。真正的 SemVer tag 仍需所有者发布。 | **Step 7 redone: `from:` works now.** A local `file://` copy of this package (`feat/spm-mirror`) tagged `99.0.0`, a consumer with `from: "99.0.0"`: `swift package resolve` succeeds (this package 99.0.0, CYLDeallocBlockExecutor-Swift 1.4.0). The 2026-12-02 "stable-version / unstable-version" error is gone because this package now depends on the mirror by version (`from: "1.100.2"`). A real SemVer tag is still the owner's to publish. |
| **体积（冷缓存，新 scratch 与 cache 路径，无 `Package.resolved`）：** 直接解析本包：repositories 122 MB、artifacts 713 MB、checkouts 516 MB、cache 321 MB；经 `from:` 的消费者：repositories 147 MB、artifacts 713 MB、checkouts 609 MB。解析出 `CYLTabBarController-Swift` 1.100.2、`lottie-spm` 4.6.1、`rive-ios` 6.31.0、`CYLDeallocBlockExecutor-Swift` 1.4.0，并下载了 `Lottie.xcframework.zip` 与 `RiveRuntime.xcframework.zip`。 | **Size (cold cache, new scratch and cache paths, no `Package.resolved`):** resolving this package directly: repositories 122 MB, artifacts 713 MB, checkouts 516 MB, cache 321 MB; a consumer through `from:`: repositories 147 MB, artifacts 713 MB, checkouts 609 MB. It resolved `CYLTabBarController-Swift` 1.100.2, `lottie-spm` 4.6.1, `rive-ios` 6.31.0 and `CYLDeallocBlockExecutor-Swift` 1.4.0, and downloaded `Lottie.xcframework.zip` and `RiveRuntime.xcframework.zip`. |
| **结论与风险：** 在 SwiftPM 6.1.3 上，`traits: []` 没有阻止 Lottie 与 Rive 的解析和下载（Package.swift 的条件依赖只影响构建，不影响解析）。镜像文档所称的 124 KB 在 6.1.3 上不成立；是否在 6.2 起被裁剪，这里没有测（Docker Hub 对 `swift:6.2-noble` 返回 429）。用 Xcode 26.x（其 Swift 版本以所有者机器为准）重测之前，不要把“`traits: []` 不下载 Lottie”写成事实。 | **Conclusion and risk:** on SwiftPM 6.1.3, `traits: []` did not stop Lottie and Rive from being resolved and downloaded (the conditional dependencies in the manifest affect the build, not the resolution). The 124 KB the mirror's document claims does not hold on 6.1.3; whether 6.2 and later prune them was not tested (Docker Hub answered 429 for `swift:6.2-noble`). Until it is re-measured with Xcode 26.x (its Swift version is whatever the owner's machine has), do not state "`traits: []` downloads no Lottie" as a fact. |
| **Swift 6.2.4 重测（同日，同样冷缓存、无 `Package.resolved`）：** 工具链同样来自 Docker Hub 官方镜像 `swift:6.2-noble`（`swift --version`：6.2.4）。`swift package resolve` 只解析 `CYLTabBarController-Swift` 1.100.2 与 `CYLDeallocBlockExecutor-Swift` 1.4.0，没有 `lottie-spm`、`rive-ios`，没有下载任何 xcframework：repositories 2.8 MB、artifacts 4 KB、checkouts 6.7 MB、cache 2.9 MB。Flutter 插件的 `Package.swift` 用 6.2.4 的 `dump-package` 通过。 | **Swift 6.2.4 re-measured (same day, same cold cache, no `Package.resolved`):** the toolchain also comes from the official Docker Hub image `swift:6.2-noble` (`swift --version`: 6.2.4). `swift package resolve` resolves only `CYLTabBarController-Swift` 1.100.2 and `CYLDeallocBlockExecutor-Swift` 1.4.0, no `lottie-spm`, no `rive-ios`, and downloads no xcframework: repositories 2.8 MB, artifacts 4 KB, checkouts 6.7 MB, cache 2.9 MB. The Flutter plugin's `Package.swift` passes `dump-package` on 6.2.4. |
| **修正上一行的结论：** 裁剪发生在 SwiftPM 6.2，不是 6.1。因此 `traits: []` 只对 Swift 6.2 及以上有“不下载引擎”的效果（Xcode 26.0 起带 Swift 6.2，以所有者机器的实际版本为准）；用 6.1.x 的消费者仍会下载约 0.7 GB。README 若写“不下载引擎”，要同时写最低工具链 6.2。 | **Correction of the previous row's conclusion:** the pruning arrives in SwiftPM 6.2, not 6.1. `traits: []` therefore drops the engine download only on a new enough toolchain (the next row says which: 6.3 is the dependable floor); a consumer on 6.1.x still downloads about 0.7 GB. If the README says "no engine is downloaded", it also names the minimum toolchain (6.3, see the next row). |
| **再修正（CYLTabBarController 会话的实测，2026-12-04，转述）：** 它在 Linux 上对 `CYLTabBarController-Swift` 1.100.2（`traits: []`）冷解析：Swift 6.1.2 取 lottie-spm 93 MB、rive-ios 26 MB、二进制 Lottie 208 MB 与 RiveRuntime 505 MB；6.2.3 取 lottie-spm 仓库 93 MB，无二进制、无 rive-ios；6.3.1 只取镜像与 CYLDeallocBlockExecutor-Swift（约 2.8 MB）；Xcode 27.2（Swift 6.4.2）干净。上面本机 6.2.4 的数据（无 lottie-spm）因此夹在 6.2.3 与 6.3.1 之间，一个补丁版本就可能不同，这里不下结论；可靠的下限是 Swift 6.3 / Xcode 27。上游已记录的 Xcode 26.6 “binary target 'Lottie' could not be mapped” 错误未复现、未诊断。包的 tag 1.100.2 不会重打；结构性修复（每个引擎一个包、空的默认 trait）是所有者对以后 tag 的决定。 | **Corrected again (the CYLTabBarController session's measurement, 2026-12-04, relayed):** its cold resolve of `CYLTabBarController-Swift` 1.100.2 with `traits: []` on Linux: Swift 6.1.2 fetched lottie-spm 93 MB, rive-ios 26 MB and the binaries Lottie 208 MB and RiveRuntime 505 MB; 6.2.3 fetched the lottie-spm repository, 93 MB, no binary and no rive-ios; 6.3.1 fetched only the mirror and CYLDeallocBlockExecutor-Swift (about 2.8 MB); Xcode 27.2 (Swift 6.4.2) was clean. The 6.2.4 figures above (no lottie-spm) therefore sit between 6.2.3 and 6.3.1, and one patch version may differ; no conclusion is drawn here. The dependable floor is Swift 6.3 / Xcode 27. Upstream's Xcode 26.6 error "binary target 'Lottie' could not be mapped" is not reproduced and not diagnosed. The tag 1.100.2 will not be re-tagged; a structural fix (one package per engine, an empty default trait) is the owner's decision for a later tag. |

## 测试条件标准（2026-12-04） / Test-readiness standard (2026-12-04)

| 中文 | English |
| --- | --- |
| **A 关（Linux，现在，全部通过才能交给 Mac）：** 1. 根与 Flutter 插件的 manifest 在 Swift 6.2.4 上 `dump-package` 通过。2. 根包 `traits` 关闭时冷 `resolve` 仍只取镜像与 CYLDeallocBlockExecutor-Swift（约 2.8 MB）。3. 每个迁移的示例，用只列出它所链接的产品的临时消费者 `Package.swift` 冷解析成功；没有 SwiftPM 产品的依赖是阻塞项，记录并保留其 Podfile，不自造镜像。4. 每个改过的 `.pbxproj` 能用 Ruby `xcodeproj` 打开（不保存）、没有悬空对象 ID、`objectVersion` 不变、不含 `Pods`、`[CP]`、`Pods-*.xcconfig`、`Pods_` 引用。5. `scripts/check-target-names.py` 0 冲突，`scripts/spm-api-surface.py` 退出码 0。6. 迁移的示例不再有 `pod install` 或 Podfile 出现在 `.github/workflows/` 与 `scripts/` 中。7. 工作流能被 Python `yaml` 解析，改过的脚本过 `shellcheck`。8. `update-docs-navigation.py` 干净。9. 下表“Static, not built”列出每个改动文件与它的 Mac 验证命令。 | **Gate A (Linux, now; all must pass before the hand-over to a Mac):** 1. The root and the Flutter plugin manifests pass `dump-package` on Swift 6.2.4. 2. A cold `resolve` of the root package with traits off still fetches only the mirror and CYLDeallocBlockExecutor-Swift (about 2.8 MB). 3. For each migrated example, a throwaway consumer `Package.swift` listing exactly the products it links resolves cold; a dependency with no SwiftPM product is a blocker: record it and keep its Podfile, no invented mirror. 4. Every edited `.pbxproj` opens with the Ruby `xcodeproj` gem (never saved), has no dangling object ID, keeps `objectVersion`, and holds no `Pods`, `[CP]`, `Pods-*.xcconfig` or `Pods_` reference. 5. `scripts/check-target-names.py` reports 0 clashes and `scripts/spm-api-surface.py` exits 0. 6. A migrated example has no `pod install` or Podfile left in `.github/workflows/` and `scripts/`. 7. Workflows parse with Python `yaml`; changed scripts pass `shellcheck`. 8. `update-docs-navigation.py` is clean. 9. The table "Static, not built" below lists every changed file with its Mac verification command. |
| **B 关（一个 Mac 会话一次性执行，不由 Linux 会话运行）：** 每次用干净的 derived data；`-resolvePackageDependencies`；在 Xcode 26 与 Xcode 27 上为模拟器构建每个迁移的示例；运行 `scripts/ci-spm-package-tests.sh` 与新测试；generic iOS Release 构建；每个示例的启动截图存入图片仓库；最后只推送一次、只读一次 CI。**评分：** 100 = A 与 B 全绿；60 = A 全绿且 Mac 提示词完整；低于 60 = A 有红项。 | **Gate B (one Mac session, once; not run by the Linux session):** a clean derived-data folder each time; `-resolvePackageDependencies`; a simulator build of each migrated example on Xcode 26 and Xcode 27; `scripts/ci-spm-package-tests.sh` and the new tests; a generic iOS Release build; a launch screenshot of each example stored in the image repository; then push once and read CI once. **Rubric:** 100 = A and B green; 60 = A green and the Mac prompt complete; below 60 = any A item red. |

## Gate A 结果与“Static, not built”（2026-12-04，Linux，Swift 6.2.4） / Gate A result and "Static, not built" (2026-12-04, Linux, Swift 6.2.4)

| 中文 | English |
| --- | --- |
| A1 根与 Flutter 插件 `dump-package` 均退出码 0。A2 根包冷 `resolve`：只解析 CYLDeallocBlockExecutor-Swift 1.4.0 与 CYLTabBarController-Swift 1.100.2，repositories 2852 KB、artifacts 4 KB。A3 迁移的两个示例只链接根包的 `CYLTableViewPlaceHolder` 产品（本地路径 `../..`），所以 A2 即其冷解析；`Example-Scenarios` 没有迁移（它链接 PAG、Rive、SVGA、GIF，SwiftPM 尚无对应路径，也依赖 `CollectionViewClassifyMenu`，其 SwiftPM 产品未核对），保留 Podfile。A4 两个 `.pbxproj` 用 Ruby `xcodeproj` 1.28.1 打开（未保存）：悬空 ID 0，`objectVersion = 46`，`Pods`、`[CP]`、`libPods` 引用 0。A5 `check-target-names.py` 0 冲突，`spm-api-surface.py` 退出码 0。A6 `.github/workflows` 与 `scripts` 中没有再为 `Example-objc-01/02` 运行 `pod install`（`ci-build-example.sh` 对没有 Podfile 的示例本来就跳过）。A7 `ios.yml` 能被 Python `yaml` 解析；本批没有改 shell 脚本；`shellcheck`、`actionlint` 在这台机器上没有安装，未运行。A8 导航脚本干净。A9 见下表。 | A1 The root and the Flutter plugin `dump-package` both exit 0. A2 Cold `resolve` of the root package resolves only CYLDeallocBlockExecutor-Swift 1.4.0 and CYLTabBarController-Swift 1.100.2: repositories 2852 KB, artifacts 4 KB. A3 The two migrated examples link only the root package's `CYLTableViewPlaceHolder` product (local path `../..`), so A2 is their cold resolve; `Example-Scenarios` is not migrated (it links PAG, Rive, SVGA and GIF, which have no SwiftPM path yet, and it needs `CollectionViewClassifyMenu`, whose SwiftPM product was not checked) and keeps its Podfile. A4 Both `.pbxproj` files open with the Ruby `xcodeproj` 1.28.1 (not saved): 0 dangling IDs, `objectVersion = 46`, 0 references to `Pods`, `[CP]`, `libPods`. A5 `check-target-names.py` 0 clashes, `spm-api-surface.py` exits 0. A6 No workflow or script runs `pod install` for `Example-objc-01/02` any more (`ci-build-example.sh` already skips it for a demo with no Podfile). A7 `ios.yml` parses with Python `yaml`; no shell script changed in this batch; `shellcheck` and `actionlint` are not installed on this machine and were not run. A8 The navigation script is clean. A9 See the table below. |

| 文件 / File | 改动 / Change | Mac 验证命令 / Mac verification |
| --- | --- | --- |
| `Examples/Example-objc-01/Example-objc-01.xcodeproj`, `Examples/Example-objc-02/Example-objc-02.xcodeproj` | VERIFIED 2026-12-05 (Xcode 27.2, resolve, simulator and generic iOS Release; Xcode 26.6 on CI): Pods phases and references removed, local package `../..` added | `xcodebuild -resolvePackageDependencies -project Examples/Example-objc-01/Example-objc-01.xcodeproj -scheme ExampleObjC01` and the same for 02, then `scripts/ci-build-example.sh Examples/Example-objc-01` / `-02` |
| `Examples/Example-objc-0{1,2}/Podfile`, `Podfile.lock`, `*.xcworkspace/contents.xcworkspacedata`, `instructions.md` | VERIFIED 2026-12-05: deleted Podfiles; each workspace lists only its project, and the scheme builds | open the workspace, the scheme builds |
| `Tests/CYLTableViewPlaceHolderTests/CYLSwiftPackageRuntimeTests.swift` | VERIFIED 2026-12-05 (Xcode 27.2, iOS 27.2 simulator, passed): new, public API only | `scripts/ci-spm-package-tests.sh` |
| `Tests/CYLTableViewPlaceHolderObjCTests/CYLBundleSelectorTests.m` | VERIFIED 2026-12-05 (Xcode 27.2, passed): new | `scripts/ci-spm-package-tests.sh` |
| `.github/workflows/ios.yml` | VERIFIED 2026-12-05 on CI (run 47465938445, head `5638f68e`): the Demo job installs pods only for `.` and `Example-Scenarios`; since 2026-12-05 the `pod lib lint` job is replaced by `SPM build` (`scripts/ci-spm-build.sh`, passed locally) | one CI run after the push |

### Prompt for a Mac session (Gate B, once)

| 中文 | English |
| --- | --- |
| 在 `feat/spm-mirror`（PR #46）上，一次性做完下面全部，用干净的 derived data，最后只推送一次、只读一次 CI：(1) 在 Xcode 26 与 Xcode 27 上对 `Example-objc-01`、`Example-objc-02` 先 `-resolvePackageDependencies`，再为模拟器构建；构建出错先看 `@import`、模块名与资源包（`Bundle.module`）。(2) `scripts/ci-spm-package-tests.sh`，重点看新增的 `CYLSwiftPackageRuntimeTests` 与 `CYLBundleSelectorTests`；这些测试是静态写的，编译错误按公开 API 修，不要为测试放宽访问级别。(3) generic iOS Release 构建。(4) 每个示例的启动截图，按 `assets` 规则存入图片仓库。(5) 用 Xcode 26 重测 `traits: []` 解析体积，并收集 “binary target 'Lottie' could not be mapped” 的诊断（`xcrun swift --version`、lottie-spm 版本、`du -sk repositories artifacts`、详细解析日志）。(6) 把结果写回本文档，A9 表的每一行标成已验证或写出失败原因。 | On `feat/spm-mirror` (PR #46), do all of this in one go with a clean derived-data folder, then push once and read CI once: (1) on Xcode 26 and Xcode 27, `-resolvePackageDependencies` and then a simulator build of `Example-objc-01` and `Example-objc-02`; for a build error look first at `@import`, module names and the resource bundle (`Bundle.module`). (2) `scripts/ci-spm-package-tests.sh`, watching the new `CYLSwiftPackageRuntimeTests` and `CYLBundleSelectorTests`; they were written statically, so fix a compile error against the public API and do not widen an access level for a test. (3) A generic iOS Release build. (4) A launch screenshot of each example, stored in the image repository per the `assets` rule. (5) Re-measure the `traits: []` resolve size with Xcode 26 and collect the diagnosis of "binary target 'Lottie' could not be mapped" (`xcrun swift --version`, the lottie-spm version, `du -sk repositories artifacts`, the verbose resolve log). (6) Write the results back into this document and mark each A9 row verified or give the failure. |
| **CI 实测（2026-12-04，run 47286892275，Xcode 26.6，SPM package tests）：** 静态编写的代码在 Xcode 26.6 上编译通过，`CYLBundleSelectorTests` 2/2、`CYLTabBarConsumerTests`、`CYLPhaseListTests` 与 `CYLSwiftPackageRuntimeTests` 中 5/6 通过；唯一失败是我的测试假设错误：场景 `TextOnly` 按设计没有图标。已改为只对 `TextOnly` 豁免图标检查，仍要求每个场景有真实文字。其余 A9 行（示例工程的构建、Release 构建、Xcode 27）仍未验证。 | **CI measurement (2026-12-04, run 47286892275, Xcode 26.6, SPM package tests):** the statically written code compiled on Xcode 26.6; `CYLBundleSelectorTests` 2/2, `CYLTabBarConsumerTests`, `CYLPhaseListTests` and 5 of 6 `CYLSwiftPackageRuntimeTests` passed. The one failure was a wrong assumption in my test: the scenario `TextOnly` has no icon by design. The icon check now skips only `TextOnly`; every scenario still needs real text. The other A9 rows (example project builds, the Release build, Xcode 27) are still unverified. |
| **CI 实测二（run 47286892275，头 `3b4308f9`，Xcode 26.6）：** `Demo Examples/Example-objc-01` 与 `Demo Examples/Example-objc-02` 成功：迁到 SwiftPM 的两个示例在 CI 上构建并截图了（A9 第一行转为已验证，Xcode 27、Release 构建仍未验证）。同一次运行里 `Accessibility` 失败于 `app.launch()` 的 “Failed to terminate org.cyl.placeholder.accessibility.host”（基础设施，非断言；本批没有改它）；`iOS 15 runtime`（run 47286892281）的 `testLargeTitleNavigationBarRefreshesAndRestoresTheTop` 在固定等待 0.6 秒后刷新次数为 0，而 8 个更早的 #46 头都通过，本批没有碰刷新代码，判断为时序不稳；测试改成等刷新回调（最多 10 秒），断言不变（UNVERIFIED: static）。 | **CI measurement 2 (run 47286892275, head `3b4308f9`, Xcode 26.6):** `Demo Examples/Example-objc-01` and `Demo Examples/Example-objc-02` succeeded: the two examples moved to SwiftPM built and were screenshotted on CI (A9 row 1 is verified; Xcode 27 and the Release build are not). In the same run `Accessibility` failed in `app.launch()` with "Failed to terminate org.cyl.placeholder.accessibility.host" (infrastructure, not an assertion; this batch did not touch it); `iOS 15 runtime` (run 47286892281) `testLargeTitleNavigationBarRefreshesAndRestoresTheTop` saw 0 refreshes after a fixed 0.6 s wait, while the 8 earlier #46 heads passed and this batch touches no refresh code, so it is judged a timing flake; the test now waits for the refresh callback (up to 10 s) with the assertion unchanged (UNVERIFIED: static). |

## Mac 一次性验证结果与 CI 替换（2026-12-05） / Mac batch results and CI replacement (2026-12-05)

| 中文 | English |
| --- | --- |
| 头 `307c3c7c`，Xcode 27.2（27B52），iOS 27.2 自有模拟器。通过：两个示例的 `-resolvePackageDependencies` 与 `scripts/ci-build-example.sh`（objc-02 含 UI 测试与本地化检查 136）；`scripts/ci-spm-package-tests.sh`；根包与两个示例的 generic iOS Release 构建；根 demo 构建与本地化检查 256；`scripts/accessibility-tests.sh` 两次。 | Head `307c3c7c`, Xcode 27.2 (27B52), own iOS 27.2 simulator. Passed: `-resolvePackageDependencies` and `scripts/ci-build-example.sh` for both examples (objc-02 with its UI tests and localization check, 136); `scripts/ci-spm-package-tests.sh`; generic iOS Release of the root package and both examples; the root demo with its localization check (256); `scripts/accessibility-tests.sh` twice. |
| Accessibility 的 `app.launch()` 失败（run 47286892275）本地两次都未复现，`testBadgeInAccessibleContainerIsReadOnItsOwn` 通过：判断为偶发。 | The Accessibility `app.launch()` failure (run 47286892275) did not reproduce in two local runs; `testBadgeInAccessibleContainerIsReadOnItsOwn` passed: judged a flake. |
| 冷解析（Swift 6.4.2，**不是**要求的 Xcode 26）：`swift package -v --scratch-path <new> --cache-path <new> resolve`；`du -sk`：repositories 2768、artifacts 0、checkouts 6120、cache 2928；只取 CYLTabBarController-Swift 1.100.2 与 CYLDeallocBlockExecutor-Swift 1.4.0。 | Cold resolve (Swift 6.4.2, **not** the requested Xcode 26): `swift package -v --scratch-path <new> --cache-path <new> resolve`; `du -sk`: repositories 2768, artifacts 0, checkouts 6120, cache 2928; only CYLTabBarController-Swift 1.100.2 and CYLDeallocBlockExecutor-Swift 1.4.0 were fetched. |
| 未做（需要维护者）：Xcode 26 本机构建、体积与 “Lottie could not be mapped” 诊断（本机只有 Xcode 27.2）；iOS 15 运行时（macOS 27 不支持），large-title 测试只能看 CI。 | Not done (needs the owner): Xcode 26 builds, size and the "Lottie could not be mapped" diagnosis on this Mac (only Xcode 27.2 is installed); the iOS 15 runtime (not supported on macOS 27), so the large-title test can only be seen on CI. |
| CI：`pod lib lint` 任务由 `SPM build` 取代（`scripts/ci-spm-build.sh`：Debug、Release × 模拟器、generic iOS，本地 4/4 通过）。**TODO，CI 不再检查：** 子 spec Lottie、LottieSwift、PAG、PAGEnterprise、Rive、SVGA、GIF（SwiftPM 尚无产品）与 podspec 文件本身。其他仍使用 CocoaPods 的任务（iOS 15 构建、单元测试、动画、根与 Scenarios 示例）保留。2026-12-05 起 `master` 的必需检查已由 `pod lib lint` 改为 `SPM build`；头 `5638f68e` 的全部检查在 CI 通过（含 `SPM build` 与 Accessibility）。`release.yml` 的 `mirror` 任务现在等待 `spm-check`（SwiftPM 构建与测试）；**TODO：** 尚未经过一次发版运行。2026-12-05 查询：CYLTabBarController-Swift 最新标签仍是 1.100.2，没有 1.100.3，动画缺口仍需上游与维护者。 | CI: the `pod lib lint` job is replaced by `SPM build` (`scripts/ci-spm-build.sh`: Debug and Release × simulator and generic iOS, 4 of 4 passed locally). **TODO, no longer checked by CI:** the subspecs Lottie, LottieSwift, PAG, PAGEnterprise, Rive, SVGA, GIF (no SwiftPM product yet) and the podspec file itself. The other jobs that still use CocoaPods (iOS 15 build, unit tests, animation, the root and Scenarios demos) stay. Since 2026-12-05 `master` requires `SPM build` instead of `pod lib lint`; every check of head `5638f68e` passed on CI (including `SPM build` and Accessibility). The `mirror` job of `release.yml` now waits for `spm-check` (SwiftPM build and tests); **TODO:** no release has run it yet. Checked 2026-12-05: the newest CYLTabBarController-Swift tag is still 1.100.2, there is no 1.100.3, so the animation gap stays with upstream and the owner. |

### CI 结果与变基后的复测（2026-12-05） / CI results and the retest after the rebase (2026-12-05)

| 中文 | English |
| --- | --- |
| CI 头 `307c3c7c`：`iOS 15 runtime`（run 47420430195）通过，即 large-title 修复在 iOS 15 上通过一次；run 47420430171 中已完成的任务全部成功（含 `pod lib lint`、SPM 包测试、iOS 15 构建、动画 PAG），其余因新推送被取消。 | CI on `307c3c7c`: `iOS 15 runtime` (run 47420430195) passed, so the large-title fix passed once on iOS 15; every job of run 47420430171 that finished succeeded (including `pod lib lint`, the SPM package tests, the iOS 15 build and the PAG animation jobs), the rest were cancelled by the newer push. |
| 变基到 `595ef88d`（角标清除修复）后在本机复测：`scripts/accessibility-tests.sh` 两次、包测试、4 个 SwiftPM 构建、单元测试。 | Retested locally after the rebase onto `595ef88d` (the badge-clearing fix): `scripts/accessibility-tests.sh` twice, the package tests, the 4 SwiftPM builds and the unit tests. |

### CYLTabBarController 会话对十个问题的答复（2026-12-05，另一会话转述） / The CYLTabBarController session's answers to ten items (2026-12-05, a peer message)

| 中文 | English |
| --- | --- |
| 1.100.3（traits Lottie 默认、Rive、PAG、SVGA）仍只是计划，无日期，需维护者批准 tag；已发布的镜像 tag 只有 1.100.0–1.100.2。只链接 `CYLAnimatedItem` 就能播放引擎：已在候选提交 `42b151f0`（PR #824）中，版本号由维护者决定；在此之前链接 product `CYLTabBarController`。 | 1.100.3 (traits Lottie, the default, Rive, PAG, SVGA) is still only planned, with no date, and the tag needs the owner; published mirror tags are 1.100.0 to 1.100.2. Playing with only `CYLAnimatedItem` is already in the candidate commit `42b151f0` (PR #824), the version number is the owner's; until then link the product `CYLTabBarController`. |
| PAGEnterprise：SwiftPM 上没有，也没有计划日期。LottieSwift：没有别名，用 trait `Lottie`；GIF 总是编译。`CYLFlatDesignTabBar`：没有单独 product，源码在 product `CYLTabBarController` 内。iOS 15.0：manifest 声明 `.v15`，全部 trait 同时开启与 iOS 15 模拟器运行时未验证。 | PAGEnterprise: not available under SwiftPM, no dated plan. LottieSwift: no alias, use trait `Lottie`; GIF is always built. `CYLFlatDesignTabBar`: no separate product, its sources are in the product `CYLTabBarController`. iOS 15.0: the manifest says `.v15`; all traits together and an iOS 15 simulator runtime are not verified. |
| `ee8ed370`（含于 tag 1.100.0）与 Dealloc `7c636dde`（tag 1.4.0）可继续 fetch。素材 `tab_list.svga`、`icons.riv` 在 `ee8ed370` 与 tag 1.100.0 上（`tab_list.svga` 不在 master）；`tab_home.pag` 由其 `scripts/fetch-animation-resources.py` 下载。 | `ee8ed370` (in tag 1.100.0) and Dealloc `7c636dde` (tag 1.4.0) stay fetchable. The fixtures `tab_list.svga` and `icons.riv` exist at `ee8ed370` and tag 1.100.0 (`tab_list.svga` is not on master); `tab_home.pag` is downloaded by their `scripts/fetch-animation-resources.py`. |
| Xcode 26.6 的 “Lottie could not be mapped”：他们未复现；转述的 CI 现象是首次冷解析失败、第二次成功，根因未知。`traits: []` 关引擎的最低工具链：他们的 README 写 Swift 6.3。 | The Xcode 26.6 "Lottie could not be mapped" error: not reproduced by them; a relayed CI observation says the first cold resolve fails and the second succeeds, root cause unknown. Minimum toolchain for engine-off `traits: []`: their README says Swift 6.3. |

![iOS 27.2 SwiftPM launch screens, 307c3c7c, 2026-12-05](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/ios-27.2-iphone18pro-spm-gate-b-launch-307c3c7c-20261205-sheet.png)

## Flutter iOS 示例两种方式构建（2026-12-05 至 06） / Flutter iOS example built both ways (2026-12-05 to 06)

`master` `81aabdee`, Flutter 3.47.9, Xcode 27.2, `flutter build ios --no-codesign`（未签名真机构建 / unsigned device build）。只构建，未运行 / Built only, never run.

| 中文 | English |
| --- | --- |
| **CocoaPods（仓库现状）：** 成功，`Runner.app` 36.4 MB。 | **CocoaPods (as committed):** succeeded, `Runner.app` 36.4 MB. |
| **SwiftPM，固定的 `flutter_cyltabbar@ee8ed370`：** 失败。其 `Package.swift` 依赖 `path: "../../../.."`，经 Flutter 符号链接落到示例的 `ios/Flutter`：`the package manifest at '.../example/ios/Flutter/Package.swift' cannot be accessed`。本仓库插件没有这个问题，示例有。 | **SwiftPM with the pinned `flutter_cyltabbar@ee8ed370`:** failed. Its `Package.swift` depends on `path: "../../../.."`, which lands in the example's `ios/Flutter` through Flutter's symlink: `the package manifest at '.../example/ios/Flutter/Package.swift' cannot be accessed`. This repository's plugin does not have the path; the example does. |
| **SwiftPM + 本地覆盖到 `06ad6e1f`：** 依赖解析通过，随后失败 `Exception: Xcode workspace not found`：`example/ios/Runner.xcworkspace` 未提交。 | **SwiftPM with a local override to `06ad6e1f`:** packages resolved, then `Exception: Xcode workspace not found`: `example/ios/Runner.xcworkspace` is not committed. |
| **再加一个临时 workspace：** 成功，`Runner.app` 37.5 MB。 | **With a temporary workspace added:** succeeded, `Runner.app` 37.5 MB. |
| **临时改动（未提交）：** pubspec `enable-swift-package-manager: true`、`dependency_overrides`、删除 Podfile 中的 `pod` 行、workspace。Flutter 仍提示示例有 CocoaPods 集成需手动迁移。 | **Temporary edits (not committed):** pubspec `enable-swift-package-manager: true`, `dependency_overrides`, the `pod` lines removed from the Podfile, the workspace. Flutter still reports CocoaPods integration to migrate by hand. |
| **磁盘占用（`du -sk build/ios/SourcePackages`，不是下载字节数）：** 共 1551772 KB；其中完整仓库 `CYLTableViewPlaceHolder`（`branch: master`）1176636 KB，`lottie-spm` 93360 KB，artifacts 207584 KB。 | **Disk usage (`du -sk build/ios/SourcePackages`, not bytes downloaded):** 1551772 KB in total; the full `CYLTableViewPlaceHolder` repository (`branch: master`) 1176636 KB, `lottie-spm` 93360 KB, artifacts 207584 KB. |
| **解析结果：** CYLTabBarController-Swift 1.100.2、CYLDeallocBlockExecutor-Swift 1.4.1、lottie-spm 4.6.1；应用链接了 `Lottie.framework`，没有 RiveRuntime。动画是否可用未验证。 | **Resolved:** CYLTabBarController-Swift 1.100.2, CYLDeallocBlockExecutor-Swift 1.4.1, lottie-spm 4.6.1; the app links `Lottie.framework`, no RiveRuntime. Whether any animation plays is unverified. |
| **已完成（2026-12-06，#51）：** 示例固定版本已改到 `6009bbe4`（tag 1.100.5，含上游路径修复）。同日用它做 SwiftPM 构建：成功，`Runner.app` 38.6 MB，不需要版本覆盖；仍需上面的其他临时改动。以上各行保留为当时 `ee8ed370` 的记录。 | **Done (2026-12-06, #51):** the example is repinned to `6009bbe4` (tag 1.100.5, which has the upstream path fix). A SwiftPM build with it the same day succeeded, `Runner.app` 38.6 MB, with no version override; the other temporary edits above are still needed. The rows above stay as the record for `ee8ed370`. |
| **TODO：** 提交 workspace 与 Podfile 迁移后再默认开启 SwiftPM；插件改用瘦镜像的版本号（`from:`），避免检出完整仓库（`SourcePackages` 中磁盘占用 1176636 KB，下载量未单独测量）。 | **TODO:** commit the workspace and the Podfile migration before turning SwiftPM on by default; make the plugin depend on a version of the thin mirror (`from:`) so it no longer checks out the full repository (1176636 KB on disk in `SourcePackages`; bytes downloaded not measured). |

## Handoff: static items to verify by hand (2026-12-06, written on Windows, UNVERIFIED) / 交接：待手动验证的静态改动

Branch `win/static-spm-unverified`. None of it was built, resolved or run. Paste-ready for one Mac session; run in this order, stop at the first red, and revert only the row that failed.

| Step | Command (repository root) | Pass signal | If it fails |
| --- | --- | --- | --- |
| 0. Toolchain | `swift --version` | Swift 6.2.4 or later, 6.3 preferred (tools 6.1 is needed for traits; on 6.1.x `traits: []` still downloads Lottie and Rive, so steps 2 and 4 can go red for that reason alone) | use a newer Xcode, do not revert |
| 1. Manifest | `swift package dump-package > dump.json && grep -i -A2 '"traits"' dump.json` | exits 0; the traits `Lottie`, `Rive`, `PAG`, `SVGA` and a `default` that enables none appear (`swift package show-traits` may also work; it was not confirmed) | revert `Package.swift` and `README.md` (rows 1, 2) |
| 2. Engines off | `rm -rf .build && swift package resolve && git diff --stat Package.resolved` | resolves; `.build/checkouts` holds no `lottie-spm`, `rive-ios`, `pag-ios`, `SVGAPlayer-Lite`; if `Package.resolved` changed (for example the `originHash`), commit the regenerated file (it is Mac-owned) | the dependency `traits:` list is wrong: compare with the 1.100.5 manifest |
| 2b. Examples' resolved files | for each migrated example: `xcodebuild -resolvePackageDependencies` against the local package, then `git status` | no `Package.resolved` changed; if one did (the manifest change can alter its `originHash`), commit it | the examples pin a different package state: regenerate and commit |
| 3. Engine on, through a URL | `git clone <this repository> /tmp/ph && git -C /tmp/ph checkout win/static-spm-unverified`; a scratch consumer whose `Package.swift` has `.package(url: "file:///tmp/ph", branch: "win/static-spm-unverified", traits: ["Lottie"])` and a target using the product `CYLTableViewPlaceHolder`; `swift package resolve` there | `.build/checkouts/lottie-spm` appears (a URL dependency, so no path-dependency limit and no download of the 1.1 GB history of the main repository beyond this clone) | the traits do not union through the forwarding: the dependency `traits:` list is wrong |
| 4. Build | `scripts/ci-spm-build.sh` and `scripts/ci-spm-package-tests.sh` | both exit 0 | `Package.swift` regression: revert row 1 |
| 5. CocoaPods regression (the example's current default) | in `CrossPlatform/flutter_cylplaceholder/example`: `flutter build ios --no-codesign`, then `git status` | builds; `git status` is clean. If `pod install` rewrote the tracked `Runner.xcworkspace` (it adds the Pods project), commit that version, or drop row 4 | row 4 breaks the default path: revert the two `Runner.xcworkspace` files |
| 6. Flutter plugin on SwiftPM | same directory: `flutter config --enable-swift-package-manager`, `flutter build ios --no-codesign` | builds; the log resolves `CYLTableViewPlaceHolder-Swift` 2.0.0 | revert the plugin `Package.swift` (row 3); a missing symbol means 2.0.0 is too old for the plugin sources: wait for a new mirror tag |
| 7. Workspace | same build, with SwiftPM on, no temporary workspace added | no `Xcode workspace not found` | revert the two `Runner.xcworkspace` files (row 4) |
| 8. Row 5 | let Flutter migrate the example (`flutter build ios` with the flag on, follow its message), commit the result | the Podfile and `Pods` references are gone, the build passes | leave the example on CocoaPods |

**Not verified by this handoff:** anything on Android, HarmonyOS, the mini program or React Native (untouched); the Xcode 26 and 27 matrix; CI. No release carried the traits at the time, so step 3 had to wait for the next mirror tag. (Update 2026-12-26: the mirror tags 2.0.1 to 2.0.5 declare the traits; 2.0.0 does not.)
