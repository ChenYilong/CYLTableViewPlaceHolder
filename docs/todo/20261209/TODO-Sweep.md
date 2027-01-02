# TODO sweep of docs/ (2026-12-09)

Owner's order (2026-12-09): "遍历寻找docs目录里的所有文档，找到todo，继续完成todo" ("Go through every document in the docs
directory, find the TODOs, and keep finishing them"). Task-Log entry: "2026-12-09 Sweep every TODO in docs/".

Baseline: master `3c915361`. 1046 lines with `TODO` in 38 files; 70 Task-Log entries marked TODO. Triage was read-only
(three agents, then spot checks). Classes: **DONE** (evidence), **SUPERSEDED** (by what), **MAC** (doable on the macOS
session now), **BLOCKED** (who unblocks). UNVERIFIED claims stay TODO until checked. Commit ids from before the history
rewrite of 2026-12-02 (`c0d36a15`, `5ef33d38`, `44175d59`) are not on master; their rewritten ids are used where known
(`44175d59` → `1a96e2a0`, the mini program icon change → `45db7e23`). The history rewrite also changed most other ids the
Task-Log cites; the sweep maps them by commit subject (for example `129a759e` → `cf55228e` PR #31, `7c6a77cb` →
`ef3f6168`, `3d320a13` → `52203df5`, `43031e59` → `751c4c54`) and cites only ids that `git merge-base --is-ancestor`
finds on master.

Facts used: CYLTabBarController is pinned at `ca4caa27` (tag 1.101.1) on iOS, Android, Flutter (pub.dev
`cyl_tab_bar_controller ^1.101.1`) and the mini program; the HarmonyOS copies still name `538de076` (Windows session).
PR #31 merged; releases 2.0.1–2.0.3 shipped on both repositories; PR #62 and #63 merged on 2026-12-08.

## 1. Task-Log entries (TODO headings)

| Line (on 3c915361) | Entry | Class | Evidence or remaining step | Estimate |
| --- | --- | --- | --- | --- |
| 2554 | Rive black band option B | DONE | `riveDrawnTable` on every platform, `Tests/CYLRefreshRiveDrawnTableTests.swift`; captures `ba0c4d8a` | – |
| 2574 | Rive END black wipe rule | DONE | Halloween fixed `ba7ea2d3`; final judgement "accept" (line 2703); owner can overrule with `也裁` | – |
| 2969 | CI run 45566803410 | SUPERSEDED | old head; later master CI green | – |
| 2987 | Hand-over iOS chapter | DONE | DONE twin at line 2996 | – |
| 3001 | Android tag-list menus | MAC | conversion done `3d320a13`; left: a 3-line title capture at large font scale, accessibility ids via `menuIdentifierForItemAtIndexPath` | 1 h |
| 3013 | Merge PR #35 | DONE | `43031e59`; leftover selector comments fixed on this branch | – |
| 3035 | Android tab bar dark mode | MAC | live light/dark switch on an emulator at `ca4caa27`, capture | 45 min |
| 3046 | Mini program copy at `b0887513` | MAC (pin SUPERSEDED) | pin now `ca4caa27`; left: blank Lottie detail page in WeChat DevTools (recheck) | 1 h |
| 3068 | RN iOS second-floor race | DONE | DONE twin at line 3086 | – |
| 3075 | Android `refreshColors` clash | MAC (pin SUPERSEDED) | rename in `b7adacfb`; left: icon and title colors on an emulator | 20 min |
| 3092 | Android red, flaky pinned header | DONE | line 3098 | – |
| 3099 | All-platform API score to 100 | MAC | step 3: `CYLPlaceholderView.restartAnimation()` calls `noteAnimationRestart()` (upstream since 1.100.5); step 5: RN iOS drawn-footer frames, early Rive end, `isOpaque = false` | 45 min + 3–4 h |
| 3125, 3146 | CI of every PR, repin; watch CI | SUPERSEDED | PRs folded into #31, merged; pin `ca4caa27` | – |
| 3221, 3281, 3295, 3309, 3360, 3419, 3425 | Watch / fix CI (time-boxed) | DONE | fixes verified (lines 3323, 3370); #31 merged; master green | – |
| 3240 | iOS defect TODOs on macOS | DONE + MAC | fixed in `1a96e2a0`; left: test whether `zh-Hans-HK` falls back to Traditional Chinese | 30 min |
| 3249 | Reply-greeting rule | DONE | `AGENTS.md:169-170` | – |
| 3266 | Reading scope hook | SUPERSEDED | rule replaced 2026-11-30 (line 3806), hook checked 2026-12-01 (line 3896) | – |
| 3334, 3371, 3396 | Badges via CYLBadge (iOS, Android, HarmonyOS) | DONE | `561deafe`, `cc93d542`, `c8de9632`, line 3404 | – |
| 3388 | PR #31 CI checks back | DONE | #31 merged | – |
| 3409 | Accessibility failure on `f9bf1bdf` | SUPERSEDED | later fix `5638f68e` (line 4159) | – |
| 3432 | Windows share of PR #31 gaps | DONE | crash source not in `ca4caa27`; leftovers tracked at 3959 and 3987 | – |
| 3500 | `resources` rule, images match iOS | MAC | 5 gaps in `docs/instructions/resources.md:50-61` (Android arrows drawn in code, Flutter arrow half size, Flutter Material marks, mini program arrow tint and size, on-screen check) | 4–6 h |
| 3535 | Same launch screen in every example | MAC | iOS examples still show the CYLTabBar logo or a blank screen (rule: big-eye picture outside CYLTabBarController); Android / Flutter / RN Android never seen on screen; needs a signed build; HarmonyOS dark: Windows. Status 2027-01-03 (PR #149 draft): all five iOS examples (`Examples/Example`, objc-01, objc-02, Example-Scenarios, Example-SwiftUI) now show the owner-confirmed LaunchImage picture, fill and center (`iPhone6-Plus-portrait@3x.png`); the CYLTabBar picture is removed from Example-Scenarios and Example-SwiftUI; cold-start screenshots of the five not taken, so this row stays TODO until they exist | 3–4 h |
| 3615 | PR #31 gaps, band above tab bar | SUPERSEDED | #31 merged `129a759e`; band `c52eed54` | – |
| 3634 | Black/white default icon | DONE | `3c196dd9`, `6196c72e`, `45db7e23` | – |
| 3647 | Line icons follow `defaultIconColor` | MAC | left: mini program line animation and `title-color="#333333"` on a dark page (`src/cyl-placeholder/index.wxml:20`) | 1–2 h |
| 3659 | Android badges, dark example page | MAC | forced `Color.WHITE` in `MainExamplePages.kt:115,160`, `IssueExamplePages.kt:115`, `HudLifecyclePage.kt:81`, `EasyRefreshPage.kt:323` | 2–3 h |
| 3676 | Repin `b3ac9633` | SUPERSEDED | pin `ca4caa27` | – |
| 3718, 3738 | Wave background; light/dark background | MAC | headings contradict (TODO / DONE); left: secondary text contrast 2.6:1 and 3.5:1, Reduce Motion retest, iOS 17.5 / 26.x runtimes | 1–2 h |
| 3756 | Liquid Glass on non-iOS examples | MAC + BLOCKED (Windows) | Android theme change on the plus page jumps to the first tab; HarmonyOS parts: Windows | 1–2 h |
| 3778 | Success under Reduce Motion | DONE | `e70d64c7`; Accessibility CI passed (run 47465938445) | – |
| 3791 | Mini program RTL badge, single pin | DONE + BLOCKED (Windows) | RTL seen (line 3976); HarmonyOS still `538de076` | – |
| 3805 | Rule for reading outside files | DONE | `AGENTS.md` line 14 | – |
| 3815 | Non-iOS icon colors | MAC + BLOCKED (Windows) | Android ignores `CYLPlaceholderItemAnimationColors`; HarmonyOS `$r(...)` colors: Windows | 2 h |
| 3847, 3907, 4001, 4047, 4066, 4075 | Old repins (`9cb6a1b3`, `a707c1ff`, `09e923ae`, `7ddef91a`, `ee8ed370`) | SUPERSEDED | pin `ca4caa27`; leftovers under 4260 | – |
| 3861 | Advisor reviews questions first | BLOCKED (owner) | hook never runs on Windows (`python3` is the Store stub); the fix edits the tracked `.claude/settings.json` | – |
| 3868 | Bash hooks allowed by default | DONE | lines 3881-3882 | – |
| 3920 | PR #31 missing points | SUPERSEDED | #31 merged | – |
| 3943 | Android badge RTL | DONE | `7c6a77cb`, test `theBadgeSitsOnTheTrailingCorner` | – |
| 3959 | Mini program AppID, DevTools | MAC (code) + BLOCKED (DevTools login) | dark-page readability fix and `npm test` here | with 3647 |
| 3987 | HarmonyOS badge RTL | BLOCKED (Windows / upstream) | "+99" and the pill under the leftmost tab | – |
| 4022 | Free RAM, Windows section | BLOCKED (Windows) | `docs/Free-RAM.md:249-257` | – |
| 4084 | Android CYLDeallocBlockExecutor 1.4.0 | MAC | change is in; left: launch Android and Flutter apps on screen | 1–1.5 h |
| 4101 | Mirror secret `SWIFT_MIRROR_TOKEN` | DONE | `release.yml` reads it; mirror tags 2.0.1–2.0.3 | – |
| 4108 | Docs-only CI walks every parent | DONE | run 47493172456 on `7abb9279` (line 4197) | – |
| 4118 | SwiftPM rules, Flutter SwiftPM, hand-offs | MAC | Example-Scenarios still on CocoaPods (needs a Rive refresh header target on `rive-ios`); stale comment `ios.yml:352` | 0.5–1 day |
| 4126 | Same-name target check | MAC | `xcodebuild -list` on ClassifyMenu, rive-ios, lottie-spm checkouts | 30–45 min |
| 4199 | Release tags on both repositories | DONE | 2.0.1–2.0.3 on both; `tags` job green | – |
| 4208, 4274 | Flutter iOS both ways; four static items | MAC | Swift-Package-Support hand-off steps 1–3 and 5–8 against mirror 2.0.3 | 2–3 h |
| 4217 | `Example-objc-02` flaky | MAC | make the two tests wait for states, repeat under load (Xcode 26 only on CI). Status 2027-01-03 (PR #149 draft): the objc-02 tests wait on states (`26578323`), with settle waits added in the review round; not run here | 2–3 h |
| 4260 | Pin 1.100.6, every platform | SUPERSEDED + MAC | launch Android, Flutter, RN apps on screen; plus-button badge on Android and iOS; HarmonyOS re-import: Windows | 2–3 h |
| 4140 (sub) | Delete ten old branches | BLOCKED (owner) | command at line 4147 | – |
| 4150, 4173 (sub) | SwiftPM Gate B on Xcode 26 | BLOCKED (owner: Xcode 26) | – | – |

## 2. Other documents

| File:line | Task | Class | Evidence or next step | Estimate |
| --- | --- | --- | --- | --- |
| Android-Port.md (332/337 "each with a test") | SmartRefreshLayout issue tests | MAC (check first) | `dc032dab` deleted `SmartRefreshKotlinIssuesTest.kt`, `SmartRefreshIssuesTest.kt`, `SmartRefreshJavaTest.kt`; restore under CYLRefresh names if they are really gone | 2–3 h |
| Android-Port.md:452… | Last 5 CYLRefreshLayout issues (#1081, #1234, #1521, #1315, #1566) | MAC | emulator instrumented tests | about 5 h |
| Android-Port.md:533, 908/915, 1016 | Stale labels | MAC (doc) | "Status: TODO" under 100/100; "no Flutter / RN packages"; "upstream not published" | 15 min |
| Android-Port.md:507, 510 | Rive blank, Halloween crash, PAG ring | BLOCKED (owner device) | try the arm64 emulator first | 1 h |
| Refresh-Library-Parity.md | RN table rows, demo map cells, status lines 66, 298, 608, 675, 686, 692, 693 | DONE (stale text) | native container, 7 RN pages, HUD module, tests | 1 h (doc) |
| Refresh-Library-Parity.md:333-361 | RN container props: trailer, `scrollMode`, safe area, `maxPullDistance`, result images | MAC | exist in `component.ts`, not exposed by `CYLRefreshContainer.tsx` | 3–4 h |
| Refresh-Library-Parity.md:377 | RN HUD status bar and look fields | MAC | – | 1–2 h |
| Refresh-Library-Parity.md:406-408, 694 | Flutter native view, stack, HUD checks on the simulator | MAC | one simulator batch | 1–1.5 h |
| Refresh-Library-Parity.md:627, 629 | Scroll-mode demo (Flutter, RN); 5 RN demo pages | MAC | – | 1 h + 3–4 h |
| Refresh-Library-Parity.md:62, 69 | Swift ports of the SVPullToRefresh / Ultra-Pull demos | BLOCKED (owner: still wanted?) | – | – |
| Refresh-Library-Parity.md:296 | Flutter Rive named inputs | BLOCKED (CYLTabBarController) | – | – |
| issue-progress.md:114 | #1610 to 100 after iOS CI | DONE | cite the green master `ios.yml` run | 10 min |
| issue-progress.md:153 | #920 section-index / inset note | MAC (doc) | – | 20 min |
| issue-progress.md:194 | Nullability on the remaining headers | MAC (core) | about 10 headers lack `NS_ASSUME_NONNULL_BEGIN` | 1 h |
| issue-progress.md:195 | Refresh texts through the localization macro | MAC (core) | `NSBundle+CYLRefresh.swift:120-124` | 1–2 h |
| issue-progress.md:196-204, 212, 219 | Simulator parts of accessibility, icons, HUD, status bar, demos, #1623 swipe test | MAC (simulator) / BLOCKED (device, owner) | one simulator batch | 3–4 h |
| issue-progress.md:202 | Quick Help spot check | MAC | – | 15 min |
| WeChat-MiniProgram.md:116 | Dark-mode title `#333333` | MAC | same as Task-Log 3647 | – |
| WeChat-MiniProgram.md:289, 469 | DevTools: `scrollMode`, trailer | MAC (if DevTools runs here) | – | 50 min |
| WeChat-MiniProgram.md:32, 121 | Take `cyl-animated-item` from npm | BLOCKED (owner decision) | `cyl-tab-bar-controller-miniprogram@1.101.1` has it | – |
| WeChat-MiniProgram.md:304 | `npm publish` | BLOCKED (owner) | – | – |
| Animated-Item-Migration.md:63, 66, 67 | Rescore; Android Feed avatar icon; repeat count / color API | DONE (rescore) / MAC | – | 10 min + 45 min + 1 h |
| instructions/resources.md:52-61 | Resource gaps | MAC | same as Task-Log 3500 | – |
| instructions/ci.md:235 | Docs navigation on docs-only pushes | BLOCKED (owner) | – | – |
| Swift-Package-Support.md:378, 412 | CI build with engine traits; Flutter SwiftPM on by default | MAC | – | 1–2 h each |
| PR31-Merge-Readiness.md:205 | Issues #8, #10, #11, #16 | MAC | reproduce #8 and #16, draft replies (owner posts) | 2 h |
| HarmonyOS.md (all open rows) | Animations through the view model, drag APIs, issue #18 | BLOCKED (Windows / upstream) | – | – |
| Free-RAM.md:249, 256; Example-Animation-Playback.md:75, 87 | Windows script; HarmonyOS screenshot | BLOCKED (Windows) | – | – |
| iTerm2-Session-Title.md:62 | `/rename` name reaches the hook | MAC | dump the hook input once | 15 min |

About 120 of the 1046 lines are not tasks (rule text about how to write a TODO, history tables, rows marked done later);
`docs/todo/` hand-overs and `docs/instructions/learn-codebase/` notes are dated history and are not swept.

## 3. Order of work

1. Bookkeeping: mark DONE / SUPERSEDED headings in place with evidence (every id checked with `git merge-base
   --is-ancestor`), fix stale doc labels; this branch (#64) stays bookkeeping and comments only.
2. Core, on follow-up branches, written statically, then one iOS run (`ruby Tests/run-tests.rb`, clean DerivedData)
   and one Android run (the task list of `android.yml`): restored Android issue tests, `restartAnimation` →
   `noteAnimationRestart`, `zh-Hans-HK` test, Android item animation colors, nullability, refresh texts through the
   localization macro.
3. Examples and visuals in two device sessions: Android emulator (3001, 3035, 3075, 3659, 4084, 4260), iOS simulator
   (gradient contrast, Flutter checks, issue-progress simulator rows); launch screens need a signed build.
4. Owner decisions in one message; HarmonyOS items in one message to the Windows session.

## 4. Progress

| Date | Item | State |
| --- | --- | --- |
| 2026-12-09 | Triage (this file) | done |
| 2026-12-09 | Selector comments `-[UIScrollView cyl_…]` (Task-Log 3013 leftover) | done, `44525eb2` |
| 2026-12-09 | Task-Log: 41 headings marked DONE / SUPERSEDED in place with a "Sweep 2026-12-09" evidence line; the two contradictory wave / light-dark headings set to TODO | done |
| 2026-12-09 | Android-Port.md: dated updates on the stale 100/100 status, the Flutter / RN premise, Maven publication, the deleted SmartRefreshLayout tests | done |
| 2026-12-09 | Deleted tests confirmed: `git show --stat dc032dab` lists the 3 files (2123 lines); `android/merged/library` has 82 tests, none of them an issue test | confirmed, restore is the first core item |
| 2026-12-09 | Core fixes on `fix/sweep-core-ios`: an explicit Chinese script (`zh-Hans-HK`, `zh-Hant-CN`) wins over the region on iOS, Android and the mini program; refresh texts follow `CYLPlaceholderLocalization.language` until their own language is set; `CYLPlaceholderView.restartAnimation()` raises `animationRestartToken` | written with tests; mini program 105 pass; iOS + Android runs pending |
| 2026-12-09 | Nullability (issue-progress.md:194) | decided: left as is. 25 of 27 unannotated headers declare nothing; annotating the legacy `CYLTableViewPlaceHolderDelegate` changes the Swift signature adopters implement (`-> UIView!`) |
| 2026-12-09 | Android `CYLPlaceholderItemAnimationColors` (Task-Log 3815) | deferred: needs an API design (iOS keypath → color map plus dark colors; Android player only has `setAnimationColors(List<Int>)`) |
| 2027-01-03 | Batch 13 (`fix/todo-batch-13-examples-tests`, PR #149 draft): 13.1 `26578323`, 13.2 `8df774b5`, 13.3 `18227a2c`, 13.4 `43ca6ac5` (picture switched to the owner-confirmed LaunchImage in the review round), 13.5 `0a3cae85`. Checks: `swiftc -parse`, `bash -n`, `shellcheck`, `xmllint`, `plutil -lint` (pbxproj), JSON parse, pbxproj reference count. Not run: xcodebuild, UI tests, cold-start and HUD screenshots, CI | done, 60/100 |
