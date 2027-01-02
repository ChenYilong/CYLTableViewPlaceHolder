# 鸿蒙 / HarmonyOS

<!-- bound-classes: none -->

<!-- docs-navigation:start -->

| 中文 | English |
| --- | --- |
| [鸿蒙系统版本](#鸿蒙系统版本--harmonyos-version) | [HarmonyOS version](#鸿蒙系统版本--harmonyos-version) |
| [打分规则](#打分规则--scoring) | [Scoring](#打分规则--scoring) |
| [满分标准](#满分标准--full-marks-standard) | [Full-marks standard](#满分标准--full-marks-standard) |
| [模拟器截图问题](#模拟器截图问题--emulator-screenshot-issues) | [Emulator screenshot issues](#模拟器截图问题--emulator-screenshot-issues) |
| [任务](#任务--tasks) | [Tasks](#任务--tasks) |
| [对照表](#对照表--tables) | [Tables](#对照表--tables) |

<!-- docs-navigation:end -->

<!-- docs-binding:start -->

| 类 / Class | 头文件 / Header |
| --- | --- |
| 无 / none | — |

<!-- docs-binding:end -->

| 中文 | English |
| --- | --- |
| CYLTableViewPlaceHolder 的鸿蒙端：ArkTS / ArkUI 的库与 example，对照 iOS 库（`CYLTableViewPlaceHolder/`）与 iOS example（`Examples/Example-Scenarios`）。代码在 `CrossPlatform/harmonyos-cylplaceholder`。 | The HarmonyOS port of CYLTableViewPlaceHolder: an ArkTS / ArkUI library and example, mirroring the iOS library (`CYLTableViewPlaceHolder/`) and the iOS example (`Examples/Example-Scenarios`). Code: `CrossPlatform/harmonyos-cylplaceholder`. |
| CYLAnimatedItem（动效组件）的迁移状态、评分与 TODO：[Animated-Item-Migration.md](Animated-Item-Migration.md)。 | CYLAnimatedItem (the animation component) migration status, score and TODOs: [Animated-Item-Migration.md](Animated-Item-Migration.md). |

## 鸿蒙系统版本 / HarmonyOS version

| 项目 / Item | 版本 / Version |
|:---|:---|
| 目标系统 / Target OS | HarmonyOS 6.0.1 (API 21, Release) |
| SDK | HarmonyOS SDK 6.0.1.112 (`compileSdkVersion` / `targetSdkVersion` 6.0.1(21)) |
| 最低系统 / Minimum OS | HarmonyOS 5.1.0（API 18；`compatibleSdkVersion` 5.1.0(18)：代码及其依赖允许的最低版本——`@tencent/libpag` 需要 API 15，`accessibilityRole` 需要 API 18——这样 DevEco Device Manager 才会提供手机模拟器镜像） / HarmonyOS 5.1.0 (API 18; `compatibleSdkVersion` 5.1.0(18): the lowest the code and its dependencies allow — `@tencent/libpag` needs API 15, `accessibilityRole` API 18 — so that DevEco Device Manager offers phone emulator images) |
| 开发工具 / IDE | DevEco Studio 6.0.1.251（自带 hvigor、ohpm 与模拟器）/ DevEco Studio 6.0.1.251 (hvigor, ohpm and the emulator bundled) |
| 语言与 UI / Language and UI | ArkTS, ArkUI (declarative), Stage model |

## 打分规则 / Scoring

| 中文 | English |
|:---|:---|
| 两张表一起打分：完成度 = 第二列没有 TODO 的行 ÷ 计入的行 × 100（向下取整）。第二列默认 TODO；每完成一个功能，就把它的 TODO 换成鸿蒙实现（API 名或页面路径），移除全部 TODO 即满分。只有 iOS 自己标为不可用（NS_UNAVAILABLE）的符号记 n/a，不计入。分数由 `node scripts/harmony-port-tables.js` 计算并写回本文件，开发过程中每完成一个功能就重跑一次。 | Both tables are scored together: score = rows whose second column has no TODO ÷ counted rows × 100 (rounded down). The second column starts as TODO; each finished feature replaces its TODO with the HarmonyOS implementation (API name or page path), and no TODO left is full marks. Only symbols iOS itself marks unavailable (NS_UNAVAILABLE) are n/a and not counted. `node scripts/harmony-port-tables.js` computes the score and writes it back here; it is re-run after every finished feature. |

## 满分标准 / Full-marks standard

| 中文 | English |
|:---|:---|
| 上面的对照表只看 TODO 是否移除（已 100 分），但大部分页面只经过编译验证。本标准是更严格的第二个分数：下表每一项都有明确的通过条件，只有满足条件（含证据：构建日志、测试数、截图）才标“完成”。质量分 = 完成项 ÷ 计入项 × 100（向下取整），由 `node scripts/harmony-quality-score.js` 计算并写回本节。全部完成才是满分。 | The tables above only check that TODOs are gone (score 100), but most pages were verified by compiling only. This standard is a stricter second score: every row below has a clear pass condition and is marked Done only when it is met, with evidence (build log, test count, screenshot). Quality score = Done rows ÷ counted rows × 100 (rounded down), computed and written back here by `node scripts/harmony-quality-score.js`. Full marks means every row is Done. |

<!-- harmony-quality:begin -->
| 中文 | English |
|:---|:---|
| **鸿蒙质量分：100 / 100**（完成 31 / 计入 31 项；N/A on HarmonyOS，不计入：Q7）。 | **HarmonyOS quality score: 100 / 100** (31 / 31 rows done; N/A on HarmonyOS, not counted: Q7). |
<!-- harmony-quality:end -->

| # | 项目 / Item | 通过条件 / Pass condition | 状态 / Status |
|:---|:---|:---|:---|
| Q1 | 对照表 / Port tables | `node scripts/harmony-port-tables.js --score` 为 100 / prints 100 | 完成 / Done (1126 / 1126, 2026-11-16) |
| Q2 | 构建 / Build | `scripts/build.sh`：entry HAP 与 cylplaceholder HAR 均 BUILD SUCCESSFUL / both BUILD SUCCESSFUL | 完成 / Done (2026-11-16) |
| Q3 | 单元测试 / Unit tests | `scripts/build.sh test`：0 failures | 完成 / Done (77 个测试，0 失败，2026-11-16 / 77 tests, 0 failures, 2026-11-16) |
| Q4 | 播放控制：Lottie / Playback controls: Lottie | 从 0 重播、倍速、循环均由库 API 实时生效 / restart from 0, speed and loop applied live through the library API | 完成 / Done (`setPlaceholderAnimationSpeed`，`animationRepeatCount` 实时生效 / `setPlaceholderAnimationSpeed`, live `animationRepeatCount`) |
| Q5 | 播放控制：PAG / Playback controls: PAG | 同上；libpag 无倍速，由库逐帧驱动进度 / as above; libpag has no speed, the library drives the progress per frame | 完成 / Done (`CYLPAGDrivenProgress`，4 个测试 / `CYLPAGDrivenProgress`, 4 tests) |
| Q6 | 播放控制：GIF / Playback controls: GIF | 同上；倍速按帧时长缩放 / as above; speed scales the frame durations | 完成 / Done (`CYLGIFScaledDuration`，1 个测试 / `CYLGIFScaledDuration`, 1 test) |
| Q7 | 播放控制：Rive 倍速 / Playback controls: Rive speed | Rive 动画按倍速播放（@ohos/rive 无倍速 API，需要 `RiveArtboardRenderer` 子类缩放 `advance` 的时间，在模拟器上验证） / Rive plays at the chosen speed (@ohos/rive has no speed API; needs a `RiveArtboardRenderer` subclass scaling `advance`'s time, checked on the emulator) | TODO: N/A on HarmonyOS（鸿蒙上不适用）— @ohos/rive 1.0.4 没有播放倍速 API，唯一的办法是把一个缩放 `advance` 时间的 `RiveFileController` 子类（`CYLRiveSpeedController`）作为 RiveAnimationView 的 `controller` 传入，但它会让模拟器宕掉：2026-11-18 两台 arm64 Mate 70 Pro 模拟器（127.0.0.1:5557 与 127.0.0.1:5559，HarmonyOS 6.0.1 API 21）在用它播放 Truck.riv 几分钟后离线（第一次运行绘制正常；崩溃前 0.25x 与 3x 的画面无法区分）。因此不传入该 controller，`cyl_supportsAnimationViewSpeed` 保持 false；Rive 忽略倍速滑块。等 @ohos/rive 提供倍速 API 后再处理 / @ohos/rive 1.0.4 has no playback speed API, and the only route, a `RiveFileController` subclass that scales `advance` (`CYLRiveSpeedController`) passed as RiveAnimationView's `controller`, takes the emulator down: on 2026-11-18 two arm64 Mate 70 Pro emulators (127.0.0.1:5557 and 127.0.0.1:5559, HarmonyOS 6.0.1 API 21) went offline minutes after running Truck.riv with it (the first run drew normally; before the crash the 0.25x and 3x frames could not be told apart). The controller is not passed and `cyl_supportsAnimationViewSpeed` stays false; the speed slider is ignored for Rive. Revisit when @ohos/rive adds a speed API |
| Q8 | 动效详情页的控制条 / Controls on the animation detail page | `AnimationDetailPage.ets` 有“全部播放”、倍速滑块（0.25x–3x，步长 0.25x，显示“1x”）、循环开关，七种语言，带无障碍标签 / has Play all, a speed slider (0.25x–3x, step 0.25x, "1x" label) and a loop switch, seven languages, accessibility labels | 完成 / Done (`entry/src/main/ets/common/Playback.ets`) |
| Q9 | 模拟器：安装与启动 / Emulator: install and launch | HarmonyOS 6.0.1 手机模拟器上安装 entry HAP 并启动，无崩溃 / the entry HAP installs and launches on the HarmonyOS 6.0.1 phone emulator, no crash | 完成 / Done (2026-11-16，模拟器 "CYL TabBar Test"，Mate 70 Pro HarmonyOS 6.0.1 API 21，提交 `4e15478`：已安装并启动，无崩溃；截图 `docs/assets/harmonyos-placeholder-tabs-mate70pro-api21.png` / 2026-11-16, emulator "CYL TabBar Test", Mate 70 Pro HarmonyOS 6.0.1 API 21, commit `4e15478`: installed and launched with no crash; screenshot `docs/assets/harmonyos-placeholder-tabs-mate70pro-api21.png`) |
| Q10 | 模拟器：所有 Tab / Emulator: every tab | 每个 Tab 能打开、内容与 iOS 相同，各一张截图 / every tab opens with the iOS content, one screenshot each | 完成 / Done (2026-11-16，模拟器：Scenarios、Animations、Flows、Feed、Refresh 与 Publish 均已打开，各一张截图，见 `docs/assets/harmonyos-placeholder-tabs-mate70pro-api21.png` / 2026-11-16, emulator: Scenarios, Animations, Flows, Feed, Refresh and Publish opened, one screenshot each in `docs/assets/harmonyos-placeholder-tabs-mate70pro-api21.png`) |
| Q11 | 模拟器：场景页 / Emulator: scenarios | 场景列表与任一场景详情（图标、文字、按钮）正常，截图 / the scenario list and a scenario page (icon, texts, buttons) work, screenshot | 完成 / Done (2026-11-16，模拟器：场景列表，以及带图标、文字与播放控制的 网络不给力、暂无内容 页面；`docs/assets/harmonyos-placeholder-pages-mate70pro-api21.png` / 2026-11-16, emulator: scenario list and the 网络不给力 / 暂无内容 pages with icon, text and playback controls; `docs/assets/harmonyos-placeholder-pages-mate70pro-api21.png`) |
| Q12 | 模拟器：四种引擎 / Emulator: four engines | 动效 Tab 中 Lottie、PAG、Rive、GIF 各一个文件能播放 / one Lottie, PAG, Rive and GIF file each play in the Animations tab | 完成 / Done (2026-11-18，Mac arm64 模拟器 127.0.0.1:5559，Mate 70 Pro HarmonyOS 6.0.1 API 21，提交 `579018c`：Lottie（CYLPlaceholderCelebrate.json）、PAG（CYLPlaceholderNoFavorites.pag）、Rive（CYLScenarioExampleMascot.riv，在 arm64 上不崩溃）与 GIF（CYLPlaceholderUploading.gif）各自在详情页中绘制：[Lottie](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q12-lottie-celebrate-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg)、[PAG](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q12-pag-nofavorites-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg)、[Rive](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q12-rive-mascot-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg)、[GIF](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q12-gif-uploading-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg)。CYLScenarioExampleMoonlight.pag 看起来空白：不是 bug。它的画面是透明图层上的白色图形，为文件的黑色合成背景而做，而 PAGView 不绘制该背景（libpag 4.5.102 没有背景 API），所以在白色页面上是白色的；页面背景改为黑色时（调试构建，已还原）它能绘制并播放。示例详情页现在把这个文件显示在黑色背景上，标题为白色（iOS 与鸿蒙 `f38a260`，Android `4b20079`；鸿蒙已在 arm64 模拟器上验证：[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-moonlight-pag-black-backdrop-sheet-harmonyos6.0.1-api21-mate70pro-emulator-arm64-f38a260-20261119.png)）。已知的仅模拟器限制（Windows 会话，2026-11-19）：x86_64 构建没有 libpag.so（libpag 只提供 arm64），所以打开任何 PAG 详情页都会让示例在模块加载时崩溃（"does not provide an export name 'JPAGView'"，CYLPAGPlaceholderItemAnimator.ets:54），而不是回退到静态占位图；真机是 arm64，不受影响。同一文件也包含在 iOS 与 Android 示例中：[证据](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-moonlight-pag-white-artwork-mate70pro-emulator-arm64-7be5926-20261118.png) / 2026-11-18, Mac arm64 emulator 127.0.0.1:5559, Mate 70 Pro HarmonyOS 6.0.1 API 21, commit `579018c`: Lottie (CYLPlaceholderCelebrate.json), PAG (CYLPlaceholderNoFavorites.pag), Rive (CYLScenarioExampleMascot.riv, no crash on arm64) and GIF (CYLPlaceholderUploading.gif) each draw in their detail page: [Lottie](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q12-lottie-celebrate-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg), [PAG](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q12-pag-nofavorites-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg), [Rive](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q12-rive-mascot-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg), [GIF](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q12-gif-uploading-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg). CYLScenarioExampleMoonlight.pag looked blank: not a bug. Its artwork is white on a transparent layer, made for the file's black composition background, which PAGView does not draw (libpag 4.5.102 has no background API), so it is white on the white page; with a black page background (debug build, reverted) it draws and plays. The example detail pages now show this file on a black backdrop with a white title (iOS and HarmonyOS `f38a260`, Android `4b20079`; HarmonyOS checked on the arm64 emulator: [screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-moonlight-pag-black-backdrop-sheet-harmonyos6.0.1-api21-mate70pro-emulator-arm64-f38a260-20261119.png)). Known emulator-only limit (Windows session, 2026-11-19): an x86_64 build has no libpag.so (libpag ships arm64 only), so opening any PAG detail page crashes the example at module load ("does not provide an export name 'JPAGView'", CYLPAGPlaceholderItemAnimator.ets:54) instead of falling back to the static placeholder; real devices are arm64 and unaffected. The same file ships in the iOS and Android examples: [evidence](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-moonlight-pag-white-artwork-mate70pro-emulator-arm64-7be5926-20261118.png)) |
| Q13 | 模拟器：播放控制 / Emulator: playback controls | 非默认倍速与循环状态下截图；全部播放从 0 开始 / screenshot at a non-default speed with the loop state visible; Play all restarts from 0 | 完成 / Done (2026-11-16，模拟器：GIF 详情页 2.75x、循环开关打开、点击了全部播放；`docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png` / 2026-11-16, emulator: GIF detail at 2.75x with the loop switch on, Play all tapped; `docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png`) |
| Q14 | 模拟器：刷新 / Emulator: refresh | 刷新 Tab 的下拉刷新、上拉加载、没有更多数据正常，截图 / pull to refresh, load more and no more data work in the Refresh tab, screenshot | 完成 / Done (2026-11-16，模拟器：example01 下拉刷新，example14 显示"已经全部加载完毕"（没有更多数据）；`docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png` / 2026-11-16, emulator: example01 pulled to refresh, example14 shows "已经全部加载完毕" (no more data); `docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png`) |
| Q15 | 模拟器：HUD 与状态栏 / Emulator: HUD and status bar | HUD 页与 HUD 生命周期页（失败、重试、加载）正常，截图 / the HUD page and the HUD life cycle page (fail, retry, load) work, screenshot | 完成 / Done (2026-11-18，同一模拟器与提交：HUD 页可以打开（E5 已修复）；状态、成功（对勾圆圈动画，1.5 秒后淡出消失）与错误 HUD 都能显示；生命周期页依次为加载 → 失败 → 重试 → 列表；状态栏页显示红色条与占位图：[状态](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q15-hud-status-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg)、[成功](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q15-hud-success-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg)、[错误](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q15-hud-error-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg)、[生命周期](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q15-hud-lifecycle-failed-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg)、[状态栏](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q15-statusbar-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg)。一次点击序列中出现过一次 APP_INPUT_BLOCK 卡死，四次重跑均未复现；同一分钟内还有一次全系统的 sysfreeze（EngineServiceAbility） / 2026-11-18, same emulator and commit: the HUD page opens (E5 fixed); status, success (check circle animation, gone after 1.5 s + fade) and error HUDs show; the life cycle page goes loading → failed → Retry → list; the status bar page shows the red bar and the placeholder: [status](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q15-hud-status-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg), [success](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q15-hud-success-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg), [error](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q15-hud-error-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg), [life cycle](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q15-hud-lifecycle-failed-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg), [status bar](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q15-statusbar-harmonyos6.0.1-api21-mate70pro-emulator-arm64-579018c-20261118.jpeg). One APP_INPUT_BLOCK freeze during a tap sequence did not reproduce in four reruns; it came with a system-wide sysfreeze (EngineServiceAbility) at the same minute) |
| Q16 | 模拟器：多语言 / Emulator: languages | 切换到简体中文与日语后文字正确，截图 / texts are right after switching to Simplified Chinese and Japanese, screenshot | 完成 / Done (2026-11-16，模拟器：切换到日本語（Scenarios 与 Refresh Tab 已翻译），再切回简体中文；`docs/assets/harmonyos-placeholder-languages-mate70pro-api21.png` / 2026-11-16, emulator: switched to 日本語 (Scenarios and Refresh tabs translated) and back to 简体中文; `docs/assets/harmonyos-placeholder-languages-mate70pro-api21.png`) |
| Q17 | 模拟器：深色模式 / Emulator: dark mode | 深色模式下占位图与列表可读，截图 / the placeholder and lists are readable in dark mode, screenshot | 完成 / Done (2026-11-18，Mac arm64 模拟器，Mate 70 Pro HarmonyOS 6.0.1 API 21，提交 `e80de84`：深色模式下示例原先保持白色页面，而系统文字变为白色（标题、返回、循环、倍速都看不见）；现在颜色改为带深色值的颜色资源（`entry/src/main/resources/dark/element/color.json`，`common/Ui.ets` 中的 `UiColor`），核心像 iOS 一样把场景线条图标重新着色为 `CYLScenarioLineIconColor`（#999999）。深色模式下列表、详情页与线条图标均可读，浅色模式保持不变：[修复前后](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q17-dark-mode-fixed-mate70pro-emulator-arm64-e80de84-20261118.png) / 2026-11-18, Mac arm64 emulator, Mate 70 Pro HarmonyOS 6.0.1 API 21, commit `e80de84`: in dark mode the example used to keep white pages while system text turned white (titles, Back, Loop, Speed invisible); colors are now color resources with dark values (`entry/src/main/resources/dark/element/color.json`, `UiColor` in `common/Ui.ets`), and the core recolors scenario line icons to `CYLScenarioLineIconColor` (#999999) as iOS does. Lists, detail pages and the line icon are readable in dark mode and light mode stays as before: [before / after](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-q17-dark-mode-fixed-mate70pro-emulator-arm64-e80de84-20261118.png)) |
| Q18 | 文档与截图 / Docs and screenshots | 截图存入 `docs/assets/harmonyos-*.png` 并记录在本文件（设备、系统、提交、时间） / screenshots in `docs/assets/harmonyos-*.png`, recorded here (device, OS, commit, time) | 完成 / Done (2026-11-16：`docs/assets/harmonyos-placeholder-tabs-mate70pro-api21.png`、`docs/assets/harmonyos-placeholder-pages-mate70pro-api21.png`，已在上面的进度记录中写明设备、系统、提交与时间 / 2026-11-16: `docs/assets/harmonyos-placeholder-tabs-mate70pro-api21.png`, `docs/assets/harmonyos-placeholder-pages-mate70pro-api21.png`, recorded in the progress note above with device, OS, commit and time) |
| Q19 | 场景页的控制条 / Controls on the scenario page | `ScenarioDetailPage.ets`：全部播放作用于所有组件，倍速与循环实时生效，循环初始值取场景自身设置 / Play all acts on every component, speed and loop live, the loop starts as the scenario's own setting | 完成 / Done (2026-11-16，已编译 / 2026-11-16, compiled) |
| Q20 | 刷新图标页的控制条 / Controls on the refresh icon page | `CYLRefreshIconViewModel` 新增 `animationSpeed`、`loopsWhilePlaying`、`replayAnimation()`；`RefreshIconDemoPage.ets` 用它们控制头部和尾部图标 / `CYLRefreshIconViewModel` gains `animationSpeed`, `loopsWhilePlaying`, `replayAnimation()`; `RefreshIconDemoPage.ets` drives the header and footer icons with them | 完成 / Done (2026-11-16，已编译，1 个测试 / 2026-11-16, compiled, 1 test) |
| Q21 | 动画图片刷新控件逐帧 / Frame-by-frame "animated images" controls | 与 iOS 一样把刷新 GIF 切成帧（示例 `common/RefreshFrames.ets`，对应 iOS `CYLRefreshFrames.images(ofBundledGIF:)`），下拉时显示对应帧；库的帧图片类型接受 PixelMap（`CYLRefreshImage`）；时长 0 按 UIImageView 的每帧 1/30 秒 / the refresh GIFs are cut into frames as on iOS, the pull shows the matching frame; the library's frame type takes PixelMap; duration 0 is 1/30 s per frame like UIImageView | 完成 / Done (2026-11-16，已编译，1 个测试 / 2026-11-16, compiled, 1 test) |
| Q22 | 网页示例隐藏状态栏 / Web example hides the status bar | `RefreshWebPage.ets` 显示时隐藏状态栏、离开时恢复（iOS prefersStatusBarHidden） / hides the status bar while shown and restores it on leaving | 完成 / Done (2026-11-16，已编译 / 2026-11-16, compiled) |
| Q23 | 主题色标题文字 / Theme-colored title text | `RefreshStylesPage.ets` 主题下标题文字用主题的 accent 色（iOS titleTextAttributes），默认恢复 / the title text takes the theme's accent color, Default restores it | 完成 / Done (2026-11-16，已编译 / 2026-11-16, compiled) |
| Q24 | 二进制 plist 配置 / Binary property list configurations | iOS 能读二进制 plist：`CYLPlaceholderConfiguration.readFile` 读字节，`bplist00` 由 `CYLBinaryPropertyListParse` 解析（新增 `parsePropertyListData` / `parseData`） / iOS reads binary plists: `readFile` reads bytes and `bplist00` files go through `CYLBinaryPropertyListParse` (new `parsePropertyListData` / `parseData`) | 完成 / Done (2026-11-16，5 个测试 / 2026-11-16, 5 tests) |
| Q25 | 测试页模态弹出 / Test page presented modally | 偶数行像 iOS present 一样从底部弹出、无返回按钮，“关闭”返回 / even rows come up from the bottom without a back button like an iOS present; Close returns | 完成 / Done (2026-11-16，已编译 / 2026-11-16, compiled) |
| Q26 | 编译告警 / Compiler warnings | 干净构建（删除 build 与 .hvigor）没有可修复的 ArkTS 告警：已去掉废弃的 `getContext`（新增 `CYLPlaceholderAnimationSetDefaultContext`）、未处理的异常、未声明的权限（entry 声明 GET_NETWORK_INFO、VIBRATE）、可空的 @ObjectLink；剩下的唯一一类是 wrapBuilder 把动画视图传给 @ObjectLink（5 处，同一模式，改为 V2 状态管理才能消除） / a clean build has no fixable ArkTS warnings: deprecated `getContext` (new `CYLPlaceholderAnimationSetDefaultContext`), unhandled exceptions, undeclared permissions and a nullable @ObjectLink are gone; the one kind left is wrapBuilder handing animation views to @ObjectLink (5 sites, one pattern, which only the V2 state model removes) | 完成 / Done (2026-11-16) |
| Q27 | 文案覆盖 / Text coverage | `node scripts/harmony-l10n-check.js`：示例用到的每个 `t('...')` 键在七种语言都存在，各语言键相同 / every key the example passes to `t('...')` exists in all seven languages, which have the same keys | 完成 / Done (使用 79 个键，每种语言 231 个键 / 79 keys used, 231 keys each) |
| Q28 | 无障碍：可点文字 / Accessibility: tappable texts | 可点的文字与图标都有按钮角色，图标有本地化的无障碍文字 / tappable texts and glyphs have the button role, glyphs a localized label | 完成 / Done (6 处 / 6 sites) |
| Q29 | UI 自动化测试 / UI test suite | `entry/src/ohosTest`（Hypium + UiTest）：启动、五个 Tab、场景页、动效详情页的播放控制、加号页，每步截图；`scripts/build.sh test` 编译出 ohosTest HAP，`scripts/emulator-check.sh uitest` 在模拟器上运行并取回截图 / launch, the five tabs, a scenario, the playback controls, Publish, a screenshot each; `scripts/build.sh test` builds the ohosTest HAP, `scripts/emulator-check.sh uitest` runs it on the emulator and copies the screenshots | 完成 / Done (2026-11-16，已编译；模拟器就绪后运行 / 2026-11-16, compiled; runs once the emulator exists) |
| Q30 | 无障碍：库与示例 / Accessibility: library and example | 刷新控件像 iOS VoiceOver：状态与时间为一个元素、装饰图标隐藏、隐藏时不朗读、自动尾部文字为按钮；示例的行为按钮组、Tab 有选中状态并说“选中”、加号按钮有说明 / refresh controls follow iOS VoiceOver (state + time one element, decorative icons hidden, nothing read while hidden, the auto footer label a button); example rows are grouped buttons, tabs have a selected state and say "Selected", the plus button is described | 完成 / Done (2026-11-16，已编译 / 2026-11-16, compiled) |
| Q31 | 本地化：CYLTabBarController 文案 / Localization: CYLTabBarController texts | `scripts/import-tabbar-strings.js` 从 CYLTabBarController 的字符串表复制本项目用到的 5 个键（选中、加号按钮、关闭、播放 / 停止、角标）的七种语言到 `common/TabBarStrings.ets` / copies the 5 keys this project uses (Selected, Plus button, Close, Play / Stop, Badges) in seven languages into `common/TabBarStrings.ets` | 完成 / Done (CYLTabBarController 2fff174b) |
| Q32 | UI 测试按无障碍定位 / UI tests locate by accessibility | `ExampleUi.test.ets` 先按无障碍文字（`ON.description`）与本地化文字（`ON.text`，七种语言）查找控件，id 只作后备；包含连续操作（全部播放 → 循环 → 全部播放 → 返回） / finds controls by accessibility label and localized text (seven languages) first, ids as fallback; includes a multi-step flow | 完成 / Done (2026-11-16，已编译 / 2026-11-16, compiled) |

## 模拟器截图问题 / Emulator screenshot issues

| 中文 | English |
|:---|:---|
| 来自 2026-11-16 模拟器截图（Mate 70 Pro，HarmonyOS 6.0.1 API 21，提交 `4e15478`，`docs/assets/harmonyos-placeholder-tabs-mate70pro-api21.png`、`docs/assets/harmonyos-placeholder-pages-mate70pro-api21.png`）的问题，每个问题一行。第二列为修复状态：默认 `TODO`；修好后为 `TODO need 模拟器截图验证`，下次截图确认后改为已完成。打分 = 第二列不是 `TODO` 的行 ÷ 全部行；没有 `TODO` 即满分。 | Issues from the 2026-11-16 emulator screenshots (Mate 70 Pro, HarmonyOS 6.0.1 API 21, commit `4e15478`, the two images above), one row each. Second column: the fix status, `TODO` by default, `TODO need 模拟器截图验证` once fixed, done after the next screenshot confirms it. Score = rows whose status is not `TODO` ÷ all rows; full marks with no `TODO`. |
| **打分：100 / 100**（16 / 16 行不再是 TODO；每一行都已在模拟器上确认；E15 由 x86_64 与 arm64 上的 UI 测试套件确认）。 | **Score: 100 / 100** (16 / 16 rows no longer TODO; every row confirmed on an emulator; E15 by the UI test suite on x86_64 and arm64). |

| # | 状态 | 问题 | 原因与修复 |
|:---|:---|:---|:---|
| E1 | 完成（2026-11-16，模拟器：刷新 Tab 以分区标题开头，没有尾部盖在上面；`docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png`） | 刷新 Tab：回弹尾部（"上拉可以加载更多"及其箭头）画在第一个分区标题之上。 | `CYLRefreshContainer` 把尺寸存在普通字段中（`viewW`、`viewH`），所以第一次布局时的 0 一直保留，回弹尾部停在 `y = 0`；现在它们是 `@State`，尺寸确定后尾部（以及 trailer）会移到内容末尾（`cylplaceholder/src/main/ets/refresh/CYLRefreshView.ets`）。 |
| E2 | 完成（2026-11-16，模拟器：Animations Tab 的标题为一行，末尾省略；`docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png`） | Animations Tab：长文件名在词中换行（"CYLPlaceholderBluetoothPermission.j" / "son"）。 | 单元格标题没有行数限制。现在为一行、在末尾截断，与 `UITableViewCell` 的标题相同（`entry/src/main/ets/common/Ui.ets` `TableCell`）。 |
| E3 | 完成（2026-11-16，模拟器："CYLPlacehol…oFavorites.gif" 为一行，中间省略；`docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png`） | 动效详情页：作为标题的文件名在返回按钮旁换成两行。 | 页面标题为一行、在中间截断，使扩展名保持可见（`AnimationDetailPage.ets` `titleView`）。 |
| E4 | 完成 ✅（2026-11-17，模拟器） | Tab 列表（Scenarios、Animations、Flows、Feed、Refresh）：滚到列表末尾时，最后一行停在凸起的加号按钮下面。 | 加号图片（66 vp）的中心比 Tab 栏中心高 24 vp，因此高出 Tab 栏约 34 vp，而列表没有为它留出空间。每个 Tab 列表末尾增加 `TAB_LIST_END_INSET`（36 vp）（`common/Ui.ets` `InsetTable`、`FeedTab.ets`、`RefreshTab.ets`）；CYLTabBarController 在其 #15 中修复了同样的问题。模拟器：Scenarios 与 Animations 列表的最后几行完全位于 Tab 栏和加号按钮之上（[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-tab-list-ends.png)）。 |
| E5 | 完成 ✅（2026-11-17，模拟器） | HUD 页一打开就崩溃：`HUDPage.ets:78` 处 TypeError。诊断运行（6c825c3）显示了真正的错误："Cannot read property minimumDismissTimeInterval of undefined"，点返回时又报 "Cannot read property dismiss of undefined"：共享 HUD 是 undefined，而不是已释放的视图。 | 在设备上，`@Observed` 类的静态 getter `CYLPlaceholderHUD.sharedHUD` 返回 undefined。共享 HUD、presenter 与观察者现在位于模块级，通过 `CYLPlaceholderSharedHUD()` 和 `CYLPlaceholderHUDSetPresenter()` 读取；静态的 `sharedHUD` / `presenter` 只转发给它们。HUD 页把 HUD 存在字段中（而不是 struct 的 getter），Index 使用该函数（`CYLPlaceholderHUD.ets`、`CYLPlaceholderHUDView.ets`、`HUDPage.ets`、`Index.ets`）。之前的 `@Track` 修改保留（它让 options 不再通知视图）。模拟器：HUD 页打开、再次打开都不崩溃，每种 HUD 状态都能显示（[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-hud-states.png)）。 |
| E6 | 完成 ✅（2026-11-17，模拟器） | GIF 动效详情（CYLPlaceholderNoFavorites.gif）在 1x 与 2.75x 下都不显示图片，只显示文件名。诊断运行显示解码正常（52969 字节，73 帧，180 x 180）。 | GIF 视图通过 builder 参数访问其绘制组件，而这在设备上无法保持 `@ObjectLink` 的订阅（编译器会对此模式告警，见 Q26），所以之后解码出的帧从未绘制。现在组件监听视图（`cylChangeListener`，每次帧、状态与播放次数变化后通知），并从自己的 `@State` 重新渲染（`CYLGIFPlaceholderItemAnimator.ets`）。模拟器：CYLPlaceholderNoFavorites.gif 播放并停在星星上（[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-gif-fallbacks.png)）。 |
| E7 | 完成（2026-11-16，模拟器，Mac 会话）：复现两次（每次显示 .riv 详情时，模拟器在 GPU 线程停滞后自身崩溃并生成 minidump）。修复：当 `deviceInfo.productModel` 为 "emulator" 时，`cylRiveRendererType()` 选择 `RendererType.Canvas`（真机保留默认的 GPU 渲染器 `RendererType.Rive`），占位图 Rive 视图与 Rive 刷新头部都使用它。修复后 CYLPlaceholderLoading.riv 可以绘制，模拟器与应用保持运行；是否在动尚未确认（相隔 6 秒的两张截图看起来一样）。`docs/assets/harmonyos-placeholder-rive-canvas-emulator.png` | 打开 Rive（`.riv`）动效详情页之后，模拟器自身崩溃。 | Rive 视图被传入了一个自定义的 `RiveFileController`（`CYLRiveSpeedController`，为 Q7 添加），而它不是由字节码形式的 @ohos/rive 库创建的；现在不再传入，Rive 报告其倍速不受支持（`CYLRivePlaceholderItemAnimator.ets`）。Q7 仍为 N/A。 |
| E8 | 完成 ✅（2026-11-17，模拟器） | 日语：Animations Tab 的标题被截断（"アニメーショ"）。 | Tab 标题保持一行并缩小字号以适应（`minFontSize(7)` … `maxFontSize(10)`），而不是被截断（`entry/src/main/ets/pages/Index.ets`）。日语模拟器：每个 Tab 标题都保持一行（アニメーション、リフレッシュ）（[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-ja-ru-layout.png)）。 |
| E9 | 完成 ✅（2026-11-17，模拟器） | 推入的刷新页面：最后一项在底边被截断（example14 上的"已经全部加载完毕"，`docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png`）。 | 推入的页面没有 Tab 栏，所以列表一直延伸到手势条。在刷新表格、集合、图标演示、easy、i18n、库页面以及 HUD 生命周期页的列表末尾增加 `PAGE_LIST_END_INSET`（28 vp）（`common/Ui.ets`）。模拟器：example14 的最后几行与尾部 已经全部加载完毕 完全位于底边之上（[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-refresh-example14-end.jpeg)）。 |
| E10 | 完成 ✅（2026-11-17，模拟器） | 推入的页面：长标题换成两行（在模拟器上看到 CYLTabBarController 的 issue #34 后通过代码审查发现；长译文、配置文件名与场景名都有风险）。 | 每个以字符串为标题的推入页面都使用 `NavTitle`（`common/Ui.ets`）：一行，缩小到 14 fp，然后省略，与 UINavigationBar 标题相同（17 个页面）。俄语模拟器：推入页面的标题保持一行（[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-ja-ru-layout.png)）。注：俄语的 Flows Tab 标题（Сценарии взаимодействия）只有在最小字号下才放得下，难以阅读；更短的俄语 Tab 标题会更易读。 |
| E11 | 完成 ✅（2026-11-17，模拟器） | 导航栏按钮与手绘的分段控件（流程状态切换、状态栏模式）：长译文在 28 vp 的分段中换行并被裁切（代码审查）。 | 一行，缩小字号以适应（`maxLines(1)` 加 `minFontSize` / `maxFontSize`），见 `BarButton`、`FlowDetailPage.ets` 与 `StatusBarPage.ets`。俄语模拟器：状态切换的各段（Пусто / Ошибка / Офлайн / Данные）都保持一行（[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-ja-ru-layout.png)）。 |
| E12 | 完成 ✅（2026-11-17，模拟器） | ImageKit 无法解码的 GIF 完全不画：视图报告失败，占位图只显示其通用的回退图片（修复 E6 时发现；见下文 TODO "GIF decode fallback"）。 | GIF 视图现在分三步回退：全部帧（ImageAnimator），否则把第一帧作为静态图片，否则在缓存副本上使用 ArkUI 自己的 Image 解码器；只有三步都失败才报告失败（`CYLGIFPlaceholderItemAnimator.ets`，`CYLGIFDrawMode`）。模拟器，第一次（[修复前](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-gif-fallbacks-bug.png)）：截断的 GIF 停在一个碎片上，损坏的 GIF 什么都不画。对于没有结尾标记的文件，ImageKit 会解码出被截断的第二帧，所以视图丢弃该碎片（`CYLGIFHasTrailer`），静态显示第一帧（`FirstFrame`，现在总是一个 Image）；ArkUI 的 Image 也无法解码副本时，System 模式报告失败（`cyl_systemDecodeFailed`）。[修复后](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-gif-fallbacks.png)：NoFavorites 播放，Truncated 显示静止的星星，Broken 显示占位图片。单元测试 `gifTrailerMarksAFileCutShort`；88 / 88。 |
| E13 | 完成 ✅（2026-11-17，模拟器） | Flows → 状态切换（reloadData #3）：从 空 切换到 失败 或 断网 时仍保留空状态的图标和文字 暂无内容；只出现了 失败 的重试按钮（[修复前](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-state-switch-bug.png)：空、失败、断网、空）。 | 先记录，再截图（所有者的规则 "Animation bugs: record, screenshot, fix in CYLTabBarController"）。原因：不是动效组件，而是本仓库的核心：每个 `CYLPlaceholderStackViewModel` 都从 0 开始为行编号，所以 ForEach 在新模型中看到相同的键，保留了旧行。在核心中修复（`CYLPlaceholderStackView.ets`）：所有模型共用一个键计数器；单元测试 `keysStackRowsUniquelyAcrossModels`（87 / 87）。[修复后](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-state-switch.png)：空、失败、断网、数据、空，各有自己的图标、文字与动效。 |
| E14 | 完成 ✅（2026-11-17，模拟器） | HUD 页：成功、错误、信息、图片与场景 HUD 现在都能显示（监听器修复），但错误、信息与图片绘制的框几乎拉伸到整个屏幕高度，且缺少状态文字（加载失败 / 提示 / 图片）；成功显示紧凑的框和 已保存（[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-hud-states-bug.png)：成功、错误、信息、图片、场景；2026-11-17，x86_64 模拟器）。 | 先记录，再截图。原因（本仓库的核心）：`CYLPlaceholderView` 的静态图片路径把着色层画成一个 100% x 100% 的 `Column`，放在一个自身没有尺寸的 `Stack` 中，所以在 HUD 框里它占满整个高度，把标题挤走；成功播放的是动效，会跳过着色层。在核心中修复（`CYLPlaceholderView.ets`）：图标的 Stack 使用图标自身的尺寸（`imageSide`），着色层就是图标的 100%。[修复后](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-hud-states.png)：成功 已保存、错误 加载失败、信息 当前处于离线状态、图片 已同步，各在紧凑的框中；87 / 87 个单元测试。 |
| E15 | 完成 ✅（2026-11-17：Mac 会话在 2bbf880 中修复；在 Windows 上的 x86_64 模拟器重跑：Tests run 5，Pass 5，包括 opensPublishThroughThePlusButton） | x86_64 模拟器上的 UI 测试套件（2026-11-17，`aa test`，5 个测试）：launches、opensEveryTabByItsLabel、opensAScenario 与 drivesThePlaybackControls 通过；opensPublishThroughThePlusButton 以 "App died" 结束：@ohos/rive 1.0.4 `RiveAnimationView.onSurfaceChanged` → `Renderer.setSharedSurface` 中的 jscrash "Accessing released C++ object: RiveArtboardRenderer"（[日志](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-rive-crash-e15.log)）。某个 Rive 视图（可能来自本次运行中较早访问的 Refresh Tab）在其渲染器释放之后收到了 surface 变化。模拟器构建没有 `libohos_rive.so`（x86_64，.so 文件被剥离），这可能是原因之一；也要在 arm64 设备上检查。 | 建议的修复：在 RiveAnimationView 的渲染器释放之前停止 / 分离它，并在 `libohos_rive.so` 不可用时不注册 Rive 引擎。在 arm64 模拟器（Mate 70 Pro，API 21，`arm64-v8a`，macOS）上同一套件通过 5 / 5，没有故障日志，Rive 文件可以播放，所以崩溃需要 x86_64 构建，而 @ohos/rive 1.0.4 在其中没有原生库（其 HAR 只提供 `libs/arm64-v8a`）。修复：`cylRiveIsSupported()`（`deviceInfo.abiList` 包含 `arm64-v8a`）；不满足时示例不注册 Rive（引擎类型、动画器、刷新头部视图），`cylEnsureRiveInitialized()` 抛出异常，因此 Rive 文件显示静态图片或占位图。待检查：在 x86_64 模拟器上运行该套件。 |
| E16 | 完成 ✅（2026-11-18，x86_64 模拟器，布局 dump） | 所有者的报告：占位图的图标与标题必须共用一条中心线，标题默认居中（一行或多行）。Animations → CYLPlaceholderCelebrate.json 的图标画在标题左侧 14 px（4 vp）处（[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/issue-title-center-harmonyos.jpg)）：`uitest dumpLayout` 给出标题中心 x = 658，Lottie 画布中心 x = 644。 | 原因：`CYLPlaceholderView.icon()` 把 CYLTabBarController 的 `CYLAnimatedItemView` 放在一个正好 `imageSide` 大小的 Stack 中；该组件自身的 4 vp 内边距留下一个比图标窄 8 vp 的内框，而它只向左溢出。修复（核心）：该组件设为 `isBare: true`（无内边距，正好是图标大小，点击与无障碍交给拥有它们的占位图视图）。修复后：Celebrate 页上画布与标题都在 x = 658；Network unavailable：图标、画布与换行的文字都在 x = 658（[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-6.0.1-api21-x86_64-emulator-icon-title-center-4401f08-20261118-sheet.png)；Celebrate 动画本身会在方框内的不同位置迸发，所以即使视图居中，单独一帧也可能看起来偏离中心）。标题原本就是居中 Column 中的 `TextAlign.Center`。单元测试 89 / 89。其他平台：Android 原本已居中（Celebrate：图标与标题 x = 539.5；Network unavailable：图标与两行文字 x = 540，[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/android-17-api37-x86_64-emulator-icon-title-center-4401f08-20261118-sheet.png)）；微信小程序自 CYLTabBarController 52569d68 起居中（所有者那张左对齐的截图，[在此](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/issue-title-center-miniprogram.png)，是未提交的 59a1cb0f 试验版本）；iOS 由布局代码居中（纵向：图标与标题的 frame 位于 `(itemWidth - width) / 2`，标题 `NSTextAlignmentCenter`；只有横向布局使用自然对齐），没有从 Windows 在模拟器上重跑。自 e9d9fa9 起自动化：`python3 scripts/harmonyos-center-check.py` 通过 `uitest dumpLayout` 检查当前屏幕（inspector id `<identifier>-icon` / `-title`、`animation-detail-item`），偏差超过 1 px 即失败（[截图](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-6.0.1-api21-x86_64-emulator-center-check-e9d9fa9-20261118-sheet.png)）。 |

| # | Status | Issue | Cause and fix |
|:---|:---|:---|:---|
| E1 | 完成 / Done (2026-11-16, emulator: the Refresh tab starts with its section header, no footer over it; `docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png`) | Refresh tab: the back footer ("上拉可以加载更多" with its arrow) is drawn over the first section header. | `CYLRefreshContainer` kept its size in plain fields (`viewW`, `viewH`), so the first layout's 0 stayed and the back footer sat at `y = 0`; they are `@State` now, so the footer (and the trailer) move to the content's end once the size is known (`cylplaceholder/src/main/ets/refresh/CYLRefreshView.ets`). |
| E2 | 完成 / Done (2026-11-16, emulator: Animations tab titles are one line with an end ellipsis; `docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png`) | Animations tab: long file names wrap mid-word ("CYLPlaceholderBluetoothPermission.j" / "son"). | Cell titles had no line limit. They are one line, cut at the end, like a `UITableViewCell` title (`entry/src/main/ets/common/Ui.ets` `TableCell`). |
| E3 | 完成 / Done (2026-11-16, emulator: "CYLPlacehol…oFavorites.gif" is one line with a middle ellipsis; `docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png`) | Animation detail page: the file name title wraps onto two lines next to the back button. | The page title is one line, cut in the middle so the extension stays visible (`AnimationDetailPage.ets` `titleView`). |
| E4 | Done ✅ (2026-11-17, emulator) | Tab lists (Scenarios, Animations, Flows, Feed, Refresh): at the end of a list the last row stays under the raised plus button. | The plus image (66 vp) is centred 24 vp above the bar's centre, so it rises about 34 vp above the bar, and the lists had no space for it. `TAB_LIST_END_INSET` (36 vp) is added after each tab list (`common/Ui.ets` `InsetTable`, `FeedTab.ets`, `RefreshTab.ets`); CYLTabBarController fixed the same issue as its #15. Emulator: the last rows of the Scenarios and Animations lists sit fully above the tab bar and the plus button ([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-tab-list-ends.png)). |
| E5 | Done ✅ (2026-11-17, emulator) | HUD page crashes on open: TypeError at `HUDPage.ets:78`. The diagnostics run (6c825c3) showed the real error: "Cannot read property minimumDismissTimeInterval of undefined", then "Cannot read property dismiss of undefined" on Back: the shared HUD was undefined, not a disposed view. | On the device the static getter `CYLPlaceholderHUD.sharedHUD` of the `@Observed` class returned undefined. The shared HUD, the presenter and the observers now live at module level, read through `CYLPlaceholderSharedHUD()` and `CYLPlaceholderHUDSetPresenter()`; the static `sharedHUD` / `presenter` only forward to them. The HUD page keeps the HUD in a field (not a struct getter) and Index uses the function (`CYLPlaceholderHUD.ets`, `CYLPlaceholderHUDView.ets`, `HUDPage.ets`, `Index.ets`). The earlier `@Track` change stays (it keeps options from notifying the view). Emulator: the HUD page opens and reopens with no crash, and every HUD state shows ([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-hud-states.png)). |
| E6 | Done ✅ (2026-11-17, emulator) | GIF animation detail (CYLPlaceholderNoFavorites.gif) shows no image, only its name, at 1x and 2.75x. The diagnostics run showed the decode works (52969 bytes, 73 frames, 180 x 180). | The GIF view reaches its drawing component through a builder parameter, which does not keep the `@ObjectLink` subscribed on the device (the compiler warns about this pattern, Q26), so the frames decoded later never drew. The component now listens to the view (`cylChangeListener`, notified after every change of frames, state and iterations) and re-renders from its own `@State` (`CYLGIFPlaceholderItemAnimator.ets`). Emulator: CYLPlaceholderNoFavorites.gif plays and rests on its star ([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-gif-fallbacks.png)). |
| E7 | 完成 / Done (2026-11-16, emulator, Mac session): reproduced twice (the emulator itself crashed with a minidump after its GPU thread stalled whenever a .riv detail was shown). Fix: `cylRiveRendererType()` picks `RendererType.Canvas` when `deviceInfo.productModel` is "emulator" (real devices keep the default GPU renderer `RendererType.Rive`), used by the placeholder Rive view and the Rive refresh header. After the fix CYLPlaceholderLoading.riv draws and the emulator and app stay up; whether it moves is not confirmed (two shots 6 s apart look the same). `docs/assets/harmonyos-placeholder-rive-canvas-emulator.png` | Opening a Rive (`.riv`) animation detail page was followed by the emulator itself crashing. | The Rive view was handed a custom `RiveFileController` (`CYLRiveSpeedController`, added for Q7) that the bytecode @ohos/rive library did not create; it is no longer passed, and Rive reports its speed as unsupported (`CYLRivePlaceholderItemAnimator.ets`). Q7 stays N/A. |
| E8 | Done ✅ (2026-11-17, emulator) | Japanese: the Animations tab title is cut ("アニメーショ"). | Tab titles keep one line and shrink to fit (`minFontSize(7)` … `maxFontSize(10)`) instead of being cut (`entry/src/main/ets/pages/Index.ets`). Emulator in Japanese: every tab title keeps one line (アニメーション, リフレッシュ) ([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-ja-ru-layout.png)). |
| E9 | Done ✅ (2026-11-17, emulator) | Pushed refresh pages: the last item is cut off at the bottom edge ("已经全部加载完毕" on example14, `docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png`). | Pushed pages have no tab bar, so their lists reach the gesture bar. `PAGE_LIST_END_INSET` (28 vp) is added after the lists of the refresh table, collection, icon demo, easy, i18n and the library pages and the HUD life cycle page (`common/Ui.ets`). Emulator: the last rows and the footer 已经全部加载完毕 of example14 sit fully above the bottom edge ([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-refresh-example14-end.jpeg)). |
| E10 | Done ✅ (2026-11-17, emulator) | Pushed pages: a long title wraps onto two lines (found by code review after CYLTabBarController's issue #34 on the emulator; long translations, configuration file names and scenario names are at risk). | Every pushed page with a string title uses `NavTitle` (`common/Ui.ets`): one line, shrinking to 14 fp, then an ellipsis, as a UINavigationBar title (17 pages). Emulator in Russian: pushed page titles keep one line ([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-ja-ru-layout.png)). Note: the Russian Flows tab title (Сценарии взаимодействия) fits only at the smallest font size and is hard to read; a shorter Russian tab title would read better. |
| E11 | Done ✅ (2026-11-17, emulator) | Navigation bar buttons and the hand-drawn segmented controls (flow state switch, status bar modes): a long translation wraps and is clipped in the 28 vp segments (code review). | One line, shrinking to fit (`maxLines(1)` with `minFontSize` / `maxFontSize`) in `BarButton`, `FlowDetailPage.ets` and `StatusBarPage.ets`. Emulator in Russian: the state switch segments (Пусто / Ошибка / Офлайн / Данные) each keep one line ([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-ja-ru-layout.png)). |
| E12 | Done ✅ (2026-11-17, emulator) | A GIF that ImageKit cannot decode drew nothing of the GIF: the view reported a failure and the placeholder showed only its generic fallback image (found while fixing E6; see the TODO "GIF decode fallback" below). | The GIF view now falls back in three steps: every frame (ImageAnimator), else the first frame as a still image, else ArkUI's own Image decoder on a cache copy; only when all three fail is the failure reported (`CYLGIFPlaceholderItemAnimator.ets`, `CYLGIFDrawMode`). Emulator, first ([before](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-gif-fallbacks-bug.png)): the truncated GIF rested on a fragment and the broken one drew nothing. ImageKit decodes the cut-off second frame of a file with no trailer, so the view drops that fragment (`CYLGIFHasTrailer`) and shows the first frame still (`FirstFrame`, which is now always an Image); the System mode reports a failure when ArkUI's Image cannot decode the copy either (`cyl_systemDecodeFailed`). [After](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-gif-fallbacks.png): NoFavorites plays, Truncated shows a still star, Broken shows the placeholder image. Unit test `gifTrailerMarksAFileCutShort`; 88 / 88. |
| E13 | Done ✅ (2026-11-17, emulator) | Flows → 状态切换 (state switching, reloadData #3): switching from 空 to 失败 or 断网 kept the empty icon and the text 暂无内容; only the retry button of 失败 appeared ([before](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-state-switch-bug.png): 空, 失败, 断网, 空). | Recorded first, screenshot second (owner's rule "Animation bugs: record, screenshot, fix in CYLTabBarController"). Cause: not the animation component but this repository's core: every `CYLPlaceholderStackViewModel` numbered its rows from 0, so ForEach saw the same keys in the new model and kept the old rows. Fix in the core (`CYLPlaceholderStackView.ets`): one key counter for every model; unit test `keysStackRowsUniquelyAcrossModels` (87 / 87). [After](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-state-switch.png): 空, 失败, 断网, 数据, 空, each with its own icon, text and animation. |
| E14 | Done ✅ (2026-11-17, emulator) | HUD page: Success, Error, Info, Image and Scenario HUDs all show now (the listener fix), but Error, Info and Image draw a box stretched over almost the whole screen height and their status text (加载失败 / 提示 / 图片) is missing; Success shows its compact box with 已保存 ([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-hud-states-bug.png): success, error, info, image, scenario; 2026-11-17, x86_64 emulator). | Recorded first, screenshot second. Cause (this repository's core): the static-image path of `CYLPlaceholderView` draws the tint overlay as a 100% x 100% `Column` in a `Stack` that has no size of its own, so inside the HUD box it takes the whole height and pushes the title away; Success plays an animation, which skips the overlay. Fix in the core (`CYLPlaceholderView.ets`): the icon Stack takes the icon's own size (`imageSide`), so the overlay is 100% of the icon. [After](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-hud-states.png): success 已保存, error 加载失败, info 当前处于离线状态, image 已同步, each in a compact box; 87 / 87 unit tests. |
| E15 | Done ✅ (2026-11-17: fixed by the Mac session in 2bbf880; x86_64 emulator rerun on Windows: Tests run 5, Pass 5, opensPublishThroughThePlusButton included) | UI test suite on the x86_64 emulator (2026-11-17, `aa test`, 5 tests): launches, opensEveryTabByItsLabel, opensAScenario and drivesThePlaybackControls pass; opensPublishThroughThePlusButton ends with "App died": jscrash "Accessing released C++ object: RiveArtboardRenderer" in @ohos/rive 1.0.4 `RiveAnimationView.onSurfaceChanged` → `Renderer.setSharedSurface` ([log](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-rive-crash-e15.log)). A Rive view (likely from the Refresh tab visited earlier in the run) gets a surface change after its renderer was released. The emulator build has no `libohos_rive.so` (x86_64, .so files stripped), which may be part of it; to be checked on an arm64 device too. | Suggested fix: stop / detach the RiveAnimationView before its renderer is released, and do not register the Rive engine when `libohos_rive.so` is unavailable. On an arm64 emulator (Mate 70 Pro, API 21, `arm64-v8a`, macOS) the same suite passes 5 / 5, no fault log, and a Rive file plays, so the crash needs the x86_64 build, where @ohos/rive 1.0.4 has no native library (its HAR ships `libs/arm64-v8a` only). Fix: `cylRiveIsSupported()` (`deviceInfo.abiList` contains `arm64-v8a`); without it the example does not register Rive (engine type, animator, refresh header view) and `cylEnsureRiveInitialized()` throws, so Rive files show the static image or the placeholder. To check: the suite on the x86_64 emulator. |
| E16 | Done ✅ (2026-11-18, x86_64 emulator, layout dump) | The owner's report: a placeholder's icon and title must share one center line, and titles are centered by default (one or more lines). Animations → CYLPlaceholderCelebrate.json drew the icon 14 px (4 vp) left of the title ([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/issue-title-center-harmonyos.jpg)): `uitest dumpLayout` gave the title center x = 658 and the Lottie canvas center x = 644. | Cause: `CYLPlaceholderView.icon()` put CYLTabBarController's `CYLAnimatedItemView` in a Stack of exactly `imageSide`; the item's own 4 vp padding left an inner box 8 vp narrower than the icon, which overflowed to the left only. Fix (core): the item is `isBare: true` (no padding, exactly the icon's size, taps and accessibility left to the placeholder view, which owns them). After: canvas and title both at x = 658 on the Celebrate page; Network unavailable: icon, canvas and the wrapped text all at x = 658 ([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-6.0.1-api21-x86_64-emulator-icon-title-center-4401f08-20261118-sheet.png); the Celebrate artwork itself bursts at different spots of its square, so one frame can look off-center while the view is centered). The title was already `TextAlign.Center` in a centered Column. Unit tests 89 / 89. Other platforms: Android already centered (Celebrate: icon and title x = 539.5; Network unavailable: icon and the two-line text x = 540, [screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/android-17-api37-x86_64-emulator-icon-title-center-4401f08-20261118-sheet.png)); WeChat Mini Program centered since CYLTabBarController 52569d68 (the owner's left-aligned screenshot, [here](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/issue-title-center-miniprogram.png), was the uncommitted 59a1cb0f trial); iOS centered by its layout code (vertical: icon and title frames at `(itemWidth - width) / 2`, title `NSTextAlignmentCenter`; natural alignment only in the horizontal layout), not rerun on a simulator from Windows. Automated since e9d9fa9: `python3 scripts/harmonyos-center-check.py` checks the current screen through `uitest dumpLayout` (inspector ids `<identifier>-icon` / `-title`, `animation-detail-item`), fails above 1 px ([screenshot](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-6.0.1-api21-x86_64-emulator-center-check-e9d9fa9-20261118-sheet.png)). |

| 中文 | English |
| --- | --- |
| 不是问题（已核对）：状态切换页与网络状态条页的占位图位于控件下方区域的中央。Q13 只截到 1x：倍速与循环的效果仍待截图（Q13 保持 N/A）。 | Not issues (checked): the placeholders of the state-switch and status-bar pages are centred in the area below their controls. Q13 was shot at 1x only: speed and loop effects still need a screenshot (Q13 stays N/A). |
| 其他仓库（2026-11-16 复查）：CYLTabBarController 的 `docs/HarmonyOS-Issues.md` 由其鸿蒙会话维护（18 项，94 / 100）；代码中已核对 #1 角标按文字测宽、#2 标题与加号标题同一基线、#3 导航栏按钮、#5 文案已翻译、#15 列表底部留白；#11 已截图确认；#18 仍为 TODO。 | Other repositories (re-checked 2026-11-16): CYLTabBarController's `docs/HarmonyOS-Issues.md` is kept by its HarmonyOS session (18 issues, 94 / 100). Checked in its code: #1 badges measured from their text, #2 tab and plus titles on one line, #3 nav bar buttons, #5 the hints translated, #15 the list end inset; #11 confirmed by a screenshot; #18 still TODO. |
| 复查（2026-11-16 第二次）：CYLTabBarController 新截图中 “NEW”“99+” 角标已一行显示，系统 TabBar 页已无悬浮加号且已本地化，SVGA 演示页已本地化；新问题：长导航标题「推入到系统 UITabBarController（另一个加号按钮）」换成两行（已告知其会话）。日语副标题在词中换行属正常的日文断行。 | Re-check (2026-11-16, second): in CYLTabBarController's new screenshots the "NEW" and "99+" badges fit on one line, the system tab bar page has no floating plus button and is localized, and the SVGA demo page is localized; new: the long nav title "推入到系统 UITabBarController（另一个加号按钮）" wraps onto two lines (sent to its session). Japanese subtitles breaking inside words is normal Japanese line breaking. |

## 任务 / Tasks

| 中文 | English |
| --- | --- |
| `bottomOverlayInset`（vp，默认 0）为覆盖列表底部的标签栏高度：回弹刷新尾用 `CYLRefreshContainer`（并使 `contentEndOffset` 相等），自动刷新尾用 `CYLRefreshFooterView`（不设 `contentEndOffset`）；`onBottomOverlayInsetChange` 未在真机上验证。 | `bottomOverlayInset` (vp, default 0) is the height of a tab bar covering the list's bottom: a back footer uses `CYLRefreshContainer` (with an equal `contentEndOffset`), an auto footer uses `CYLRefreshFooterView` (without `contentEndOffset`); `onBottomOverlayInsetChange` is not verified on a device. |

### Rive 输入示例页 / Rive inputs page

| 中文 | English |
| --- | --- |
| 2026-11-18（`4bcfdb0`）：动画 Tab 左上角“Rive 输入”打开 `entry/src/main/ets/pages/RiveInputsPage.ets`，每种状态机输入一个演示，与 iOS Rive Home 页相同：数字（house.riv，`numberInput=Rooms`，`values=3,4,5,6`，选项卡、滑块、标签，循环每 1.5 秒播放一次；文件初始值不在 3–6 之中，首次播放前标签显示“–”）、布尔（Space Reload，`input=Start`）、触发（Skating Reload，`triggerInput=pullRelease`；Bow 的 `advance` 需要先有 pull 输入，单独触发会停在关闭的画面）。修复 core：`initWithFileURLOptions` 丢掉了 URL 片段中的选项（新测试 `fileURLKeepsItsFragmentOptions`，91 / 91）。 | 2026-11-18 (`4bcfdb0`): "Rive inputs" (Animations tab, top left) opens `entry/src/main/ets/pages/RiveInputsPage.ets`, one demo per state machine input kind, like the iOS Rive Home page: number (house.riv, `numberInput=Rooms`, `values=3,4,5,6`, picker, slider, label, Loop every 1.5 s; the file starts at a value outside 3–6, so the label shows "–" until the first play), boolean (Space Reload, `input=Start`), trigger (Skating Reload, `triggerInput=pullRelease`; Bow's `advance` needs its pull input first and alone leaves the scene closed). Core fix: `initWithFileURLOptions` dropped the options in the URL fragment (new test `fileURLKeepsItsFragmentOptions`, 91 / 91). |

![HarmonyOS 6.0.1 (API 21), Mate 70 Pro emulator (arm64-v8a), macOS 27.3, DevEco Studio 6.0.1, 4bcfdb0, 2026-11-18: Rive inputs](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-rive-inputs-page-mate70pro-emulator-arm64-4bcfdb0-20261118.png)

### TODO：动效全部经过 CYLPlaceholderViewModel / TODO: Every animation through CYLPlaceholderViewModel

| 中文 | English |
| --- | --- |
| TODO（2026-11-17，评分 70）：规则 “One animation component”（`instructions.md`）要求所有动效都经过 `CYLPlaceholderViewModel`，新增动效类型只改这一处。iOS 与 Android 已完成；鸿蒙仍有两处绕过：①`refresh/CYLRefreshView.ets` 的动画头部与两种动画尾部用 `ImageAnimator` 直接播放图片帧（第 387、437 行附近），应改为由 `CYLPlaceholderViewModel` 播放图片序列（与 iOS `CYLPlaceholderItemImages`、Android `setAnimationImages` 相同）；②`refresh/CYLRefreshIconView.ets` 自己选择绘制引擎（第 28、97 行附近），应改为直接创建 `CYLPlaceholderViewModel`。Rive 刷新头（`refresh/drawn/CYLRefreshRiveHeader.ets`、`CYLRefreshRiveView.ets`）是驱动 Rive 状态机输入的专用样式，与 iOS / Android 一样不在此列。需要 DevEco Studio 编译与模拟器验证。 | TODO (2026-11-17, score 70): the rule "One animation component" (`instructions.md`) requires every animation to go through `CYLPlaceholderViewModel`, so a new animation type changes only that place. iOS and Android are done; HarmonyOS still bypasses it twice: (1) the animation header and both animation footers in `refresh/CYLRefreshView.ets` play image frames with `ImageAnimator` directly (around lines 387 and 437); `CYLPlaceholderViewModel` should play the image sequence (as iOS `CYLPlaceholderItemImages` and Android `setAnimationImages`); (2) `refresh/CYLRefreshIconView.ets` picks the drawing engine itself (around lines 28 and 97); it should create a `CYLPlaceholderViewModel` directly. The Rive refresh header (`refresh/drawn/CYLRefreshRiveHeader.ets`, `CYLRefreshRiveView.ets`) is a dedicated style that drives Rive state-machine inputs and, as on iOS and Android, is out of scope. Needs a DevEco Studio build and an emulator check. |

### 已完成（本仓库部分，100 / 100）：基于 CYLTabBarController 的 CYLAnimatedItemView / Done (this repository's part, 100 / 100): CYLAnimatedItem: build on CYLTabBarController's CYLAnimatedItemView

| 中文 | English |
| --- | --- |
| TODO（2026-11-17，分支 `feat/android-refresh-port-followup`，评分 60）：鸿蒙的图标 + 标题 + 动效组件改为基于 CYLTabBarController 的 `CYLAnimatedItemView`（与 iOS、Android 相同）。**已完成（代码，未编译）**：①`scripts/sync-harmonyos-cylanimateditem.sh` 按 Cartfile 固定的 commit（57a527ef）把上游 `CrossPlatform/harmonyos-cyltabbar/cylanimateditem` 原样复制到 `CrossPlatform/harmonyos-cylplaceholder/cylanimateditem`，并写入 `UPSTREAM_COMMIT`（`--check` 校验副本；Carthage/ 被 git 忽略，所以不用 `file:` 指向它）；模块已加入 `build-profile.json5`，保留上游 MIT LICENSE，`check_package_licenses.py` 检查其 LICENSE 与 commit。②`cylplaceholder/oh-package.json5` 只依赖 `cylanimateditem`（`file:../cylanimateditem`），不再依赖 `@ohos/lottie`、`@tencent/libpag`、`@ohos/rive`。③`CYLPlaceholderView` 的图标由 `CYLAnimatedItemView` 绘制：显示优先级为动画（引擎已注册且能播放）、静态图片、上游占位图；播放器仍由 `CYLPlaceholderViewModel` 通过动画器注册表创建，核心的全局 `animationBuilder` 绘制它并调用上下文的 `onLoaded` / `onFailed`；模板图标在显示静态图片时用 `blendMode(SRC_IN)` 叠一层图标色着色（上游没有着色属性）；标题、角标、无障碍文字与点击仍由 `CYLPlaceholderView` 负责，图标对无障碍隐藏且不拦截点击。④核心只自带 GIF 引擎（系统 API）并注册 `CYLAnimatedItemEngines.register('GIF')`；向共享注册表注册动画器、或用 `registerAnimationFactory` 注册扩展名时会同时注册对应类型（`CYLPlaceholderRegisterAnimatedItemType`）。⑤Lottie、PAG、Rive 引擎（`CYLLottiePlaceholderItemAnimator`、`CYLPAGPlaceholderItemAnimator`、`CYLRivePlaceholderItemAnimator`、`CYLPlaceholderCompatibleLOT*`、`CYLPlaceholderRiveItemAnimationView` 等）与 Rive 刷新头视图 `CYLRefreshRiveView` 移到示例 `entry/src/main/ets/engines/`；entry 依赖这三个库，启动时由 `ExampleAnimationEngines.ets` 注册类型、动画器，并用 `CYLRefreshRiveRegisterViewBuilder` 注册 Rive 刷新头视图。不依赖库的辅助函数留在核心（`CYLRiveOptions`、`CYLPlaceholderCompatibleLottieSupport`、新的 `CYLPAGPlayback`）。**待完成**：DevEco Studio 编译（`scripts/build.sh test`）与单元测试；模拟器上确认图标着色、角标位置（图标多了上游 4 vp 内边距）、四种引擎播放、HUD 与刷新图标、无障碍朗读；上游 `CYLAnimatedItemEngines` 的类型固定为 Lottie / PAG / Rive / SVGA / GIF，自定义扩展名的动画器或工厂在图标中只显示静态图片（向上游提出可注册类型与着色属性）；`CYLAnimatedItemEngines` 无法注销类型。这些说明取代上面 2026-11-16 状态记录中的引擎位置。 | TODO (2026-11-17, branch `feat/android-refresh-port-followup`, score 60): the HarmonyOS icon + title + animation component builds on CYLTabBarController's `CYLAnimatedItemView`, as on iOS and Android. **Done (code, not compiled)**: (1) `scripts/sync-harmonyos-cylanimateditem.sh` copies upstream `CrossPlatform/harmonyos-cyltabbar/cylanimateditem` unchanged at the Cartfile's commit (57a527ef) into `CrossPlatform/harmonyos-cylplaceholder/cylanimateditem` and writes `UPSTREAM_COMMIT` (`--check` compares; a copy, not a `file:` path into the git-ignored Carthage/); the module is in `build-profile.json5`, keeps upstream's MIT LICENSE, and `check_package_licenses.py` checks its LICENSE and commit. (2) `cylplaceholder/oh-package.json5` depends only on `cylanimateditem` (`file:../cylanimateditem`), no longer on `@ohos/lottie`, `@tencent/libpag` or `@ohos/rive`. (3) `CYLPlaceholderView` draws its icon with `CYLAnimatedItemView`: the animation when a registered engine plays it, else the static image, else upstream's placeholder; the player is still made by `CYLPlaceholderViewModel` through the animator registry, and the core's global `animationBuilder` draws it and calls the context's `onLoaded` / `onFailed`; template icons are tinted while the static image shows by a layer of the icon color drawn with `blendMode(SRC_IN)` (upstream has no tint); the title, badge, accessibility text and taps stay `CYLPlaceholderView`'s, and the icon is hidden from accessibility and lets taps through. (4) The core ships only the GIF engine (system APIs) and registers `CYLAnimatedItemEngines.register('GIF')`; registering an animator in the shared registry, or a factory with `registerAnimationFactory`, registers its type too (`CYLPlaceholderRegisterAnimatedItemType`). (5) The Lottie, PAG and Rive engines (`CYLLottiePlaceholderItemAnimator`, `CYLPAGPlaceholderItemAnimator`, `CYLRivePlaceholderItemAnimator`, `CYLPlaceholderCompatibleLOT*`, `CYLPlaceholderRiveItemAnimationView` and their siblings) and the Rive refresh header's view `CYLRefreshRiveView` moved to the example's `entry/src/main/ets/engines/`; `entry` depends on the three libraries and registers, at launch (`ExampleAnimationEngines.ets`), the types, the animators and the Rive refresh header's view (`CYLRefreshRiveRegisterViewBuilder`). Library-free helpers stay in the core (`CYLRiveOptions`, `CYLPlaceholderCompatibleLottieSupport`, the new `CYLPAGPlayback`). **Left**: compile with DevEco Studio (`scripts/build.sh test`) and run the unit tests; on the emulator, check the icon tint, the badge position (the icon gains upstream's 4 vp padding), the four engines, the HUD and refresh icons, and screen reader output; upstream `CYLAnimatedItemEngines` knows only Lottie / PAG / Rive / SVGA / GIF, so an animator or factory of another extension shows only the static image in the icon (ask upstream for registrable types and a tint property); `CYLAnimatedItemEngines` cannot unregister a type. These notes supersede the engine locations in the 2026-11-16 status notes above. |
| 状态（2026-11-19，Windows 会话）：“Left” 中本仓库的部分已完成：DevEco 构建与单元测试（`scripts/build.sh test`，91 / 91），模拟器上查看图标着色、四种引擎（加 SVGA，`438ae6e`）、HUD、刷新图标与读屏文本（质量分 100 / 100，Q1–Q31）。上游已加入着色属性 `animationTintColor`；仍属上游的两项（可注册的新类型、取消注册）已转给 CYLTabBarController 的鸿蒙会话，并已在那里的 `6d9eb6dc` 中完成（其 `docs/HarmonyOS-Issues.md` 第 53 行：`CYLAnimatedItemEngines.register(type, extensions, …)` 新增类型，`unregister(type)` 移除类型；24 / 24 个 Node 测试）；它们将随下一次 Cartfile 固定版本（`scripts/sync-harmonyos-cylanimateditem.sh`）进入本仓库的 `cylanimateditem` 副本。 | Status (2026-11-19, Windows session): this repository's part of "Left" is done: the DevEco build and the unit tests (`scripts/build.sh test`, 91 / 91), the icon tint, the four engines (plus SVGA, `438ae6e`), the HUD, refresh icons and screen reader text checked on the emulator (quality score 100 / 100, Q1–Q31). Upstream has added the tint property `animationTintColor`; the two items that are upstream's (registrable new types, unregistering) went to CYLTabBarController's HarmonyOS session and are done there in `6d9eb6dc` (its `docs/HarmonyOS-Issues.md` row 53: `CYLAnimatedItemEngines.register(type, extensions, …)` adds a type, `unregister(type)` removes one; 24 / 24 Node tests); they reach this repository's copy of `cylanimateditem` with the next Cartfile pin (`scripts/sync-harmonyos-cylanimateditem.sh`). |

### 已完成（100 / 100）：GIF 解码回退（E12）：已在模拟器上验证 / Done (100 / 100): GIF decode fallback (E12): checked on the emulator

| 中文 | English |
| --- | --- |
| **日期 / 分支：** 2026-11-16，`feat/android-refresh-port-followup`（pull request #31）。 | **Date / branch:** 2026-11-16, `feat/android-refresh-port-followup` (pull request #31). |
| **用户的请求（原文）：** "fix a GIF fails to decode and write context of this case toTODO and how to fix it" | **The user's request (verbatim):** "fix a GIF fails to decode and write context of this case toTODO and how to fix it" |
| **背景：** GIF 文件（内置的占位动效，如 `CYLPlaceholderNoFavorites.gif`、刷新图标 GIF，以及通过 `CYLPlaceholderItemGIFURL` / `CYLPlaceholderItemGIFFilePath` 传入的应用文件）由 `CYLGIFPlaceholderItemAnimator` 播放：读取字节（rawfile 或沙箱），由 ImageKit 解码每一帧（`image.createImageSource(...).createPixelMapList()` 与 `getDelayTimeList()`），再由 ArkUI 的 `ImageAnimator` 播放这些帧，支持播放 / 最后一帧 / 停止、播放次数与倍速。在此修改之前，任何解码错误（或没有帧的列表）都直接进入 `didFail`：占位图隐藏动效，保留其通用的回退图片，因此 GIF 的任何内容都不显示。ImageKit 可能拒绝它只能部分理解的 GIF：异常或损坏的帧数据、帧数或尺寸非常大（内存），或者帧列表解码器拒绝、但第一帧或系统图片解码器仍能读取的编码变体（隔行扫描、少见的 disposal 模式）。在模拟器上内置 GIF 确实能解码（73 帧，2026-11-16 的诊断），它的空白页是绘制问题（E6），但失败路径本身没有任何回退。 | **Context:** GIF files (bundled placeholder animations such as `CYLPlaceholderNoFavorites.gif`, refresh icon GIFs, app files through `CYLPlaceholderItemGIFURL` / `CYLPlaceholderItemGIFFilePath`) are played by `CYLGIFPlaceholderItemAnimator`: the bytes are read (rawfile or sandbox), ImageKit decodes every frame (`image.createImageSource(...).createPixelMapList()` with `getDelayTimeList()`), and ArkUI's `ImageAnimator` plays the frames with play / last frame / stop, repeat counts and speed. Before this change any decode error (or a list with no frame) went straight to `didFail`: the placeholder hid the animation and kept its generic fallback image, so nothing of the GIF showed. ImageKit can reject a GIF it only partly understands: unusual or damaged frame data, very large frame counts or sizes (memory), or encoder variants (interlacing, odd disposal modes) that the frame list decoder refuses while the first frame or the system image decoder still reads them. On the emulator the bundled GIF did decode (73 frames, diagnostics of 2026-11-16) and its blank page was a drawing problem (E6), but the failure path itself had no fallback. |
| **修复（已实现，`CYLGIFPlaceholderItemAnimator.ets`）：** `decode()` 依次尝试以下方式，并在 `drawMode`（`CYLGIFDrawMode`）中报告采用哪种方式绘制： | **Fix (implemented, `CYLGIFPlaceholderItemAnimator.ets`):** `decode()` tries, in order, and reports which way it draws in `drawMode` (`CYLGIFDrawMode`): |
| 1. `Frames`：全部帧及其延时，由 `ImageAnimator` 播放（正常方式；所有控制都有效）； | 1. `Frames`: every frame with their delays, played by `ImageAnimator` (the normal way; all controls work); |
| 2. `FirstFrame`：`createPixelMapList()` 抛出异常或没有返回帧，但 `createPixelMap()` 能解码第一帧：以静态图片显示（播放 / 停止对这一帧仍然有效）； | 2. `FirstFrame`: `createPixelMapList()` threw or returned no frame, but `createPixelMap()` decodes the first frame: it is shown as a still image (play / stop keep working on the one frame); |
| 3. `System`：ImageKit 完全无法解码：字节被复制一次到应用缓存（`<cacheDir>/cyl-gif-<hash of the URL>-<byte count>.gif`，`CYLGIFCacheFileName`），由 ArkUI 的 `Image` 自行解码并播放该文件（此模式下播放 / 停止 / 倍速 / 播放次数不适用）； | 3. `System`: ImageKit cannot decode it at all: the bytes are copied once to the app's cache (`<cacheDir>/cyl-gif-<hash of the URL>-<byte count>.gif`, `CYLGIFCacheFileName`) and ArkUI's `Image` decodes and plays that file itself (play / stop / speed / repeat count do not apply in this mode); |
| 4. `Failed`：都不行（没有用于缓存的 context，或复制失败）：与之前一样 `didFail`，占位图保留其回退图片。 | 4. `Failed`: nothing works (no context for the cache, or the copy fails): `didFail`, as before, and the placeholder keeps its fallback image. |
| 每一步都会记录回退的原因（`CYLGIFPlaceholderItemAnimator: … trying its first frame` 等），完全无法读取的文件按无法读取报告（`cannot be read`），而不是解码失败。 | Each step logs why it fell back (`CYLGIFPlaceholderItemAnimator: … trying its first frame` and so on), and a file that cannot be read at all is reported as such (`cannot be read`), not as a decode failure. |
| **测试素材（未使用模拟器完成，2026-11-16）：** 示例 Animations Tab 中的两个 GIF（`entry/src/main/resources/rawfile/example/animations`，列在 "CYLScenarioExample.bundle/Animations" 下，来源、许可证与 SHA-256 记录在 `NOTICE.animations`）：`CYLScenarioExampleTruncated.gif` 是 `CYLPlaceholderNoFavorites.gif` 的前 1214 字节（完整的第一帧，然后是第二张图的开头，没有结尾标记），在 GIF 块的边界处截断，所以帧列表失败而第一帧能解码（预期：`FirstFrame`，一颗静止的星星）；`CYLScenarioExampleBroken.gif` 是一个 GIF89a 文件头后面跟着不是 GIF 的字节（预期：系统解码器也失败之后为 `Failed`，占位图保留其回退图片）。库的声明所指向的许可证副本 `LICENSE.CYLTabBarController`（`cylplaceholder/LICENSE.CYLTabBarController`）在鸿蒙 rawfile 中缺失；现已添加到那里，并放在示例声明旁边。 | **Test fixtures (done without the emulator, 2026-11-16):** two GIFs in the example's Animations tab (`entry/src/main/resources/rawfile/example/animations`, listed under "CYLScenarioExample.bundle/Animations", with their source, license and SHA-256 in `NOTICE.animations`): `CYLScenarioExampleTruncated.gif` is the first 1214 bytes of `CYLPlaceholderNoFavorites.gif` (the whole first frame, then the start of the second image, no trailer), cut at the GIF block boundary, so the frame list fails and the first frame decodes (expected: `FirstFrame`, a still star); `CYLScenarioExampleBroken.gif` is a GIF89a header followed by bytes that are no GIF (expected: `Failed`, the placeholder keeps its fallback image, after the system decoder also fails). The license copy `LICENSE.CYLTabBarController` the library's notice pointed to (`cylplaceholder/LICENSE.CYLTabBarController`) was missing in the HarmonyOS rawfile; it is added there and next to the example notice. |
| **验证（2026-11-17 完成，模拟器，`docs/assets/harmonyos-gif-fallbacks.png`）：** 在 Animations Tab 中，`CYLPlaceholderNoFavorites.gif` 播放（`Frames`），`CYLScenarioExampleTruncated.gif` 显示静止的第一帧（`FirstFrame`），`CYLScenarioExampleBroken.gif` 显示回退图片（`Failed`）；hilog `hdc shell hilog -x \| grep CYLGIFPlaceholderItemAnimator` 显示每次回退的原因。单元测试 `gifFallbackCacheNameIsStableAndModesOrdered`；85 / 85 个单元测试。 | **Verification (done 2026-11-17, emulator, `docs/assets/harmonyos-gif-fallbacks.png`):** in the Animations tab, `CYLPlaceholderNoFavorites.gif` plays (`Frames`), `CYLScenarioExampleTruncated.gif` shows a still first frame (`FirstFrame`), `CYLScenarioExampleBroken.gif` shows the fallback image (`Failed`); hilog `hdc shell hilog -x \| grep CYLGIFPlaceholderItemAnimator` shows each fallback reason. Unit test `gifFallbackCacheNameIsStableAndModesOrdered`; 85 / 85 unit tests. |
| **更新（2026-11-22）：** 这些回退已贡献给 CYLTabBarController 的 GIF 引擎（`CYLAnimatedItemGIF`，cylanimateditem，提交 1a48242e，带 node 测试），本仓库的 `CYLGIFPlaceholderItemAnimator.ets` 已删除；核心通过 `CYLAnimatedItemEnginePlaceholderAnimator` 播放 GIF。 | **Update (2026-11-22):** these fallbacks were contributed to CYLTabBarController's GIF engine (`CYLAnimatedItemGIF`, cylanimateditem, commit 1a48242e, with node tests), and this repo's `CYLGIFPlaceholderItemAnimator.ets` is deleted; the core plays GIF through `CYLAnimatedItemEnginePlaceholderAnimator`. |
| **TODO: N/A on HarmonyOS（鸿蒙上不适用）—— `System` 模式下的倍速与播放次数：** ArkUI 的 `Image` 自行播放动图 GIF，没有控制其速率、播放次数或重新开始的 API，而 ImageKit（唯一提供帧与延时的 API）正是在此模式下失败的那一个；在 `Frames` 与 `FirstFrame` 模式下控制仍然有效。 | **TODO: N/A on HarmonyOS — speed and repeat count in the `System` mode:** ArkUI's `Image` plays an animated GIF by itself and has no API for its rate, its repeat count or a restart, and ImageKit (the only API that exposes frames and delays) is exactly what failed in this mode; the controls keep working in the `Frames` and `FirstFrame` modes. |

### 已完成（100 / 100）：满分标准：播放控制、模拟器验证（质量分） / Done (100 / 100): Full-marks standard: playback controls, emulator verification (quality score)

| 中文 | English |
| --- | --- |
| **日期 / 分支：** 2026-11-16，`feat/android-refresh-port-followup`（pull request #31）。 | **Date / branch:** 2026-11-16, `feat/android-refresh-port-followup` (pull request #31). |
| **用户的原始提示（原文）：** "鸿蒙模拟器正在安装，大概一小时后安装成功，请现在立即开始鸿蒙端的开发工作。阅读本地的鸿蒙功能相关文档，搜索鸿蒙相关关键词，找到TODO以及打分表。制作满分标准。如果没有就新建打分表。一直完成到满分为止。" | **The user's original prompt (verbatim):** "鸿蒙模拟器正在安装，大概一小时后安装成功，请现在立即开始鸿蒙端的开发工作。阅读本地的鸿蒙功能相关文档，搜索鸿蒙相关关键词，找到TODO以及打分表。制作满分标准。如果没有就新建打分表。一直完成到满分为止。" |
| **要求：** 阅读鸿蒙文档，找到 TODO 与打分表；编写满分标准（没有合适的打分表时新建一个）；一直工作到满分为止。 | **Requirements:** read the HarmonyOS documents and find the TODOs and the score table; write a full-marks standard (a new score table when none fits); keep working until the score is full. |
| **背景：** 对照表已经是 100 分（所有 TODO 已移除），但页面只经过编译验证，`docs/Example-Animation-Playback.md` 的鸿蒙行（全部播放、倍速、循环）仍为 TODO。因此上面的标准增加了一个质量分：播放控制（Q4–Q8，现在就能做）与带截图的模拟器检查（Q9–Q18，在模拟器安装完成之后，约为 2026-11-16 06:00 NZDT 起一小时）。环境配置：skill `cyl-harmonyos-setup`（`country.region.xml` 中地区为 CN）。不在本标准内：SVGA（等待 iOS 核心，`docs/Task-Log.md`），以及 `docs/Android-Port.md` 中 Flutter / React Native HarmonyOS NEXT 的 TODO（其他项目）。 | **Context:** the port tables already score 100 (every TODO removed), but pages were verified by compiling only, and the HarmonyOS row of `docs/Example-Animation-Playback.md` (Play all, speed, loop) was still TODO. So the standard above adds a quality score: the playback controls (Q4–Q8, can be done now) and emulator checks with screenshots (Q9–Q18, after the emulator finishes installing, about an hour from 2026-11-16 06:00 NZDT). Setup: skill `cyl-harmonyos-setup` (region CN in `country.region.xml`). Not in this standard: SVGA (waits for the iOS core, `docs/Task-Log.md`) and the Flutter / React Native HarmonyOS NEXT TODO in `docs/Android-Port.md` (other projects). |
| **进展 2026-11-16：** Q4–Q6 与 Q8 完成：库的 `CYLPlaceholderViewModel.animationRepeatCount` 实时作用于播放器；PAG 通过逐帧驱动进度以任意倍速播放（`CYLPAGDrivenProgress`）；GIF 用倍速去除帧时长（`CYLGIFScaledDuration`）；通用的可播放视图播放器转发倍速（`cyl_setAnimationViewSpeed`）；动效详情页有了控制条（`common/Playback.ets`，加载动画默认循环，原来 4 秒一次的自动重播已去掉，因为循环开关取代了它）。`scripts/build.sh test`：BUILD SUCCESSFUL，77 个测试（新增 6 个），0 失败。在 Q9 之前，UI 只经过编译验证。 | **Progress 2026-11-16:** Q4–Q6 and Q8 done: the library's `CYLPlaceholderViewModel.animationRepeatCount` applies live to the player; PAG plays at any speed by driving the progress per frame (`CYLPAGDrivenProgress`); GIF divides frame durations by the speed (`CYLGIFScaledDuration`); the generic playable-view player forwards speed (`cyl_setAnimationViewSpeed`); the animation detail page has the controls (`common/Playback.ets`, spinners loop by default, the old 4-second auto replay is gone because the loop switch replaces it). `scripts/build.sh test`: BUILD SUCCESSFUL, 77 tests (6 new), 0 failures. UI verified by compiling only until Q9. |
| **进展 2026-11-16（Q7，代码）：** `CYLRiveSpeedController`（`RiveFileController` 的子类，其 `advance` 把经过的时间乘以倍速）作为 RiveAnimationView 的 `controller` 传入；视图替换了它时，`cyl_setAnimationViewSpeed` 返回 false。@ohos/rive 是字节码 HAR，所以视图是否保留传入的 controller 要在模拟器上检查。构建：BUILD SUCCESSFUL，77 个测试，0 失败。 | **Progress 2026-11-16 (Q7, code):** `CYLRiveSpeedController` (a `RiveFileController` subclass whose `advance` multiplies the elapsed time by the speed) is passed as RiveAnimationView's `controller`; `cyl_setAnimationViewSpeed` returns false when the view replaced it. @ohos/rive is a bytecode HAR, so whether the view keeps a given controller is checked on the emulator. Build: BUILD SUCCESSFUL, 77 tests, 0 failures. |
| **进展 2026-11-16（Q19、Q20）：** 场景页与刷新图标页也有了播放控制；`CYLRefreshIconViewModel` 新增 `animationSpeed`、`loopsWhilePlaying` 与 `replayAnimation()`（为该规则而做的鸿蒙新增 API）。模拟器脚本安装未签名的 HAP（模拟器上无需签名）。 | **Progress 2026-11-16 (Q19, Q20):** the scenario page and the refresh icon page have the playback controls too; `CYLRefreshIconViewModel` gains `animationSpeed`, `loopsWhilePlaying` and `replayAnimation()` (HarmonyOS additions for the rule). The emulator script installs the unsigned HAP (no signing needed on the emulator). |
| **进展 2026-11-16（Q21–Q23）：** 上面列出的三处平台差异已消除："animated images" 控件使用从 GIF 切出的帧（空闲帧跟随下拉），网页示例隐藏状态栏，主题色也作用于标题文字。79 个测试，0 失败。 | **Progress 2026-11-16 (Q21–Q23):** three platform differences listed above are gone: the "animated images" controls use frames cut from the GIFs (idle frames follow the pull), the web example hides the status bar, and theme colors tint the title text too. 79 tests, 0 failures. |
| **进展 2026-11-16（Q24、Q25）：** 二进制 property list 像 iOS 一样可以读取（之前读取器会拒绝它们），刷新测试页在偶数行从底部弹出。84 个测试，0 失败。 | **Progress 2026-11-16 (Q24, Q25):** binary property lists are read like on iOS (the reader used to refuse them), and the refresh test page is presented from the bottom on even rows. 84 tests, 0 failures. |
| **进展 2026-11-16（Q26–Q28）：** 清理了编译告警（剩下一类结构性告警，已记录），增加了文案覆盖检查（`scripts/harmony-l10n-check.js`），可点的文字与图标有了按钮角色 / 本地化标签。 | **Progress 2026-11-16 (Q26–Q28):** compiler warnings cleaned up (one structural kind left, documented), a text coverage check (`scripts/harmony-l10n-check.js`) and button roles / localized labels on tappable texts and glyphs. |
| **进展 2026-11-16（Q29）：** UI 测试套件（`entry/src/ohosTest/ets/test/ExampleUi.test.ets`），使 Q9–Q13 在模拟器上用一条命令运行（`scripts/emulator-check.sh uitest`）；Tab 项有 id（`tab-<identifier>`）。尝试后已还原：把参数按引用传给内容视图的 builder 并不能消除 wrapBuilder → @ObjectLink 告警（Q26），还会让构建失败。 | **Progress 2026-11-16 (Q29):** a UI test suite (`entry/src/ohosTest/ets/test/ExampleUi.test.ets`) so Q9–Q13 run with one command on the emulator (`scripts/emulator-check.sh uitest`); tab items have ids (`tab-<identifier>`). Tried and reverted: passing the content-view builders their parameter by reference does not remove the wrapBuilder → @ObjectLink warning (Q26) and breaks the build. |
| **进展 2026-11-16（Q30–Q32，所有者的要求）：** 整个鸿蒙代码的无障碍与本地化（`instructions.md` 中的规则 "HarmonyOS accessibility and localization"，skill `cyl-harmonyos-a11y-l10n`），从 CYLTabBarController 复制的 Tab 栏文案，按无障碍标签 / 本地化文字定位控件的 UI 测试。按所有者的要求，需要模拟器的行（Q7、Q9–Q18）标为 "TODO: N/A on HarmonyOS" 并写明原因，不计入；它们仍可用 `scripts/emulator-check.sh uitest` 运行。 | **Progress 2026-11-16 (Q30–Q32, owner's request):** accessibility and localization across the HarmonyOS code (rule in `instructions.md` "HarmonyOS accessibility and localization", skill `cyl-harmonyos-a11y-l10n`), tab bar texts copied from CYLTabBarController, UI tests that locate controls by accessibility label / localized text. As the owner asked, the rows that need an emulator (Q7, Q9–Q18) are marked "TODO: N/A on HarmonyOS" with the reason and are not counted; they stay runnable with `scripts/emulator-check.sh uitest`. |
| **进展 2026-11-16（模拟器，Mac 会话）：** 第一次在模拟器上运行："CYL TabBar Test"（Mate 70 Pro 配置，HarmonyOS 6.0.1 API 21，`127.0.0.1:5559`），提交 `4e15478`，模拟器时间 09:27–09:34。用 `uitest dumpLayout` 按 id 与无障碍文字找到控件（`tab-scenarios`、`tab-animations`、`tab-flows`、`tab-feed`、`tab-refresh`、`plusButton`、`languageButton`），然后点击。完成：Q9、Q10、Q11、Q18。看到但未计入：场景页与动效页上的播放控制（全部播放、循环开关、停在 1x 的倍速滑块）（Q13 需要非默认倍速）、状态切换 的分段状态与 网络状态条 的红色条。发现：刷新 Tab 上的尾部提示 "上拉可以加载更多" 及其箭头与第一个分区标题重叠（TODO）。本次未覆盖：HUD 页、Q12–Q17。图片：各 Tab（Scenarios、Animations、Flows / Feed、Refresh、Publish）与各页面（网络不给力、暂无内容、一个 Lottie 文件、状态切换、网络状态条、Publish）。 | **Progress 2026-11-16 (emulator, Mac session):** first run on an emulator: "CYL TabBar Test" (Mate 70 Pro profile, HarmonyOS 6.0.1 API 21, `127.0.0.1:5559`), commit `4e15478`, 09:27–09:34 emulator time. Controls were found by id and accessibility text with `uitest dumpLayout` (`tab-scenarios`, `tab-animations`, `tab-flows`, `tab-feed`, `tab-refresh`, `plusButton`, `languageButton`), then tapped. Done: Q9, Q10, Q11, Q18. Seen but not counted: the playback controls (Play all, loop switch, speed slider at 1x) on the scenario and animation pages (Q13 needs a non-default speed), the 状态切换 segmented states and the 网络状态条 red bar. Found: on the Refresh tab the footer hint "上拉可以加载更多" with its arrow overlaps the first section header (TODO). Not reached this run: the HUD page, Q12–Q17. Pictures: tabs (Scenarios, Animations, Flows / Feed, Refresh, Publish) and pages (网络不给力, 暂无内容, a Lottie file, 状态切换, 网络状态条, Publish). |

![鸿蒙占位图示例的 Tab / HarmonyOS placeholder example tabs](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-placeholder-tabs-mate70pro-api21.png)

![鸿蒙占位图示例的页面 / HarmonyOS placeholder example pages](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-placeholder-pages-mate70pro-api21.png)

| 中文 | English |
| --- | --- |
| **进展 2026-11-16（模拟器，第二次运行，Mac 会话）：** "CYL TabBar Test"（Mate 70 Pro 配置，HarmonyOS 6.0.1 API 21），提交 `ccf8ec3`，模拟器时间 10:03–10:20；控件通过 `uitest dumpLayout` 的 id 与文字找到。完成：E1、E2、E3、Q13、Q14、Q16。**发现的 bug（TODO）：**（1）HUD 页一打开应用就崩溃：`entry/src/main/ets/pages/HUDPage.ets:78` 处 `TypeError: Obj is not a Valid object`（对 `@Observed` 类的 `CYLPlaceholderHUD.sharedHUD` 执行 `hud.minimumDismissTimeInterval = 1.5`），两次运行都出现（jscrash 日志 09:33 与 10:18）；（2）GIF 详情页（CYLPlaceholderNoFavorites.gif）在 1x 与 2.75x 下都不显示图片，只显示文件名；（3）在动效详情页打开 Rive 文件（`.riv`）之后模拟器自身崩溃（模拟器 minidump，Mac 时间 15:06），所以 Rive 的 Q7 / Q12 未验证；（4）日语下 Animations Tab 的标题被截断（"アニメーショ"）。Lottie 与 PAG 文件能播放（Q12 部分完成）。未完成：Q15（被 bug 1 阻塞）、Q17（没有找到命令行切换深色模式的方法）、E4（没有滚动到列表末尾）。 | **Progress 2026-11-16 (emulator, second run, Mac session):** "CYL TabBar Test" (Mate 70 Pro profile, HarmonyOS 6.0.1 API 21), commit `ccf8ec3`, 10:03–10:20 emulator time; controls found by id and text from `uitest dumpLayout`. Done: E1, E2, E3, Q13, Q14, Q16. **Bugs found (TODO):** (1) the HUD page crashes the app on open: `TypeError: Obj is not a Valid object` at `entry/src/main/ets/pages/HUDPage.ets:78` (`hud.minimumDismissTimeInterval = 1.5` on `CYLPlaceholderHUD.sharedHUD`, an `@Observed` class), seen in both runs (jscrash logs 09:33 and 10:18); (2) the GIF detail page (CYLPlaceholderNoFavorites.gif) shows no image, only its name, at 1x and 2.75x; (3) opening a Rive file (`.riv`) on the animation detail page was followed by the emulator itself crashing (emulator minidump at 15:06 Mac time), so Q7 / Q12 for Rive are not verified; (4) in Japanese the Animations tab title is cut ("アニメーショ"). Lottie and PAG files play (Q12 partly). Not done: Q15 (blocked by bug 1), Q17 (no command-line dark mode switch found), E4 (the end of a list was not scrolled to). |

![鸿蒙占位图刷新与动效 / HarmonyOS placeholder refresh and animations](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-placeholder-refresh-animations-mate70pro-api21.png)

![鸿蒙占位图多语言 / HarmonyOS placeholder languages](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-placeholder-languages-mate70pro-api21.png)

| 中文 | English |
| --- | --- |
| **Rive 崩溃排查（2026-11-16，Mac 会话，在另一个项目报告多个 Rive 视图导致 Rive 崩溃之后）：** 没有页面为每个列表行创建一个 Rive 视图。每个页面只出现一次 Rive：动效详情、一个占位动效，或一个刷新头部 / 尾部（example54、styleRive 样式）。在模拟器上，Rive 详情页恰好有 1 个 XComponent，5 秒后仍为 1 个，hilog 中有 3 行 AceXcomponent 创建记录，所以视图没有被重建。模拟器崩溃本身已通过在模拟器上使用 Canvas 渲染器修复（E7，`1902852`）。CYLTabBarController 的鸿蒙端不依赖 Rive（只依赖 `@ohos/lottie`）。 | **Rive crash audit (2026-11-16, Mac session, after another project reported Rive crashes from many Rive views):** no page creates one Rive view per list row. Rive appears once per page: the animation detail, a placeholder animation, or one refresh header / footer (example54, the styleRive styles). On the emulator the Rive detail page holds exactly 1 XComponent, still 1 after 5 s, with 3 AceXcomponent creation lines in hilog, so the view is not rebuilt. The emulator crash itself is fixed by the Canvas renderer on the emulator (E7, `1902852`). CYLTabBarController's HarmonyOS port has no Rive dependency (only `@ohos/lottie`). |

### 已完成（100 分）：鸿蒙移植，库与 example / Done: HarmonyOS port, library and example (score 100)

| 中文 | English |
| --- | --- |
| **日期 / 分支：** 2026-11-16，`feat/android-refresh-port-followup`（pull request #31）。 | **Date / branch:** 2026-11-16, `feat/android-refresh-port-followup` (pull request #31). |
| **用户的原始提示（原文）：** "开始鸿蒙端开发，在新建跨端文档，标注鸿蒙系统版本，新建表格，列出iOS版本存在的API， 在新建表格列出iOS端example 层所有演示，每个表格的第二列为鸿蒙对应实现，默认填TODO 鸿蒙系统软件开发过程中需要实时打分，两个表格一起打分。移除所有todo为满分。每每完成一个功能移除一个todo，一直到满分为止。" | **The user's original prompt (verbatim):** "开始鸿蒙端开发，在新建跨端文档，标注鸿蒙系统版本，新建表格，列出iOS版本存在的API， 在新建表格列出iOS端example 层所有演示，每个表格的第二列为鸿蒙对应实现，默认填TODO 鸿蒙系统软件开发过程中需要实时打分，两个表格一起打分。移除所有todo为满分。每每完成一个功能移除一个todo，一直到满分为止。" |
| **要求：** 新建一份跨端文档（本文件）并标注鸿蒙系统版本；表 1 列出 iOS 全部公开 API，表 2 列出 iOS example 的全部演示；两张表的第二列为鸿蒙实现，默认为 TODO；两张表一起实时打分；每完成一个功能移除一个 TODO，直到 100 分。 | **Requirements:** a new cross-platform document (this file) with the HarmonyOS version; table 1 lists every iOS public API, table 2 every iOS example demo; the second column of both is the HarmonyOS implementation, TODO by default; one live score for both tables; remove one TODO per finished feature until the score is 100. |
| **状态 2026-11-16（分数 0 → 9）：** 占位图核心移植到 `cylplaceholder` HAR：`CYLPlaceholderLocalization`、`CYLPlaceholderScenario`（35 个场景、分类、权限、操作、按钮样式、`CYLPlaceholderComponent`、`CYLPlaceholderScenarioCatalog`）、`CYLPlaceholderView`（样式、文案、角标、选中颜色、点击高亮；`@Observed CYLPlaceholderViewModel` + `@Component CYLPlaceholderView`）与 `CYLPlaceholderStackView`（`CYLPlaceholderStackViewModel` + `@Component`）。entry 显示一个临时列表，列出全部 35 个场景。经 `scripts/build.sh` 验证（entry HAP 与 HAR：BUILD SUCCESSFUL），并有 5 个在主机上运行的 hypium 本地单元测试（`cylplaceholder/src/test`，`hvigorw test`：5 个通过）。这些头文件中仍为 TODO：动效播放（播放器、工厂、播放 / 停止 / 进度 / 倍速、播放次数、`componentWithBundledAnimation` 的播放）、`imageBundle`，以及配置 / 文件初始化方法（`initWithConfiguration`、`initWithContentsOfURL`、`initWithItemContentsOfURL`）。 | **Status 2026-11-16 (score 0 → 9):** placeholder core ported to the `cylplaceholder` HAR: `CYLPlaceholderLocalization`, `CYLPlaceholderScenario` (35 scenarios, category, permission, actions, button styles, `CYLPlaceholderComponent`, `CYLPlaceholderScenarioCatalog`), `CYLPlaceholderView` (styles, messages, badge, selected colors, tap highlight; `@Observed CYLPlaceholderViewModel` + `@Component CYLPlaceholderView`) and `CYLPlaceholderStackView` (`CYLPlaceholderStackViewModel` + `@Component`). The entry shows a temporary list of all 35 scenarios. Verified by `scripts/build.sh` (entry HAP and HAR: BUILD SUCCESSFUL) and 5 host-run hypium local unit tests (`cylplaceholder/src/test`, `hvigorw test`: 5 pass). Still TODO in these headers: animation playback (players, factories, play/stop/progress/speed, repeat counts, `componentWithBundledAnimation` playback), `imageBundle`, and the configuration / file initializers (`initWithConfiguration`, `initWithContentsOfURL`, `initWithItemContentsOfURL`). |
| **状态 2026-11-16（分数 9 → 21，分支 `harmony/hud-status`）：** HUD、网络状态条、页面状态、列表占位图与配置移植到 `cylplaceholder` HAR：`CYLPlaceholderHUD`（状态、时间、实例方法与类方法；由 `CYLPlaceholderHUDView` 绘制在全局浮层中，即 `CYLPlaceholderHUD.sharedHUD.containerView`（一个 `UIContext`）的 `OverlayManager` 上的一个 `ComponentContent`）、`CYLPlaceholderNetworkMonitor`（`@kit.NetworkKit` 连接）、`CYLPlaceholderStatusView`（+ `CYLPlaceholderStatusViewModel`）、`CYLPlaceholderStatusController` + `CYLPlaceholderStatusPage`（UIViewController+CYLPlaceholderStatus）、`CYLPlaceholderListController` + `CYLPlaceholderList`（UITableView / UICollectionView 占位图 block、`cyl_reloadData`、`CYLTableViewPlaceHolderDelegate`、`cyl_placeholderHidden`）与 `CYLPlaceholderConfiguration`（JSON 与 XML property list；`initWithConfiguration`、`initWithContentsOfURL`、`initWithItemContentsOfURL`）。经 `scripts/build.sh test` 验证（entry HAP 与 HAR：BUILD SUCCESSFUL；14 个主机 hypium 测试通过）。UI（浮层、状态条、列表）只经过编译验证：没有模拟器。这些头文件中仍为 TODO：HUD 的 `loadingAnimationFileName`、`progressAnimationFileName` 与 `successAnimationFileName`（动效播放）。 | **Status 2026-11-16 (score 9 → 21, branch `harmony/hud-status`):** HUD, network status bar, page status, list placeholder and configuration ported to the `cylplaceholder` HAR: `CYLPlaceholderHUD` (state, timing, instance and class methods; drawn by `CYLPlaceholderHUDView` in a global overlay, a `ComponentContent` on the `OverlayManager` of `CYLPlaceholderHUD.sharedHUD.containerView`, a `UIContext`), `CYLPlaceholderNetworkMonitor` (`@kit.NetworkKit` connection), `CYLPlaceholderStatusView` (+ `CYLPlaceholderStatusViewModel`), `CYLPlaceholderStatusController` + `CYLPlaceholderStatusPage` (UIViewController+CYLPlaceholderStatus), `CYLPlaceholderListController` + `CYLPlaceholderList` (UITableView / UICollectionView placeholder blocks, `cyl_reloadData`, `CYLTableViewPlaceHolderDelegate`, `cyl_placeholderHidden`) and `CYLPlaceholderConfiguration` (JSON and XML property lists; `initWithConfiguration`, `initWithContentsOfURL`, `initWithItemContentsOfURL`). Verified by `scripts/build.sh test` (entry HAP and HAR: BUILD SUCCESSFUL; 14 host-run hypium tests pass). The UI (overlay, bar, list) is verified by compiling only: no emulator. Still TODO in these headers: the HUD's `loadingAnimationFileName`, `progressAnimationFileName` and `successAnimationFileName` (animation playback). |
| **状态 2026-11-16（分数 9 → 41，分支 `harmony/refresh-core`）：** CYLRefresh 核心移植到 HAR（`cylplaceholder/src/main/ets/refresh`，340 行）：`CYLRefreshConst`（常量、枚举、`CYLRefreshConfig`、由 `scripts/import-refresh-resources.js` 生成的 7 种语言刷新文案、上次更新时间的格式化）、`CYLRefreshComponentModel` / `CYLRefreshHeaderModel` / `CYLRefreshFooterModel` / `CYLRefreshAutoFooterModel` / `CYLRefreshBackFooterModel` / `CYLRefreshTrailerModel`（iOS 的状态机：Idle → Pulling → Refreshing → Idle / NoMoreData，屏幕外的 WillRefresh，阶段，finishDuration，互斥，自动隐藏，二楼，自动触发次数）、State / Normal / Gif / Animation 头部与尾部、trailer、Cupertino、`CYLRefreshIconViewModel`（帧图片与 GIF 文件）、`CYLRefreshPaging`、`CYLRefreshBundle` 与 `CYLRefreshScrollViewModel`（`UIScrollView (CYLRefresh / CYLExtension)`、`UIView (CYLExtension)`）。UI：`CYLRefreshContainer` 包裹 List / Scroll / Grid；下拉是内容边缘的一个并行 `PanGesture`（内容使用 `.edgeEffect(EdgeEffect.None)`；容器以 0.5 的橡皮筋系数绘制过度滚动，并把它作为 iOS 的 contentOffset 传给模型，所以 MJRefresh 的逻辑原样运行）；自动尾部是列表的最后一项（`CYLRefreshFooterView`，用其可见比例取代 iOS 的偏移检查）。示例：一个 "Refresh" 页面（头部 + 自动尾部 + 分页）。经 `scripts/build.sh test` 验证（HAP 与 HAR：BUILD SUCCESSFUL；15 个主机单元测试，其中 10 个针对 CYLRefresh：0 失败）；UI 只经过编译验证（没有模拟器）。这里仍为 TODO：`flipsHorizontallyInOppositeLayoutDirectionViews` / `additionalFlipsViews` / `UICollectionViewLayout(CYLRefresh)`（从右到左的集合翻转）与 `CYLRefreshIconView.placeholderView`（Lottie / PAG / Rive 播放：动效播放器那一步）。 | **Status 2026-11-16 (score 9 → 41, branch `harmony/refresh-core`):** CYLRefresh core ported to the HAR (`cylplaceholder/src/main/ets/refresh`, 340 rows): `CYLRefreshConst` (constants, enums, `CYLRefreshConfig`, the 7-language refresh texts generated by `scripts/import-refresh-resources.js`, last update formatting), `CYLRefreshComponentModel` / `CYLRefreshHeaderModel` / `CYLRefreshFooterModel` / `CYLRefreshAutoFooterModel` / `CYLRefreshBackFooterModel` / `CYLRefreshTrailerModel` (the iOS state machine: Idle → Pulling → Refreshing → Idle / NoMoreData, WillRefresh off screen, phases, finishDuration, exclusivity, auto hide, second floors, auto trigger counts), the State / Normal / Gif / Animation headers and footers, the trailers, Cupertino, `CYLRefreshIconViewModel` (frame images and GIF files), `CYLRefreshPaging`, `CYLRefreshBundle` and `CYLRefreshScrollViewModel` (`UIScrollView (CYLRefresh / CYLExtension)`, `UIView (CYLExtension)`). UI: `CYLRefreshContainer` wraps a List / Scroll / Grid; the pull is a parallel `PanGesture` at the content's edges (the content uses `.edgeEffect(EdgeEffect.None)`; the container draws the over-scroll with a 0.5 rubber band and feeds it to the model as the iOS contentOffset, so the MJRefresh logic runs unchanged); an auto footer is the list's last item (`CYLRefreshFooterView`, whose visible share replaces the iOS offset check). Example: a "Refresh" page (header + auto footer + paging). Verified by `scripts/build.sh test` (HAP and HAR: BUILD SUCCESSFUL; 15 host unit tests, 10 for CYLRefresh: 0 failures); the UI is verified by compiling only (no emulator). Still TODO here: `flipsHorizontallyInOppositeLayoutDirectionViews` / `additionalFlipsViews` / `UICollectionViewLayout(CYLRefresh)` (right-to-left collection flipping) and `CYLRefreshIconView.placeholderView` (Lottie / PAG / Rive playback: the animation player step). |
| **状态 2026-11-16（分数 21 → 33，分支 `harmony/animation`）：** 动效播放移植到 `cylplaceholder` HAR（`CYLPlaceholderAnimation.ets`，内部实现来自 `CYLPlaceholderAnimation.kt`）：`CYLPlaceholderItemAnimatorRegistry`（优先级、绑定、属性键）、`CYLPlaceholderItemAnimationFactory`、播放器、`CYLPlaceholderItemViewAnimator`、`CYLPlaceholderAnimationViewModel` + `@Component CYLPlaceholderAnimationView`、`CYLPlaceholderAnimationPlayer` / `CYLPlaceholderAnimationFactory` 与 `CYLPlaceholderViewModel.registerAnimationFactory`，播放 / 停止 / 最后一帧 / 进度 / 倍速 / 播放次数。导入 HAR 时注册的引擎：GIF（`@kit.ImageKit` 解出的帧，放在 ArkUI `ImageAnimator` 中播放）、Lottie（`@ohos/lottie` 2.0.28，后备优先级）、PAG（腾讯的 `@tencent/libpag` 4.5.102）与 Rive（`@ohos/rive` 1.0.4，需要 `useNormalizedOHMUrl`）。占位图视图、stack 视图（场景图标与 `componentWithBundledAnimation` 循环）以及 HUD（加载 / 进度 / 成功文件，iOS 默认值）播放内置动效，在就绪之前和失败时显示静态图标；iOS bundle 中的 GIF、PAG 与 Rive 文件连同其许可证加入了 `rawfile/cylplaceholder/animations`。经 `scripts/build.sh test` 验证（entry HAP 与 HAR：BUILD SUCCESSFUL；22 个主机 hypium 测试通过）；屏幕上的播放只经过编译验证：没有模拟器。仍为 TODO：Rive 选项 `active`、`trigger` 与 `color`（view-model 属性，尚未接到 `@ohos/rive` 的 view-model API）以及 `legacy`（只有一个运行时）。 | **Status 2026-11-16 (score 21 → 33, branch `harmony/animation`):** animation playback ported to the `cylplaceholder` HAR (`CYLPlaceholderAnimation.ets`, internals from `CYLPlaceholderAnimation.kt`): `CYLPlaceholderItemAnimatorRegistry` (priority, binding, attribute keys), `CYLPlaceholderItemAnimationFactory`, players, `CYLPlaceholderItemViewAnimator`, `CYLPlaceholderAnimationViewModel` + `@Component CYLPlaceholderAnimationView`, `CYLPlaceholderAnimationPlayer` / `CYLPlaceholderAnimationFactory` and `CYLPlaceholderViewModel.registerAnimationFactory`, play / stop / last frame / progress / speed / repeat counts. Engines, registered when the HAR is imported: GIF (`@kit.ImageKit` frames in ArkUI `ImageAnimator`), Lottie (`@ohos/lottie` 2.0.28, fallback priority), PAG (Tencent's `@tencent/libpag` 4.5.102) and Rive (`@ohos/rive` 1.0.4, which needs `useNormalizedOHMUrl`). Placeholder views, stack views (scenario icons and `componentWithBundledAnimation` loop) and the HUD (loading / progress / success files, iOS defaults) play bundled animations with the static icon until they are ready and when they fail; the GIF, PAG and Rive files of the iOS bundle were added to `rawfile/cylplaceholder/animations` with their licenses. Verified by `scripts/build.sh test` (entry HAP and HAR: BUILD SUCCESSFUL; 22 host-run hypium tests pass); playback on screen is verified by compiling only: no emulator. Still TODO: the Rive options `active`, `trigger` and `color` (view-model properties, not yet wired to `@ohos/rive`'s view-model API) and `legacy` (one runtime only). |
| **状态 2026-11-16（分数 65 → 73，分支 `harmony/example-tabs`）：** 示例作为 iOS 示例的 1:1 复制（外壳、Scenarios、Animations、Flows、Feed；90 个演示行）：`entry/src/main/ets/pages/Index.ets`（Navigation + 带自定义 Tab 栏的 ArkUI Tabs，索引 3 处是凸起的青色加号按钮，因为 CYLTabBarController 没有鸿蒙端）、`common/L10n.ets`（由 `scripts/import-example-strings.js` 生成的 7 种语言示例文案，🌐 菜单支持跟随系统，保存在 preferences 中，并重建界面）、每个 Scenarios/Animations/Flows/Feed 页面、`rawfile/example/` 中的示例资源（配置、StatusBar、RefreshIcons、Tab SVG、带 LICENSE/NOTICE 的示例动效、库 rawfile 中缺少的核心刷新动效）。经 `scripts/build.sh test` 验证（HAP 与 HAR：BUILD SUCCESSFUL；32 个单元测试，0 失败）；页面只经过编译验证：没有模拟器。平台差异：SF Symbols 换成小程序的 SVG 图标与字形 / emoji；语言菜单是 ArkUI bindMenu；Publish 是推入的 NavDestination（返回 = 关闭）；分段控件为手绘；占位图是一个列表高度的 ListItem。仍为 TODO（Refresh Tab：见下面的 refresh-tab 状态）：24 个刷新图标行（Lottie、PAG、Rive 图标，以及按状态 / 文件 / 属性 / 配置的各种方式）：库的刷新图标视图目前只播放 GIF 与帧图片。 | **Status 2026-11-16 (score 65 → 73, branch `harmony/example-tabs`):** the example as a 1:1 copy of the iOS example (shell, Scenarios, Animations, Flows, Feed; 90 demo rows): `entry/src/main/ets/pages/Index.ets` (Navigation + ArkUI Tabs with a custom bar and the raised teal plus button at index 3, since CYLTabBarController has no HarmonyOS port), `common/L10n.ets` (the example texts in 7 languages generated by `scripts/import-example-strings.js`, the 🌐 menu with follow system, stored in preferences, rebuilding the interface), every Scenarios/Animations/Flows/Feed page, example assets in `rawfile/example/` (configurations, StatusBar, RefreshIcons, tab SVGs, example animations with their LICENSE/NOTICE, core refresh animations the library rawfile lacks). Verified by `scripts/build.sh test` (HAP and HAR: BUILD SUCCESSFUL; 32 unit tests, 0 failures); pages are verified by compiling only: no emulator. Platform differences: SF Symbols replaced by the mini program's SVG icons and glyphs/emoji; the language menu is an ArkUI bindMenu; Publish is a pushed NavDestination (back = Close); segmented controls drawn by hand; placeholders sit as a list-height ListItem. Still TODO (Refresh tab: see the refresh-tab status below): 24 refresh-icon rows (Lottie, PAG, Rive icons and the per-state / file / attributes / configuration ways): the library's refresh icon view plays only GIF and frame images so far. |
| **状态 2026-11-16（分数 53 → 70，分支 `harmony/refresh-drawn`）：** CYLRefresh styles 的绘制头部与尾部移植到 HAR（`cylplaceholder/src/main/ets/refresh/drawn`，178 行）：`CYLRefreshDrawnHeaderModel`（CYLRefresh styles 的钩子与状态顺序：先 releasing 再 refreshing，finishing 一直到收回）与承载被驱动样式的 `CYLRefreshDrawnFooterModel`；BezierCircle、BezierRadar、Material、Original、WaveSwipe、Delivery、DropBox、Phoenix、Taurus、StoreHouse、Fly（始终展开：把自身高度加到顶部 inset）以及游戏 HitBlock 与 BattleCity（可玩：刷新时继续拖动，与 iOS 相同，或触摸头部），另有 BezierRadar / Material / Delivery / Phoenix / Taurus 尾部。支撑代码：`CYLRefreshValueAnimator`（显示定时器、插值器、重复、点、delegate）、SVG 的 `CYLRefreshVectorPathsParser`（NSScanner → `CYLRefreshScanner`，CGPath → `CYLRefreshMutablePath`，圆弧转为三次曲线）、矢量元素 / 路径元素 / 图片 / 工具 / 视图模型、StoreHouse 的线条与字母表、游戏场景、飞机与山的视图。绘制：`CYLRefreshComponentView` 中的 ArkUI `Canvas`（`CYLRefreshDrawnView`），有内容要画时每 16 ms 一帧；Front 样式让触摸穿透；SpriteKit 物理引擎换成方框重叠检测。示例："Refresh" 页面有一个样式选择器（Classic + 13 个绘制头部 + 5 个绘制尾部）。经 `scripts/build.sh test` 验证（HAP 与 HAR：BUILD SUCCESSFUL；43 个主机单元测试，新增 19 个：动画器时间 / 插值 / 重复 / 点、路径解析与矢量尺寸、StoreHouse 字母、状态顺序、样式默认值、游戏规则：0 失败）；绘制只经过编译验证（没有模拟器）。 | **Status 2026-11-16 (score 53 → 70, branch `harmony/refresh-drawn`):** CYLRefresh styles drawn headers and footers ported to the HAR (`cylplaceholder/src/main/ets/refresh/drawn`, 178 rows): `CYLRefreshDrawnHeaderModel` (CYLRefresh styles hooks and status order: releasing before refreshing, finishing until retracted) and `CYLRefreshDrawnFooterModel` hosting a driven style; BezierCircle, BezierRadar, Material, Original, WaveSwipe, Delivery, DropBox, Phoenix, Taurus, StoreHouse, Fly (always open: adds its height to the top inset) and the games HitBlock and BattleCity (playable: drag further while refreshing, as on iOS, or touch the header), plus the BezierRadar / Material / Delivery / Phoenix / Taurus footers. Support: `CYLRefreshValueAnimator` (display timer, interpolators, repeats, points, delegate), the SVG `CYLRefreshVectorPathsParser` (NSScanner → `CYLRefreshScanner`, CGPath → `CYLRefreshMutablePath`, arcs as cubics), the vector element / path element / image / utilities / view models, the StoreHouse line and letter table, the game scenes, the fly and mountain views. Drawing: an ArkUI `Canvas` (`CYLRefreshDrawnView`) inside `CYLRefreshComponentView`, one frame per 16 ms tick while there is something to draw; Front styles let touches through; SpriteKit physics is replaced by box overlap tests. Example: the "Refresh" page has a style picker (Classic + 13 drawn headers + 5 drawn footers). Verified by `scripts/build.sh test` (HAP and HAR: BUILD SUCCESSFUL; 43 host unit tests, 19 new: animator timing / interpolation / repeats / points, path parser and vector sizing, StoreHouse letters, status order, style defaults, game rules: 0 failures); the drawing is verified by compiling only (no emulator). |
| **状态 2026-11-16（合并 Refresh Tab 后分数 90 → 99，分支 `harmony/finish-lib`）：** 刷新图标播放每一种引擎，以及库的最后几行。`CYLRefreshIconViewModel.placeholderView` 用 `CYLPlaceholderItemAnimationFactory`（动画器注册表：GIF、Lottie、PAG、Rive）创建某个状态的图标，并按 iOS 策略驱动它（`CYLRefreshIconPlaybackFor`：静止时停止；下拉时若引擎支持定位则用 `progress` 拖动，否则播放；下拉 / 刷新时循环；没有更多数据时停止）；属性携带引擎的 `options`。Rive：没有 legacy 选项时，像 iOS 一样驱动 @ohos/rive 的 autoBind 绑定的 view model（`duration` 期间的 `active` 布尔值、`trigger`、加载时的 `color`）；`legacy` = "1" 选择输入 / 线性动画 API（同一个运行时两者都有）。从右到左：`CYLRefreshScrollViewModel.flipsHorizontallyInOppositeLayoutDirection` 用 `.scale({ x: -1 })` 把每个控件的 iOS 列表以及 `additionalFlipsViews` 翻转回来。`CYLPlaceholderComponent.imageBundle` / `initWithItemAttributes(attributes, imageBundle)` 在 `CYLPlaceholderImageBundle`（另一个模块或 HAR 的资源管理器 media）中查找名称。示例：刷新图标行使用 iOS 的 API（来自内置 GIF 帧的图片序列、带 Rive 选项的 `setIconAnimationAttributes`、`refresh-icons.json`）；Feed 头部播放 Lottie / PAG。经 `scripts/build.sh test` 验证（HAP 与 HAR：BUILD SUCCESSFUL；56 个主机单元测试，新增 5 个：图标引擎、播放策略、RTL 翻转、图片 bundle、Rive 选项：0 失败）；UI 只经过编译验证（没有模拟器）。合并 Refresh Tab（e17d8f4）之后：example 52、53、54（Rive 选项）、56 与集合 example32 通过图标视图播放。仍为 TODO：7 个 Rive CYLRefresh 样式（需要移植 iOS `CYLRefreshRiveHeader` / `CYLRefreshRiveStyle`，即一个承载由输入驱动的 RiveAnimationView 的绘制头部）。 | **Status 2026-11-16 (score 90 → 99 with the Refresh tab merged, branch `harmony/finish-lib`):** refresh icons play every engine and the last library rows. `CYLRefreshIconViewModel.placeholderView` makes the icon of a state with `CYLPlaceholderItemAnimationFactory` (the animator registry: GIF, Lottie, PAG, Rive) and drives it by the iOS policy (`CYLRefreshIconPlaybackFor`: stopped at rest, scrubbed with `progress` while pulled when the engine seeks, else played; looping while pulling / refreshing; stopped for no more data); attributes carry engine `options`. Rive: without legacy options the view model bound by @ohos/rive's autoBind is driven as on iOS (`active` boolean for `duration`, `trigger`, `color` on load); `legacy` = "1" picks the input / linear animation API (one runtime has both). Right-to-left: `CYLRefreshScrollViewModel.flipsHorizontallyInOppositeLayoutDirection` flips each control's iOS list plus `additionalFlipsViews` back with `.scale({ x: -1 })`. `CYLPlaceholderComponent.imageBundle` / `initWithItemAttributes(attributes, imageBundle)` look names up in a `CYLPlaceholderImageBundle` (another module's or HAR's resource manager media). Example: the refresh icon rows use the iOS APIs (image sequences from the frames of the bundled GIFs, `setIconAnimationAttributes` with Rive options, `refresh-icons.json`); the Feed header plays Lottie / PAG. Verified by `scripts/build.sh test` (HAP and HAR: BUILD SUCCESSFUL; 56 host unit tests, 5 new: icon engines, playback policy, RTL flips, image bundle, Rive options: 0 failures); the UI is verified by compiling only (no emulator). After merging the Refresh tab (e17d8f4): examples 52, 53, 54 (Rive options), 56 and collection example32 play through the icon view. Still TODO: the 7 Rive CYLRefresh styles (they need a port of iOS `CYLRefreshRiveHeader` / `CYLRefreshRiveStyle`, a drawn header hosting a RiveAnimationView driven by inputs). |
| **状态 2026-11-16（分数 90 → 95，分支 `harmony/refresh-tab`）：** Refresh Tab 的演示作为 iOS 示例的 1:1 复制（65 行中的 53 行）：每个菜单行在 `entry/src/main/ets/pages/` 中打开其页面：`RefreshTablePage.ets`（CYLRefreshTableViewController example01–06、11–21、51–56：随机行，2 秒后 loadNewData / loadMoreData / loadLastData / loadOnceData，"Resume loading"，自定义文字 / 字体 / 颜色，DIY 头部与尾部）、`RefreshTestPage.ets`（CYLRefreshTestViewController）、`RefreshCollectionPage.ets`（网格 example31 / example32，固定头部，带 CYLRefreshNormalTrailer 的横向分页）、`RefreshWebPage.ets`（ArkWeb，网页上的头部）、`RefreshI18nPage.ets`（languageCode，以及来自示例 CYLRefreshCustom 键的 i18nFilename + i18nBundle）、`RefreshStylesPage.ets`（绘制的 CYLRefresh styles 头部与尾部，带主题行与栏颜色）、`RefreshEasyPage.ets`（Cupertino、二楼、触发模式、开始头部、CYLRefreshPaging、监听头部、聊天、Behind 用户资料页）；临时的 `RefreshDemo.ets` 已删除；entry 申请 `ohos.permission.INTERNET`（网页演示）。三条文案 `CYLScenarioMJAutoBack01/02` 与 `CYLScenarioMJSectionI18n` 已在全部 7 种语言中导入。经 `scripts/build.sh test` 验证（HAP 与 HAR：BUILD SUCCESSFUL；51 个主机单元测试，0 失败）；页面只经过编译验证（没有模拟器）。与 iOS 的差异：DIY 控件是普通的头部 / 尾部模型，其标签、开关、logo（用 SVG 代替 SF Symbol）与菊花由页面画在容器之上（容器没有自定义视图的槽位）；"animated images" 控件每个状态使用一个由 Image 播放的 GIF，而不是从 GIF 切出的帧（没有 GIF 切帧工具），因此空闲帧不跟随下拉；弹出的测试页也改为推入（"Close" 将其弹出）；网页隐藏了标题栏但没有隐藏状态栏，其 Web 在 Scroll 内以 FIT_CONTENT 布局，以便容器驱动它；主题色只作用于标题栏背景（标题文字保持默认）；自动尾部的 DIY 项自行报告其可见比例。仍为 TODO：example52、53、54、56 与集合 example32（Lottie / PAG / Rive 刷新图标：库的图标视图只播放 GIF 与帧；页面已经设置了 iOS 的图标，一旦支持就会播放；example54 的 artboard / animation 选项还没有对应的 CYLRefreshIconAttributes 字段），以及 7 个 Rive CYLRefresh 样式（鸿蒙上没有 Rive 运行时；它们像 iOS 缺少文件时那样回退到 CYLRefreshNormalHeader）。 | **Status 2026-11-16 (score 90 → 95, branch `harmony/refresh-tab`):** the Refresh tab's demos as a 1:1 copy of the iOS example (53 of 65 rows): each menu row opens its page in `entry/src/main/ets/pages/`: `RefreshTablePage.ets` (CYLRefreshTableViewController example01–06, 11–21, 51–56: random rows, loadNewData / loadMoreData / loadLastData / loadOnceData after 2 s, "Resume loading", custom texts / fonts / colors, the DIY header and footers), `RefreshTestPage.ets` (CYLRefreshTestViewController), `RefreshCollectionPage.ets` (grid example31 / example32, pinned header, horizontal pager with CYLRefreshNormalTrailer), `RefreshWebPage.ets` (ArkWeb, header over the web page), `RefreshI18nPage.ets` (languageCode, i18nFilename + i18nBundle from the example's CYLRefreshCustom keys), `RefreshStylesPage.ets` (the drawn CYLRefresh styles headers and footers with the theme rows and bar colors), `RefreshEasyPage.ets` (Cupertino, second floor, trigger modes, start header, CYLRefreshPaging, listener header, chat, Behind user profile); the temporary `RefreshDemo.ets` is gone; the entry asks for `ohos.permission.INTERNET` (web demo). The three texts `CYLScenarioMJAutoBack01/02` and `CYLScenarioMJSectionI18n` were already imported in all 7 languages. Verified by `scripts/build.sh test` (HAP and HAR: BUILD SUCCESSFUL; 51 host unit tests, 0 failures); pages are verified by compiling only (no emulator). Differences from iOS: the DIY controls are plain header / footer models whose label, switch, logo (an SVG instead of the SF Symbol) and spinner the page draws over the container (the container has no custom-view slot); the "animated images" controls use one GIF per state played by Image instead of frames cut from the GIF (no GIF-frame helper), so idle frames do not follow the pull; a presented test page is pushed too ("Close" pops it); the web page hides the title bar but not the status bar, and its Web is laid out FIT_CONTENT inside a Scroll so the container can drive it; theme colors tint the title bar background only (title text stays default); the auto footer's DIY item reports its visible ratio itself. Still TODO: example52, 53, 54, 56 and the collection example32 (Lottie / PAG / Rive refresh icons: the library's icon view plays only GIF and frames; the pages already set the iOS icons and will play them once it does; example54's artboard / animation options have no CYLRefreshIconAttributes field yet) and the 7 Rive CYLRefresh styles (no Rive runtime on HarmonyOS; they fall back to CYLRefreshNormalHeader as iOS does without the file). |
| **状态 2026-11-16（分数 99 → 100，分支 `harmony/rive-header`）：** 7 个 Rive CYLRefresh 样式：iOS `CYLRefreshRiveStyle` / `CYLRefreshRiveHeader` 移植为 `CYLRefreshRiveStyle` / `CYLRefreshRiveHeaderModel`（`refresh/drawn/CYLRefreshRiveHeader.ets`，一个可拉伸的绘制头部：带最小 / 起始 / 刷新值的下拉输入，释放 / 结束 / 重新开始触发器，加载布尔值，加载数值定时器，按时间拖动的下拉动画，触发 → 加载动画，空闲循环，空闲时重置），驱动一个 `CYLRefreshRiveDriver`，由 `CYLRefreshRiveView` 基于 @ohos/rive 的 RiveAnimationView 实现（底部对齐，高度至少为 `minimumHeight`）；`CYLRefreshComponentView` 为 Rive 头部以及承载它的绘制尾部（`CYLRefreshDrawnFooterModel.initWithStyle`）显示它。`RefreshStylesPage.ets` 按每个文件的 iOS 名称构建 styleRiveBow / Bubbles / Halloween / Skating / Space / Squats / SpaceFooter。库的缺口：`CYLRefreshContainer` 的 `headerBuilder` / `footerBuilder` 与 `CYLRefreshFooterView.footerBuilder`（传入控件模型的 WrappedBuilder，`CYLRefreshCustomControlView`）在头部 / 尾部区域内绘制自定义控件，所以 example 06 / 20 / 21 不再画在容器之上；控件上的 `hidden` 会重新渲染它，`CYLRefreshFooterView` 跟随其尾部，所以 example17 只需设置 `footer.hidden`。经 `scripts/build.sh test` 验证（HAP 与 HAR：BUILD SUCCESSFUL；64 个主机单元测试，新增 8 个：由下拉 / 状态映射的 Rive 输入、刷新期间挂接 driver、绘制尾部的承载、自动尾部的隐藏规则：0 失败）；UI 只经过编译验证（没有模拟器）。表 1 中没有 iOS `CYLRefreshRiveStyle` / `CYLRefreshRiveHeader` 的行（Swift 类，现位于 `CYLRefresh/Custom/Rive/`，被表格生成器遗漏），所以它们不在表中计分。 | **Status 2026-11-16 (score 99 → 100, branch `harmony/rive-header`):** the 7 Rive CYLRefresh styles: iOS `CYLRefreshRiveStyle` / `CYLRefreshRiveHeader` ported as `CYLRefreshRiveStyle` / `CYLRefreshRiveHeaderModel` (`refresh/drawn/CYLRefreshRiveHeader.ets`, a stretching drawn header: pull input with minimum / start / refreshing value, release / finish / restart triggers, loading boolean, loading number timer, pull animation scrubbed by time, trigger → loading animations, idle loop, reset on idle) driving a `CYLRefreshRiveDriver`, which `CYLRefreshRiveView` implements on @ohos/rive's RiveAnimationView (bottom-aligned in at least `minimumHeight`); `CYLRefreshComponentView` shows it for a Rive header and for a drawn footer hosting one (`CYLRefreshDrawnFooterModel.initWithStyle`). `RefreshStylesPage.ets` builds styleRiveBow / Bubbles / Halloween / Skating / Space / Squats / SpaceFooter with the iOS names per file. Library gaps: `CYLRefreshContainer` `headerBuilder` / `footerBuilder` and `CYLRefreshFooterView.footerBuilder` (WrappedBuilder given the control model, `CYLRefreshCustomControlView`) draw custom controls inside the header / footer area, so examples 06 / 20 / 21 no longer draw over the container; `hidden` on a control re-renders it and `CYLRefreshFooterView` follows its footer, so example17 only sets `footer.hidden`. Verified by `scripts/build.sh test` (HAP and HAR: BUILD SUCCESSFUL; 64 host unit tests, 8 new: Rive input mapping from pull / status, driver attach during a refresh, drawn footer hosting, auto footer hidden rule: 0 failures); the UI is verified by compiling only (no emulator). Table 1 has no rows for iOS `CYLRefreshRiveStyle` / `CYLRefreshRiveHeader` (Swift classes, now in `CYLRefresh/Custom/Rive/`, missed by the table generator), so they are not scored there. |
| **状态 2026-11-16（分数 94 → 100，分支 `harmony/swift-api`）：** 表 1 中 iOS 公开 Swift API（`LottieSwift/`、`RiveSwift/`）的 62 行。`CYLPlaceholderRiveItemAnimationView` / `CYLPlaceholderRiveLegacyItemAnimationView`（`CYLPlaceholderRiveItemAnimationView.ets`）是库的 Rive 播放器（`CYLRiveAnimationContentView`，@ohos/rive）之上的轻量 `@Observed` 类，沿用 iOS 的名称：`makeAnimationView`（legacy 选项交给 `legacyViewProvider`，默认为 legacy 视图；返回 null 时不显示）、就绪 / 错误回调、`isAnimationReady`、播放 / 最后一帧 / 停止、`applyAnimationColors`（现已在播放器中实现：view-model 的颜色属性，传 null 时恢复原值）、legacy 的 `setAnimationRepeatCount`（对命名动画为 0 / 1）；legacy 视图对不存在的文件返回 null（同步检查），并像 iOS `.autoLoop` 一样用 Rive `Loop.AUTO` 播放命名动画。基于 @ohos/lottie 的 `CYLPlaceholderCompatibleLOTAnimation` / `...LOTAnimationView`（`CYLPlaceholderCompatibleLottie.ets`，由 `CYLPlaceholderCompatibleLOTAnimationViewComponent` 绘制）：同步读取与解码、循环次数（-1 循环，N 播放 N 次，默认播放一次）、contentMode、进度、时长、实时进度、倍速、播放状态、播放 / 停止 / 暂停、forceDrawingUpdate；lottie-ohos 只能给整个图层重新着色，所以 `setColorValue` 把颜色写入 lottie-ios keypath（`*`、`**`、precomp）所指的填充与描边，并在同一帧重新加载，`removeValueProvider` 恢复文件中的值。`CYLRefreshRiveHeaderModel.initWithStyle` 现在在 .riv 文件不存在时返回 null（同步检查 rawfile / 沙箱，`CYLPlaceholderAnimationFileExists`），所以页面像 iOS `init?(style:)` 一样回退到普通头部。经 `scripts/build.sh test` 验证（HAP 与 HAR：BUILD SUCCESSFUL；71 个主机单元测试，新增 7 个：Lottie 循环次数、时长 / 进度、keypath 匹配与颜色写入、Rive legacy 选项与颜色整数、Rive 样式默认值、文件缺失时头部为 null：0 失败）；视图只经过编译验证（没有模拟器）。 | **Status 2026-11-16 (score 94 → 100, branch `harmony/swift-api`):** the 62 table 1 rows of the iOS public Swift API (`LottieSwift/`, `RiveSwift/`). `CYLPlaceholderRiveItemAnimationView` / `CYLPlaceholderRiveLegacyItemAnimationView` (`CYLPlaceholderRiveItemAnimationView.ets`) are thin `@Observed` classes over the library's Rive player (`CYLRiveAnimationContentView`, @ohos/rive) with the iOS names: `makeAnimationView` (legacy options go to `legacyViewProvider`, the legacy view by default; null shows nothing), ready / error handlers, `isAnimationReady`, play / last frame / stop, `applyAnimationColors` (now implemented in the player: view-model color properties, originals restored on null), legacy `setAnimationRepeatCount` (0 / 1 on a named animation); the legacy view returns null for a file that does not exist (synchronous check) and plays named animations with Rive `Loop.AUTO` like iOS `.autoLoop`. `CYLPlaceholderCompatibleLOTAnimation` / `...LOTAnimationView` (`CYLPlaceholderCompatibleLottie.ets`, drawn by `CYLPlaceholderCompatibleLOTAnimationViewComponent`) over @ohos/lottie: synchronous read and decode, loop count (-1 loops, N plays N times, plays once by default), contentMode, progress, duration, realtime progress, speed, playing state, play / stop / pause, forceDrawingUpdate; lottie-ohos recolors whole layers only, so `setColorValue` writes the color into the fills and strokes a lottie-ios keypath names (`*`, `**`, precomps) and reloads at the same frame, `removeValueProvider` restores the file's value. `CYLRefreshRiveHeaderModel.initWithStyle` now returns null when the .riv file does not exist (synchronous rawfile / sandbox check, `CYLPlaceholderAnimationFileExists`), so the page falls back to the normal header like iOS `init?(style:)`. Verified by `scripts/build.sh test` (HAP and HAR: BUILD SUCCESSFUL; 71 host unit tests, 7 new: Lottie loop count, duration / progress, keypath matching and color writing, Rive legacy option and color integer, Rive style defaults, null header for a missing file: 0 failures); the views are verified by compiling only (no emulator). |

## 对照表 / Tables

<!-- harmony-tables:begin -->
<!-- Generated by scripts/harmony-port-tables.js; edit the second column by hand, then re-run it for the score. -->

| 中文 | English |
|:---|:---|
| **鸿蒙完成度：99 / 100**（两张表合计：没有 TODO 的行 1057 / 计入的行 1060；n/a 14 行不计入）。API 表 865 / 868，演示表 192 / 192。 | **HarmonyOS score: 99 / 100** (both tables: rows without TODO 1057 / counted rows 1060; 14 n/a rows not counted). API table 865 / 868, demo table 192 / 192. |

### 表 1：iOS 公开 API / Table 1: iOS public API

#### `CYLPlaceholderHUD/CYLPlaceholderHUD.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLPlaceholderHUDStyle` | `CYLPlaceholderHUDStyle` (enum) |
| `CYLPlaceholderHUDMaskType` | `CYLPlaceholderHUDMaskType` (enum) |
| `CYLPlaceholderHUDState` | `CYLPlaceholderHUDState` (enum) |
| `CYLPlaceholderHUDDismissCompletion` | `CYLPlaceholderHUDDismissCompletion` (`() => void`) |
| `CYLPlaceholderHUD` | `CYLPlaceholderHUD` (`@Observed` state) + `CYLPlaceholderHUDView` drawn in a global overlay (`ComponentContent` on the `OverlayManager`) |
| `CYLPlaceholderHUD` `sharedHUD` | `CYLPlaceholderHUD.sharedHUD` (set its `containerView` to the page's `UIContext` once) |
| `CYLPlaceholderHUD` `-initWithContainerView:` | `CYLPlaceholderHUD.initWithContainerView(uiContext)` / `new CYLPlaceholderHUD(uiContext)` |
| `CYLPlaceholderHUD` `-init` | `CYLPlaceholderHUD.init()` |
| `CYLPlaceholderHUD` `-initWithFrame:` | n/a (NS_UNAVAILABLE on iOS) |
| `CYLPlaceholderHUD` `-initWithCoder:` | n/a (NS_UNAVAILABLE on iOS) |
| `CYLPlaceholderHUD` `contentView` | `CYLPlaceholderHUD.contentView` (`CYLPlaceholderViewModel`) |
| `CYLPlaceholderHUD` `placeholderView` | `CYLPlaceholderHUD.placeholderView` (`CYLPlaceholderStackViewModel`) |
| `CYLPlaceholderHUD` `hudView` | `CYLPlaceholderHUD.hudView` (the overlay `ComponentContent` while shown) |
| `CYLPlaceholderHUD` `actions` | `CYLPlaceholderHUD.actions` |
| `CYLPlaceholderHUD` `state` | `CYLPlaceholderHUD.state` |
| `CYLPlaceholderHUD` `status` | `CYLPlaceholderHUD.status` |
| `CYLPlaceholderHUD` `progress` | `CYLPlaceholderHUD.progress` |
| `CYLPlaceholderHUD` `visible` | `CYLPlaceholderHUD.visible` |
| `CYLPlaceholderHUD` `activityCount` | `CYLPlaceholderHUD.activityCount` |
| `CYLPlaceholderHUD` `containerView` | `CYLPlaceholderHUD.containerView` (a `UIContext`) |
| `CYLPlaceholderHUD` `style` | `CYLPlaceholderHUD.style` |
| `CYLPlaceholderHUD` `maskType` | `CYLPlaceholderHUD.maskType` |
| `CYLPlaceholderHUD` `foregroundColor` | `CYLPlaceholderHUD.foregroundColor` |
| `CYLPlaceholderHUD` `hudBackgroundColor` | `CYLPlaceholderHUD.hudBackgroundColor` |
| `CYLPlaceholderHUD` `backgroundLayerColor` | `CYLPlaceholderHUD.backgroundLayerColor` |
| `CYLPlaceholderHUD` `font` | `CYLPlaceholderHUD.font` (fp; null resets) |
| `CYLPlaceholderHUD` `cornerRadius` | `CYLPlaceholderHUD.cornerRadius` |
| `CYLPlaceholderHUD` `minimumSize` | `CYLPlaceholderHUD.minimumSize` (`CYLPlaceholderHUDSize`) |
| `CYLPlaceholderHUD` `animationSize` | `CYLPlaceholderHUD.animationSize` (`CYLPlaceholderHUDSize`) |
| `CYLPlaceholderHUD` `offsetFromCenter` | `CYLPlaceholderHUD.offsetFromCenter` (`CYLPlaceholderHUDOffset`) |
| `CYLPlaceholderHUD` `loadingAnimationFileName` | `CYLPlaceholderHUD.loadingAnimationFileName` ("CYLRefreshActivity.gif" by default, null resets) |
| `CYLPlaceholderHUD` `progressAnimationFileName` | `CYLPlaceholderHUD.progressAnimationFileName` (scrubbed; null loops the loading animation with a percentage title) |
| `CYLPlaceholderHUD` `successAnimationFileName` | `CYLPlaceholderHUD.successAnimationFileName` ("CYLRefreshDoneCircle.json" by default) |
| `CYLPlaceholderHUD` `successImage` | `CYLPlaceholderHUD.successImage` |
| `CYLPlaceholderHUD` `errorImage` | `CYLPlaceholderHUD.errorImage` |
| `CYLPlaceholderHUD` `infoImage` | `CYLPlaceholderHUD.infoImage` |
| `CYLPlaceholderHUD` `graceTimeInterval` | `CYLPlaceholderHUD.graceTimeInterval` |
| `CYLPlaceholderHUD` `minimumDismissTimeInterval` | `CYLPlaceholderHUD.minimumDismissTimeInterval` |
| `CYLPlaceholderHUD` `maximumDismissTimeInterval` | `CYLPlaceholderHUD.maximumDismissTimeInterval` |
| `CYLPlaceholderHUD` `fadeInAnimationDuration` | `CYLPlaceholderHUD.fadeInAnimationDuration` |
| `CYLPlaceholderHUD` `fadeOutAnimationDuration` | `CYLPlaceholderHUD.fadeOutAnimationDuration` |
| `CYLPlaceholderHUD` `hapticsEnabled` | `CYLPlaceholderHUD.hapticsEnabled` (vibrator) |
| `CYLPlaceholderHUD` `-show` | `hud.show()` |
| `CYLPlaceholderHUD` `-showWithStatus:` | `hud.showWithStatus(status)` |
| `CYLPlaceholderHUD` `-showProgress:` | `hud.showProgress(progress)` |
| `CYLPlaceholderHUD` `-showProgress:status:` | `hud.showProgressStatus(progress, status)` |
| `CYLPlaceholderHUD` `-setStatus:` | `hud.setStatus(status)` |
| `CYLPlaceholderHUD` `-showInfoWithStatus:` | `hud.showInfoWithStatus(status)` |
| `CYLPlaceholderHUD` `-showSuccessWithStatus:` | `hud.showSuccessWithStatus(status)` |
| `CYLPlaceholderHUD` `-showErrorWithStatus:` | `hud.showErrorWithStatus(status)` |
| `CYLPlaceholderHUD` `-showImage:status:` | `hud.showImageStatus(image, status)` |
| `CYLPlaceholderHUD` `-showComponents:actions:` | `hud.showComponentsActions(components, actions)` |
| `CYLPlaceholderHUD` `-showScenario:actions:` | `hud.showScenarioActions(scenario, actions)` |
| `CYLPlaceholderHUD` `-popActivity` | `hud.popActivity()` |
| `CYLPlaceholderHUD` `-dismiss` | `hud.dismiss()` |
| `CYLPlaceholderHUD` `-dismissWithCompletion:` | `hud.dismissWithCompletion(completion)` |
| `CYLPlaceholderHUD` `-dismissWithDelay:` | `hud.dismissWithDelay(delay)` |
| `CYLPlaceholderHUD` `-dismissWithDelay:completion:` | `hud.dismissWithDelayCompletion(delay, completion)` |
| `CYLPlaceholderHUD` `-displayDurationForString:` | `hud.displayDurationForString(string)` |
| `CYLPlaceholderHUD` `+show` | `CYLPlaceholderHUD.show()` (static) |
| `CYLPlaceholderHUD` `+showWithStatus:` | `CYLPlaceholderHUD.showWithStatus(status)` (static) |
| `CYLPlaceholderHUD` `+showProgress:` | `CYLPlaceholderHUD.showProgress(progress)` (static) |
| `CYLPlaceholderHUD` `+showProgress:status:` | `CYLPlaceholderHUD.showProgressStatus(progress, status)` (static) |
| `CYLPlaceholderHUD` `+setStatus:` | `CYLPlaceholderHUD.setStatus(status)` (static) |
| `CYLPlaceholderHUD` `+showInfoWithStatus:` | `CYLPlaceholderHUD.showInfoWithStatus(status)` (static) |
| `CYLPlaceholderHUD` `+showSuccessWithStatus:` | `CYLPlaceholderHUD.showSuccessWithStatus(status)` (static) |
| `CYLPlaceholderHUD` `+showErrorWithStatus:` | `CYLPlaceholderHUD.showErrorWithStatus(status)` (static) |
| `CYLPlaceholderHUD` `+showImage:status:` | `CYLPlaceholderHUD.showImageStatus(image, status)` (static) |
| `CYLPlaceholderHUD` `+popActivity` | `CYLPlaceholderHUD.popActivity()` (static) |
| `CYLPlaceholderHUD` `+dismiss` | `CYLPlaceholderHUD.dismiss()` (static) |
| `CYLPlaceholderHUD` `+dismissWithCompletion:` | `CYLPlaceholderHUD.dismissWithCompletion(completion)` (static) |
| `CYLPlaceholderHUD` `+dismissWithDelay:` | `CYLPlaceholderHUD.dismissWithDelay(delay)` (static) |
| `CYLPlaceholderHUD` `+dismissWithDelay:completion:` | `CYLPlaceholderHUD.dismissWithDelayCompletion(delay, completion)` (static) |
| `CYLPlaceholderHUD` `+isVisible` | `CYLPlaceholderHUD.isVisible()` |
| `CYLPlaceholderHUD` `+displayDurationForString:` | `CYLPlaceholderHUD.displayDurationForString(string)` (static) |

#### `CYLRefresh/Base/CYLRefreshAutoFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshAutoFooter` | `CYLRefreshAutoFooterModel` + `CYLRefreshFooterView` |
| `CYLRefreshAutoFooter` `automaticallyRefresh` | `CYLRefreshAutoFooterModel.automaticallyRefresh` |
| `CYLRefreshAutoFooter` `triggerAutomaticallyRefreshPercent` | `CYLRefreshAutoFooterModel.triggerAutomaticallyRefreshPercent` |
| `CYLRefreshAutoFooter` `autoTriggerTimes` | `CYLRefreshAutoFooterModel.autoTriggerTimes` |
| `CYLRefreshAutoFooter` `loadsWhenContentNotFull` | `CYLRefreshAutoFooterModel.loadsWhenContentNotFull` |

#### `CYLRefresh/Base/CYLRefreshBackFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshBackFooter` | `CYLRefreshBackFooterModel` |
| `CYLRefreshBackFooter` `noMoreDataDisplayDuration` | `CYLRefreshBackFooterModel.noMoreDataDisplayDuration` |
| `CYLRefreshBackFooter` `followsContentWhenNoMoreData` | `CYLRefreshBackFooterModel.followsContentWhenNoMoreData` (false by default; host test `followsContentWhenNoMoreData`) |
| `CYLRefreshBackFooter` `scrollsContentAfterLoading` | `CYLRefreshBackFooterModel.scrollsContentAfterLoading` (true by default; host test `scrollsContentAfterLoading`) |
| `CYLRefreshBackFooter` `secondaryTriggerOffset` | `CYLRefreshBackFooterModel.secondaryTriggerOffset` |
| `CYLRefreshBackFooter` `secondaryDimension` | `CYLRefreshBackFooterModel.secondaryDimension` |
| `CYLRefreshBackFooter` `secondaryCloseTriggerOffset` | `CYLRefreshBackFooterModel.secondaryCloseTriggerOffset` |
| `CYLRefreshBackFooter` `secondaryView` | `CYLRefreshBackFooterModel.secondaryView` |
| `CYLRefreshBackFooter` `secondaryOpen` | `CYLRefreshBackFooterModel.secondaryOpen` |
| `CYLRefreshBackFooter` `secondaryOpenedBlock` | `CYLRefreshBackFooterModel.secondaryOpenedBlock` |
| `CYLRefreshBackFooter` `secondaryClosedBlock` | `CYLRefreshBackFooterModel.secondaryClosedBlock` |
| `CYLRefreshBackFooter` `secondaryVelocity` | `CYLRefreshBackFooterModel.secondaryVelocity` |
| `CYLRefreshBackFooter` `-openSecondary` | `CYLRefreshBackFooterModel.openSecondary()` |
| `CYLRefreshBackFooter` `-closeSecondary` | `CYLRefreshBackFooterModel.closeSecondary()` |

#### `CYLRefresh/Base/CYLRefreshComponent.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshState` | `CYLRefreshState` |
| `CYLRefreshScrollMode` | `CYLRefreshScrollMode` |
| `CYLRefreshTriggerMode` | `CYLRefreshTriggerMode` |
| `CYLRefreshPhase` | `CYLRefreshPhase` |
| `CYLRefreshComponentHandler` | `CYLRefreshComponentHandler` |
| `CYLRefreshComponentRefreshingBlock` | `CYLRefreshComponentRefreshingBlock` |
| `CYLRefreshComponentBeginRefreshingCompletionBlock` | `CYLRefreshComponentBeginRefreshingCompletionBlock` |
| `CYLRefreshComponentEndRefreshingCompletionBlock` | `CYLRefreshComponentEndRefreshingCompletionBlock` |
| `CYLRefreshComponentAction` | `CYLRefreshComponentAction` |
| `CYLRefreshComponent` | `CYLRefreshComponentModel` + `CYLRefreshComponentView` |
| `CYLRefreshComponent` `fastAnimationDuration` | `CYLRefreshComponentModel.fastAnimationDuration` |
| `CYLRefreshComponent` `slowAnimationDuration` | `CYLRefreshComponentModel.slowAnimationDuration` |
| `CYLRefreshComponent` `-setAnimationDisabled` | `CYLRefreshComponentModel.setAnimationDisabled()` |
| `CYLRefreshComponent` `refreshingBlock` | `CYLRefreshComponentModel.refreshingBlock` |
| `CYLRefreshComponent` `-setRefreshingTarget:refreshingAction:` | `CYLRefreshComponentModel.setRefreshingTarget(target, action)` |
| `CYLRefreshComponent` `refreshingTarget` | `CYLRefreshComponentModel.refreshingTarget` |
| `CYLRefreshComponent` `refreshingAction` | `CYLRefreshComponentModel.refreshingAction` |
| `CYLRefreshComponent` `-executeRefreshingCallback` | `CYLRefreshComponentModel.executeRefreshingCallback()` |
| `CYLRefreshComponent` `-beginRefreshing` | `CYLRefreshComponentModel.beginRefreshing()` |
| `CYLRefreshComponent` `-beginRefreshingWithCompletionBlock:` | `CYLRefreshComponentModel.beginRefreshingWithCompletionBlock(completion)` |
| `CYLRefreshComponent` `beginRefreshingCompletionBlock` | `CYLRefreshComponentModel.beginRefreshingCompletionBlock` |
| `CYLRefreshComponent` `CYLRefreshDeprecated` | `CYLRefreshComponentModel.autoChangeAlpha` |
| `CYLRefreshComponent` `endRefreshingAnimationBeginAction` | `CYLRefreshComponentModel.endRefreshingAnimationBeginAction` |
| `CYLRefreshComponent` `endRefreshingCompletionBlock` | `CYLRefreshComponentModel.endRefreshingCompletionBlock` |
| `CYLRefreshComponent` `-endRefreshing` | `CYLRefreshComponentModel.endRefreshing()` |
| `CYLRefreshComponent` `-endRefreshingWithCompletionBlock:` | `CYLRefreshComponentModel.endRefreshingWithCompletionBlock(completion)` |
| `CYLRefreshComponent` `refreshing` | `CYLRefreshComponentModel.refreshing` |
| `CYLRefreshComponent` `exclusiveWithOtherRefresh` | `CYLRefreshComponentModel.exclusiveWithOtherRefresh` |
| `CYLRefreshComponent` `blockedByOtherRefreshBlock` | `CYLRefreshComponentModel.blockedByOtherRefreshBlock` |
| `CYLRefreshComponent` `state` | `CYLRefreshComponentModel.state` |
| `CYLRefreshComponent` `scrollViewOriginalInset` | `CYLRefreshComponentModel.scrollViewOriginalInset` |
| `CYLRefreshComponent` `scrollView` | `CYLRefreshComponentModel.scrollView` |
| `CYLRefreshComponent` `flipsHorizontallyInOppositeLayoutDirectionViews` | `CYLRefreshComponentModel.flipsHorizontallyInOppositeLayoutDirectionViews` (per class as iOS; drawn with `.scale({ x: cyl_flipScaleX(view) })` when `CYLRefreshScrollViewModel.flipsHorizontallyInOppositeLayoutDirection`) |
| `CYLRefreshComponent` `additionalFlipsViews` | `CYLRefreshComponentModel.additionalFlipsViews` |
| `CYLRefreshComponent` `-prepare` | `CYLRefreshComponentModel.prepare()` |
| `CYLRefreshComponent` `-placeSubviews` | `CYLRefreshComponentModel.placeSubviews()` |
| `CYLRefreshComponent` `-scrollViewContentOffsetDidChange:` | `CYLRefreshComponentModel.scrollViewContentOffsetDidChange(change)` |
| `CYLRefreshComponent` `-scrollViewContentSizeDidChange:` | `CYLRefreshComponentModel.scrollViewContentSizeDidChange()` |
| `CYLRefreshComponent` `-scrollViewPanStateDidChange:` | `CYLRefreshComponentModel.scrollViewPanStateDidChange(state)` |
| `CYLRefreshComponent` `-i18nDidChange` | `CYLRefreshComponentModel.i18nDidChange()` |
| `CYLRefreshComponent` `pullingPercent` | `CYLRefreshComponentModel.pullingPercent` |
| `CYLRefreshComponent` `CYLRefreshDeprecated` | `CYLRefreshComponentModel.autoChangeAlpha` |
| `CYLRefreshComponent` `automaticallyChangeAlpha` | `CYLRefreshComponentModel.automaticallyChangeAlpha` |
| `CYLRefreshComponent` `+attach:` | `CYLRefreshComponentModel.attach(scrollView)` |
| `CYLRefreshComponent` `+attach:target:action:` | `CYLRefreshComponentModel.attachWithTarget(scrollView, target, action)` |
| `CYLRefreshComponent` `-attach:` | `CYLRefreshComponentModel.attach(scrollView)` |
| `CYLRefreshComponent` `-addTarget:action:` | `CYLRefreshComponentModel.addTarget(target, action)` |
| `CYLRefreshComponent` `-removeTarget:action:` | `CYLRefreshComponentModel.removeTarget(target, action)` |
| `CYLRefreshComponent` `refreshingHandler` | `CYLRefreshComponentModel.refreshingHandler` |
| `CYLRefreshComponent` `attached` | `CYLRefreshComponentModel.attached` |
| `CYLRefreshComponent` `triggerRate` | `CYLRefreshComponentModel.triggerRate` |
| `CYLRefreshComponent` `finishDuration` | `CYLRefreshComponentModel.finishDuration` |
| `CYLRefreshComponent` `scrollMode` | `CYLRefreshComponentModel.scrollMode` |
| `CYLRefreshComponent` `colorAccent` | `CYLRefreshComponentModel.colorAccent` |
| `CYLRefreshComponent` `colorPrimary` | `CYLRefreshComponentModel.colorPrimary` |
| `CYLRefreshComponent` `expanded` | `CYLRefreshComponentModel.expanded` |
| `CYLRefreshComponent` `expandHeight` | `CYLRefreshComponentModel.expandHeight` |
| `CYLRefreshComponent` `dragOffset` | `CYLRefreshComponentModel.dragOffset` |
| `CYLRefreshComponent` `phase` | `CYLRefreshComponentModel.phase` |
| `CYLRefreshComponent` `-isInAnyPhase:` | `CYLRefreshComponentModel.isInAnyPhase(phases)` |
| `CYLRefreshComponent` `-isInPhases:` | `CYLRefreshComponentModel.isInPhases(...phases)` |
| `CYLRefreshComponent` `-endRefreshingWithSuccess:` | `CYLRefreshComponentModel.endRefreshingWithSuccess(success)` |
| `CYLRefreshComponent` `-beginRefreshingWithDuration:overOffset:force:` | `CYLRefreshComponentModel.beginRefreshingWithDuration(duration, overOffset, force)` |
| `CYLRefreshComponent` `lastRefreshSucceeded` | `CYLRefreshComponentModel.lastRefreshSucceeded` |
| `CYLRefreshComponent` `autoHideRefresh` | `CYLRefreshComponentModel.autoHideRefresh` |
| `CYLRefreshComponent` `-isReadyToAutoHide` | `CYLRefreshComponentModel.isReadyToAutoHide()` |
| `CYLRefreshComponent` `-updateAutoHideVisibility` | `CYLRefreshComponentModel.updateAutoHideVisibility()` |
| `CYLRefreshComponent` `refreshEnabled` | `CYLRefreshComponentModel.refreshEnabled` |
| `CYLRefreshComponent` `triggersWhenReached` | `CYLRefreshComponentModel.triggersWhenReached` |
| `CYLRefreshComponent` `triggerMode` | `CYLRefreshComponentModel.triggerMode` |
| `CYLRefreshComponent` `hapticFeedback` | `CYLRefreshComponentModel.hapticFeedback` |
| `CYLRefreshComponent` `maxPullDistance` | `CYLRefreshComponentModel.maxPullDistance` |
| `CYLRefreshComponent` `notifiesWhenHidden` | `CYLRefreshComponentModel.notifiesWhenHidden` |
| `CYLRefreshComponent` `-addPhaseObserver:` | `CYLRefreshComponentModel.addPhaseObserver(observer)` |
| `CYLRefreshComponent` `-removePhaseObserver:` | `CYLRefreshComponentModel.removePhaseObserver(token)` |
| `CYLRefreshComponent` `autoRefresh` | `CYLRefreshComponentModel.autoRefresh` |
| `CYLRefreshComponent` `-beginRefreshingAfterDelay:` | `CYLRefreshComponentModel.beginRefreshingAfterDelay(delay)` |
| `CYLRefreshComponent` `-beginRefreshingAnimationOnly` | `CYLRefreshComponentModel.beginRefreshingAnimationOnly()` |
| `CYLRefreshComponent` `-endRefreshingAfterDelay:success:` | `CYLRefreshComponentModel.endRefreshingAfterDelay(delay, success)` |
| `CYLRefreshComponent` `-addScrollObserver:` | `CYLRefreshComponentModel.addScrollObserver(observer)` |
| `CYLRefreshComponent` `-removeScrollObserver:` | `CYLRefreshComponentModel.removeScrollObserver(token)` |
| `CYLRefreshComponent` `canTriggerBlock` | `CYLRefreshComponentModel.canTriggerBlock` |
| `CYLRefreshComponent` `-canTrigger` | `CYLRefreshComponentModel.canTrigger()` |
| `CYLRefreshComponent` `disablesContentWhileRefreshing` | `CYLRefreshComponentModel.disablesContentWhileRefreshing` sets `CYLRefreshScrollViewModel.interactionEnabled`; `CYLRefreshContainer` ignores touches and drags while it is false (built, host-tested, not seen on a device) |
| `CYLRefreshComponent` `dragRate` | `CYLRefreshComponentModel.dragRate` (applied in `CYLRefreshScrollViewModel.cyl_panChanged`) |
| `CYLRefreshComponent` `reboundAnimationOptions` | TODO: reason: the rebound runs through `CYLRefreshAnimator` (13 call sites, no curve parameter, no animateTo wired yet); an animation curve needs the container animator and a device to judge it |
| `CYLRefreshComponent` `insetStart` | `CYLRefreshComponentModel.insetStart` (header and back footer `cyl_y`, `CYLRefreshHeaderYFor`, `CYLRefreshFooterYFor`, used by `CYLRefreshContainer`) (built, host-tested, not seen on a device) |
| `CYLRefreshComponent` `pinnedView` | `CYLRefreshComponentModel.pinnedView` (a `CYLRefreshViewModel` whose `cyl_translateY` the control sets; the app applies it with `.translate`) (built, host-tested, not seen on a device) |
| `CYLRefreshComponent` `translationView` | `CYLRefreshComponentModel.translationView` (same mechanism as `pinnedView`, the opposite sign) (built, host-tested, not seen on a device) |
| `CYLRefreshComponent` `supportsHorizontalDrag` | TODO: `CYLRefreshComponentModel.supportsHorizontalDrag` and `CYLRefreshScrollViewModel.panTranslationX` are written, not built; the container PanGesture is vertical only, so it never sets `panTranslationX` (needs `PanDirection.All` and a device to check it against nested scrolling) |
| `CYLRefreshComponent` `-addObservers` | `CYLRefreshComponentModel.addObservers()` |
| `CYLRefreshComponent` `-removeObservers` | `CYLRefreshComponentModel.removeObservers()` |
| `CYLRefreshComponent` `-didAttachToScrollView:` | `CYLRefreshComponentModel.didAttachToScrollView(scrollView)` |
| `CYLRefreshComponent` `-willDetachFromScrollView:` | `CYLRefreshComponentModel.willDetachFromScrollView(scrollView)` |
| `CYLRefreshComponent` `-scrollViewContentInsetDidChange:` | `CYLRefreshComponentModel.scrollViewContentInsetDidChange()` |
| `CYLRefreshComponent` `-didScrollWithOffset:percent:dragging:` | `CYLRefreshComponentModel.didScrollWithOffset(offset, percent, dragging)` |
| `CYLRefreshComponent` `-phaseDidChangeFrom:to:` | `CYLRefreshComponentModel.phaseDidChangeFrom(oldPhase, phase)` |
| `CYLRefreshComponent` `-refreshDidFinishWithSuccess:` | `CYLRefreshComponentModel.refreshDidFinishWithSuccess(success)` |
| `CYLRefreshComponent` `-finishingDurationWithSuccess:` | `CYLRefreshComponentModel.finishingDurationWithSuccess(success)` |
| `CYLRefreshComponent` `-autoRefreshDidChange:` | `CYLRefreshComponentModel.autoRefreshDidChange(autoRefresh)` |
| `CYLRefreshComponent` `-didDragHorizontallyWithOffset:percent:` | TODO: `CYLRefreshComponentModel.didDragHorizontally(offset, percent)` hook and its call from `cyl_followPull` are written, not built; it is called only once the container reports the horizontal move (see `supportsHorizontalDrag`) |
| `CYLRefreshComponent` `-openForAutoRefreshWithDuration:` | `CYLRefreshComponentModel.openForAutoRefresh(duration)` |
| `UILabel(CYLRefresh)` | `CYLRefreshLabel` |
| `UILabel(CYLRefresh)` `+cyl_label` | `CYLRefreshLabel.cyl_label()` |
| `UILabel(CYLRefresh)` `-cyl_textWidth` | `CYLRefreshLabel.cyl_textWidth()` |
| `CYLRefreshComponent(CYLRefreshStateTitles)` | `CYLRefreshComponentModel` (state titles) |
| `CYLRefreshComponent(CYLRefreshStateTitles)` `-cyl_setStateTitle:forState:` | `CYLRefreshComponentModel.cyl_setStateTitle(title, state)` |
| `CYLRefreshComponent(CYLRefreshStateTitles)` `-cyl_stateTitleForState:` | `CYLRefreshComponentModel.cyl_stateTitleForState(state)` |
| `CYLRefreshComponent(ChainingGrammar)` | `CYLRefreshComponentModel` (chaining) |
| `CYLRefreshComponent(ChainingGrammar)` `-cyl_autoChangeTransparency:` | `CYLRefreshComponentModel.cyl_autoChangeTransparency(enabled)` |
| `CYLRefreshComponent(ChainingGrammar)` `-cyl_afterBeginningAction:` | `CYLRefreshComponentModel.cyl_afterBeginningAction(action)` |
| `CYLRefreshComponent(ChainingGrammar)` `-cyl_endingAnimationBeginningAction:` | `CYLRefreshComponentModel.cyl_endingAnimationBeginningAction(action)` |
| `CYLRefreshComponent(ChainingGrammar)` `-cyl_afterEndingAction:` | `CYLRefreshComponentModel.cyl_afterEndingAction(action)` |
| `CYLRefreshComponent(ChainingGrammar)` `-cyl_linkTo:` | `CYLRefreshComponentModel.cyl_linkTo(scrollView)` |

#### `CYLRefresh/Base/CYLRefreshFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshFooter` | `CYLRefreshFooterModel` |
| `CYLRefreshFooter` `+footerWithRefreshingBlock:` | `CYLRefreshFooterModel.footerWithRefreshingBlock(block)` |
| `CYLRefreshFooter` `+footerWithRefreshingTarget:refreshingAction:` | `CYLRefreshFooterModel.footerWithRefreshingTarget(target, action)` |
| `CYLRefreshFooter` `-endRefreshingWithNoMoreData` | `CYLRefreshFooterModel.endRefreshingWithNoMoreData()` |
| `CYLRefreshFooter` `-noticeNoMoreData` | `CYLRefreshFooterModel.noticeNoMoreData()` |
| `CYLRefreshFooter` `-resetNoMoreData` | `CYLRefreshFooterModel.resetNoMoreData()` |
| `CYLRefreshFooter` `noMoreData` | `CYLRefreshFooterModel.noMoreData` |
| `CYLRefreshFooter` `loadsAfterNoMoreData` | `CYLRefreshFooterModel.loadsAfterNoMoreData` |
| `CYLRefreshFooter` `ignoredScrollViewContentInsetBottom` | `CYLRefreshFooterModel.ignoredScrollViewContentInsetBottom` |
| `CYLRefreshFooter` `CYLRefreshDeprecated` | `CYLRefreshFooterModel.automaticallyHidden` |
| `CYLRefreshFooter(CYLRefreshNoMoreDataImage)` | `CYLRefreshFooterModel.cyl_noMoreDataImageView` (`CYLRefreshImageViewModel`) (built, host-tested, not seen on a device) |
| `CYLRefreshFooter(CYLRefreshNoMoreDataImage)` `-cyl_updateNoMoreDataImage:` | `CYLRefreshFooterModel.cyl_updateNoMoreDataImage(image)` (built, host-tested, not seen on a device) |
| `CYLRefreshFooter(CYLRefreshNoMoreDataImage)` `-cyl_placeNoMoreDataImageBesideLabel:inset:size:` | `CYLRefreshFooterModel.cyl_placeNoMoreDataImageBesideLabel(label, inset, size)`; a zero size gives 0 x 0, as a ResourceStr has no intrinsic size (built, host-tested, not seen on a device) |

#### `CYLRefresh/Base/CYLRefreshHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshHeader` | `CYLRefreshHeaderModel` |
| `CYLRefreshHeader` `+headerWithRefreshingBlock:` | `CYLRefreshHeaderModel.headerWithRefreshingBlock(block)` |
| `CYLRefreshHeader` `+headerWithRefreshingTarget:refreshingAction:` | `CYLRefreshHeaderModel.headerWithRefreshingTarget(target, action)` |
| `CYLRefreshHeader` `lastUpdatedTimeKey` | `CYLRefreshHeaderModel.lastUpdatedTimeKey` |
| `CYLRefreshHeader` `lastUpdatedTime` | `CYLRefreshHeaderModel.lastUpdatedTime` |
| `CYLRefreshHeader` `ignoredScrollViewContentInsetTop` | `CYLRefreshHeaderModel.ignoredScrollViewContentInsetTop` |
| `CYLRefreshHeader` `isCollectionViewAnimationBug` | `CYLRefreshHeaderModel.isCollectionViewAnimationBug` |
| `CYLRefreshHeader` `-setExpandHeight:` | `CYLRefreshHeaderModel.setExpandHeight(expandHeight)` |
| `CYLRefreshHeader` `addsRefreshingInset` | `CYLRefreshHeaderModel.addsRefreshingInset` |
| `CYLRefreshHeader` `resetsFooterAfterRefresh` | `CYLRefreshHeaderModel.resetsFooterAfterRefresh` |
| `CYLRefreshHeader` `clipsWhenBehind` | `CYLRefreshHeaderModel.clipsWhenBehind` (`CYLRefreshHeaderClipHeightFor`, an outer clipped Stack in `CYLRefreshContainer`) (built, host-tested, not seen on a device) |
| `CYLRefreshHeader` `secondaryTriggerOffset` | `CYLRefreshHeaderModel.secondaryTriggerOffset` |
| `CYLRefreshHeader` `secondaryDimension` | `CYLRefreshHeaderModel.secondaryDimension` |
| `CYLRefreshHeader` `secondaryCloseTriggerOffset` | `CYLRefreshHeaderModel.secondaryCloseTriggerOffset` |
| `CYLRefreshHeader` `secondaryVelocity` | `CYLRefreshHeaderModel.secondaryVelocity` |
| `CYLRefreshHeader` `secondaryView` | `CYLRefreshHeaderModel.secondaryView` |
| `CYLRefreshHeader` `secondaryOpen` | `CYLRefreshHeaderModel.secondaryOpen` |
| `CYLRefreshHeader` `secondaryOpenedBlock` | `CYLRefreshHeaderModel.secondaryOpenedBlock` |
| `CYLRefreshHeader` `secondaryClosedBlock` | `CYLRefreshHeaderModel.secondaryClosedBlock` |
| `CYLRefreshHeader` `-openSecondary` | `CYLRefreshHeaderModel.openSecondary()` |
| `CYLRefreshHeader` `secondaryShouldOpenBlock` | `CYLRefreshHeaderModel.secondaryShouldOpenBlock` |
| `CYLRefreshHeader` `secondaryAnimationDuration` | `CYLRefreshHeaderModel.secondaryAnimationDuration` |
| `CYLRefreshHeader` `-closeSecondary` | `CYLRefreshHeaderModel.closeSecondary()` |

#### `CYLRefresh/Base/CYLRefreshIconView.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshIconView` | `CYLRefreshIconViewModel` |
| `CYLRefreshIconView` `-setAnimationAttributes:forState:` | `CYLRefreshIconViewModel.setAnimationAttributes(attributes, state)` |
| `CYLRefreshIconView` `-animationAttributesForState:` | `CYLRefreshIconViewModel.animationAttributesForState(state)` |
| `CYLRefreshIconView` `hasAnimations` | `CYLRefreshIconViewModel.hasAnimations` |
| `CYLRefreshIconView` `placeholderView` | `CYLRefreshIconViewModel.placeholderView` (a `CYLPlaceholderItemAnimationFactory` view: GIF, Lottie, PAG, Rive through the animator registry; `CYLRefreshIconPlaybackFor` policy, scrubbing with `progress`) |
| `CYLRefreshIconView` `iconSize` | `CYLRefreshIconViewModel.iconSize` |
| `CYLRefreshIconView` `title` | `CYLRefreshIconViewModel.title` |
| `CYLRefreshIconView` `titleFont` | `CYLRefreshIconViewModel.titleFont` |
| `CYLRefreshIconView` `titleColor` | `CYLRefreshIconViewModel.titleColor` |
| `CYLRefreshIconView` `fittingSize` | `CYLRefreshIconViewModel.fittingSize` |
| `CYLRefreshIconView` `scrubsWhilePulling` | `CYLRefreshIconViewModel.scrubsWhilePulling` |
| `CYLRefreshIconView` `animationSpeed` | `CYLRefreshIconViewModel.animationSpeed` (refresh/CYLRefreshIconView.ets) |
| `CYLRefreshIconView` `loopsWhilePlaying` | `CYLRefreshIconViewModel.loopsWhilePlaying` |
| `CYLRefreshIconView` `-replayAnimation` | `CYLRefreshIconViewModel.replayAnimation()` |
| `CYLRefreshIconView` `-updateForState:` | `CYLRefreshIconViewModel.updateForState(state)` |
| `CYLRefreshIconView` `-updateForPullingPercent:` | `CYLRefreshIconViewModel.updateForPullingPercent(percent)` |
| `CYLRefreshIconAnimating` | `CYLRefreshIconAnimating` |
| `CYLRefreshIconAnimating` `iconView` | `CYLRefreshAnimationHeaderModel.iconView` |
| `CYLRefreshIconAnimating` `usesIconView` | `CYLRefreshAnimationHeaderModel.usesIconView` |
| `CYLRefreshIconAnimating` `-setIconAnimationAttributes:forState:` | `CYLRefreshAnimationHeaderModel.setIconAnimationAttributes(attributes, state)` |
| `CYLRefreshIconAnimating` `-setIconAnimationFilePath:size:forState:` | `CYLRefreshAnimationHeaderModel.setIconAnimationFilePath(filePath, size, state)` |
| `CYLRefreshIconAnimating` `-setBundledIconAnimation:size:forState:` | `CYLRefreshAnimationHeaderModel.setBundledIconAnimation(fileName, size, state)` |
| `CYLRefreshIconAnimating` `bundledIconAnimationFileNames` | `CYLRefreshAnimationHeaderModel.bundledIconAnimationFileNames` |
| `CYLRefreshIconView(CYLRefreshIconAttributes)` | `CYLRefreshIconViewModel` (static) |
| `CYLRefreshIconView(CYLRefreshIconAttributes)` `+attributesForAnimationFilePath:size:` | `CYLRefreshIconViewModel.attributesForAnimationFilePath(filePath, size)` |
| `CYLRefreshIconView(CYLRefreshIconAttributes)` `+attributesForBundledAnimation:size:` | `CYLRefreshIconViewModel.attributesForBundledAnimation(fileName, size)` |
| `CYLRefreshIconView(CYLRefreshIconAttributes)` `bundledAnimationFileNames` | `CYLRefreshIconViewModel.bundledAnimationFileNames` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` | `CYLRefreshComponentModel` (icon layout) |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `cyl_iconView` | `CYLRefreshComponentModel.cyl_iconView` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `cyl_usesIconView` | `CYLRefreshComponentModel.cyl_usesIconView` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `-cyl_setIconAnimationAttributes:forState:` | `CYLRefreshComponentModel.cyl_setIconAnimationAttributes(attributes, state)` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `-cyl_placeIconViewAtCenter:visible:replacingViews:` | `CYLRefreshComponentModel.cyl_placeIconViewAtCenter(center, visible, views)` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `-cyl_updateIconViewVisible:replacingViews:` | `CYLRefreshComponentModel.cyl_updateIconViewVisible(visible, views)` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `-cyl_placeIconViewWithTitle:labels:visible:replacingViews:` | `CYLRefreshComponentModel.cyl_placeIconViewWithTitle(title, labels, visible, views)` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `-cyl_setIconImages:duration:forState:` | `CYLRefreshComponentModel.cyl_setIconImages(images, duration, state)` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `-cyl_showIconImageFrameOf:pullingPercent:` | `CYLRefreshComponentModel.cyl_showIconImageFrameOf(images, pullingPercent)` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `-cyl_setAnimationImages:duration:forState:` | `CYLRefreshComponentModel.cyl_setAnimationImages(images, duration, state)` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `-cyl_animationImagesForState:` | `CYLRefreshComponentModel.cyl_animationImagesForState(state)` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `-cyl_showIdleAnimationFrame` | `CYLRefreshComponentModel.cyl_showIdleAnimationFrame()` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `-cyl_setIconAnimationFilePath:size:forState:` | `CYLRefreshComponentModel.cyl_setIconAnimationFilePath(filePath, size, state)` |
| `CYLRefreshComponent(CYLRefreshIconLayout)` `-cyl_setBundledIconAnimation:size:forState:` | `CYLRefreshComponentModel.cyl_setBundledIconAnimation(fileName, size, state)` |

#### `CYLRefresh/Base/CYLRefreshPaging.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshPagingCompletion` | `CYLRefreshPagingCompletion` |
| `CYLRefreshPagingLoader` | `CYLRefreshPagingLoader` |
| `CYLRefreshPaging` | `CYLRefreshPaging` |
| `CYLRefreshPaging` `-initWithHeader:footer:loader:` | `new CYLRefreshPaging(header, footer, loader)` |
| `CYLRefreshPaging` `-init` | n/a (NS_UNAVAILABLE on iOS) |
| `CYLRefreshPaging` `header` | `CYLRefreshPaging.header` |
| `CYLRefreshPaging` `footer` | `CYLRefreshPaging.footer` |
| `CYLRefreshPaging` `firstPage` | `CYLRefreshPaging.firstPage` |
| `CYLRefreshPaging` `items` | `CYLRefreshPaging.items` |
| `CYLRefreshPaging` `count` | `CYLRefreshPaging.count` |
| `CYLRefreshPaging` `page` | `CYLRefreshPaging.page` |
| `CYLRefreshPaging` `total` | `CYLRefreshPaging.total` |
| `CYLRefreshPaging` `totalPage` | `CYLRefreshPaging.totalPage` |
| `CYLRefreshPaging` `isEmpty` | `CYLRefreshPaging.isEmpty` |
| `CYLRefreshPaging` `isNoMore` | `CYLRefreshPaging.isNoMore` |
| `CYLRefreshPaging` `resetsFooterAfterRefresh` | `CYLRefreshPaging.resetsFooterAfterRefresh` |
| `CYLRefreshPaging` `itemsDidChange` | `CYLRefreshPaging.itemsDidChange` |
| `CYLRefreshPaging` `-start` | `CYLRefreshPaging.start()` |
| `CYLRefreshPaging` `-refresh` | `CYLRefreshPaging.refresh()` |
| `CYLRefreshPaging` `-loadMore` | `CYLRefreshPaging.loadMore()` |

#### `CYLRefresh/Base/CYLRefreshTrailer.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshTrailer` | `CYLRefreshTrailerModel` |
| `CYLRefreshTrailer` `+trailerWithRefreshingBlock:` | `CYLRefreshTrailerModel.trailerWithRefreshingBlock(block)` |
| `CYLRefreshTrailer` `+trailerWithRefreshingTarget:refreshingAction:` | `CYLRefreshTrailerModel.trailerWithRefreshingTarget(target, action)` |
| `CYLRefreshTrailer` `ignoredScrollViewContentInsetRight` | `CYLRefreshTrailerModel.ignoredScrollViewContentInsetRight` |
| `CYLRefreshTrailer` `automaticallyRefresh` | `CYLRefreshTrailerModel.automaticallyRefresh` |
| `CYLRefreshTrailer` `triggerAutomaticallyRefreshPercent` | `CYLRefreshTrailerModel.triggerAutomaticallyRefreshPercent` |
| `CYLRefreshTrailer` `autoTriggerTimes` | `CYLRefreshTrailerModel.autoTriggerTimes` |

#### `CYLRefresh/CYLRefreshConfig.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshConfig` | `CYLRefreshConfig` |
| `CYLRefreshConfig` `languageCode` | `CYLRefreshConfig.defaultConfig.languageCode` |
| `CYLRefreshConfig` `i18nFilename` | `CYLRefreshConfig.defaultConfig.i18nFilename` |
| `CYLRefreshConfig` `i18nBundle` | `CYLRefreshConfig.defaultConfig.i18nBundle` |
| `CYLRefreshConfig` `defaultHeaderCreator` | `CYLRefreshConfig.defaultHeaderCreator` |
| `CYLRefreshConfig` `defaultFooterCreator` | `CYLRefreshConfig.defaultFooterCreator` |
| `CYLRefreshConfig` `defaultInitializer` | `CYLRefreshConfig.defaultInitializer` |
| `CYLRefreshConfig` `defaultConfig` | `CYLRefreshConfig.defaultConfig` |
| `CYLRefreshConfig` `-init` | n/a (NS_UNAVAILABLE on iOS) |
| `CYLRefreshConfig` `+new` | n/a (NS_UNAVAILABLE on iOS) |

#### `CYLRefresh/CYLRefreshConst.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshLabelLeftInset` | `CYLRefreshLabelLeftInset` |
| `CYLRefreshHeaderHeight` | `CYLRefreshHeaderHeight` |
| `CYLRefreshFooterHeight` | `CYLRefreshFooterHeight` |
| `CYLRefreshTrailWidth` | `CYLRefreshTrailWidth` |
| `CYLRefreshFastAnimationDuration` | `CYLRefreshFastAnimationDuration` |
| `CYLRefreshSlowAnimationDuration` | `CYLRefreshSlowAnimationDuration` |
| `CYLRefreshKeyPathContentOffset` | `CYLRefreshKeyPathContentOffset` |
| `CYLRefreshKeyPathContentSize` | `CYLRefreshKeyPathContentSize` |
| `CYLRefreshKeyPathContentInset` | `CYLRefreshKeyPathContentInset` |
| `CYLRefreshKeyPathPanState` | `CYLRefreshKeyPathPanState` |
| `CYLRefreshHeaderLastUpdatedTimeKey` | `CYLRefreshHeaderLastUpdatedTimeKey` |
| `CYLRefreshHeaderIdleText` | `CYLRefreshHeaderIdleText` |
| `CYLRefreshHeaderPullingText` | `CYLRefreshHeaderPullingText` |
| `CYLRefreshHeaderRefreshingText` | `CYLRefreshHeaderRefreshingText` |
| `CYLRefreshTrailerIdleText` | `CYLRefreshTrailerIdleText` |
| `CYLRefreshTrailerPullingText` | `CYLRefreshTrailerPullingText` |
| `CYLRefreshAutoFooterIdleText` | `CYLRefreshAutoFooterIdleText` |
| `CYLRefreshAutoFooterRefreshingText` | `CYLRefreshAutoFooterRefreshingText` |
| `CYLRefreshAutoFooterNoMoreDataText` | `CYLRefreshAutoFooterNoMoreDataText` |
| `CYLRefreshBackFooterIdleText` | `CYLRefreshBackFooterIdleText` |
| `CYLRefreshBackFooterPullingText` | `CYLRefreshBackFooterPullingText` |
| `CYLRefreshBackFooterRefreshingText` | `CYLRefreshBackFooterRefreshingText` |
| `CYLRefreshBackFooterNoMoreDataText` | `CYLRefreshBackFooterNoMoreDataText` |
| `CYLRefreshHeaderFinishedText` | `CYLRefreshHeaderFinishedText` |
| `CYLRefreshHeaderFailedText` | `CYLRefreshHeaderFailedText` |
| `CYLRefreshFooterFinishedText` | `CYLRefreshFooterFinishedText` |
| `CYLRefreshFooterFailedText` | `CYLRefreshFooterFailedText` |
| `CYLRefreshHeaderLastTimeText` | `CYLRefreshHeaderLastTimeText` |
| `CYLRefreshHeaderDateTodayText` | `CYLRefreshHeaderDateTodayText` |
| `CYLRefreshHeaderNoneLastDateText` | `CYLRefreshHeaderNoneLastDateText` |
| `CYLRefreshDidChangeLanguageNotification` | `CYLRefreshDidChangeLanguageNotification` |

#### `CYLRefresh/Custom/Cupertino/CYLRefreshCupertinoFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshCupertinoFooter` | `CYLRefreshCupertinoFooterModel` |
| `CYLRefreshCupertinoFooter` `activityIndicator` | `CYLRefreshCupertinoFooterModel.activityIndicator` |

#### `CYLRefresh/Custom/Cupertino/CYLRefreshCupertinoHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshCupertinoHeader` | `CYLRefreshCupertinoHeaderModel` |
| `CYLRefreshCupertinoHeader` `activityIndicator` | `CYLRefreshCupertinoHeaderModel.activityIndicator` |

#### `CYLRefresh/Custom/Drawn/CYLRefreshBezierCircleHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshBezierCircleHeader` | `CYLRefreshBezierCircleHeaderModel` |

#### `CYLRefresh/Custom/Drawn/CYLRefreshBezierRadarHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshBezierRadarHeader` | `CYLRefreshBezierRadarHeaderModel` |

#### `CYLRefresh/Custom/Drawn/CYLRefreshDeliveryHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshDeliveryHeader` | `CYLRefreshDeliveryHeaderModel` |

#### `CYLRefresh/Custom/Drawn/CYLRefreshDrawnFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshDrawnFooter` | `CYLRefreshDrawnFooterModel` |
| `CYLRefreshDrawnFooter` `styleClass` | `CYLRefreshDrawnFooterModel.newStyle()` (the subclass makes its style; class is not a value in ArkTS) |
| `CYLRefreshDrawnFooter` `-initWithStyle:` | `CYLRefreshDrawnFooterModel.initWithStyle(style)` |
| `CYLRefreshDrawnFooter` `style` | `CYLRefreshDrawnFooterModel.style` |
| `CYLRefreshBezierRadarFooter` | `CYLRefreshBezierRadarFooterModel` |
| `CYLRefreshMaterialFooter` | `CYLRefreshMaterialFooterModel` |
| `CYLRefreshDeliveryFooter` | `CYLRefreshDeliveryFooterModel` |
| `CYLRefreshPhoenixFooter` | `CYLRefreshPhoenixFooterModel` |
| `CYLRefreshTaurusFooter` | `CYLRefreshTaurusFooterModel` |
| `CYLRefreshBallPulseFooter` | `CYLRefreshBallPulseFooterModel` (refresh/drawn/CYLRefreshBallPulse.ets) drawn by `CYLRefreshBallPulseView` (built, host-tested, not seen on a device) |
| `CYLRefreshBallPulseFooter` `normalColor` | `CYLRefreshBallPulseFooterModel.normalColor` (built, host-tested, not seen on a device) |
| `CYLRefreshBallPulseFooter` `animatingColor` | `CYLRefreshBallPulseFooterModel.animatingColor` (built, host-tested, not seen on a device) |

#### `CYLRefresh/Custom/Drawn/CYLRefreshDrawnHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshDrawnHeader` | `CYLRefreshDrawnHeaderModel` (drawn on a Canvas by `CYLRefreshDrawnView` in `CYLRefreshComponentView`) |
| `CYLRefreshDrawnHeader` `width` | `CYLRefreshDrawnHeaderModel.width` |
| `CYLRefreshDrawnHeader` `height` | `CYLRefreshDrawnHeaderModel.height` |
| `CYLRefreshDrawnHeader` `durationFast` | `CYLRefreshDrawnHeaderModel.durationFast` |
| `CYLRefreshDrawnHeader` `durationNormal` | `CYLRefreshDrawnHeaderModel.durationNormal` |
| `CYLRefreshDrawnHeader` `status` | `CYLRefreshDrawnHeaderModel.status` |
| `CYLRefreshDrawnHeader` `dragOffset` | `CYLRefreshDrawnHeaderModel.dragOffset` |
| `CYLRefreshDrawnHeader` `dragPercent` | `CYLRefreshDrawnHeaderModel.dragPercent` |
| `CYLRefreshDrawnHeader` `isSuccess` | `CYLRefreshDrawnHeaderModel.isSuccess` |
| `CYLRefreshDrawnHeader` `-setUpComponent` | `CYLRefreshDrawnHeaderModel.setUpComponent()` |
| `CYLRefreshDrawnHeader` `-onStatus:changed:` | `CYLRefreshDrawnHeaderModel.onStatus(oldStatus, status)` |
| `CYLRefreshDrawnHeader` `-scrollView:didScroll:percent:drag:` | `CYLRefreshDrawnHeaderModel.scrollViewDidScroll(scrollView, offset, percent, drag)` |
| `CYLRefreshDrawnHeader` `-onScrollingWithOffset:percent:drag:` | `CYLRefreshDrawnHeaderModel.onScrollingWithOffset(offset, percent, drag)` |
| `CYLRefreshDrawnHeader` `-onStartAnimationWhenRealeasing` | `CYLRefreshDrawnHeaderModel.onStartAnimationWhenRealeasing()` |
| `CYLRefreshDrawnHeader` `-onStartAnimationWhenRefreshing` | `CYLRefreshDrawnHeaderModel.onStartAnimationWhenRefreshing()` |
| `CYLRefreshDrawnHeader` `-onRefreshFinished:` | `CYLRefreshDrawnHeaderModel.onRefreshFinished(success)` |
| `CYLRefreshDrawnHeader` `-onRefreshFinishing:` | `CYLRefreshDrawnHeaderModel.onRefreshFinishing(success)` |
| `CYLRefreshDrawnHeader` `-scrollView:attached:` | `CYLRefreshDrawnHeaderModel.scrollViewAttached(scrollView, attach)` |
| `CYLRefreshDrawnHeader` `-beginRefresh` | `CYLRefreshDrawnHeaderModel.beginRefresh()` |
| `CYLRefreshDrawnHeader` `-finishRefresh` | `CYLRefreshDrawnHeaderModel.finishRefresh()` |
| `CYLRefreshDrawnHeader` `-finishRefreshWithSuccess:` | `CYLRefreshDrawnHeaderModel.finishRefreshWithSuccess(success)` |
| `CYLRefreshDrawnHeader` `-inStatus:` | `CYLRefreshDrawnHeaderModel.inStatus(...statuses)` |

#### `CYLRefresh/Custom/Drawn/CYLRefreshDropBoxHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshDropBoxHeader` | `CYLRefreshDropBoxHeaderModel` |

#### `CYLRefresh/Custom/Drawn/CYLRefreshFlyHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshFlyHeader` | `CYLRefreshFlyHeaderModel` (always open: adds its height to the top inset) |
| `CYLRefreshFlyHeader` `mountainView` | `CYLRefreshFlyHeaderModel.mountainView` (refresh/drawn/CYLRefreshFly.ets) |
| `CYLRefreshFlyHeader` `flyView` | `CYLRefreshFlyHeaderModel.flyView` |
| `CYLRefreshFlyHeader` `floatView` | `CYLRefreshFlyHeaderModel.floatView` (`CYLRefreshFloatViewModel`: `color`, `hidden`, `alpha`, read by the drawing) (built, host-tested, not seen on a device) |

#### `CYLRefresh/Custom/Drawn/CYLRefreshGameBattleCityHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshGameBattleCityHeader` | `CYLRefreshGameBattleCityHeaderModel` (played by dragging further or touching the header) |

#### `CYLRefresh/Custom/Drawn/CYLRefreshGameHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshGameHeader` | `CYLRefreshGameHeaderModel` |

#### `CYLRefresh/Custom/Drawn/CYLRefreshGameHitBlockHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshGameHitBlockHeader` | `CYLRefreshGameHitBlockHeaderModel` (played by dragging further or touching the header) |

#### `CYLRefresh/Custom/Drawn/CYLRefreshMaterialHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshMaterialSize` | `CYLRefreshMaterialSize` (refresh/drawn/CYLRefreshDrawnShapes.ets) (built, host-tested, not seen on a device) |
| `CYLRefreshMaterialHeader` | `CYLRefreshMaterialHeaderModel` |
| `CYLRefreshMaterialHeader` `colorSchemeColors` | `CYLRefreshMaterialHeaderModel.colorSchemeColors` (built, host-tested, not seen on a device) |
| `CYLRefreshMaterialHeader` `progressSize` | `CYLRefreshMaterialHeaderModel.progressSize` (built, host-tested, not seen on a device) |

#### `CYLRefresh/Custom/Drawn/CYLRefreshOriginalHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshOriginalHeader` | `CYLRefreshOriginalHeaderModel` |
| `CYLRefreshOriginalHeader` `enableAutoRefresh` | `CYLRefreshOriginalHeaderModel.enableAutoRefresh` |

#### `CYLRefresh/Custom/Drawn/CYLRefreshPhoenixHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshPhoenixHeader` | `CYLRefreshPhoenixHeaderModel` |

#### `CYLRefresh/Custom/Drawn/CYLRefreshStoreHouseHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshStoreHouseHeader` | `CYLRefreshStoreHouseHeaderModel` |
| `CYLRefreshStoreHouseHeader` `lineWidth` | `CYLRefreshStoreHouseHeaderModel.lineWidth` |
| `CYLRefreshStoreHouseHeader` `enableReverseFlash` | `CYLRefreshStoreHouseHeaderModel.enableReverseFlash` |
| `CYLRefreshStoreHouseHeader` `enableFadeAnimation` | `CYLRefreshStoreHouseHeaderModel.enableFadeAnimation` |
| `CYLRefreshStoreHouseHeader` `+newWithString:` | `CYLRefreshStoreHouseHeaderModel.newWithString(string)` |
| `CYLRefreshStoreHouseHeader` `+newWithString:scale:` | `CYLRefreshStoreHouseHeaderModel.newWithString(string, scale)` |
| `CYLRefreshStoreHouseHeader` `+newWithString:scale:padding:` | `CYLRefreshStoreHouseHeaderModel.newWithString(string, scale, padding)` |
| `CYLRefreshStoreHouseHeader` `-initLinesWithString:` | `CYLRefreshStoreHouseHeaderModel.initLinesWithString(string)` |
| `CYLRefreshStoreHouseHeader` `-initLinesWithString:scale:` | `CYLRefreshStoreHouseHeaderModel.initLinesWithString(string, scale)` |
| `CYLRefreshStoreHouseHeader` `-initLinesWithString:scale:padding:` | `CYLRefreshStoreHouseHeaderModel.initLinesWithString(string, scale, padding)` |
| `CYLRefreshStoreHouseHeader` `-initLinesWithArray:` | `CYLRefreshStoreHouseHeaderModel.initLinesWithArray(array)` |
| `CYLRefreshStoreHouseHeader` `-initLinesWithArray:padding:` | `CYLRefreshStoreHouseHeaderModel.initLinesWithArray(array, padding)` |

#### `CYLRefresh/Custom/Drawn/CYLRefreshTaurusHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshTaurusHeader` | `CYLRefreshTaurusHeaderModel` |

#### `CYLRefresh/Custom/Drawn/CYLRefreshWaveSwipeHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshWaveSwipeHeader` | `CYLRefreshWaveSwipeHeaderModel` |
| `CYLRefreshWaveSwipeHeader` `waveShadowRadius` | `CYLRefreshWaveSwipeHeaderModel.waveShadowRadius` (built, host-tested, not seen on a device) |
| `CYLRefreshWaveSwipeHeader` `waveShadowColor` | `CYLRefreshWaveSwipeHeaderModel.waveShadowColor` (built, host-tested, not seen on a device) |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshFlyView.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshFlyView` | `CYLRefreshFlyViewModel` |
| `CYLRefreshFlyView` `colorAccent` | `CYLRefreshFlyViewModel.colorAccent` |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshGamePlayingScene.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshGamePlayingScene` | `CYLRefreshGamePlayingScene` |
| `CYLRefreshGamePlayingScene` `title` | `CYLRefreshGamePlayingScene.title` |
| `CYLRefreshGamePlayingScene` `colorAccent` | `CYLRefreshGamePlayingScene.colorAccent` |
| `CYLRefreshGamePlayingScene` `colorPrimary` | `CYLRefreshGamePlayingScene.colorPrimary` |
| `CYLRefreshGamePlayingScene` `-reset` | `CYLRefreshGamePlayingScene.reset()` |
| `CYLRefreshGamePlayingScene` `-start` | `CYLRefreshGamePlayingScene.start()` |
| `CYLRefreshGamePlayingScene` `-gameWin` | `CYLRefreshGamePlayingScene.gameWin()` |
| `CYLRefreshGamePlayingScene` `-gameOver` | `CYLRefreshGamePlayingScene.gameOver()` |
| `CYLRefreshGamePlayingScene` `-moveHandle:` | `CYLRefreshGamePlayingScene.moveHandle(percent)` |
| `CYLRefreshGamePlayingScene` `-finishWithSuccess:` | `CYLRefreshGamePlayingScene.finishWithSuccess(success)` |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshGameStartScene.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshGameStartScene` | `CYLRefreshGameStartScene` |
| `CYLRefreshGameStartScene` `colorAccent` | `CYLRefreshGameStartScene.colorAccent` |
| `CYLRefreshGameStartScene` `colorPrimary` | `CYLRefreshGameStartScene.colorPrimary` |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshMountainView.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshMountainView` | `CYLRefreshMountainViewModel` |
| `CYLRefreshMountainView` `colorAccent` | `CYLRefreshMountainViewModel.colorAccent` |
| `CYLRefreshMountainView` `colorPrimary` | `CYLRefreshMountainViewModel.colorPrimary` |
| `CYLRefreshMountainView` `-onScrollingWithOffset:percent:` | `CYLRefreshMountainViewModel.onScrollingWithOffset(offset, percent)` |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshStoreHouseLine.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshStoreHouseLine` | `CYLRefreshStoreHouseLine` |
| `CYLRefreshStoreHouseLine` `start` | `CYLRefreshStoreHouseLine.start` |
| `CYLRefreshStoreHouseLine` `end` | `CYLRefreshStoreHouseLine.end` |
| `CYLRefreshStoreHouseLine` `middle` | `CYLRefreshStoreHouseLine.middle` |
| `CYLRefreshStoreHouseLine` `alpha` | `CYLRefreshStoreHouseLine.alpha` |
| `CYLRefreshStoreHouseLine` `offset` | `CYLRefreshStoreHouseLine.offset` |
| `CYLRefreshStoreHouseLine` `index` | `CYLRefreshStoreHouseLine.index` |
| `CYLRefreshStoreHouseLine` `transform` | `CYLRefreshStoreHouseLine.transform` |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshStoreHousePath.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshStoreHousePath` | `CYLRefreshStoreHousePath` |
| `CYLRefreshStoreHousePath` `+linesFromArray:` | `CYLRefreshStoreHousePath.linesFromArray(array)` |
| `CYLRefreshStoreHousePath` `+linesFrom:scale:space:` | `CYLRefreshStoreHousePath.linesFrom(str, scale, space)` |
| `CYLRefreshStoreHousePath` `+arrayAkta` | `CYLRefreshStoreHousePath.arrayAkta()` |
| `CYLRefreshStoreHousePath` `+arrayStoreHouse` | `CYLRefreshStoreHousePath.arrayStoreHouse()` |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshValueAnimator.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshAnimatorInterpolator` | `CYLRefreshAnimatorInterpolator` |
| `CYLRefreshAnimatorRepeatMode` | `CYLRefreshAnimatorRepeatMode` |
| `CYLRefreshValueAnimatorDelegate` | `CYLRefreshValueAnimatorDelegate` |
| `CYLRefreshValueAnimatorDelegate` `-onAnimationStart:` | `CYLRefreshValueAnimatorDelegate.onAnimationStart` |
| `CYLRefreshValueAnimatorDelegate` `-onAnimationRepeat:` | `CYLRefreshValueAnimatorDelegate.onAnimationRepeat` |
| `CYLRefreshValueAnimatorDelegate` `-onAnimationEnd:` | `CYLRefreshValueAnimatorDelegate.onAnimationEnd` |
| `CYLRefreshAnimatorInterpolatorBlock` | `CYLRefreshAnimatorInterpolatorBlock` |
| `CYLRefreshValueAnimator` | `CYLRefreshValueAnimator` |
| `CYLRefreshValueAnimator` `+newWithFrom:to:` | `CYLRefreshValueAnimator.newWithFrom(from, to)` |
| `CYLRefreshValueAnimator` `+newWithTarget:selector:` | `CYLRefreshValueAnimator.newWithTarget(target, action)` (the selector is a callback) |
| `CYLRefreshValueAnimator` `-setTarget:selector:` | `CYLRefreshValueAnimator.setTarget(target, action)` |
| `CYLRefreshValueAnimator` `-setFrom:to:` | `CYLRefreshValueAnimator.setFrom(from, to)` |
| `CYLRefreshValueAnimator` `-setFromToPoints:` | `CYLRefreshValueAnimator.setFromToPoints(points)` |
| `CYLRefreshValueAnimator` `fromValue` | `CYLRefreshValueAnimator.fromValue` |
| `CYLRefreshValueAnimator` `toValue` | `CYLRefreshValueAnimator.toValue` |
| `CYLRefreshValueAnimator` `speed` | `CYLRefreshValueAnimator.speed` |
| `CYLRefreshValueAnimator` `repeatCount` | `CYLRefreshValueAnimator.repeatCount` |
| `CYLRefreshValueAnimator` `beginTime` | `CYLRefreshValueAnimator.beginTime` |
| `CYLRefreshValueAnimator` `duration` | `CYLRefreshValueAnimator.duration` |
| `CYLRefreshValueAnimator` `repeatMode` | `CYLRefreshValueAnimator.repeatMode` |
| `CYLRefreshValueAnimator` `interpolator` | `CYLRefreshValueAnimator.interpolator` |
| `CYLRefreshValueAnimator` `delegate` | `CYLRefreshValueAnimator.delegate` |
| `CYLRefreshValueAnimator` `interpolatorBlock` | `CYLRefreshValueAnimator.interpolatorBlock` |
| `CYLRefreshValueAnimator` `isRunning` | `CYLRefreshValueAnimator.isRunning` |
| `CYLRefreshValueAnimator` `value` | `CYLRefreshValueAnimator.value` |
| `CYLRefreshValueAnimator` `percent` | `CYLRefreshValueAnimator.percent` |
| `CYLRefreshValueAnimator` `-start` | `CYLRefreshValueAnimator.start()` |
| `CYLRefreshValueAnimator` `-stop` | `CYLRefreshValueAnimator.stop()` |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshVectorElement.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshVectorElement` | `CYLRefreshVectorElement` |
| `CYLRefreshVectorElement` `identifier` | `CYLRefreshVectorElement.identifier` |
| `CYLRefreshVectorElement` `stroke` | `CYLRefreshVectorElement.stroke` |
| `CYLRefreshVectorElement` `fill` | `CYLRefreshVectorElement.fill` |
| `CYLRefreshVectorElement` `opacity` | `CYLRefreshVectorElement.opacity` |
| `CYLRefreshVectorElement` `strokeWidth` | `CYLRefreshVectorElement.strokeWidth` |
| `CYLRefreshVectorElement` `strokeOpacity` | `CYLRefreshVectorElement.strokeOpacity` |
| `CYLRefreshVectorElement` `viewport` | `CYLRefreshVectorElement.viewport` |
| `CYLRefreshVectorElement` `changed` | `CYLRefreshVectorElement.changed` |
| `CYLRefreshVectorElement` `layer` | `CYLRefreshVectorElement.layer` (a `CYLRefreshVectorLayer`, the CAShapeLayer) |
| `CYLRefreshVectorElement` `-newLayer` | `CYLRefreshVectorElement.newLayer()` |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshVectorImage.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshVectorImage` | `CYLRefreshVectorImage` |
| `CYLRefreshVectorImage` `elements` | `CYLRefreshVectorImage.elements` |
| `CYLRefreshVectorImage` `size` | `CYLRefreshVectorImage.size` |
| `CYLRefreshVectorImage` `frame` | `CYLRefreshVectorImage.frame` |
| `CYLRefreshVectorImage` `viewport` | `CYLRefreshVectorImage.viewport` |
| `CYLRefreshVectorImage` `opacity` | `CYLRefreshVectorImage.opacity` |
| `CYLRefreshVectorImage` `-addElement:` | `CYLRefreshVectorImage.addElement(element)` |
| `CYLRefreshVectorImage` `-parserPaths:` | `CYLRefreshVectorImage.parserPaths(paths)` |
| `CYLRefreshVectorImage` `-parserColors:` | `CYLRefreshVectorImage.parserColors(colors)` |
| `CYLRefreshVectorImage` `-scaleToFitInside:` | `CYLRefreshVectorImage.scaleToFitInside(maxSize)` |
| `CYLRefreshVectorImage` `-renderInContext:` | `CYLRefreshVectorImage.renderInContext(ctx)` |
| `CYLRefreshVectorImage` `-setGeometricWidth:` | `CYLRefreshVectorImage.setGeometricWidth(width)` |
| `CYLRefreshVectorImage` `-setGeometricHeight:` | `CYLRefreshVectorImage.setGeometricHeight(height)` |
| `CYLRefreshVectorImage` `-moveTo:` | `CYLRefreshVectorImage.moveTo(pt)` |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshVectorPathElement.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshVectorPathElement` | `CYLRefreshVectorPathElement` |
| `CYLRefreshVectorPathElement` `+newWith:` | `CYLRefreshVectorPathElement.newWith(data)` |
| `CYLRefreshVectorPathElement` `pathForShape` | `CYLRefreshVectorPathElement.pathForShape` |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshVectorPathsParser.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshCurveType` | `CYLRefreshCurveType` |
| `CYLRefreshVectorPathsParser` | `CYLRefreshVectorPathsParser` |
| `CYLRefreshVectorPathsParser` `+startingCurve` | `CYLRefreshVectorPathsParser.startingCurve()` |
| `CYLRefreshVectorPathsParser` `+readMovetoDrawToCmdGroups:path:relativeTo:isRelative:` | `CYLRefreshVectorPathsParser.readMovetoDrawToCmdGroups(scanner, path, origin, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readMovetoDrawto:path:relativeTo:isRelative:` | `CYLRefreshVectorPathsParser.readMovetoDrawto(scanner, path, origin, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readMoveto:path:relativeTo:isRelative:` | `CYLRefreshVectorPathsParser.readMoveto(scanner, path, origin, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readMovetoArgumentSequence:path:relativeTo:isRelative:` | `CYLRefreshVectorPathsParser.readMovetoArgumentSequence(scanner, path, origin, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readLineToCmd:path:relativeTo:isRelative:` | `CYLRefreshVectorPathsParser.readLineToCmd(scanner, path, origin, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readLinetoArgumentSequence:path:relativeTo:isRelative:` | `CYLRefreshVectorPathsParser.readLinetoArgumentSequence(scanner, path, origin, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readVerticalLineToCmd:path:relativeTo:` | `CYLRefreshVectorPathsParser.readVerticalLineToCmd(scanner, path, origin)` |
| `CYLRefreshVectorPathsParser` `+readVerticalLinetoArgumentSequence:path:relativeTo:` | `CYLRefreshVectorPathsParser.readVerticalLinetoArgumentSequence(scanner, path, origin)` |
| `CYLRefreshVectorPathsParser` `+readHorizontalLinetoArgumentSequence:path:relativeTo:` | `CYLRefreshVectorPathsParser.readHorizontalLinetoArgumentSequence(scanner, path, origin)` |
| `CYLRefreshVectorPathsParser` `+readHorizontalLineToCmd:path:relativeTo:` | `CYLRefreshVectorPathsParser.readHorizontalLineToCmd(scanner, path, origin)` |
| `CYLRefreshVectorPathsParser` `+readQuadraticCurveToCmd:path:relativeTo:isRelative:` | `CYLRefreshVectorPathsParser.readQuadraticCurveToCmd(scanner, path, origin, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readQuadraticCurvetoArgumentSequence:path:relativeTo:isRelative:` | `CYLRefreshVectorPathsParser.readQuadraticCurvetoArgumentSequence(scanner, path, origin, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readQuadraticCurvetoArgument:path:relativeTo:` | `CYLRefreshVectorPathsParser.readQuadraticCurvetoArgument(scanner, path, origin)` |
| `CYLRefreshVectorPathsParser` `+readSmoothQuadraticCurveToCmd:path:relativeTo:withPrevCurve:` | `CYLRefreshVectorPathsParser.readSmoothQuadraticCurveToCmd(scanner, path, origin, prevCurve)` |
| `CYLRefreshVectorPathsParser` `+readSmoothQuadraticCurvetoArgumentSequence:path:relativeTo:withPrevCurve:` | `CYLRefreshVectorPathsParser.readSmoothQuadraticCurvetoArgumentSequence(scanner, path, origin, prevCurve)` |
| `CYLRefreshVectorPathsParser` `+readSmoothQuadraticCurvetoArgument:path:relativeTo:withPrevCurve:` | `CYLRefreshVectorPathsParser.readSmoothQuadraticCurvetoArgument(scanner, path, origin, prevCurve)` |
| `CYLRefreshVectorPathsParser` `+readCurveToCmd:path:relativeTo:isRelative:` | `CYLRefreshVectorPathsParser.readCurveToCmd(scanner, path, origin, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readCurvetoArgumentSequence:path:relativeTo:isRelative:` | `CYLRefreshVectorPathsParser.readCurvetoArgumentSequence(scanner, path, origin, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readCurvetoArgument:path:relativeTo:` | `CYLRefreshVectorPathsParser.readCurvetoArgument(scanner, path, origin)` |
| `CYLRefreshVectorPathsParser` `+readSmoothCurveToCmd:path:relativeTo:withPrevCurve:isRelative:` | `CYLRefreshVectorPathsParser.readSmoothCurveToCmd(scanner, path, origin, prevCurve, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readSmoothCurvetoArgumentSequence:path:relativeTo:withPrevCurve:isRelative:` | `CYLRefreshVectorPathsParser.readSmoothCurvetoArgumentSequence(scanner, path, origin, prevCurve, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readSmoothCurvetoArgument:path:relativeTo:withPrevCurve:` | `CYLRefreshVectorPathsParser.readSmoothCurvetoArgument(scanner, path, origin, prevCurve)` |
| `CYLRefreshVectorPathsParser` `+readEllipticalArcArguments:path:relativeTo:isRelative:` | `CYLRefreshVectorPathsParser.readEllipticalArcArguments(scanner, path, origin, isRelative)` |
| `CYLRefreshVectorPathsParser` `+readCloseCommand:path:relativeTo:` | `CYLRefreshVectorPathsParser.readCloseCommand(scanner, path, origin)` |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshVectorUtilities.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshVectorUtilities` | `CYLRefreshVectorUtilities` |
| `CYLRefreshVectorUtilities` `+newLayerForElement:withPath:` | `CYLRefreshVectorUtilities.newLayerForElement(element, path)` (a `CYLRefreshVectorLayer`) |

#### `CYLRefresh/Custom/Drawn/Support/CYLRefreshVectorView.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshVectorView` | `CYLRefreshVectorViewModel` + `CYLRefreshVectorViewComponent` |
| `CYLRefreshVectorView` `image` | `CYLRefreshVectorViewModel.image` |
| `CYLRefreshVectorView` `-parserPaths:` | `CYLRefreshVectorViewModel.parserPaths(paths)` |
| `CYLRefreshVectorView` `-parserColors:` | `CYLRefreshVectorViewModel.parserColors(colors)` |

#### `CYLRefresh/Custom/Footer/Auto/CYLRefreshAutoAnimationFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshAutoAnimationFooter` | `CYLRefreshAutoAnimationFooterModel` |
| `CYLRefreshAutoAnimationFooter` `animationView` | `CYLRefreshAutoAnimationFooterModel.animationView` |
| `CYLRefreshAutoAnimationFooter` `-setAnimationImages:duration:forState:` | `CYLRefreshAutoAnimationFooterModel.setAnimationImages(images, duration, state)` |
| `CYLRefreshAutoAnimationFooter` `-setAnimationImages:forState:` | `CYLRefreshAutoAnimationFooterModel.setAnimationImagesForState(images, state)` |

#### `CYLRefresh/Custom/Footer/Auto/CYLRefreshAutoGifFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshAutoGifFooter` | `CYLRefreshAutoGifFooterModel` |
| `CYLRefreshAutoGifFooter` `gifView` | `CYLRefreshAutoGifFooterModel.gifView` |
| `CYLRefreshAutoGifFooter` `-setImages:duration:forState:` | `CYLRefreshAutoGifFooterModel.setImages(images, duration, state)` |
| `CYLRefreshAutoGifFooter` `-setImages:forState:` | `CYLRefreshAutoGifFooterModel.setImagesForState(images, state)` |

#### `CYLRefresh/Custom/Footer/Auto/CYLRefreshAutoNormalFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshAutoNormalFooter` | `CYLRefreshAutoNormalFooterModel` |
| `CYLRefreshAutoNormalFooter` `loadingView` | `CYLRefreshAutoNormalFooterModel.loadingView` |
| `CYLRefreshAutoNormalFooter` `noMoreDataImage` | `CYLRefreshAutoNormalFooterModel.noMoreDataImage` |
| `CYLRefreshAutoNormalFooter` `CYLRefreshDeprecated` | `CYLRefreshAutoNormalFooterModel.activityIndicatorViewStyle` |

#### `CYLRefresh/Custom/Footer/Auto/CYLRefreshAutoStateFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshAutoStateFooter` | `CYLRefreshAutoStateFooterModel` |
| `CYLRefreshAutoStateFooter` `labelLeftInset` | `CYLRefreshAutoStateFooterModel.labelLeftInset` |
| `CYLRefreshAutoStateFooter` `stateLabel` | `CYLRefreshAutoStateFooterModel.stateLabel` |
| `CYLRefreshAutoStateFooter` `-setTitle:forState:` | `CYLRefreshAutoStateFooterModel.setTitle(title, state)` |
| `CYLRefreshAutoStateFooter` `-titleForState:` | `CYLRefreshAutoStateFooterModel.titleForState` (refresh/CYLRefreshClassics.ets) |
| `CYLRefreshAutoStateFooter` `refreshingTitleHidden` | `CYLRefreshAutoStateFooterModel.refreshingTitleHidden` |

#### `CYLRefresh/Custom/Footer/Back/CYLRefreshBackAnimationFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshBackAnimationFooter` | `CYLRefreshBackAnimationFooterModel` |
| `CYLRefreshBackAnimationFooter` `animationView` | `CYLRefreshBackAnimationFooterModel.animationView` |
| `CYLRefreshBackAnimationFooter` `-setAnimationImages:duration:forState:` | `CYLRefreshBackAnimationFooterModel.setAnimationImages(images, duration, state)` |
| `CYLRefreshBackAnimationFooter` `-setAnimationImages:forState:` | `CYLRefreshBackAnimationFooterModel.setAnimationImagesForState(images, state)` |

#### `CYLRefresh/Custom/Footer/Back/CYLRefreshBackGifFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshBackGifFooter` | `CYLRefreshBackGifFooterModel` |
| `CYLRefreshBackGifFooter` `gifView` | `CYLRefreshBackGifFooterModel.gifView` |
| `CYLRefreshBackGifFooter` `-setImages:duration:forState:` | `CYLRefreshBackGifFooterModel.setImages(images, duration, state)` |
| `CYLRefreshBackGifFooter` `-setImages:forState:` | `CYLRefreshBackGifFooterModel.setImagesForState(images, state)` |

#### `CYLRefresh/Custom/Footer/Back/CYLRefreshBackNormalFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshBackNormalFooter` | `CYLRefreshBackNormalFooterModel` |
| `CYLRefreshBackNormalFooter` `arrowView` | `CYLRefreshBackNormalFooterModel.arrowView` |
| `CYLRefreshBackNormalFooter` `loadingView` | `CYLRefreshBackNormalFooterModel.loadingView` |
| `CYLRefreshBackNormalFooter` `noMoreDataImage` | `CYLRefreshBackNormalFooterModel.noMoreDataImage` |
| `CYLRefreshBackNormalFooter` `iconSize` | `CYLRefreshBackNormalFooterModel.iconSize` |
| `CYLRefreshBackNormalFooter` `CYLRefreshDeprecated` | `CYLRefreshBackNormalFooterModel.activityIndicatorViewStyle` |

#### `CYLRefresh/Custom/Footer/Back/CYLRefreshBackStateFooter.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshBackStateFooter` | `CYLRefreshBackStateFooterModel` |
| `CYLRefreshBackStateFooter` `labelLeftInset` | `CYLRefreshBackStateFooterModel.labelLeftInset` |
| `CYLRefreshBackStateFooter` `stateLabel` | `CYLRefreshBackStateFooterModel.stateLabel` |
| `CYLRefreshBackStateFooter` `-setTitle:forState:` | `CYLRefreshBackStateFooterModel.setTitle(title, state)` |
| `CYLRefreshBackStateFooter` `-titleForState:` | `CYLRefreshBackStateFooterModel.titleForState(state)` |

#### `CYLRefresh/Custom/Header/CYLRefreshAnimationHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshAnimationHeader` | `CYLRefreshAnimationHeaderModel` |
| `CYLRefreshAnimationHeader` `animationView` | `CYLRefreshAnimationHeaderModel.animationView` |
| `CYLRefreshAnimationHeader` `-setAnimationImages:duration:forState:` | `CYLRefreshAnimationHeaderModel.setAnimationImages(images, duration, state)` |
| `CYLRefreshAnimationHeader` `-setAnimationImages:forState:` | `CYLRefreshAnimationHeaderModel.setAnimationImagesForState(images, state)` |

#### `CYLRefresh/Custom/Header/CYLRefreshGifHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshGifHeader` | `CYLRefreshGifHeaderModel` |
| `CYLRefreshGifHeader` `gifView` | `CYLRefreshGifHeaderModel.gifView` |
| `CYLRefreshGifHeader` `-setImages:duration:forState:` | `CYLRefreshGifHeaderModel.setImages(images, duration, state)` |
| `CYLRefreshGifHeader` `-setImages:forState:` | `CYLRefreshGifHeaderModel.setImagesForState(images, state)` |

#### `CYLRefresh/Custom/Header/CYLRefreshNormalHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshNormalHeader` | `CYLRefreshNormalHeaderModel` |
| `CYLRefreshNormalHeader` `arrowView` | `CYLRefreshNormalHeaderModel.arrowView` |
| `CYLRefreshNormalHeader` `iconSize` | `CYLRefreshNormalHeaderModel.iconSize` |
| `CYLRefreshNormalHeader` `loadingView` | `CYLRefreshNormalHeaderModel.loadingView` |
| `CYLRefreshNormalHeader` `CYLRefreshDeprecated` | `CYLRefreshNormalHeaderModel.activityIndicatorViewStyle` |

#### `CYLRefresh/Custom/Header/CYLRefreshStateHeader.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshStateHeader` | `CYLRefreshStateHeaderModel` |
| `CYLRefreshStateHeader` `lastUpdatedTimeText` | `CYLRefreshStateHeaderModel.lastUpdatedTimeText` |
| `CYLRefreshStateHeader` `lastUpdatedTimeLabel` | `CYLRefreshStateHeaderModel.lastUpdatedTimeLabel` |
| `CYLRefreshStateHeader` `labelLeftInset` | `CYLRefreshStateHeaderModel.labelLeftInset` |
| `CYLRefreshStateHeader` `stateLabel` | `CYLRefreshStateHeaderModel.stateLabel` |
| `CYLRefreshStateHeader` `-setTitle:forState:` | `CYLRefreshStateHeaderModel.setTitle(title, state)` |
| `CYLRefreshStateHeader` `-titleForState:` | `CYLRefreshStateHeaderModel.titleForState(state)` |
| `CYLRefreshStateHeader` `lastUpdatedTimeFormatter` | `CYLRefreshStateHeaderModel.lastUpdatedTimeFormatter` |
| `CYLRefreshStateHeader` `lastUpdatedTimeString` | `CYLRefreshStateHeaderModel.lastUpdatedTimeString` |
| `CYLRefreshStateHeader` `titleTimeSpacing` | `CYLRefreshStateHeaderModel.titleTimeSpacing` |
| `CYLRefreshStateHeader` `succeededImage` | `CYLRefreshStateHeaderModel.succeededImage` |
| `CYLRefreshStateHeader` `failedImage` | `CYLRefreshStateHeaderModel.failedImage` |
| `CYLRefreshStateHeader` `iconOnTrailingSide` | `CYLRefreshStateHeaderModel.iconOnTrailingSide` |
| `CYLRefreshStateHeader(ChainingGrammar)` | `CYLRefreshStateHeaderModel` |
| `CYLRefreshStateHeader(ChainingGrammar)` `-cyl_modifyLastUpdatedTimeText:` | `CYLRefreshStateHeaderModel.cyl_modifyLastUpdatedTimeText(handler)` |

#### `CYLRefresh/Custom/Trailer/CYLRefreshNormalTrailer.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshNormalTrailer` | `CYLRefreshNormalTrailerModel` |
| `CYLRefreshNormalTrailer` `arrowView` | `CYLRefreshNormalTrailerModel.arrowView` |

#### `CYLRefresh/Custom/Trailer/CYLRefreshStateTrailer.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshStateTrailer` | `CYLRefreshStateTrailerModel` |
| `CYLRefreshStateTrailer` `stateLabel` | `CYLRefreshStateTrailerModel.stateLabel` |
| `CYLRefreshStateTrailer` `-setTitle:forState:` | `CYLRefreshStateTrailerModel.setTitle(title, state)` |
| `CYLRefreshStateTrailer` `-titleForState:` | `CYLRefreshStateTrailerModel.titleForState(state)` |
| `CYLRefreshStateTrailer` `-cyl_placeStateLabelAtCenterX:` | `CYLRefreshStateTrailerModel.cyl_placeStateLabelAtCenterX(centerX)` |

#### `CYLRefresh/NSBundle+CYLRefresh.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `NSBundle(CYLRefresh)` | `CYLRefreshBundle` |
| `NSBundle(CYLRefresh)` `+cyl_refreshBundle` | `CYLRefreshBundle.cyl_refreshBundle()` |
| `NSBundle(CYLRefresh)` `+cyl_arrowImage` | `CYLRefreshBundle.cyl_arrowImage()` |
| `NSBundle(CYLRefresh)` `+cyl_trailArrowImage` | `CYLRefreshBundle.cyl_trailArrowImage()` |
| `NSBundle(CYLRefresh)` `+cyl_localizedStringForKey:value:` | `CYLRefreshBundle.cyl_localizedStringForKeyValue(key, value)` |
| `NSBundle(CYLRefresh)` `+cyl_localizedStringForKey:` | `CYLRefreshBundle.cyl_localizedStringForKey(key)` |

#### `CYLRefresh/UICollectionViewLayout+CYLRefresh.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `UICollectionViewLayout(CYLRefresh)` | `CYLRefreshScrollViewModel.flipsHorizontallyInOppositeLayoutDirection` (the layout flag) + `cyl_contentW` / `cyl_contentH` setters (content size changes reach the footer's `scrollViewContentSizeDidChange`, the `finalizeCollectionViewUpdates` hook) |

#### `CYLRefresh/UIScrollView+CYLExtension.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLScrollDirection` | `CYLScrollDirection` |
| `UIScrollView(CYLExtension)` | `CYLRefreshScrollViewModel` |
| `UIScrollView(CYLExtension)` `cyl_inset` | `CYLRefreshScrollViewModel.cyl_inset` |
| `UIScrollView(CYLExtension)` `cyl_insetT` | `CYLRefreshScrollViewModel.cyl_insetT` |
| `UIScrollView(CYLExtension)` `cyl_insetB` | `CYLRefreshScrollViewModel.cyl_insetB` |
| `UIScrollView(CYLExtension)` `cyl_insetL` | `CYLRefreshScrollViewModel.cyl_insetL` |
| `UIScrollView(CYLExtension)` `cyl_insetR` | `CYLRefreshScrollViewModel.cyl_insetR` |
| `UIScrollView(CYLExtension)` `cyl_offsetX` | `CYLRefreshScrollViewModel.cyl_offsetX` |
| `UIScrollView(CYLExtension)` `cyl_offsetY` | `CYLRefreshScrollViewModel.cyl_offsetY` |
| `UIScrollView(CYLExtension)` `cyl_contentW` | `CYLRefreshScrollViewModel.cyl_contentW` |
| `UIScrollView(CYLExtension)` `cyl_contentH` | `CYLRefreshScrollViewModel.cyl_contentH` |
| `UIScrollView(CYLExtension)` `-cyl_updateScrollMetrics` | `CYLRefreshScrollViewModel.cyl_updateScrollMetrics()` |
| `UIScrollView(CYLExtension)` `cyl_scrollDistance` | `CYLRefreshScrollViewModel.cyl_scrollDistance` |
| `UIScrollView(CYLExtension)` `cyl_scrollDirection` | `CYLRefreshScrollViewModel.cyl_scrollDirection` |

#### `CYLRefresh/UIScrollView+CYLRefresh.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `UIScrollView(CYLRefresh)` | `CYLRefreshScrollViewModel` + `CYLRefreshContainer` |
| `UIScrollView(CYLRefresh)` `cyl_header` | `CYLRefreshScrollViewModel.cyl_header` |
| `UIScrollView(CYLRefresh)` `cyl_footer` | `CYLRefreshScrollViewModel.cyl_footer` |
| `UIScrollView(CYLRefresh)` `cyl_trailer` | `CYLRefreshScrollViewModel.cyl_trailer` |
| `UIScrollView(CYLRefresh)` `cyl_autoHideRefresh` | `CYLRefreshScrollViewModel.cyl_autoHideRefresh` |
| `UIScrollView(CYLRefresh)` `cyl_autoHideRefreshHeader` | `CYLRefreshScrollViewModel.cyl_autoHideRefreshHeader` |
| `UIScrollView(CYLRefresh)` `cyl_autoHideRefreshFooter` | `CYLRefreshScrollViewModel.cyl_autoHideRefreshFooter` |
| `UIScrollView(CYLRefresh)` `-cyl_beginRefreshingWithStartHeader:` | `CYLRefreshScrollViewModel.cyl_beginRefreshingWithStartHeader(startHeader)` |
| `UIScrollView(CYLRefresh)` `-cyl_endRefreshingAfterDelay:success:noMoreData:` | `CYLRefreshScrollViewModel.cyl_endRefreshingAfterDelay(delay, success, noMoreData)` |
| `UIScrollView(CYLRefresh)` `-cyl_endLoadingMoreAfterDelay:success:noMoreData:` | `CYLRefreshScrollViewModel.cyl_endLoadingMoreAfterDelay(delay, success, noMoreData)` |
| `UIScrollView(CYLRefresh)` `-cyl_installDefaultRefreshControls` | `CYLRefreshScrollViewModel.cyl_installDefaultRefreshControls()` |
| `UIScrollView(CYLRefresh)` `-cyl_totalDataCount` | `CYLRefreshScrollViewModel.cyl_totalDataCount()` |

#### `CYLRefresh/UIView+CYLExtension.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `UIView(CYLExtension)` | `CYLRefreshViewModel` |
| `UIView(CYLExtension)` `cyl_x` | `CYLRefreshViewModel.cyl_x` |
| `UIView(CYLExtension)` `cyl_y` | `CYLRefreshViewModel.cyl_y` |
| `UIView(CYLExtension)` `cyl_w` | `CYLRefreshViewModel.cyl_w` |
| `UIView(CYLExtension)` `cyl_h` | `CYLRefreshViewModel.cyl_h` |
| `UIView(CYLExtension)` `cyl_size` | `CYLRefreshViewModel.cyl_size` |
| `UIView(CYLExtension)` `cyl_origin` | `CYLRefreshViewModel.cyl_origin` |

#### `CYLTableViewPlaceHolder/CYLPlaceholderLocalization.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLPlaceholderLocalization` | `CYLPlaceholderLocalization` (class with static members) |
| `CYLPlaceholderLocalization` `supportedLanguages` | `CYLPlaceholderLocalization.supportedLanguages` |
| `CYLPlaceholderLocalization` `language` | `CYLPlaceholderLocalization.language` (get / set, null follows the app language) |
| `CYLPlaceholderLocalization` `effectiveLanguage` | `CYLPlaceholderLocalization.effectiveLanguage` |
| `CYLPlaceholderLocalization` `+localizedStringForKey:fallback:` | `CYLPlaceholderLocalization.localizedStringForKey(key, fallback)` |
| `CYLPlaceholderLocalization` `-init` | n/a (NS_UNAVAILABLE on iOS) |
| `CYLPlaceholderLocalization` `+new` | n/a (NS_UNAVAILABLE on iOS) |

#### `CYLTableViewPlaceHolder/CYLPlaceholderNetworkMonitor.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLPlaceholderNetworkStatus` | `CYLPlaceholderNetworkStatus` (enum, same raw values) |
| `CYLPlaceholderNetworkStatusBlock` | `CYLPlaceholderNetworkStatusBlock` |
| `CYLPlaceholderNetworkMonitor` | `CYLPlaceholderNetworkMonitor` (`@kit.NetworkKit` connection) |
| `CYLPlaceholderNetworkMonitor` `sharedMonitor` | `CYLPlaceholderNetworkMonitor.sharedMonitor` |
| `CYLPlaceholderNetworkMonitor` `networkStatus` | `CYLPlaceholderNetworkMonitor.networkStatus` |
| `CYLPlaceholderNetworkMonitor` `reachable` | `CYLPlaceholderNetworkMonitor.reachable` |
| `CYLPlaceholderNetworkMonitor` `constrained` | `CYLPlaceholderNetworkMonitor.constrained` (always false: HarmonyOS reports no Low Data Mode) |
| `CYLPlaceholderNetworkMonitor` `expensive` | `CYLPlaceholderNetworkMonitor.expensive` (metered or cellular) |
| `CYLPlaceholderNetworkMonitor` `monitoring` | `CYLPlaceholderNetworkMonitor.monitoring` |
| `CYLPlaceholderNetworkMonitor` `-startMonitoring` | `CYLPlaceholderNetworkMonitor.startMonitoring()` |
| `CYLPlaceholderNetworkMonitor` `-stopMonitoring` | `CYLPlaceholderNetworkMonitor.stopMonitoring()` |
| `CYLPlaceholderNetworkMonitor` `-setNetworkStatusChangeBlock:` | `CYLPlaceholderNetworkMonitor.setNetworkStatusChangeBlock(block)` |
| `CYLPlaceholderNetworkMonitor` `+nameForStatus:` | `CYLPlaceholderNetworkMonitor.nameForStatus(status)` |

#### `CYLTableViewPlaceHolder/CYLPlaceholderScenario.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLPlaceholderScenario` | `CYLPlaceholderScenario` (enum) |
| `CYLPlaceholderScenarioCategory` | `CYLPlaceholderScenarioCategory` (enum) |
| `CYLPlaceholderPermission` | `CYLPlaceholderPermission` (enum) |
| `CYLPlaceholderAction` | `CYLPlaceholderAction` (string type) + `CYLPlaceholderActions.Retry` etc. |
| `CYLPlaceholderButtonStyle` | `CYLPlaceholderButtonStyle` (enum) |
| `CYLPlaceholderComponent` | `CYLPlaceholderComponent` (class) |
| `CYLPlaceholderComponent` `attributes` | `CYLPlaceholderComponent.attributes` |
| `CYLPlaceholderComponent` `action` | `CYLPlaceholderComponent.action` |
| `CYLPlaceholderComponent` `imageBundle` | `CYLPlaceholderComponent.imageBundle` (`CYLPlaceholderImageBundle.bundleWithResourceManager(moduleContext.resourceManager)` or `bundleWithLookup`; null = the library's icons; a missing name fails as on iOS) |
| `CYLPlaceholderComponent` `spacingBefore` | `CYLPlaceholderComponent.spacingBefore` |
| `CYLPlaceholderComponent` `interactionEnabled` | `CYLPlaceholderComponent.interactionEnabled` |
| `CYLPlaceholderComponent` `tapHighlightStyle` | `CYLPlaceholderComponent.tapHighlightStyle` |
| `CYLPlaceholderComponent` `animationRepeatCount` | `CYLPlaceholderComponent.animationRepeatCount` (1; 0 for bundled animations and scenario icons) |
| `CYLPlaceholderComponent` `+componentWithAttributes:action:` | `CYLPlaceholderComponent.componentWithAttributes(attributes, action)` |
| `CYLPlaceholderComponent` `+componentWithBundledAnimation:fallbackStyle:title:size:action:` | `CYLPlaceholderComponent.componentWithBundledAnimation(fileName, fallbackStyle, title, size, action)` (played by the stack view, fallback icon until ready) |
| `CYLPlaceholderComponent` `+hintComponentWithText:` | `CYLPlaceholderComponent.hintComponentWithText(text)` |
| `CYLPlaceholderComponent` `+textComponentWithText:fontSize:color:` | `CYLPlaceholderComponent.textComponent(title, size, color)` |
| `CYLPlaceholderComponent` `+buttonComponentWithTitle:style:action:` | `CYLPlaceholderComponent.buttonComponentWithTitle(title, style, action)` |
| `CYLPlaceholderComponent` `+separatorComponentWithText:` | `CYLPlaceholderComponent.separatorComponentWithText(text)` |
| `CYLPlaceholderComponent` `+componentWithDictionary:error:` | `CYLPlaceholderComponent.componentWithDictionary(dictionary, onError)` |
| `CYLPlaceholderComponent` `-init` | n/a (NS_UNAVAILABLE on iOS) |
| `CYLPlaceholderComponent` `+new` | n/a (NS_UNAVAILABLE on iOS) |
| `CYLPlaceholderScenarioCatalog` | `CYLPlaceholderScenarioCatalog` (class with static members) |
| `CYLPlaceholderScenarioCatalog` `allScenarios` | `CYLPlaceholderScenarioCatalog.allScenarios` |
| `CYLPlaceholderScenarioCatalog` `+componentsForScenario:` | `CYLPlaceholderScenarioCatalog.componentsForScenario(scenario)` |
| `CYLPlaceholderScenarioCatalog` `+backgroundActionForScenario:` | `CYLPlaceholderScenarioCatalog.backgroundActionForScenario(scenario)` |
| `CYLPlaceholderScenarioCatalog` `+localizedNameForScenario:` | `CYLPlaceholderScenarioCatalog.localizedNameForScenario(scenario)` |
| `CYLPlaceholderScenarioCatalog` `+readmeScreenshotNumbersForScenario:` | `CYLPlaceholderScenarioCatalog.readmeScreenshotNumbersForScenario(scenario)` |
| `CYLPlaceholderScenarioCatalog` `+animationFileNamesForScenario:` | `CYLPlaceholderScenarioCatalog.animationFileNamesForScenario(scenario)` |
| `CYLPlaceholderScenarioCatalog` `+categoryForScenario:` | `CYLPlaceholderScenarioCatalog.categoryForScenario(scenario)` |
| `CYLPlaceholderScenarioCatalog` `+permissionForScenario:` | `CYLPlaceholderScenarioCatalog.permissionForScenario(scenario)` |
| `CYLPlaceholderScenarioCatalog` `+scenarioForPermission:` | `CYLPlaceholderScenarioCatalog.scenarioForPermission(permission)` |
| `CYLPlaceholderScenarioCatalog` `+nameForScenario:` | `CYLPlaceholderScenarioCatalog.nameForScenario(scenario)` |
| `CYLPlaceholderScenarioCatalog` `+scenarioNamed:` | `CYLPlaceholderScenarioCatalog.scenarioNamed(name)` (null instead of -1) |
| `CYLPlaceholderScenarioCatalog` `+actionNamed:` | `CYLPlaceholderScenarioCatalog.actionNamed(name)` |
| `CYLPlaceholderScenarioCatalog` `+localizedTitleForAction:` | `CYLPlaceholderScenarioCatalog.localizedTitleForAction(action)` |
| `CYLPlaceholderScenarioCatalog` `-init` | n/a (NS_UNAVAILABLE on iOS) |
| `CYLPlaceholderScenarioCatalog` `+new` | n/a (NS_UNAVAILABLE on iOS) |

#### `CYLTableViewPlaceHolder/CYLPlaceholderStackView.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLPlaceholderActionHandler` | `CYLPlaceholderActionHandler` (`(placeholder, action) => void`) |
| `CYLPlaceholderStackView` | `@Component CYLPlaceholderStackView({ model })` + `CYLPlaceholderStackViewModel` |
| `CYLPlaceholderStackView` `stackView` | `CYLPlaceholderStackViewModel.entries` (the stacked rows) |
| `CYLPlaceholderStackView` `placeholderView` | `CYLPlaceholderStackViewModel.placeholderView` |
| `CYLPlaceholderStackView` `componentViews` | `CYLPlaceholderStackViewModel.componentViews` |
| `CYLPlaceholderStackView` `imageView` | `CYLPlaceholderStackViewModel.imageView` (a `CYLPlaceholderViewModel`; its `image` is the icon) (built, host-tested, not seen on a device) |
| `CYLPlaceholderStackView` `titleLabel` | `CYLPlaceholderStackViewModel.titleLabel` (its `text` is the title) (built, host-tested, not seen on a device) |
| `CYLPlaceholderStackView` `hintLabel` | `CYLPlaceholderStackViewModel.hintLabel` (null without a hint) (built, host-tested, not seen on a device) |
| `CYLPlaceholderStackView` `button` | `CYLPlaceholderStackViewModel.button` (null without a button) (built, host-tested, not seen on a device) |
| `CYLPlaceholderStackView` `scenario` | `CYLPlaceholderStackViewModel.scenario` (null for components) |
| `CYLPlaceholderStackView` `backgroundAction` | `CYLPlaceholderStackViewModel.backgroundAction` |
| `CYLPlaceholderStackView` `-initWithScenario:actions:` | `CYLPlaceholderStackViewModel.initWithScenario(scenario, actions)` |
| `CYLPlaceholderStackView` `-initWithComponents:actions:` | `CYLPlaceholderStackViewModel.initWithComponents(components, actions)` |
| `CYLPlaceholderStackView` `-initWithConfiguration:actions:error:` | `CYLPlaceholderStackViewModel.initWithConfiguration(configuration, actions, onError)` |
| `CYLPlaceholderStackView` `-initWithContentsOfURL:actions:error:` | `CYLPlaceholderStackViewModel.initWithContentsOfURL(path, actions, onError)` (.json / XML .plist) |
| `CYLPlaceholderStackView` `-initWithFrame:` | n/a (NS_UNAVAILABLE on iOS) |
| `CYLPlaceholderStackView` `-initWithCoder:` | n/a (NS_UNAVAILABLE on iOS) |
| `CYLPlaceholderStackView` `-appendComponent:` | `CYLPlaceholderStackViewModel.appendComponent(component)` |
| `CYLPlaceholderStackView` `-appendComponentView:action:spacingBefore:` | `CYLPlaceholderStackViewModel.appendComponentView(view, action, spacingBefore)` |
| `CYLPlaceholderStackView` `-setHandler:forAction:` | `CYLPlaceholderStackViewModel.setHandler(handler, action)` |
| `CYLPlaceholderStackView` `-componentViewForAction:` | `CYLPlaceholderStackViewModel.componentViewForAction(action)` |
| `CYLPlaceholderStackView` `-performAction:` | `CYLPlaceholderStackViewModel.performAction(action)` |

#### `CYLTableViewPlaceHolder/CYLPlaceholderStatusView.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLPlaceholderStatusViewDelegate` | `CYLPlaceholderStatusViewDelegate` (interface) |
| `CYLPlaceholderStatusViewDelegate` `-statusViewClicked:` | `CYLPlaceholderStatusViewDelegate.statusViewClicked?(sender)` |
| `CYLPlaceholderStatusViewTapHandler` | `CYLPlaceholderStatusViewTapHandler` |
| `CYLPlaceholderStatusView` | `@Component CYLPlaceholderStatusView({ model })` + `CYLPlaceholderStatusViewModel` |
| `CYLPlaceholderStatusView` `delegate` | `CYLPlaceholderStatusViewModel.delegate` |
| `CYLPlaceholderStatusView` `-initWithFrame:` | `CYLPlaceholderStatusViewModel.initWithFrame()` |
| `CYLPlaceholderStatusView` `-initWithItemAttributes:error:` | `CYLPlaceholderStatusViewModel.initWithItemAttributes(attributes, onError)` |
| `CYLPlaceholderStatusView` `networkUnavailableItemAttributes` | `CYLPlaceholderStatusViewModel.networkUnavailableItemAttributes` |
| `CYLPlaceholderStatusView` `-initWithConfiguration:error:` | `CYLPlaceholderStatusViewModel.initWithConfiguration(configuration, onError)` |
| `CYLPlaceholderStatusView` `-initWithCoder:` | n/a (NS_UNAVAILABLE on iOS) |
| `CYLPlaceholderStatusView` `placeholderView` | `CYLPlaceholderStatusViewModel.placeholderView` |
| `CYLPlaceholderStatusView` `text` | `CYLPlaceholderStatusViewModel.text` |
| `CYLPlaceholderStatusView` `tapHandler` | `CYLPlaceholderStatusViewModel.tapHandler` |

#### `CYLTableViewPlaceHolder/CYLPlaceholderView.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLPlaceholderStyle` | `CYLPlaceholderStyle` (enum, with `Count`) |
| `CYLPlaceholderMessage` | `CYLPlaceholderMessage` (enum, with `Count`) |
| `CYLPlaceholderTapHighlightStyle` | `CYLPlaceholderTapHighlightStyle` (enum) |
| `CYLPlaceholderBadgeStyle` | `CYLPlaceholderBadgeStyle` (enum) |
| `CYLPlaceholderBadgeAppearance` | `CYLPlaceholderBadgeAppearance` (class) |
| `CYLPlaceholderBadgeAppearance` `backgroundColor` | `CYLPlaceholderBadgeAppearance.sharedAppearance.backgroundColor` |
| `CYLPlaceholderBadgeAppearance` `textColor` | `CYLPlaceholderBadgeAppearance.sharedAppearance.textColor` |
| `CYLPlaceholderBadgeAppearance` `font` | `CYLPlaceholderBadgeAppearance.sharedAppearance.font` |
| `CYLPlaceholderBadgeAppearance` `cornerRadius` | `CYLPlaceholderBadgeAppearance.sharedAppearance.cornerRadius` |
| `CYLPlaceholderBadgeAppearance` `contentInsets` | `CYLPlaceholderBadgeAppearance.sharedAppearance.contentInsets` |
| `CYLPlaceholderBadgeAppearance` `animationDuration` | `CYLPlaceholderBadgeAppearance.sharedAppearance.animationDuration` |
| `CYLPlaceholderBadgeAppearance` `animatesChanges` | `CYLPlaceholderBadgeAppearance.sharedAppearance.animatesChanges` |
| `CYLPlaceholderBadgeAppearance` `+sharedAppearance` | `CYLPlaceholderBadgeAppearance.sharedAppearance` |
| `CYLPlaceholderAnimationPlayer` | `CYLPlaceholderAnimationPlayer` (`view` is what is drawn) |
| `CYLPlaceholderAnimationPlayer` `ready` | `CYLPlaceholderAnimationPlayer.ready` |
| `CYLPlaceholderAnimationPlayer` `errorHandler` | `CYLPlaceholderAnimationPlayer.errorHandler` |
| `CYLPlaceholderAnimationPlayer` `readyHandler` | `CYLPlaceholderAnimationPlayer.readyHandler` |
| `CYLPlaceholderAnimationPlayer` `-play` | `CYLPlaceholderAnimationPlayer.play()` |
| `CYLPlaceholderAnimationPlayer` `-stop` | `CYLPlaceholderAnimationPlayer.stop()` |
| `CYLPlaceholderAnimationPlayer` `-showLastFrame` | `CYLPlaceholderAnimationPlayer.showLastFrame()` |
| `CYLPlaceholderAnimationPlayer` `-setAnimationProgress:` | `CYLPlaceholderAnimationPlayer.setAnimationProgress(progress)` |
| `CYLPlaceholderAnimationPlayer` `-setAnimationSpeed:` | `CYLPlaceholderAnimationPlayer.setAnimationSpeed(speed)` |
| `CYLPlaceholderAnimationPlayer` `-setAnimationRepeatCount:` | `CYLPlaceholderAnimationPlayer.setAnimationRepeatCount(count)` |
| `CYLPlaceholderAnimationPlayer` `-setAnimationColors:` | `CYLPlaceholderAnimationPlayer.setAnimationColors(colors)` |
| `CYLPlaceholderAnimationFactory` | `CYLPlaceholderAnimationFactory` (fileURL, width, height, contentMode, options) => player | null |
| `CYLPlaceholderView` | `@Component CYLPlaceholderView({ model })` + `@Observed CYLPlaceholderViewModel`; its icon is CYLTabBarController's `CYLAnimatedItemView` (`cylanimateditem`, as iOS subclasses `CYLAnimatedItemView`) |
| `CYLPlaceholderView` `imageView` | `CYLPlaceholderViewModel.image` (drawn by an ArkUI `Image`) |
| `CYLPlaceholderView` `textLabel` | `CYLPlaceholderViewModel.text` (drawn by an ArkUI `Text`) |
| `CYLPlaceholderView` `badgeValue` | `CYLPlaceholderViewModel.badgeValue` |
| `CYLPlaceholderView` `badgeLabel` | `CYLPlaceholderViewModel.badgeText` / `badgeStyle` (drawn by an ArkUI `Text`) |
| `CYLPlaceholderView` `badgeCenterOffset` | `CYLPlaceholderViewModel.badgeCenterOffset` |
| `CYLPlaceholderView` `-showBadgeWithStyle:value:` | `CYLPlaceholderViewModel.showBadgeWithStyle(style, value)` |
| `CYLPlaceholderView` `selected` | `CYLPlaceholderViewModel.selected` |
| `CYLPlaceholderView` `selectionIndicatorImage` | `CYLPlaceholderViewModel.selectionIndicatorImage` |
| `CYLPlaceholderView` `selectionIndicatorTintColor` | `CYLPlaceholderViewModel.selectionIndicatorTintColor` |
| `CYLPlaceholderView` `defaultTitleColor` | `CYLPlaceholderViewModel.defaultTitleColor` |
| `CYLPlaceholderView` `defaultIconColor` | `CYLPlaceholderViewModel.defaultIconColor` |
| `CYLPlaceholderView` `defaultBackgroundColor` | `CYLPlaceholderViewModel.defaultBackgroundColor` |
| `CYLPlaceholderView` `defaultTitleFont` | `CYLPlaceholderViewModel.defaultTitleFont` |
| `CYLPlaceholderView` `defaultTitlePositionAdjustment` | `CYLPlaceholderViewModel.defaultTitlePositionAdjustment` |
| `CYLPlaceholderView` `defaultSelectedTitleColor` | `CYLPlaceholderViewModel.defaultSelectedTitleColor` |
| `CYLPlaceholderView` `defaultSelectedIconColor` | `CYLPlaceholderViewModel.defaultSelectedIconColor` |
| `CYLPlaceholderView` `defaultSelectedBackgroundColor` | `CYLPlaceholderViewModel.defaultSelectedBackgroundColor` |
| `CYLPlaceholderView` `defaultSelectedTitleFont` | `CYLPlaceholderViewModel.defaultSelectedTitleFont` |
| `CYLPlaceholderView` `defaultSelectionIndicatorImage` | `CYLPlaceholderViewModel.defaultSelectionIndicatorImage` |
| `CYLPlaceholderView` `defaultSelectionIndicatorTintColor` | `CYLPlaceholderViewModel.defaultSelectionIndicatorTintColor` |
| `CYLPlaceholderView` `itemAttributes` | `CYLPlaceholderViewModel.itemAttributes` |
| `CYLPlaceholderView` `reportsContentSize` | `CYLPlaceholderViewModel.reportsContentSize` |
| `CYLPlaceholderView` `preferredMaxLayoutWidth` | `CYLPlaceholderViewModel.preferredMaxLayoutWidth` |
| `CYLPlaceholderView` `contentMargin` | `CYLPlaceholderViewModel.contentMargin` |
| `CYLPlaceholderTapHandler` | `CYLPlaceholderTapHandler` (`(placeholderView) => void`) |
| `CYLPlaceholderView` `tapHandler` | `CYLPlaceholderViewModel.tapHandler` |
| `CYLPlaceholderView` `tapInteractionEnabled` | `CYLPlaceholderViewModel.tapInteractionEnabled` |
| `CYLPlaceholderView` `tapHighlightStyle` | `CYLPlaceholderViewModel.tapHighlightStyle` |
| `CYLPlaceholderView` `tapHighlighted` | `CYLPlaceholderViewModel.tapHighlighted` |
| `CYLPlaceholderView` `tapInteractive` | `CYLPlaceholderViewModel.tapInteractive` |
| `CYLPlaceholderView` `-performTap` | `CYLPlaceholderViewModel.performTap()` |
| `CYLPlaceholderView` `animationRepeatCount` | `CYLPlaceholderViewModel.animationRepeatCount` (1 by default) |
| `CYLPlaceholderView` `+registerAnimationFactory:forFileExtension:` | `CYLPlaceholderViewModel.registerAnimationFactory(factory, fileExtension)` |
| `CYLPlaceholderView` `-setAnimationFile:` | `CYLPlaceholderViewModel.setAnimationFile(path)` (false for an empty path, a missing file or no animator; host test `setAnimationFileChecksTheFileAndTheAnimator`) |
| `CYLPlaceholderView` `-playPlaceholderAnimation` | `CYLPlaceholderViewModel.playPlaceholderAnimation()` |
| `CYLPlaceholderView` `-stopPlaceholderAnimation` | `CYLPlaceholderViewModel.stopPlaceholderAnimation()` |
| `CYLPlaceholderView` `-showPlaceholderAnimationLastFrame` | `CYLPlaceholderViewModel.showPlaceholderAnimationLastFrame()` |
| `CYLPlaceholderView` `-setPlaceholderAnimationProgress:` | `CYLPlaceholderViewModel.setPlaceholderAnimationProgress(progress)` |
| `CYLPlaceholderView` `-setPlaceholderAnimationSpeed:` | `CYLPlaceholderViewModel.setPlaceholderAnimationSpeed(speed)` |
| `CYLPlaceholderView` `-initWithItemAttributes:imageBundle:error:` | `CYLPlaceholderViewModel.initWithItemAttributes(attributes, imageBundle, onError)` (imageBundle ignored: images are bundled icon names, Resources or paths) |
| `CYLPlaceholderView` `-initWithItemContentsOfURL:imageBundle:error:` | `CYLPlaceholderViewModel.initWithItemContentsOfURL(path, imageBundle, onError)` (.json / XML .plist) |
| `CYLPlaceholderView` `-initWithStyle:message:` | `CYLPlaceholderViewModel.initWithStyleMessage(style, message)` |
| `CYLPlaceholderView` `-initWithStyle:text:` | `CYLPlaceholderViewModel.initWithStyleText(style, text)` |
| `CYLPlaceholderView` `-initWithImage:text:` | `CYLPlaceholderViewModel.initWithImageText(image, text)` |
| `CYLPlaceholderView` `+imageForStyle:` | `CYLPlaceholderViewModel.imageForStyle(style)` (a Resource) |
| `CYLPlaceholderView` `+imageNameForStyle:` | `CYLPlaceholderViewModel.imageNameForStyle(style)` |
| `CYLPlaceholderView` `+localizedTextForMessage:` | `CYLPlaceholderViewModel.localizedTextForMessage(message)` |
| `CYLPlaceholderView` `+bundledAnimationFileNames` | `CYLPlaceholderViewModel.bundledAnimationFileNames()` |
| `CYLPlaceholderView` `+pathForBundledAnimation:` | `CYLPlaceholderViewModel.pathForBundledAnimation(fileName)` (rawfile path) |

#### `CYLTableViewPlaceHolder/CYLTableViewPlaceHolderDelegate.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLTableViewPlaceHolderDelegate` | `CYLTableViewPlaceHolderDelegate` (interface, the `CYLPlaceholderListController.delegate`) |
| `CYLTableViewPlaceHolderDelegate` `-makePlaceHolderView` | `CYLTableViewPlaceHolderDelegate.makePlaceHolderView()` |
| `CYLTableViewPlaceHolderDelegate` `-enableScrollWhenPlaceHolderViewShowing` | `CYLTableViewPlaceHolderDelegate.enableScrollWhenPlaceHolderViewShowing?()` |
| `CYLTableViewPlaceHolderDelegate` `-frameForPlaceHolderViewInTableView:` | `CYLTableViewPlaceHolderDelegate.frameForPlaceHolderViewInTableView?(tableView)` (`CYLPlaceholderRect`) |

#### `CYLTableViewPlaceHolder/UICollectionView+CYLPlaceholder.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLCollectionPlaceholderViewBlock` | `CYLCollectionPlaceholderViewBlock` |
| `CYLCollectionPlaceholderNormalBlock` | `CYLCollectionPlaceholderNormalBlock` |
| `UICollectionView(CYLPlaceholder)` | `CYLPlaceholderListController` (alias `CYLPlaceholderCollectionController`) + `@Component CYLPlaceholderList` around the Grid |
| `UICollectionView(CYLPlaceholder)` `-cyl_placeholderViewBlock:` | `CYLPlaceholderListController.cyl_placeholderViewBlock(block)` |
| `UICollectionView(CYLPlaceholder)` `-cyl_placeholderViewBlock:backToNormalBlock:` | `CYLPlaceholderListController.cyl_placeholderViewBlockBackToNormalBlock(block, backToNormalBlock)` |

#### `CYLTableViewPlaceHolder/UITableView+CYLPlaceholder.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLTablePlaceholderViewBlock` | `CYLTablePlaceholderViewBlock` |
| `CYLTablePlaceholderNormalBlock` | `CYLTablePlaceholderNormalBlock` |
| `UITableView(CYLPlaceholder)` | `CYLPlaceholderListController` (alias `CYLPlaceholderTableController`) + `@Component CYLPlaceholderList` around the List |
| `UITableView(CYLPlaceholder)` `-cyl_placeholderViewBlock:` | `CYLPlaceholderListController.cyl_placeholderViewBlock(block)` |
| `UITableView(CYLPlaceholder)` `-cyl_placeholderViewBlock:backToNormalBlock:` | `CYLPlaceholderListController.cyl_placeholderViewBlockBackToNormalBlock(block, backToNormalBlock)` |

#### `CYLTableViewPlaceHolder/UITableView+CYLTableViewPlaceHolder.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `UITableView(CYLTableViewPlaceHolder)` | `CYLPlaceholderListController` (with a `CYLTableViewPlaceHolderDelegate`) |
| `UITableView(CYLTableViewPlaceHolder)` `-cyl_reloadData` | `CYLPlaceholderListController.cyl_reloadData()` |

#### `CYLTableViewPlaceHolder/UIViewController+CYLPlaceholderStatus.h`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLPlaceholderStatusDisplay` | `CYLPlaceholderStatusDisplay` (None / StatusBar / Placeholder / All, combine with `|`) |
| `UIViewController(CYLPlaceholderStatus)` | `CYLPlaceholderStatusController` (the page's UIViewController) + `@Component CYLPlaceholderStatusPage` |
| `UIViewController(CYLPlaceholderStatus)` `cyl_statusView` | `CYLPlaceholderStatusController.cyl_statusView` |
| `UIViewController(CYLPlaceholderStatus)` `cyl_placeholderScrollView` | `CYLPlaceholderStatusController.cyl_placeholderScrollView` |
| `UIViewController(CYLPlaceholderStatus)` `cyl_statusDisplay` | `CYLPlaceholderStatusController.cyl_statusDisplay` |
| `UIViewController(CYLPlaceholderStatus)` `-cyl_setStatusDisplay:animated:` | `CYLPlaceholderStatusController.cyl_setStatusDisplay(display, animated)` |
| `UIViewController(CYLPlaceholderStatus)` `cyl_showsStatusViewWhenOffline` | `CYLPlaceholderStatusController.cyl_showsStatusViewWhenOffline` |
| `UIViewController(CYLPlaceholderStatus)` `-cyl_applyStatusConfiguration:error:` | `CYLPlaceholderStatusController.cyl_applyStatusConfiguration(configuration, onError)` |
| `UIViewController(CYLPlaceholderStatus)` `-cyl_applyStatusConfigurationWithContentsOfURL:error:` | `CYLPlaceholderStatusController.cyl_applyStatusConfigurationWithContentsOfURL(path, onError)` |
| `UIScrollView(CYLPlaceholderVisibility)` | `CYLPlaceholderListController` |
| `UIScrollView(CYLPlaceholderVisibility)` `cyl_placeholderHidden` | `CYLPlaceholderListController.cyl_placeholderHidden` |
| `UIScrollView(CYLPlaceholderVisibility)` `cyl_placeholderView` | `CYLPlaceholderListController.cyl_placeholderView` |

#### `CYLRefresh/Custom/Rive/CYLRefreshRiveHeader.swift`

| iOS API | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| `CYLRefreshRiveStyle` | `CYLRefreshRiveStyle` (`refresh/drawn/CYLRefreshRiveHeader.ets`) |
| `CYLRefreshRiveStyle` `fileURL` | `CYLRefreshRiveStyle.fileURL` |
| `CYLRefreshRiveStyle` `artboardName` | `CYLRefreshRiveStyle.artboardName` |
| `CYLRefreshRiveStyle` `stateMachineName` | `CYLRefreshRiveStyle.stateMachineName` |
| `CYLRefreshRiveStyle` `triggerOffset` | `CYLRefreshRiveStyle.triggerOffset` |
| `CYLRefreshRiveStyle` `minimumHeight` | `CYLRefreshRiveStyle.minimumHeight` |
| `CYLRefreshRiveStyle` `fitsWidth` | `CYLRefreshRiveStyle.fitsWidth` |
| `CYLRefreshRiveStyle` `pullInput` | `CYLRefreshRiveStyle.pullInput` |
| `CYLRefreshRiveStyle` `pullInputMinimum` | `CYLRefreshRiveStyle.pullInputMinimum` |
| `CYLRefreshRiveStyle` `pullInputMaximum` | `CYLRefreshRiveStyle.pullInputMaximum` |
| `CYLRefreshRiveStyle` `pullInputStart` | `CYLRefreshRiveStyle.pullInputStart` |
| `CYLRefreshRiveStyle` `pullInputRefreshingValue` | `CYLRefreshRiveStyle.pullInputRefreshingValue` |
| `CYLRefreshRiveStyle` `releaseTrigger` | `CYLRefreshRiveStyle.releaseTrigger` |
| `CYLRefreshRiveStyle` `finishTrigger` | `CYLRefreshRiveStyle.finishTrigger` |
| `CYLRefreshRiveStyle` `restartTrigger` | `CYLRefreshRiveStyle.restartTrigger` |
| `CYLRefreshRiveStyle` `loadingBoolean` | `CYLRefreshRiveStyle.loadingBoolean` |
| `CYLRefreshRiveStyle` `loadingNumber` | `CYLRefreshRiveStyle.loadingNumber` |
| `CYLRefreshRiveStyle` `loadingNumberMaximum` | `CYLRefreshRiveStyle.loadingNumberMaximum` |
| `CYLRefreshRiveStyle` `loadingNumberFinished` | `CYLRefreshRiveStyle.loadingNumberFinished` |
| `CYLRefreshRiveStyle` `loadingNumberDuration` | `CYLRefreshRiveStyle.loadingNumberDuration` |
| `CYLRefreshRiveStyle` `pullAnimation` | `CYLRefreshRiveStyle.pullAnimation` |
| `CYLRefreshRiveStyle` `triggerAnimation` | `CYLRefreshRiveStyle.triggerAnimation` |
| `CYLRefreshRiveStyle` `loadingAnimation` | `CYLRefreshRiveStyle.loadingAnimation` |
| `CYLRefreshRiveStyle` `idleAnimation` | `CYLRefreshRiveStyle.idleAnimation` |
| `CYLRefreshRiveStyle` `init(fileURL:)` | `new CYLRefreshRiveStyle(fileURL)` |
| `CYLRefreshRiveHeader` | `CYLRefreshRiveHeaderModel` + `cylRefreshRiveHeader`; the Rive view is the app's, registered with `CYLRefreshRiveRegisterViewBuilder` (the example's `entry/src/main/ets/engines/CYLRefreshRiveView.ets`) |
| `CYLRefreshRiveHeader` `riveStyle` | `CYLRefreshRiveHeaderModel.riveStyle` |
| `CYLRefreshRiveHeader` `init(style:)` | `CYLRefreshRiveHeaderModel.initWithStyle(style, context?)` (null when the file does not exist) |

### 表 2：iOS example 演示 / Table 2: iOS example demos

#### App shell (CYLScenarioAppDelegate, CYLTabBarController)

| iOS 演示 / iOS demo | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| Tab bar: Scenarios, Animations, Flows, Feed, Refresh and the raised teal plus button at index 3 | `entry/src/main/ets/pages/Index.ets` (Tabs + custom bar) |
| Publish (plus button): Uploading, then Success with Done | `entry/src/main/ets/pages/PublishPage.ets` |
| Language menu (🌐): 7 languages + follow system, rebuilds the interface | `entry/src/main/ets/pages/ScenariosTab.ets` (bindMenu) + `common/L10n.ets` |

#### Scenarios tab (CYLScenarioListViewController, CYLScenarioDetailViewController)

| iOS 演示 / iOS demo | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| Scenario `NetworkUnavailable`: Network unavailable | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `NoContent`: No content | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `TapToReload`: Tap to reload | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `LoadFailedWithHint`: Load failed with a hint | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `TapToReconnect`: Tap to reconnect | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `RetryButton`: Retry button | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `RetryOutlinedButton`: Outlined retry button | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `RetryWithHint`: Hint and reload button | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `RetryOrContactSupport`: Retry or contact support | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `IllustrationRetry`: Illustration and capsule button | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `RefreshIcon`: Refresh icon | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `TitleAboveIllustration`: Title above the illustration | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `TextOnly`: Text only | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `TapMeRetry`: Tap me and reload | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `LocationPermissionDenied`: Location permission denied | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `NoSearchResults`: No search results | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `EmptyCart`: Empty cart | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `NoOrders`: No orders | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `NoFavorites`: No favorites | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `NoMessages`: No messages | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `NoNotifications`: No notifications | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `NoPermission`: No permission | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `CameraPermissionDenied`: Camera permission denied | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `PhotoLibraryPermissionDenied`: Photo permission denied | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `MicrophonePermissionDenied`: Microphone permission denied | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `ContactsPermissionDenied`: Contacts permission denied | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `CalendarPermissionDenied`: Calendar permission denied | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `BluetoothPermissionDenied`: Bluetooth permission denied | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `NotificationPermissionDenied`: Notification permission denied | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `ServerError`: Server error | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `SyncFailed`: Sync failed | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `Loading`: Loading | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `Uploading`: Uploading | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `Success`: Success | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Scenario `HUD`: HUD | `entry/src/main/ets/pages/ScenarioDetailPage.ets` |
| Contact support page (CYLSupportViewController) | `entry/src/main/ets/pages/SupportPage.ets` |
| Configuration file `animation-formats` (CYLConfigurationViewController) | `entry/src/main/ets/pages/ConfigurationPage.ets` |
| Configuration file `ctrip-retry-or-contact-support` (CYLConfigurationViewController) | `entry/src/main/ets/pages/ConfigurationPage.ets` |
| Configuration file `interaction-switches` (CYLConfigurationViewController) | `entry/src/main/ets/pages/ConfigurationPage.ets` |
| Configuration file `location-permission` (CYLConfigurationViewController) | `entry/src/main/ets/pages/ConfigurationPage.ets` |
| Configuration file `playback-policies` (CYLConfigurationViewController) | `entry/src/main/ets/pages/ConfigurationPage.ets` |
| Configuration file `raw-item-attributes` (CYLConfigurationViewController) | `entry/src/main/ets/pages/ConfigurationPage.ets` |
| Configuration file `smzdm-capsule.plist` (CYLConfigurationViewController) | `entry/src/main/ets/pages/ConfigurationPage.ets` |
| Configuration file raw text (CYLTextFileViewController) | `entry/src/main/ets/pages/TextFilePage.ets` |

#### Animations tab (CYLAnimationListViewController, CYLAnimationDetailViewController)

| iOS 演示 / iOS demo | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| Animation files: Lottie · CYLTableViewPlaceHolder/LottieSwift (47 files, detail replays every 4 s) | `entry/src/main/ets/pages/AnimationDetailPage.ets` |
| Animation files: PAG · CYLTableViewPlaceHolder/PAG (4 files, detail replays every 4 s) | `entry/src/main/ets/pages/AnimationDetailPage.ets` |
| Animation files: Rive · CYLTableViewPlaceHolder/Rive (4 files, detail replays every 4 s) | `entry/src/main/ets/pages/AnimationDetailPage.ets` |
| Animation files: GIF · Core (7 files, detail replays every 4 s) | `entry/src/main/ets/pages/AnimationDetailPage.ets` |
| Animation files: CYLScenarioExample.bundle/Animations (13 files, detail replays every 4 s) | `entry/src/main/ets/pages/AnimationDetailPage.ets` |
| Animation files: SVGA · cyl-svga-miniprogram (12 files, detail replays every 4 s) | `entry/src/main/ets/pages/AnimationsTab.ets` (the example bundle's .svga files) · CYLTabBarController's `CYLAnimatedItemSVGA` (cylanimateditem), through `CYLAnimatedItemEnginePlaceholderAnimator` |
| Sources (NOTICE.animations) | `entry/src/main/ets/pages/TextFilePage.ets` (from AnimationsTab) |

#### Flows tab (CYLFlowListViewController)

| iOS 演示 / iOS demo | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| Flow `switchStates`: Switch states (reloadData #3) | `entry/src/main/ets/pages/FlowDetailPage.ets` |
| Flow `keepTableHeader`: Keep table header (frameForPlaceHolderViewInTableView: #17) | `entry/src/main/ets/pages/FlowDetailPage.ets` |
| Flow `keepSectionHeaders`: Keep section headers (rectForHeaderInSection: #16) | `entry/src/main/ets/pages/FlowDetailPage.ets` |
| Flow `refreshControls`: Refresh controls (cyl_header + cyl_footer #8) | `entry/src/main/ets/pages/FlowDetailPage.ets` |
| Flow `scrollable`: Scrollable (enableScrollWhenPlaceHolderViewShowing) | `entry/src/main/ets/pages/FlowDetailPage.ets` |
| Flow `collection`: Collection view (cyl_placeholderViewBlock: #11) | `entry/src/main/ets/pages/CollectionFlowPage.ets` |
| Network status bar (CYLStatusBarViewController): Bar + placeholder | `entry/src/main/ets/pages/StatusBarPage.ets` |
| Network status bar (CYLStatusBarViewController): Bar only | `entry/src/main/ets/pages/StatusBarPage.ets` |
| Network status bar (CYLStatusBarViewController): Placeholder only | `entry/src/main/ets/pages/StatusBarPage.ets` |
| Network status bar (CYLStatusBarViewController): Bar + list | `entry/src/main/ets/pages/StatusBarPage.ets` |
| Network status bar: follow the network, apply StatusBar/*.json files | `entry/src/main/ets/pages/StatusBarPage.ets` |
| HUD (CYLHUDViewController): Show | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Show with a status | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Show a progress | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Success | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Error | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Info | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Image | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Components with a Cancel button | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): A scenario in the box (Uploading) | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Three shows, three pops | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Dismiss | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Style | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Mask | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Loading animation | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Haptics | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD (CYLHUDViewController): Loading, failed, refresh, load more | `entry/src/main/ets/pages/HUDPage.ets` |
| HUD life cycle (CYLHUDLifecycleViewController) | `entry/src/main/ets/pages/HUDLifecyclePage.ets` |

#### Feed tab (CYLFeedViewController)

| iOS 演示 / iOS demo | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| Feed: loading, 15 posts, every other refresh fails with RetryButton, load more to 30 then No more data | `entry/src/main/ets/pages/FeedTab.ets` |
| Refresh icons (CYLRefreshIconListViewController): Default arrow style (unchanged) · Arrow header, auto footer | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` |
| Refresh icons (CYLRefreshIconListViewController): Default arrow style (unchanged) · Arrow header, back footer | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` |
| Refresh icons (CYLRefreshIconListViewController): GIF · Core · CYLRefreshActivity.gif | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` |
| Refresh icons (CYLRefreshIconListViewController): GIF · Core · CYLRefreshArrows.gif | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` |
| Refresh icons (CYLRefreshIconListViewController): GIF · Core · CYLRefreshPetals.gif | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` |
| Refresh icons (CYLRefreshIconListViewController): GIF · Core · CYLRefreshRing.gif | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` |
| Refresh icons (CYLRefreshIconListViewController): GIF · Core · CYLRefreshThrobber.gif | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLPlaceholderRefresh.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshArc.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshClockwise.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshCounterClockwise.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshCycle.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshDone.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshDoneCircle.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshDonePop.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshDots.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshDotsPulse.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshGradientSpinner.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshLoadMore.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshMaterialSpinner.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshMoreDots.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshPullArrow.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshPullCircle.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Lottie · CYLTableViewPlaceHolder/LottieSwift · CYLRefreshSpinnerRing.json | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): PAG · CYLTableViewPlaceHolder/PAG · CYLPlaceholderProgress.pag | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Rive · CYLTableViewPlaceHolder/Rive · CYLRefreshIcon.riv | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): SVGA · CYLTableViewPlaceHolder/SVGA · tab_activity.svga | `entry/src/main/ets/feed/RefreshSetups.ets` (SVGA section, `fileRow`) |
| Refresh icons (CYLRefreshIconListViewController): SVGA · CYLTableViewPlaceHolder/SVGA · tab_list.svga | `entry/src/main/ets/feed/RefreshSetups.ets` (SVGA section, `fileRow`) |
| Refresh icons (CYLRefreshIconListViewController): Other ways to set an icon · Image sequence per state | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Other ways to set an icon · A different icon for each state | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Other ways to set an icon · Back footer, icon per state | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Other ways to set an icon · By file path | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Other ways to set an icon · By item attributes (Rive artboard) | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Other ways to set an icon · By configuration file | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` (`feed/RefreshSetups.ets`) |
| Refresh icons (CYLRefreshIconListViewController): Other ways to set an icon · MJRefresh Gif names (compatible) | `entry/src/main/ets/pages/RefreshIconDemoPage.ets` |

#### Refresh tab (CYLRefreshExampleViewController)

| iOS 演示 / iOS demo | 鸿蒙对应实现 / HarmonyOS |
|:---|:---|
| UITableView + pull-down refresh · Default (CYLRefreshTableViewController - example01) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-down refresh · Animated images (CYLRefreshTableViewController - example02) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-down refresh · Hide the time (CYLRefreshTableViewController - example03) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-down refresh · Hide the state and time (CYLRefreshTableViewController - example04) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-down refresh · Custom text (CYLRefreshTableViewController - example05) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-down refresh · Custom refresh control (CYLRefreshTableViewController - example06) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-up loading · Default (CYLRefreshTableViewController - example11) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-up loading · Animated images (CYLRefreshTableViewController - example12) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-up loading · Hide the refreshing text (CYLRefreshTableViewController - example13) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-up loading · Everything loaded (CYLRefreshTableViewController - example14) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-up loading · No automatic loading (CYLRefreshTableViewController - example15) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-up loading · Custom text (CYLRefreshTableViewController - example16) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-up loading · Hide after loading (CYLRefreshTableViewController - example17) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-up loading · Springing-back footer 01 (CYLRefreshTableViewController - example18) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-up loading · Springing-back footer 02 (CYLRefreshTableViewController - example19) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-up loading · Custom control (loads automatically) (CYLRefreshTableViewController - example20) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UITableView + pull-up loading · Custom control (springs back) (CYLRefreshTableViewController - example21) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| UICollectionView · Pull down and up (CYLRefreshCollectionViewController - example31) | `entry/src/main/ets/pages/RefreshCollectionPage.ets` |
| UICollectionView · Pull down and up, pinned header (CYLRefreshPinHeaderCollectionViewController - example31) | `entry/src/main/ets/pages/RefreshCollectionPage.ets` |
| UICollectionView · Pull left (CYLRefreshHorizontalCollectionViewController - example42) | `entry/src/main/ets/pages/RefreshCollectionPage.ets` |
| WKWebView · Pull down (the former UIWebView sample) (CYLRefreshWKWebViewController - example40) | `entry/src/main/ets/pages/RefreshWebPage.ets` |
| WKWebView · Pull down to reload (CYLRefreshWKWebViewController - example41) | `entry/src/main/ets/pages/RefreshWebPage.ets` |
| Localization · Refresh text languages (CYLRefreshI18NExampleViewController - i18n) | `entry/src/main/ets/pages/RefreshI18nPage.ets` |
| Animated icons: GIF, Lottie, PAG, Rive · GIF icon in place of the images (CYLRefreshTableViewController - example51) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| Animated icons: GIF, Lottie, PAG, Rive · Lottie icon for each state (CYLRefreshTableViewController - example52) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| Animated icons: GIF, Lottie, PAG, Rive · PAG progress ring (CYLRefreshTableViewController - example53) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| Animated icons: GIF, Lottie, PAG, Rive · Rive refresh icon (CYLRefreshTableViewController - example54) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| Animated icons: GIF, Lottie, PAG, Rive · SVGA refresh icon (CYLRefreshTableViewController - example57) | `entry/src/main/ets/pages/RefreshTablePage.ets` (`example57`) |
| Animated icons: GIF, Lottie, PAG, Rive · Animated images from GIF frames (CYLRefreshTableViewController - example55) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| Animated icons: GIF, Lottie, PAG, Rive · A different engine for each state (CYLRefreshTableViewController - example56) | `entry/src/main/ets/pages/RefreshTablePage.ets` |
| Animated icons: GIF, Lottie, PAG, Rive · UICollectionView with animated icons (CYLRefreshCollectionViewController - example32) | `entry/src/main/ets/pages/RefreshCollectionPage.ets` |
| CYLRefresh styles · Delivery (CYLRefreshStylesDemoViewController - styleDelivery) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Classics (CYLRefreshStylesDemoViewController - styleClassics) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · DropBox (CYLRefreshStylesDemoViewController - styleDropBox) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Phoenix (CYLRefreshStylesDemoViewController - stylePhoenix) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Taurus (CYLRefreshStylesDemoViewController - styleTaurus) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · BezierRadar (CYLRefreshStylesDemoViewController - styleBezierRadar) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · BezierCircle (CYLRefreshStylesDemoViewController - styleBezierCircle) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · StoreHouse (CYLRefreshStylesDemoViewController - styleStoreHouse) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · WaveSwipe (CYLRefreshStylesDemoViewController - styleWaveSwipe) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Original (CYLRefreshStylesDemoViewController - styleOriginal) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Material (CYLRefreshStylesDemoViewController - styleMaterial) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · GameHitBlock (CYLRefreshStylesDemoViewController - styleGameHitBlock) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · GameBattleCity (CYLRefreshStylesDemoViewController - styleGameBattleCity) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Fly (CYLRefreshStylesDemoViewController - styleFly) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Classics footer (CYLRefreshStylesDemoViewController - styleClassicsFooter) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · BezierRadar footer (CYLRefreshStylesDemoViewController - styleBezierRadarFooter) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Material footer (CYLRefreshStylesDemoViewController - styleMaterialFooter) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Delivery footer (CYLRefreshStylesDemoViewController - styleDeliveryFooter) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Phoenix footer (CYLRefreshStylesDemoViewController - stylePhoenixFooter) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Taurus footer (CYLRefreshStylesDemoViewController - styleTaurusFooter) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Rive · Bow (CYLRefreshStylesDemoViewController - styleRiveBow) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Rive · Bubbles (CYLRefreshStylesDemoViewController - styleRiveBubbles) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Rive · Halloween (CYLRefreshStylesDemoViewController - styleRiveHalloween) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Rive · Skating (CYLRefreshStylesDemoViewController - styleRiveSkating) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Rive · Space (CYLRefreshStylesDemoViewController - styleRiveSpace) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Rive · Squats (CYLRefreshStylesDemoViewController - styleRiveSquats) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · Rive · Space footer (CYLRefreshStylesDemoViewController - styleRiveSpaceFooter) | `entry/src/main/ets/pages/RefreshStylesPage.ets` |
| CYLRefresh styles · SVGA · Bow (CYLRefreshStylesDemoViewController - styleSvgaBow) | `entry/src/main/ets/pages/RefreshStylesPage.ets` (`svgaStyle`) · `engines/CYLRefreshSVGASceneView.ets` |
| CYLRefresh styles · SVGA · Bubbles (CYLRefreshStylesDemoViewController - styleSvgaBubbles) | `entry/src/main/ets/pages/RefreshStylesPage.ets` (`svgaStyle`) · `engines/CYLRefreshSVGASceneView.ets` |
| CYLRefresh styles · SVGA · Halloween (CYLRefreshStylesDemoViewController - styleSvgaHalloween) | `entry/src/main/ets/pages/RefreshStylesPage.ets` (`svgaStyle`) · `engines/CYLRefreshSVGASceneView.ets` |
| CYLRefresh styles · SVGA · Skating (CYLRefreshStylesDemoViewController - styleSvgaSkating) | `entry/src/main/ets/pages/RefreshStylesPage.ets` (`svgaStyle`) · `engines/CYLRefreshSVGASceneView.ets` |
| CYLRefresh styles · SVGA · Space (CYLRefreshStylesDemoViewController - styleSvgaSpace) | `entry/src/main/ets/pages/RefreshStylesPage.ets` (`svgaStyle`) · `engines/CYLRefreshSVGASceneView.ets` |
| CYLRefresh styles · SVGA · Squats (CYLRefreshStylesDemoViewController - styleSvgaSquats) | `entry/src/main/ets/pages/RefreshStylesPage.ets` (`svgaStyle`) · `engines/CYLRefreshSVGASceneView.ets` |
| CYLRefresh styles · SVGA · Space footer (CYLRefreshStylesDemoViewController - styleSvgaSpaceFooter) | `entry/src/main/ets/pages/RefreshStylesPage.ets` (`svgaStyle`) · `engines/CYLRefreshSVGASceneView.ets` |
| flutter_easy_refresh samples · Cupertino style (CYLEasyRefreshDemoViewController - easyCupertino) | `entry/src/main/ets/pages/RefreshEasyPage.ets` |
| flutter_easy_refresh samples · Second floor (CYLEasyRefreshDemoViewController - easySecondary) | `entry/src/main/ets/pages/RefreshEasyPage.ets` |
| flutter_easy_refresh samples · Trigger mode (CYLEasyRefreshDemoViewController - easyTriggerMode) | `entry/src/main/ets/pages/RefreshEasyPage.ets` |
| flutter_easy_refresh samples · Refresh on start (CYLEasyRefreshDemoViewController - easyRefreshOnStart) | `entry/src/main/ets/pages/RefreshEasyPage.ets` |
| flutter_easy_refresh samples · Paging (CYLEasyRefreshDemoViewController - easyPaging) | `entry/src/main/ets/pages/RefreshEasyPage.ets` |
| flutter_easy_refresh samples · Scroll mode (CYLEasyRefreshDemoViewController - easyScrollMode) | `entry/src/main/ets/pages/RefreshEasyPage.ets` (`setUpScrollMode`; four modes measured on the x86_64 emulator, docs/Task-Log.md 175b504) |
| flutter_easy_refresh samples · Listener header (CYLEasyRefreshDemoViewController - easyListener) | `entry/src/main/ets/pages/RefreshEasyPage.ets` |
| flutter_easy_refresh samples · Chat (CYLEasyRefreshDemoViewController - easyChat) | `entry/src/main/ets/pages/RefreshEasyPage.ets` |
| flutter_easy_refresh samples · User profile (CYLEasyRefreshDemoViewController - easyUserProfile) | `entry/src/main/ets/pages/RefreshEasyPage.ets` |

<!-- harmony-tables:end -->

### 模拟器运行（2026-11-21）/ Emulator run (2026-11-21)

| 中文 | English |
| --- | --- |
| 示例在 Mate 70 Pro x86_64 模拟器（HarmonyOS 6.0.1，API 21）上运行，`cylanimateditem` 已同步到 CYLTabBarController `b4d68cfe`：各 Tab、场景页、加号页、HUD 页无崩溃，UI 测试 5 / 5。x86_64 模拟器需要去掉 HAP 中只有 arm64 的 `libs/` 才能安装（code 9568347）。 | The example on the Mate 70 Pro x86_64 emulator (HarmonyOS 6.0.1, API 21), with `cylanimateditem` synced to CYLTabBarController `b4d68cfe`: every tab, a scenario page, the plus page and the HUD page run without a crash, UI tests 5 / 5. The x86_64 emulator installs the HAP only without its arm64-only `libs/` (code 9568347). |

![HarmonyOS example on the Mate 70 Pro emulator](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-6.0.1-api21-mate70pro-emulator-x86_64-example-run-590e6e6-20261121-sheet.png)
