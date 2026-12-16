# Notes: ios-placeholder (learn-codebase). Repo <repository root>, read-only. Nothing built or run; all defects are from reading.

> **Unverified reading notes.** Written by AI agents from reading commit `1ab14227`; nothing was built, run or tested. Defect and difference claims are unchecked leads (some are guesses), except the ones `docs/Task-Log.md` lists as checked again in the source (those were not reproduced either). Check the current code before acting on any of them.

Paths below: P = CYLTableViewPlaceHolder/CYLTableViewPlaceHolder, H = CYLTableViewPlaceHolder/CYLPlaceholderHUD.

## 1. Per file / group

**Shared pattern (Swift migration, 2026-11-19).** Classes are Swift with unchanged ObjC names/selectors. Headers keep enums, block typedefs, macros; *Support.m keeps FOUNDATION_EXPORT constants, +load and @try/@finally. ObjC callers get classes through the umbrella CYLTableViewPlaceHolder.h (generated -Swift.h imported last, under #ifndef __swift__, SpriteKit first; then two variadic ObjC categories). @objc "objc..." shims marked obsoleted for Swift take NSDictionary of blocks (unsafeBitCast, StackView.swift:244-255) or Any.

**CYLPlaceholderView (.h/.swift/Support.m)** - core icon+title view, subclass of CYLAnimatedItemView (pod CYLAnimatedItem/Core). 51 styles (names array at swift:2774 matches), 9 messages. Item keys mostly use CYLTabBar... strings (Support.m); library-only ones use CYLPlaceholder... init(itemAttributes:imageBundle:) validates everything and throws (domain CYLPlaceholderConfigurationError, codes 1-5 per config type). Colors: UIColor or #RGB/#RRGGBB/#RRGGBBAA. Animation source priority GIF, Lottie, PAG, Rive, generic; dark keys substituted in configureAnimations (1914-1968). Options go into URL fragment. Engine code compiled only with CYL_ANIMATION_ENGINE_AVAILABLE (set by podspec animation subspecs). Playback policy updateAnimationPlayback (2530): plays only in window, not hidden, not stopped, no Reduce Motion; repeat N>1 uses a 50 ms timer polling player.progress. Layers appearance: item attribute > default* (UIAppearance) > built-in; values set directly by app are never overwritten ("ownership" comparison). Object-swizzles imageView/titleLabel classes (1289-1290, subclasses add no storage). Not an a11y element by default; button only with tapHandler; touches pass through when not handlesTouches. reportsContentSize gates intrinsic size/sizeThatFits. Custom animation factories register in CYLTabBarItemAnimatorRegistry at priority 1000. Badge via CYLPlaceholderBadgeAppearance.shared. Missing files reported to ResourceReporter (DEBUG only).

**CYLPlaceholderItemStackView** - CYLAnimatedItemStackView subclass, dispatchesItemTaps=false; component interactive iff isTapInteractive.

**CYLPlaceholderScenario (.h/.swift/.m)** - 35 scenarios + count sentinel (name table matches); categories, permission mapping, README screenshot numbers, animation variants. CYLPlaceholderComponent = attributes dict + action + spacingBefore + kind(item/hint/button/separator); factories hint/text/button/separator/bundledAnimation; init(dictionary:) (types icon/hint/button/separator/item). Bundled animations play once unless file name contains a spinner word (swift:136-140, substring match). Actions are typed-extensible strings; action(named:) maps config names to constants. Success scenario uses Lottie + still checkmark (iOS Rive has no onEnded). applyConfiguration also serves stack "overrides" ("action" only honored when no "type").

**CYLPlaceholderStackView (.h/.swift)** - vertical stack; componentViews[0] reserved (default view if empty/invalid). init(scenario:), init(components:actions:), init(configuration:) ("scenario"/"components"/"overrides"/"backgroundAction"), init(contentsOf:) (.json else plist). Handlers dict per action; backgroundAction forwarded to inner stack; reserved component is the VoiceOver route; decorative components hidden from a11y.

**CYLPlaceholderHUD (.h/.swift/.m)** - UIView; shared + class methods (SVProgressHUD style); off-main calls hop to main (only the methods wrapped in CYLPlaceholderHUDOnMain; property setters are not wrapped despite "every method" doc). States hidden/loading/progress/success/error/info/image/custom. Icon states: one CYLPlaceholderView is the box; custom: CYLPlaceholderStackView with backgroundAction=nil. activityCount for popActivity (results reset it). generation counter guards delayed dismiss and fade-out; pendingShow = grace time. Container: containerView else key window looked up reflectively (app-extension safe). hitTest posts touch notifications; mask None passes outside touches. displayDuration = len(UTF-16)*0.06+0.5 clamped to [min (default 5 s), max].

**CYLPlaceholderBridge.swift** - Flutter/RN entry points: placeholderView(params:), updatePlaceholderView (animationLoops/animationSpeed/restartAnimation), stackView(configuration:onAction:), CYLPlaceholderHUDBridge.handle(method:arguments:). Normalizes style names, text "message" into title, "asset:" names (main bundle then bundled), bare URL names.

**Localization (.h/.swift/Support.m)** - en zh-Hans zh-Hant ja ko ru uk; runtime language override + notification; macro CYLPlaceholderLocalizedString; resource bundle located next to class then main bundle (cached once); ResourceURLForPath rejects absolute and "..".

**NetworkMonitor (3 files)** - NWPathMonitor, new one each start, generation guard, private queue then main; unknown counts as reachable; notification also for constrained/expensive changes; stop sets unknown and fires the block. Tests call cyl_setStatus:constrained:expensive:.

**ResourceReporter** - DEBUG-gated (settable); entries keyed by last path segment, weak sources; text(visibleIn:) filters to a page's views; used by the status bar.

**StatusView (3 files)** - red 44 pt bar ported from CYLChatKit LCCKStatusView; horizontal CYLPlaceholderView; tappable only with delegate/tapHandler. Both Hight and Height constants.

**UIViewController+CYLPlaceholderStatus (.h/.swift)** - one presenter per VC; options statusBar/placeholder; adds additionalSafeAreaInsets.top; placeholder toggled via scrollView.cylPlaceholderHidden; offline auto-bar; missing-resources text (offline text wins); cylApplyStatusConfiguration validates before mutating. contentsOf: treats non-.plist as JSON (opposite default from StackView).

**UIScrollView+CYLPlaceholder (.swift/Support.m), UITableView/UICollectionView+CYLPlaceholder.h** - +load swizzles reloadData, setDataSource, all insert/delete/move/reload/reconfigure, performBatchUpdates (+ begin/endUpdates on tables). One CYLPlaceholderController per list: coalesced main-async check, batchDepth/batchCallDepth, generation for reentrancy, view pinned to frameLayoutGuide, keyboard inset (at least 1/3 height kept), brings CYL/MJ refresh controls to front, hides footers/trailers while shown (issue #8). Setting a table block removes the legacy placeholder. cyl_placeholderView reads either path.

**Legacy: UITableView+CYLTableViewPlaceHolder (.h/.swift), Delegate.h** - cyl_reloadData; synchronous check; provider is first of table/delegate/dataSource that responds (unsafeBitCast, no conformance needed); scrolling disabled by default; frameForPlaceHolderView after layoutIfNeeded (issue #16); skipped if automatic placeholder enabled.

**CYLTableViewPlaceHolder.podspec** - 1.1.0, iOS 15, static_framework; Core includes P, H, CYLRefresh (Rive swift only in Rive subspec), resources on Core, privacy manifest in own resource bundle; subspecs Lottie->LottieSwift, PAG, PAGEnterprise (exclusive with PAG), Rive, SVGA, GIF, each setting the Swift engine condition. Adding CYLAnimatedItem/<Type> alone is not enough.

## 2. Suspected defects / stale docs
Confirmed by reading the code (not executed):
1. H/CYLPlaceholderHUD.swift:435-441 + 839-874: show() (same kind) during fade-out is lost. dismissAnimated leaves presented/state/iconView until finish; show() takes the in-place path and returns without bumping generation or restoring alpha, so finish (859 guard passes) calls tearDown(). activityCount left at 1 on a hidden HUD. Contradicts comment at 676. HUD tests set fade durations to 0 (Tests/CYLPlaceholderHUDTests.swift:42-43, 258-259).
2. Same in-place path vs comment :67 "Bumped by every show and dismiss": a pending dismiss(withDelay:) (828-835) still dismisses after a later same-kind show()/progress update.
3. P/CYLPlaceholderStatusView.swift:130-140 requires configuration "backgroundColor" to be a String, but :175-181 uses `background as? UIColor` -> always falls back to pink; and since it is replaced with clear at :176 before the item view validates, an invalid string does not throw either (header :124-125 and docs/Status-Bar.md say key is supported / invalid throws). Same applies to string colors via init(itemAttributes:). Test at Tests/CYLPlaceholderStatusViewTests.swift:168 only passes a UIColor.
4. P/CYLPlaceholderLocalization.swift:112-115: explicit language "zh_TW" -> zh-Hans (hyphen-only suffix checks); "zh-Hans-HK"/"zh-Hans-TW" -> zh-Hant. Only affects explicit `language` override.
5. P/CYLPlaceholderView.swift:1805-1809 setAnimationFile removes light keys but not *Dark* URL/path keys; in Dark Mode 1916-1941 substitutes the old dark file over the new one, still returning true.
6. P/CYLPlaceholderView.swift:2339-2349: "animationSpeed" missing from PAG/GIF/Rive allowed options, so logs "not supported" although the view applies it itself (1949-1954) and CYLPlaceholderComponent.animationSpeed writes it there (Scenario.swift:337-342). (Whether the player honors speed is separate.)
7. H/CYLPlaceholderHUD.swift:289-292 animationSize "size of the icon or animation": iconComponent only gets AnimationSize when a bundled animation path exists (Scenario.swift:540-543), so static error/info/custom images use their natural size (a large show(image:) is not constrained to 40x40).
8. Observers never removed: UIScrollView+CYLPlaceholder.swift:123-126 discards the block observer token per controller; UITableView+CYLTableViewPlaceHolder.swift:105-111 stores it but never calls removeObserver. Closures are weak, so only small accumulation.
Minor:
- HUD :684-692 grace timer not generation-guarded: show, dismiss, show within grace -> first timer presents early.
- HUD :259-271 backgroundLayerColor/font setters do not reapply to a visible HUD.
- HUD :757-762 progressAnimationFileName set but missing: no percentage in title and no scrubbed animation.
- Bridge.swift:166-167 showProgress clamps to [0,1], missing => 0, so bridge cannot request the indeterminate state through showProgress (Android bridge does the same, CYLPlaceholderBridge.kt:98, so deliberate parity possible).
- Legacy cyl_reloadData path ignores cylPlaceholderHidden (UITableView+...swift:128-197). docs/Status-Bar.md ~:91 says "block API only"; header comments (UIViewController+CYLPlaceholderStatus.h:129-133, swift 660-663) do not say so.
- GUESS: reduce-motion observer is added only in init(itemAttributes:) (View.swift:1273); views from other inits that get setAnimationFile may not react to a live Reduce Motion change unless the base class handles it (not checked).
Stale docs:
- NetworkMonitor.h:11,22 calls iOS 12 "the library's minimum"; podspec:9 and pbxproj say 15.0.
- Podspec summary/description (:4-5) describe only the old table placeholder.
- UITableView+CYLTableViewPlaceHolder.h:2 header names UITableViewController+...; cosmetic.

## 3. Cross-platform differences (Android spot-checked by grep/sed only, outside my list)
- Android HUD.showProgress (hud/CYLPlaceholderHUD.kt:353) does not touch activityCount; iOS counts a determinate show when count is 0.
- Android showWithStatus always increments and rebuilds content; iOS updates in place for same state.
- Android haptics only Success/Error; iOS also Info (warning).
- Android success fallback icon is Info style (kt showSuccessWithStatus) while iOS uses a checkmark SF Symbol.
- Android grace time delays content creation; iOS builds content then delays visibility.
- Comments state parity with Android for text(), kinds/hintLabel/button, setAnimationFile, IMAGES/DURATION keys, bridge keys (not independently verified beyond bridge).
- iOS Rive lacks onEnded (Scenario.swift:1148-1152).

## 4. Coverage
All 34 listed files read in full (every line printed in untruncated chunks <=28k chars). Nothing skipped.

| File | Total lines | Lines read |
|---|---|---|
| CYLTableViewPlaceHolder/CYLPlaceholderHUD/CYLPlaceholderHUD.h | 179 | 179 |
| CYLTableViewPlaceHolder/CYLPlaceholderHUD/CYLPlaceholderHUD.swift | 1128 | 1128 |
| CYLTableViewPlaceHolder/CYLPlaceholderHUD/CYLPlaceholderHUDSupport.m | 24 | 24 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderBridge.swift | 189 | 189 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderItemStackView.swift | 52 | 52 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderLocalization.h | 70 | 70 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderLocalization.swift | 120 | 120 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderLocalizationSupport.m | 47 | 47 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderNetworkMonitor.h | 93 | 93 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderNetworkMonitor.swift | 204 | 204 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderNetworkMonitorSupport.m | 16 | 16 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderResourceReporter.swift | 224 | 224 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderScenario.h | 346 | 346 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderScenario.swift | 1169 | 1169 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderScenarioSupport.m | 21 | 21 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderStackView.h | 49 | 49 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderStackView.swift | 501 | 501 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderStatusView.h | 73 | 73 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderStatusView.swift | 256 | 256 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderStatusViewSupport.m | 17 | 17 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderView.h | 1139 | 1139 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderView.swift | 2850 | 2850 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderViewSupport.m | 115 | 115 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.h | 52 | 52 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLTableViewPlaceHolderDelegate.h | 40 | 40 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/UICollectionView+CYLPlaceholder.h | 49 | 49 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/UIScrollView+CYLPlaceholder.swift | 691 | 691 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/UIScrollView+CYLPlaceholderSupport.m | 42 | 42 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/UITableView+CYLPlaceholder.h | 48 | 48 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/UITableView+CYLTableViewPlaceHolder.h | 33 | 33 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/UITableView+CYLTableViewPlaceHolder.swift | 198 | 198 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/UIViewController+CYLPlaceholderStatus.h | 145 | 145 |
| CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/UIViewController+CYLPlaceholderStatus.swift | 416 | 416 |
| CYLTableViewPlaceHolder.podspec | 130 | 130 |

Extra (partial, only to verify findings): git grep hits, snippets of Tests/CYLPlaceholderStatusViewTests.swift, docs/Status-Bar.md, Android bridge and HUD .kt.
