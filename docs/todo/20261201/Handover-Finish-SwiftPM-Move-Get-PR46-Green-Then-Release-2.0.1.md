# Next developer: finish the SwiftPM move, get PR #46 green, then release 2.0.1

Written 2026-12-04 (Friday) by the departing developer's Windows session ("Windows/CYLTableViewPlaceHolder").
Repository: <https://github.com/ChenYilong/CYLTableViewPlaceHolder>. Working branch: `feat/spm-mirror`, [PR #46](https://github.com/ChenYilong/CYLTableViewPlaceHolder/pull/46) into `master`. It is the only open pull request.

**Folder rule.** `docs/todo/<YYYYMM><WW>/`, `WW = ceil(day / 7)`. 2026-12-04 is in week 1 of December 2026: `20261201`. One file per folder; if it exists, append to it.

**Earlier hand-over (still useful for platform chapters and rules):** [2026-11-26](../20261104/Handover-Merge-Open-PRs-Publish-Packages-Close-Port-Gaps.md). Where the two disagree, this file is newer.

**How much to trust this file.** Nothing was built or run on iOS in the last session (Windows). Rows marked "from 2026-11-26, not re-checked" were copied, not verified.

## 1. What to do next, in this order

1. **SonarCloud gate on PR #46 is ERROR** (2026-12-04: the dead ignore lines are removed from `.sonarcloud.properties`; only the UI step below is left) (head `b3e11a70`: 1 vulnerability, `swift:S7694` on `CrossPlatform/flutter_cylplaceholder/ios/cyl_table_view_place_holder/Package.swift`). The `sonar.issue.ignore.multicriteria` lines added to `.sonarcloud.properties` did **not** work. Mark the finding "Accepted" in the SonarCloud UI (needs project admin), or find another fix, then remove the dead ignore lines.
2. **Get CI green on the head of #46.** At `b3e11a70` most jobs were pending (macOS runners queue for hours). Only `shellcheck`, `Docs navigation` and `Localization files` had passed. Check that the iOS 15 runtime test `testLargeTitleNavigationBarRefreshesAndRestoresTheTop` passes, twice if possible.
3. **Fix the README before merging:** it tells users to turn on a "Swift Package trait", and this package has **no trait**.
4. **Mac work (iOS):** move the four iOS examples and CI from CocoaPods to SwiftPM, replace `pod lib lint`, build the Flutter plugin both ways. Prompt: [Swift-Package-Support](../../Swift-Package-Support.md), "Prompt for a Mac session".
5. **Wait for CYLTabBarController `1.100.3`** (SVGA and PAG traits, not published), then forward traits in the root `Package.swift` and add the Rive refresh header target. Animation through `CYLAnimatedItem` alone needs their `1.101.0`.
6. **Release 2.0.1** (needs the owner's approval): the mirror job of `release.yml` has never run; it uses the secret `SWIFT_MIRROR_TOKEN` (fallback `SPM_MIRROR_TOKEN`).

## 2. Rules you must follow

- Full rules: [AGENTS.md](../../../AGENTS.md) and [docs/instructions](../../instructions/). Reply in Chinese starting `Hi, <Mac|Windows>/CYLTableViewPlaceHolder:`.
- Never merge, tag, release or publish without the owner's approval. Push only to a branch that has an open pull request.
- Commits in git cz style, English, with the author line `By @ChenYilong <...>` as in the history.
- Windows owns Android, HarmonyOS, mini program, Flutter and React Native; a Mac owns iOS (Podfiles, locks, Tests, `Package.swift`, release).
- Every commit: check unfinished runs of open PRs and cancel superseded ones ([ci.md](../../instructions/ci.md)).
- iOS examples and CI use SwiftPM, not CocoaPods ([examples.md](../../instructions/examples.md)); no example target may have a package target's name.
- The history of this repository was rewritten (screenshots moved to `ChenYilong/ChenYilong`, all commit ids changed). **Never merge a pre-rewrite branch or clone.** Re-clone old checkouts.

## 3. Scores (advisor estimate, 2026-12-04, from session evidence; nothing built on iOS)

- **Project progress: 74 / 100** (84 on 2026-11-26). It fell because the scope grew: the owner decided on 2026-12-04 that iOS moves to SwiftPM only. iOS core and the ports are mostly done; the SwiftPM move is about 40% done and its engines are blocked upstream.
- **Release readiness: 44 / 100** (50 on 2026-11-26). The advisor gave 45; one point was taken off because the Sonar re-scan then failed.
- **SwiftPM feature retention: 51 / 100**, 60 to pass (a different yardstick, in [Swift-Package-Support](../../Swift-Package-Support.md)).

| Criterion | Points | Now | Miss points |
| --- | --: | --: | --- |
| CI green on the release head | 20 | 8 | #46 head never seen green; runs cancelled or queued; large-title fix unverified |
| SwiftPM path delivers what the README says | 20 | 6 | engines 2/25; examples still on CocoaPods; Flutter unbuilt |
| CocoaPods path (examples and CI still use it) | 10 | 4 | dependencies not on trunk; `:commit` pins; README no longer documents it |
| Non-iOS ports | 20 | 16 | HarmonyOS right-to-left badge and glass pill; Android launch image |
| SonarCloud gate | 5 | 1 | ERROR on `b3e11a70` |
| Documents truthful | 10 | 5 | README traits claim; stale "21/100" status line; Task-Log headings that contradict themselves |
| Release mechanics | 10 | 3 | mirror job never run; secret fallback unverified; 2.0.1 tag needs the owner |
| Owner decisions closed | 5 | 1 | section 6 |
| **Total** | **100** | **44** | |

## 4. Branches

No branch is "open" except #46. All remote branches that exist on 2026-12-04:

| Branch | Progress | TODO |
| --- | --: | --- |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/feat/spm-mirror> (PR #46, 23+ commits ahead of master) | 55% | Section 1, items 1 to 6 |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/master> | released line; iOS run of `2a768bfb` succeeded | Gets #46. Turn "Allow force pushes" off (owner) |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/feat/android-refresh-port-followup> (PR #31 merged) | 100% of code | 6 docs-only commits of 2026-12-01 are not on master by patch id (`46dbb436`, `adf7d475`, `5e94740a`, `e1dd6b50`, `d8658da6`, `69024e6a`: tab cover icon rule and task records). Check whether their text is already on master, port what is missing, then delete |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/ci-screenshots> | CI artifact branch | Written by CI, not for development. **389 files, about 50 MB in its tree.** SwiftPM clones every branch, so consumers download it: see section 6 |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/claude/serene-darwin-h01oa6> | 100% (0 ahead) | Delete after owner approval |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/dependabot/github_actions/actions-a5cde2f575> (#40 closed) | 100% (0 ahead) | Delete; check the action versions once |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/feat/android-refresh-port> (#36 closed) | 100% (38 patch-unique commits after the rewrite, superseded: Task-Log 2026-11-28 `merge -s ours`) | Delete (approved 2026-12-04, pending: the session's proxy refused it) |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/feat/harmony-example-taglist> (#39 merged) | 100% | Delete (approved 2026-12-04, pending: the session's proxy refused it) |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/feat/harmony-missing-resource-bar> (#37 merged) | 100% | Delete (approved 2026-12-04, pending: the session's proxy refused it) |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/feat/red-bar-debug-guard> (#38 merged) | 100% | Delete (approved 2026-12-04, pending: the session's proxy refused it) |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/feat/repin-tabbar-a707c1ff> (#42 closed, superseded) | 100% (0 ahead) | Delete (approved 2026-12-04, pending: the session's proxy refused it) |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/feat/spm-core> (#43 merged) | 100% | Delete (approved 2026-12-04, pending: the session's proxy refused it) |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/fix/ios-swift-todos-placeholder> (#35 merged) | 100% | Delete (approved 2026-12-04, pending: the session's proxy refused it) |
| <https://github.com/ChenYilong/CYLTableViewPlaceHolder/tree/win/mp-icon-color> (#41 closed, superseded) | 100% (0 ahead) | Delete (approved 2026-12-04, pending: the session's proxy refused it) |

## 5. TODO list

### 5.1 SwiftPM (the main work)

| TODO | Owner | State |
| --- | --- | --- |
| iOS examples (`Example-objc-01`, `-02`, `-Scenarios`, `-SwiftUI`) on SwiftPM; delete Podfiles and locks | Mac | not started (`Example-SwiftUI` already uses the local package) |
| CI: remove `pod install`, `pod lib lint`, CocoaPods caches; add Debug and Release, simulator and generic iOS SwiftPM checks | Mac | not started |
| Release script: after iOS, Flutter's SwiftPM release (`from:` instead of `branch: "master"`, `flutter pub publish --dry-run`) | Mac | not started |
| Build the Flutter plugin through SwiftPM and through CocoaPods (Flutter 3.44 or later); test the trait union through a path dependency | Mac | written, never built |
| Forward traits `Lottie`, `SVGA`, `PAG`, `Rive` in `Package.swift` (tested line in Swift-Package-Support) | Windows writes, Mac builds | waits for tab bar `1.100.3` |
| Rive refresh header as its own target with its own `rive-ios` dependency | Mac | waits |
| `PAGEnterprise`: planned by the tab bar for `1.101.0`, unchecked; do not promise it | tab bar | open |
| Verify with an Objective-C `@import` test the 48 headers the API script counts as "swift"; decide `NSBundle+CYLRefresh.h` | Mac | open (`python3 scripts/spm-api-surface.py` exits 1) |
| Privacy manifest bundle name; framework auto-linking; game headers on a simulator; runtime tests of refresh, HUD, status view, network monitor | Mac | open |
| React Native documents: say it stays on CocoaPods (no SwiftPM path) | any | open |
| Wire `scripts/check-target-names.py` into CI (the API script only after its open item) | any | open |

### 5.2 Other open items

| TODO | State |
| --- | --- |
| HarmonyOS: re-check the "+99" badge with right-to-left layout and the glass pill under the leftmost tab at `ee8ed370` | not checked |
| Android native launch image not re-checked; decide on the plain peach splash frame before it (Flutter, React Native) | open |
| `check_screenshots.py` rejects `wechat-miniprogram-smartrefresh.png` in the image repository | open |
| `scripts/free-ram-windows.ps1` gaps (baidu, OneDrive, Copilot, jetbrains, llama-server, lock reset); dimming unverified | open |
| Move the commit pins to unversioned pods only when CocoaPods trunk lists them (may be moot after the SwiftPM move) | open |
| CYLTabBarController sessions: send the Xcode `traits: []` result, `1.100.3` tag and shas | waiting |
| A release request (patch release plus mirror tag, release script test) was queued to a Mac session that was offline | not answered |

### 5.3 Task-Log entries still marked TODO, since 2026-11-26

Generated from the headings of [Task-Log](../../Task-Log.md); read the entry for its missing points. Some headings say TODO in one language and DONE in the other (for example the 2026-11-30 wave gradient and light/dark entries): verify, then fix the heading.

- 2026-11-26 CI failures: Unit tests and the three Animation jobs of run 45566803410 (TODO)
- 2026-11-26 Hand-over document: iOS chapter, iOS table cells, whole-project score (TODO)
- 2026-11-27 Hand-over iOS priority 1: merge PR #35 into the integration branch (TODO)
- 2026-11-27 Android example tab bar: icon tint and a dark bar in dark mode (TODO)
- 2026-11-27 Mini program: cyl-animated-item copy synced to the Cartfile pin b0887513 (TODO)
- 2026-11-27 Hand-over iOS TODOs 8 and 9 (section 5.6.3) (DONE / not needed)
- 2026-11-27 React Native iOS: second-floor flags, same race as `refreshing`? (TODO)
- 2026-11-27 Android core does not compile on CYLTabBarController dd691795 (refreshColors clash) (TODO)
- 2026-11-27 CI check: Android red from a new engine commit, a flaky pinned-header test (TODO)
- 2026-11-27 All-platform API score review by the advisor, then implement to 100 (TODO)
- 2026-11-28 CI errors of every open pull request, and repin CYLTabBarController (TODO: fixes pushed, CI re-run pending)
- 2026-11-28 Watch CI for one hour, keep fixing; fix the CI of CYLTabBarController and CollectionViewClassifyMenu (TODO)
- 2026-11-29 监看 CI 一小时并修复错误 (TODO) / 2026-11-29 Watch CI for one hour and fix errors (TODO)
- 2026-11-29 读取近期文档中的 TODO 并继续修复 (DONE) / 2026-11-29 Collect the TODOs of recently updated docs and fix them (DONE)
- 2026-11-29 macOS 修复 iOS 缺陷 TODO (TODO) / 2026-11-29 Fix the iOS defect TODOs on macOS (TODO)
- 2026-11-29 修正回复问候语规则 (TODO) / 2026-11-29 Fix the reply-greeting rule (TODO)
- 2026-11-29 用 hook 强制读取范围 (TODO) / 2026-11-29 Enforce the reading scope with a hook (TODO)
- 2026-11-29 第二次监看 CI 一小时并修复错误 (TODO) / 2026-11-29 Watch CI for one hour again and fix errors (TODO)
- 2026-11-29 macOS 监看 CI 一小时并修复错误 (TODO) / 2026-11-29 macOS: watch CI for one hour and fix errors (TODO)
- 2026-11-29 读取 CI 诊断结果并继续修复 (TODO) / 2026-11-29 Read the CI diagnostics and keep fixing (TODO)
- 2026-11-29 repin CYLTabBarController，角标只用 CYLBadge 实现 (TODO) / 2026-11-29 Repin CYLTabBarController and draw badges only with CYLBadge (TODO)
- 2026-11-29 修复 CI 错误 (TODO) / 2026-11-29 Fix the CI errors (TODO)
- 2026-11-29 Android 和鸿蒙占位页角标改用 cylbadge (TODO) / 2026-11-29 Draw the Android and HarmonyOS placeholder badges with cylbadge (TODO)
- 2026-11-30 恢复 PR #31 的 CI 检查并修复失败 (TODO) / 2026-11-30 Bring back the CI checks of PR #31 and fix the failures (TODO)
- 2026-11-30 整合本地未提交改动，完成鸿蒙角标迁移 (TODO) / 2026-11-30 Fold in the uncommitted local changes and finish the HarmonyOS badge migration (TODO)
- 2026-11-30 排查 f9bf1bdf 的 Accessibility 失败 (TODO) / 2026-11-30 Investigate the Accessibility failure on f9bf1bdf (TODO)
- 2026-11-30 盯 PR #31 的 CI 一小时并修复错误 (TODO) / 2026-11-30 Watch the CI of PR #31 for one hour and fix errors (TODO)
- 2026-11-30 再盯 PR #31 的 CI 一小时并修复错误 (TODO) / 2026-11-30 Watch the CI of PR #31 for another hour and fix errors (TODO)
- 2026-11-30 补齐 PR #31 合并评分的缺分项（Windows 部分）(TODO) / 2026-11-30 Close the Windows share of the PR #31 merge-readiness gaps (TODO)
- 2026-11-30 新增 `resources` 规则并统一各平台核心资源图 (TODO) / 2026-11-30 Add the `resources` rule and make every port's core images match iOS (TODO)
- 2026-11-30 统一各端示例启动页 (TODO) / 2026-11-30 Give every example the same launch screen (TODO)
- 2026-11-30 合并评分缺失项与 TabBar 上方截断 (TODO) / 2026-11-30 merge-readiness gaps and the band cut off above the tab bar (TODO)
- 2026-11-30 占位图图标默认黑白与 repin 范围 (TODO) / 2026-11-30 black or white default placeholder icon, and the repin scope (TODO)
- 2026-11-30 线条图标跟随 defaultIconColor (TODO) / 2026-11-30 built-in line icons follow defaultIconColor (TODO)
- 2026-11-30 Android 角标裁剪与深色示例页 (TODO) / 2026-11-30 clipped Android badges and the dark example page (TODO)
- 2026-11-30 固定到只带修复的 CYLTabBarController 提交 (TODO) / 2026-11-30 repin to the fix-only CYLTabBarController commit (TODO)
- 2026-11-30 渐变背景波浪动效 (TODO, CI on the new head not seen, 85/100) / 2026-11-30 moving wave gradient background (DONE, 90/100)
- 2026-11-30 背景随白天与暗黑模式切换 (DONE, 90/100) / 2026-11-30 background follows light and dark mode (TODO)
- 2026-11-30 非 iOS 示例移植液态玻璃与渐变背景 (TODO, 76/100) / 2026-11-30 port Liquid Glass and the gradient to the non-iOS examples (TODO)
- 2026-11-30 减弱动态效果下的成功图标与合并缺分项 (TODO) / 2026-11-30 Success icon under Reduce Motion, and the merge points (TODO)
- 2026-11-30 合并缺口：小程序角标从右到左镜像与 G5 固定版本分叉 (TODO, 40/100) / 2026-11-30 merge gaps: mini program badge right to left, and the split pins of gate G5 (TODO)
- 2026-11-30 仓库外文件读取权限规则 (TODO) / 2026-11-30 rule for reading files outside the repository (TODO)
- 2026-11-30 非 iOS 默认图标颜色与线条图标跟随应用颜色 (TODO) / 2026-11-30 Default icon color and line icon color on the non-iOS ports (TODO)
- 2026-11-30 Flutter 固定版本换到 9cb6a1b3 (TODO, 70/100) / 2026-11-30 repin Flutter to 9cb6a1b3 (TODO)
- 2026-11-30 向我提问前先由 advisor 审核 (TODO) / 2026-11-30 the advisor reviews questions before they reach the owner (TODO)
- 2026-11-30 默认授权 Bash 的 hook 操作 (TODO, 70/100) / 2026-11-30 authorize Bash hook operations by default (TODO)
- 2026-12-01 小程序固定版本换到 9cb6a1b3 与 Windows 钩子检查 (TODO, 80/100) / 2026-12-01 repin the mini program to 9cb6a1b3 and check the hooks on Windows (TODO)
- 2026-12-01 继续修复 PR #31 合并到 master 的缺失项 / 2026-12-01 Keep fixing the missing points to merge PR #31 into master (TODO)
- 2026-12-01 Android 角标截图与从右到左修复 (TODO, 90/100) / 2026-12-01 Android badge captures and the right-to-left fix (TODO)
- 2026-12-01 小程序 AppID 规则与开发者工具验证 (TODO, 85/100) / 2026-12-01 Mini program AppID rule and DevTools verification (TODO, 85/100)
- 2026-12-01 鸿蒙角标位置对比与从右到左检查 (TODO, 90/100) / 2026-12-01 HarmonyOS badge anchor comparison and right to left check (TODO)
- 2026-12-01 换到 CYLTabBarController a707c1ff (TODO, 70/100) / 2026-12-01 repin to CYLTabBarController a707c1ff (TODO)
- 2026-12-02 释放 RAM, Windows 章节 (TODO, 85/100) / 2026-12-02 Free RAM, Windows section (TODO)
- 2026-12-02 全部换到 09e923ae (TODO, 70/100) / 2026-12-02 Move every platform to 09e923ae (TODO)
- 2026-12-02 副本跟随 7ddef91a (TODO, 75/100) / 2026-12-02 Copies follow 7ddef91a (TODO)
- 2026-12-02 副本跟随 ee8ed370 (TODO, 75/100) / 2026-12-02 Copies follow ee8ed370 (TODO)
- 2026-12-02 Android 依赖 CYLDeallocBlockExecutor 1.4.0 (TODO, 85/100) / 2026-12-02 Android depends on CYLDeallocBlockExecutor 1.4.0 (TODO)
- 2026-12-04 iOS 15 runtime: 大标题测试等待结束状态 (TODO, 55/100) / 2026-12-04 iOS 15 runtime: large title test waits for the end state (TODO)
- 2026-12-04 镜像密钥改名 SWIFT_MIRROR_TOKEN (TODO, 70/100) / 2026-12-04 Mirror secret renamed to SWIFT_MIRROR_TOKEN (TODO)
- 2026-12-04 文档提交的 CI 判断走所有父提交 (TODO, 90/100) / 2026-12-04 Documents-only CI decision walks every parent (TODO)
- 2026-12-04 iOS 示例与 CI 改用 SPM 的规则、Flutter SPM 目录与交接提示词 (TODO, 40/100) / 2026-12-04 SwiftPM rules for iOS examples and CI, Flutter SwiftPM layout, hand-off prompts (TODO)
- 2026-12-04 同名 target 排查 (Multiple commands produce) (TODO, 70/100) / 2026-12-04 Same-name target check (TODO)

Older TODO headings are listed in Appendix A (closure not verified).

## 6. Decisions the owner has not made (assume nothing)

| # | Question | Recommendation |
| --- | --- | --- |
| 1 | `ci-screenshots` (about 50 MB tree) is downloaded by every SwiftPM consumer. Move it elsewhere or delete it? | Move the screenshots to the image repository |
| 2 | Delete the merged and closed branches of section 4? | Yes, after the followup branch's docs are checked |
| 3 | Accept `swift:S7694` in SonarCloud (Flutter plugin; `.sonarcloud.properties` says the root one was accepted, which was **not confirmed**) | Accept both, verify the root one |
| 4 | "Allow force pushes" on `master` is on | Turn it off |
| 5 | Thin source mirror of this repository for SwiftPM size (D2), and version tags (D3) | See Swift-Package-Support |
| 6 | Release 2.0.1: when, and who publishes | After CI is green |
| 7 | Peach splash frame before the launch image: accept or change | Accept and record |
| 8 | SwiftPM default of the tab bar turns Lottie on, CocoaPods turns no engine on (decided in the tab bar repository) | This package keeps `traits: []` |
| 9 | GitHub issues #8, #10, #11, #16 are still open although scored 100 | Close them |
| 10 | Delete `C:\y` on the old PC; cancel stale queued iOS runs or add a macOS runner | Owner |

Older decisions of 2026-11-26 (flat tab bar icon colours, Rive END black wipe, publishing accounts for Maven, npm, pub.dev, and others) are in section 6 of the [earlier hand-over](../20261104/Handover-Merge-Open-PRs-Publish-Packages-Close-Port-Gaps.md); **not re-checked**.

## 7. Bugs and major defects

### 7.1 Current (2026-12-04)

| Bug or defect | Why it is not fixed | Fix plan and idea | Docs |
| --- | --- | --- | --- |
| ~~**README promises a SwiftPM trait that does not exist**~~ DONE 2026-12-04 (Linux session): README row 79 now says SwiftPM has no animation trait yet; CocoaPods installs subspecs | Written ahead of the trait work | Say "animations are not available through SwiftPM yet" until traits are forwarded | [README](../../../README.md) |
| **`traits: []` downloads Lottie and Rive on Swift 6.1.x (about 0.7 GB) but not on 6.2.4 here, 6.3 is the dependable floor** (resolve: 2.8 MB repositories, 4 KB artifacts; measured on Linux 2026-12-04) | SwiftPM prunes trait-disabled dependencies only from 6.2 | Say "Swift 6.3 or Xcode 27 (6.2.3 still fetched lottie-spm, 6.2.4 did not here)" wherever the docs promise a thin download; confirm once with Xcode 26 on a Mac | [Swift-Package-Support](../../Swift-Package-Support.md) |
| **No animation engine through SwiftPM** (Lottie only if the app links `CYLTabBarController`; PAG, SVGA, GIF, Rive, PAGEnterprise none) | Upstream: animators register only through the tab bar product | Forward traits after `1.100.3`; full playback after `1.101.0` | [Swift-Package-Support](../../Swift-Package-Support.md) |
| Rive refresh header excluded from SwiftPM; privacy bundle name differs; `-Werror` flags lost | Needs a Mac | Own target; check manifest clash; keep a CI check | same |
| Only 12 of 63 headers forwarded (49 are declared in Swift); `NSBundle+CYLRefresh.h` was a false alarm: `NSBundle+CYLRefresh.swift` declares all four selectors with `@objc`, and `scripts/spm-api-surface.py` now matches the full file stem (2026-12-04, Linux, script output: MISSING 2, both accepted umbrella headers) | Name matching only | An `@import` test on a Mac still proves the selectors resolve | `scripts/spm-api-surface.py` |
| Flutter plugin SwiftPM changes unbuilt; `branch: "master"` dependency; `flutter >=3.41.0` raised; `Tests/run-tests.rb` edited from Windows | No Mac | Build both paths, switch to `from:` | [Swift-Package-Support](../../Swift-Package-Support.md) |
| Examples and CI still use CocoaPods while the README dropped it | Mac work not started | Section 5.1 | [examples.md](../../instructions/examples.md) |
| SonarCloud gate ERROR | Ignore rule ineffective | Section 1, item 1 | `.sonarcloud.properties` |
| iOS 15 large-title refresh test was flaky; fix pushed, unverified | Runner queue | Watch the iOS 15 runtime job | [Task-Log](../../Task-Log.md) |
| Root app target `CYLTableViewPlaceHolder` has the package target's name | No clash today (that project uses no package) | Rename to `-App` if it ever depends on the package | [examples.md](../../instructions/examples.md) |
| HarmonyOS badge right to left and pill; Android launch image | Not re-checked after the repin | Emulator checks | [HarmonyOS](../../HarmonyOS.md) |
| Image repository screenshot complaint; free-RAM script gaps | Low priority | Section 5.2 | [Free-RAM](../../Free-RAM.md) |

### 7.2 Carried over from 2026-11-26 (not re-checked; some may be fixed since)

| Bug | Platform | Why it is not fixed | Fix plan and idea | Docs |
| --- | --- | --- | --- | --- |
| Long-press callout never dismisses on tab switch or blank tap | Android (ClassifyMenu library) | Found only in the last capture; the library belongs to another repository | Ask ClassifyMenu to dismiss the callout on attach/detach and outside touch; recheck on the next pinned SHA | `docs/Task-Log.md` (Android tag-list entry) |
| Dark-mode glass tags unreadable (plate not night-aware) | Android example | Fix written, not committed | Commit `TagMenu.kt` night-aware plate colours; capture dark mode again | `docs/Task-Log.md` |
| Selected tab icon only ~62% opaque | Android (CYLTabBarController) | Fixed at `d19e138e` (platform icons had max alpha 153; SRC_IN keeps source alpha) | Done: alpha scaled by 255/maxAlpha, verified by pixels | `docs/assets/*tabbar-tint-fix*` |
| Merged example tab bar: no icon tint, bar stays light in dark mode | Android example | Configuration facts: no rendering mode or selected colour, no bar background key; the tab bar owner does not change the example | Set the icon rendering mode and colours and a bar background key in the example configuration | `docs/Task-Log.md` |
| Unselected icons keep original colours in the flat style | Android | Owner decision open (section 6, item 1) | Option (c) recommended | CYLTabBarController `Tab-Item-Colors.md` |
| Rive Bow black at low pull input (header black up to input ~30) | Android (and iOS) | The black is drawn by the Bow file | Owner chose B: clip to the drawn height with a per-file table (`riveDrawnTable`); done on Android and HarmonyOS | `docs/Refresh-Library-Parity.md` |
| Black band while the header collapses after finish | Android | The Rive surface stays 2-3 frames while the slot resizes | Early hide 500 ms before the hold ends (`29e42572`); the last 500 ms of the hold shows the white page | `docs/Task-Log.md` |
| Pull start: Bow shows 1-27 black rows for 1-4 frames | Android | Drawn art, not the surface | Look at the Bow table ramping faster than the art's band grows | `docs/Task-Log.md` |
| End animation holds the full timeout | Android | The layout has one fixed delay; Bow never reports a stop | Not stated | `docs/Task-Log.md` |
| END black wipe at refresh end (Bow, Halloween) | iOS and Android | Owner decision open (section 6, item 2) | Clip the end phase (`也裁`) or accept; investigate if the library causes it | `docs/Task-Log.md` |
| Classic header clipped when held | Android Flutter | Fixed for move mode, front/behind in `46040d51`; no before/after pair for one case | Re-capture a held pull | `docs/Task-Log.md` |
| PAG ring draws only its grey track | Android emulator | Emulator ANGLE ("called unimplemented OpenGL ES API") | A real device must confirm | `docs/Android-Port.md:510` |
| Plus page Success state shows no icon | Android | Status not confirmed | Re-run the 2026-11-21 scenario | `docs/Android-Port.md:1022` |
| `:placeholder` fails to compile on newest CYLTabBarController `eff4fbc7` (`drivesAnimationPlayback` unresolved) | Android CI | Branches diverged; a shim would weaken the core API | Merge `82b85e064` into `feat/cross-platform-components` or keep the pin | `docs/Task-Log.md` |
| Feed tab footer showed a frozen spinner and no "No more data" | HarmonyOS | Spinner fixed in `6bcb2867`; "No more data" never seen | Re-check at 30 rows | `docs/Task-Log.md` |
| `laysTheBallPulseBallsOut` float comparison | HarmonyOS | Fixed with 1e-9 tolerance | Done | `docs/Task-Log.md` |
| HUD page crash, GIF detail empty, emulator crash on `.riv`, title cut | HarmonyOS | Old status; table says 16/16 confirmed | Verify and delete stale lines | `docs/HarmonyOS.md:99,114,210` |
| Search example DevTools: `registry.js is not defined` | Mini program | Vendored module, cause open | Check the vendored copy of `cyl-dealloc-block-executor` | `docs/Refresh-Library-Parity.md:588` |
| DevTools refuses `touristappid`; CLI fails on 8.3 short paths or BOM | Mini program | Tool limits | Real AppID in `project.private.config.json` | `docs/WeChat-MiniProgram.md:180,314` |
| Rive view blank for ~2 s of the pull (iOS RN and Flutter) | React Native / Flutter iOS | Cause not proven; the test target has no RiveRuntime | Try `isOpaque = false` on the Rive view and its `CAMetalLayer` | `docs/Refresh-Library-Parity.md:476` |
| `typecheck` shows 3 `react-native-cyltabbar` errors | React Native | Optional peer not installed | Install the peer or type-stub it | `docs/Task-Log.md` |
| Tracked Gradle 8.10.2 cannot evaluate the repo (`failOnNoDiscoveredTests`) | Android | The wrapper's Gradle 9.9.2 is used | Always use `./gradlew` | `docs/Task-Log.md` |
| Flutter `message` of a single placeholder not accepted | Flutter Android | Not stated | Not stated | `docs/Refresh-Library-Parity.md:405` |

#### iOS bugs and further rows added by the Mac developer

| Bug | Platform | Why it is not fixed | Fix plan and idea | Docs |
| --- | --- | --- | --- | --- |
| PR #35 fixes missing on the integration branch (load-more footer shown under the empty placeholder; pinned section header with a back footer #1627 / #1507; #1568; #1146; #862). Footer defect inferred from code, not reproduced | iOS and others | PR #35 is unmerged and conflicts | Port the commits in section 5.6.2 | [Task-Log](../../Task-Log.md), [issue-progress](../../issue-progress.md), PR #35 |
| Example-SwiftUI installs no refresh control on iOS 27 (SwiftUIIntrospect 26.0.0 has no iOS 27 selector) | iOS example | Fix only on #35 (`a169386c`) and #36 (`05c7f126`) | Port one, run its UI tests on iOS 27 | [issue-progress](../../issue-progress.md) |
| "Success" still image is the info symbol | iOS | Fix only on #35 (`4236e998`) | Port | [Task-Log](../../Task-Log.md) |
| JavaScript sets `refreshing` true then false within 0.25 s: the pending block still reports `onRefresh` / `onLoadMore` (one-shot flags `_refreshAskedByJS`, `_loadAskedByJS` in `CYLRefreshContainerView`). Self-score 90 | React Native (iOS wrapper) | Rare; found while fixing CI; not yet done | Suggestion: a token per request instead of a one-shot flag, with a failing-first test | [Task-Log](../../Task-Log.md) |
| **Test added 2026-11-30** (`CYLRefreshRiveStopTests`; Bow and a screen recording not covered). Earlier: Rive "stop ends the hold early" never seen; Bow relies on the 1.5 s timeout; the stop callback link is untested | iOS | Needs RiveRuntime and a real file; a video could not tell it from the timeout | Test hook or core test with a real file | [Refresh-Library-Parity](../../Refresh-Library-Parity.md) |
| Bow END black bars (about the last 0.5 s of the hold) | iOS | Accepted by the advisor, revisable (drawn by the file) | Shorter finish timeout or early hide as on Android, if the owner says `也裁` | [Refresh-Library-Parity](../../Refresh-Library-Parity.md) |
| Rive art squeezed with black bands during the 0.4 s retract inside the open slot (state after `ba7ea2d3` unverified) | Flutter on iOS | Reason not recorded after the Halloween fix | Suggestion: default Dart `finishDuration` to the finish timeout | [Task-Log](../../Task-Log.md) |
| Material header circle may be cut at the bottom on a deep pull (a later fix `126d439b`; remaining case unverified); Bezier circle and Delivery deep pull not captured | iOS | Listed as a known limit | Capture a deep pull | [Task-Log](../../Task-Log.md) |
| Missing-resource bar does not check bare relative names | iOS | By design (an app's factory may take any string) | None | [Task-Log](../../Task-Log.md) |
| `CYLPlaceholderView.restartAnimation()` does not call `super`, so the restart token never grows (2026-11-23 audit; current state unverified) | iOS | Calling `super` would bypass Reduce Motion | Needs an upstream hook | [Task-Log](../../Task-Log.md) |
| Three item properties lost `@objc` when the core adopted the engine's versions (`999049e7`) | iOS | No Objective-C caller exists | Closed by the migration note | [Swift-Migration](../../Swift-Migration.md) |
| ClassifyMenu header fold-control defects at `c5c3a2d7` (no "Less", control on non-foldable sections, huge at accessibility text sizes); fixed upstream: unverified | iOS example / library | Upstream library; examples now use the tail control | Recheck on the pinned commit | [Task-Log](../../Task-Log.md) |
| #1630 sporadic KVO removal crash (score 75) | iOS | No reproduction steps | Ask for the reporter's project | [issue-progress](../../issue-progress.md) |
| Largest Dynamic Type: placeholder does not scroll; right-to-left unsupported; VoiceOver / Switch Control never walked | iOS | Needs a device or work not done; the owner later ruled out physical devices | Scrollable stack; accessibility audit UI test | [Placeholder-Scenarios](../../Placeholder-Scenarios.md) |
| FIXME in `CYLRefreshVectorPathsParser.swift:145`, HACK in `CYLRefreshTaurusHeader.swift:285` | iOS | Reason not recorded | Not stated | source |
| No real iOS 15 runtime ever tested | iOS CI | The runtime download fails on `macos-26`; the local Mac cannot run iOS 15 | A macOS 14 or older host | [CI-CD](../../CI-CD.md), [Task-Log](../../Task-Log.md) |
| Test timing on slow runners (fixed-wait family; accessibility badge test failed twice, root cause unverified; one 65 s header test) | iOS CI | Loaded runner; most waits now wait on the condition | Rerun once; raise caps if it repeats | [CI-CD](../../CI-CD.md) |
| GitHub #16 (placeholder covers header / section), #8 (covers refresh footer), #11 (why table view), #10 (linker error): scored 100 but still open. PR #20 merged into a non-default branch, so auto-close did not fire (inference). #16 default stays full screen; #8 changed behaviour; #10 original error not reproduced | iOS | Nobody closed them | Owner closes them | [issue-progress](../../issue-progress.md) |
| Upstream MJRefresh issues partly handled, below 100: #1630 75, #1593 45, #1589 90, #1585 40, #1587 75, #1586 90, #1575 50, #1563 50, #1523 70, #1506 25, #1483 90, #1481 85, #1430 95, #1317 80, #1041 80, #1623 90, #1 10 | iOS | Mostly needs the reporter's data, a device or an old runtime | Per-row notes in the table | [issue-progress](../../issue-progress.md) |
| 31 upstream issues listed as "not investigated" on this branch (#1627 #1625 #1624 #1615 #1614 #1613 #1607 #1600 #1598 #1597 #1595 #1592 #1591 #1590 #1585 #1583 #1582 #1572 #1571 #1570 #1568 #1564 #1540 #1535 #1507 #1238 #1146 #1067 #1029 #920 #862; the same document also scores #1585) | iOS | Their investigation is only on PR #35 | Port the PR #35 documents and fixes | [issue-progress](../../issue-progress.md) |
| `CYLAnimatedItem` not on CocoaPods trunk, so this pod cannot be pushed; Carthage cannot bootstrap CYLTabBarController for one example (script workaround); `libpag` has no licence file (lint with `--allow-warnings`) | iOS / upstream | Upstream | Upstream requests; `scripts/cyltabbarcontroller-xcframework.sh` | [Animated-Item-Migration](../../Animated-Item-Migration.md), [CI-CD](../../CI-CD.md) |
| Newest engine commit by time is not a superset across branches (broke Android CI once; Android CI still follows the newest commit; the test comment to restore waits for CYLTabBarController #824) | Android CI | Upstream branches not merged | Merge #824 or pin the Android CI | [Task-Log](../../Task-Log.md) |
| Rive refresh started from code leaves its area undrawn; Halloween closes the emulator (emulator graphics) | Android emulator | Needs a real device, which the owner ruled out | Not stated | [Android-Port](../../Android-Port.md) |
| 5 CYLRefreshLayout issues unfixed: #1081, #1234, #1315, #1521, #1566 | Android | Need a device or a specific component | Not stated | [Android-Port](../../Android-Port.md) |
| 3 API rows missing (rebound animation options, horizontal drag, drag callback); two code paths bypass `CYLPlaceholderViewModel`; Rive speed not applicable; GIF fallback has no speed or repeat; the `animation` configuration key is not read (state of the last one unverified) | HarmonyOS | Gesture / animator work needs a device; the Rive library has no speed API | See section 5.2 | [HarmonyOS](../../HarmonyOS.md) |
| Footer second floor tested with Robolectric only; library animated icon does not play in the example (no Lottie library) | React Native Android | Robolectric cannot load Rive / Lottie natives | Run on an emulator | [Task-Log](../../Task-Log.md) |

Source for most rows: `docs/Refresh-Library-Parity.md`, `docs/Task-Log.md`, `docs/Android-Port.md`,
`docs/HarmonyOS.md`, `docs/WeChat-MiniProgram.md` (line numbers were correct on 2026-11-26 and move as files grow).
Some older HarmonyOS and mini program statuses conflict with later tables: treat "probably resolved" lines as "verify".

## 8. Things you cannot see on GitHub

- **Only on the old Windows PC:** many worktrees under `C:\w\` and inside the main clone's `.claude\worktrees\`, with local branches (`backup/*`, `worktree-*`, `rive-end-docs`, `rn-android-secondfloor`, `tab-tint`, `w1-tbc-e62`, `harmony-rive-drawn-table`, `ci-fix-android`, `win/*`) whose content was **not checked** against the remote; two stashes (an Android launch-image timer experiment that did not work, 2026-11-30; a pre-merge backup of an old ClassifyMenu pin and notes). Ask for them before the PC is wiped.
- Session scratchpad scripts are temporary and may be gone.
- Related repositories: `CYLTabBarController` (and its mirror `CYLTabBarController-Swift`), `CYLDeallocBlockExecutor`, `CollectionViewClassifyMenu`, `CYLSearchViewController`, and the image repository `ChenYilong/ChenYilong` (screenshots: `CYLTableViewPlaceHolder/docs/assets/`; clone it next to this one).
- Secrets: `SWIFT_MIRROR_TOKEN` in the repository's Actions secrets.

## 9. Useful commands

```text
gh pr checks 46
python3 scripts/update-docs-navigation.py --check
bash scripts/test-ci-docs-only.sh
python3 scripts/check-target-names.py
python3 scripts/spm-api-surface.py --list
shellcheck scripts/*.sh
```

## Appendix A. Task-Log TODO headings before 2026-11-26 (closure not verified)

- TODO：按静态分析重新评估 `cyl_` / `CYL` 前缀并调整 Swift 命名 / TODO: Re-evaluate the `cyl_` / `CYL` prefixes from the static analysis and adjust Swift names
- 2026-11-25 owner decision: Rive black band option B (TODO)
- 2026-11-25 owner rule for the Rive END animation black wipe (TODO)
- 2026-11-25 iOS examples: sectioned index lists use CollectionViewClassifyMenu's tag list (DONE, see the entry at the end of this file; was TODO, then BLOCKED)
- 2026-11-25 Android example: menu lists become CollectionViewClassifyMenu tag lists (TODO)
- TODO (done in this entry): one open pull request, #31 (2026-11-28)

## 10. Uncommitted local work saved to the repository (TODO)

Added 2026-12-04. [PR #47](https://github.com/ChenYilong/CYLTableViewPlaceHolder/pull/47) (branch `chore/handoff-local-leftovers`, into `feat/spm-mirror`) archives it under `docs/leftovers/20261201/`. Nothing there is applied to the code or built. **Do not merge it as is**: decide each item, then close the pull request. This changes section 1: #46 is no longer the only open pull request.

| TODO | Item | What is known | Recommendation |
| --- | --- | --- | --- |
| [ ] | `stash0-android-launch-image-timer-experiment.patch` | experiment of 2026-11-30, noted as not working | drop |
| [ ] | `stash1-old-classifymenu-pin.patch` | old ClassifyMenu pin `590c4d8f` | drop after checking the current pin |
| [ ] | `tab-tint-android-classifymenu.commit` | `c0b183de`; master has `fd5b804a` | drop |
| [ ] | `react-native-example-package-lock.json` | untracked lock file of an old worktree, public npm registry only | decide whether the React Native example tracks a lock file |

- **Already on `master`, nothing to do:** the 14 Android launch-image files uncommitted in `C:\w\ph-hm` are byte-identical to `master`.
- **Left out on purpose:** build logs and `C:\w\tab-tint\scr\` emulator screenshots (screenshots go to the image repository).
- **[ ] TODO, not saved:** the local branches of the old PC (section 8) hold commits made before the history rewrite. They were **not pushed**, because pushing them would bring the removed screenshots back into this repository. If one is needed, export it as patches on that PC, never push the branch.
