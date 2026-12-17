> Read at commit 2ee30e88 (origin/master), 2026-12-16, mode weekly. UNVERIFIED: nothing was built, run or tested; defect claims are leads. Files re-read in this run are those changed since 1ab14227; areas not changed keep the notes of 1ab14227.

# Notes: ios-placeholder (learn-codebase). Repo <repository root>, read-only. Nothing built or run; all defects are from reading.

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

**CYLTableViewPlaceHolder.podspec** - version 2.0.4 (podspec:3; was 1.1.0 at 1ab14227), Core now also depends on the CYLBadge pod (podspec:26-27), iOS 15, static_framework; Core includes P, H, CYLRefresh (Rive swift only in Rive subspec), resources on Core, privacy manifest in own resource bundle; subspecs Lottie->LottieSwift, PAG, PAGEnterprise (exclusive with PAG), Rive, SVGA, GIF, each setting the Swift engine condition. Adding CYLAnimatedItem/<Type> alone is not enough.

## 2. Suspected defects / stale docs
Confirmed by reading the code (not executed):
1. [FIXED since 1ab14227, checked in source only: HUD.swift gained a `fadingOut` flag, the in-place path of show now requires `!fadingOut`, present() resets it; new Tests/CYLRefreshReviewDefectTests.swift testAHUDShownAgainWhileFadingOutStays; not run] (old text:) H/CYLPlaceholderHUD.swift:435-441 + 839-874: show() (same kind) during fade-out is lost. dismissAnimated leaves presented/state/iconView until finish; show() takes the in-place path and returns without bumping generation or restoring alpha, so finish (859 guard passes) calls tearDown(). activityCount left at 1 on a hidden HUD. Contradicts comment at 676. HUD tests set fade durations to 0 (Tests/CYLPlaceholderHUDTests.swift:42-43, 258-259).
2. [STILL A LEAD: the 2026-12-16 diff does not touch generation in the in-place path; unverified] Same in-place path vs comment :67 "Bumped by every show and dismiss": a pending dismiss(withDelay:) (828-835) still dismisses after a later same-kind show()/progress update.
3. P/CYLPlaceholderStatusView.swift:130-140 requires configuration "backgroundColor" to be a String, but :175-181 uses `background as? UIColor` -> always falls back to pink; and since it is replaced with clear at :176 before the item view validates, an invalid string does not throw either (header :124-125 and docs/Status-Bar.md say key is supported / invalid throws). Same applies to string colors via init(itemAttributes:). Test at Tests/CYLPlaceholderStatusViewTests.swift:168 only passes a UIColor.
4. [FIXED since 1ab14227, checked in source: Localization.swift:120-126 splits the tag into parts, an explicit "hans" wins, "_" accepted; tests extended in CYLPlaceholderScenarioTests.testUnsupportedLanguagesFallBack] (old text:) P/CYLPlaceholderLocalization.swift:112-115: explicit language "zh_TW" -> zh-Hans (hyphen-only suffix checks); "zh-Hans-HK"/"zh-Hans-TW" -> zh-Hant. Only affects explicit `language` override.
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

## 4. Coverage at 1ab14227 (previous run; see section 5 for this run)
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

## 5. Update at 2ee30e88 (2026-12-16; diff since 1ab14227, re-read from diffs and, for new files, in full)
Line numbers quoted above for CYLPlaceholderView.swift, CYLPlaceholderHUD.swift and CYLPlaceholderScenario.swift have shifted; grep again before using them.

**New: Swift Package Manager support** (all paths from repo root).
- Package.swift (tools 6.1, platforms iOS 15 at :10, swiftLanguageModes v5 at :124): product CYLTableViewPlaceHolder; two library targets: C target CYLTableViewPlaceHolderObjC (sources: Package/ObjC/*.m plus the existing *Support.m / CYLRefreshConst.m; public headers Package/ObjC/include) and Swift target CYLTableViewPlaceHolder (resources: .copy of CYLTableViewPlaceHolder.bundle at :102, license files, privacy manifest via .process; swiftSettings define CYL_ANIMATION_ENGINE_AVAILABLE at :110). Depends on the CYLTabBarController-Swift mirror package from "1.100.6" (:25) products CYLAnimatedItem, CYLBadge, CYLUtilsKit; deliberately NOT the CYLTabBarController product (it links Lottie and the placeholder hid image and animation, comment :74-75). Traits Lottie, Rive, PAG, SVGA forwarded to the mirror, all off by default (:16-30), so no engine is downloaded unless the consumer enables one.
- Package.resolved pins CYLDeallocBlockExecutor-Swift 1.4.0 and CYLTabBarController-Swift 1.100.6 (rev f72ee86a).
- CYLTableViewPlaceHolder/CYLPlaceholderSPMImports.swift (121 lines, SPM only): re-exports the C module and CYLAnimatedItemViews; redeclares in Swift what a C target cannot see: enum CYLRefreshMaterialSize, typealiases CYLPlaceholderActionHandler / CYLRefreshComponentHandler / CYLPlaceholderStatusViewTapHandler, protocol CYLRefreshIconAnimating (:54), the three C functions as @_cdecl (CYLPlaceholderResourceBundle :79, CYLPlaceholderResourceURLForPath :86, CYLPlaceholderLocalizedStringForKey :98) reading Bundle.module, and the notification names for NetworkMonitor (:112) and Localization (:119).
- Package/ObjC: forwarding headers (one #import each) for 12 existing headers; CYLSPMTypedefs.h repeats the table/collection placeholder block typedefs and CYLPlaceholderStatusDisplay; CYLPhaseListSPM.h/.m declares the variadic isInPhases: / inStatus: on NSObject (the CocoaPods build has them on the component classes); CYLPlaceholderLocalizationConstants.m keeps the language-change notification constant; CYLTableViewPlaceHolderObjC.m is a comment only.
- Leads (unverified): CYLPhaseListSPM.m only checks respondsToSelector:"phase"/"status", so any NSObject with such a property answers, although the header text says other objects answer NO; the list terminator is 0 and the first argument 0 returns NO (CYLRefreshPhaseIdle is 1, so fine). Package.swift:108-110 says SwiftPM always builds with the engine flag; with every trait off no animator is registered, so playback falls back to the still image (reading of the code, not run).
- Xcodeproj (CYLTableViewPlaceHolder.xcodeproj/project.pbxproj) links and embeds one more xcframework, CYLDeallocBlockExecutor (Carthage/Build, +8 lines); Cartfile pins CYLTabBarController to ca4caa27 (tag 1.101.1; Cartfile:10), with a history of owner pins in comments.

**Badge now drawn by CYLBadge** (CYLPlaceholderView.swift). `placeholderBadgeValue` is deprecated (:593), `badgeLabel` is deprecated and now a computed `(UIView & CYLBadgeTextDisplaying)?` = badgeAnchorView.cyl_badge, nil until a badge is set (:603); the old UILabel, container view and stored accessibility value bookkeeping are gone. setPlaceholderBadge (:~1510) gives the anchor a 40x40 frame if narrower than 10 pt, applies corner radius and margin from CYLPlaceholderBadgeAppearance to the anchor, builds the attribute dictionary (centerOffset, maximumNumber Int32.max, color, textColor, scaled font, optional pop animation unless Reduce Motion), sets badgeValue, and nil calls cyl_clearBadge (:1526). layoutBadgeAnchor puts the anchor on the icon (title when no icon) and keeps it visible to accessibility when the view is not itself an element. Consequences: CYLPlaceholderBadgeAppearance.shared is read when a badge is set (header CYLPlaceholderView.h comment changed); a value a caller sets on the badge view directly is replaced by the next value; the accessibility value text is now CYLBadge's wording ("Synced, 3 new messages"); RTL puts the badge at the top-left (new test). The font follows Dynamic Type (refreshPlaceholderBadgeFont on content size change).

**Icon colors.** setIconColor(nil) now forgets the owned color and the engine's own color applies: UIColor.label when normal, tintColor when selected (View.swift ~2409-2420, doc comment on defaultTitleColor/defaultIconColor). So an icon without an app color is black in light and white in dark, no longer the tint (tests testIconWithoutAColorIsBlackInLightAndWhiteInDark, testAppearanceProxyAndTintFollowTheHierarchy). New internal item attribute "CYLPlaceholderItemLineIconColor" (placeholderLineIconColorKey, :52): built-in line icons (scenarioLineIcons, Scenario.swift ~550) carry a middle gray (0.6); effectiveAnimationColors() (:2395) paints the whole animation ("**.Color") in the app's icon color if set, else the gray, resolved per trait; explicit CYLPlaceholderItemAnimationColors still win. CYLPlaceholderEmpty.json was edited (one fill gray to black, so one color; NOTICE.animations records the new sha256).

**Reduce Motion.** An animation that ends in its still image (showsImageWhenAnimationEnds, not looping, repeat count != 0) now shows that image while Reduce Motion blocks playback (fixes a blank Success icon): updateStillImageForReducedMotion, internal closure reducesMotion (:909) replaceable by tests; layout sets animationView.isHidden once per pass. restartAnimation() now calls noteAnimationRestart() (:2457) so animationRestartToken still rises although super is not called.

**HUD top bar (new public API).** CYLPlaceholderHUDProgressStyle { Box (default), TopBar } (HUD.h:113-122), `progressStyle` (HUD.swift:378) and `topBarHeight` (default 3, :383), both @objc. With TopBar, show(progress:) draws a thin bar along the container's top edge (internal CYLPlaceholderHUDTopBarView, :1288, identifier "CYLPlaceholderHUDTopBar"), box hidden, tint color or foregroundColor when style custom, status text is the accessibility label ("Loading" localized when none, :869), VoiceOver percent as value, silent (no announcement or layout notification), touches pass through when maskType is none (:1157). Progress 1 (or dismiss) fills the bar in 0.2 s then fades; a progress shown meanwhile cancels the end and runs the queued dismiss completions; progress 1 with nothing shown shows nothing; a result, scenario, components, indeterminate show() or a box progress replaces the bar. Reduce Motion or a move back jumps instead of animating. Tests: Tests/CYLPlaceholderHUDTests.swift (14 new), CYLObjectiveCAPISmokeTests.m.
- Lead (unverified): top-bar state machine uses 5 flags (topBarShown, topBarEnding, topBarFilled, fadingOut, generation); the fill-completion closure compares generation, so a dismiss racing a new show could be subtle; the tests cover cancel and double dismiss.

**Localization.** CYLPlaceholderLocalization: setting language now also, when CYLRefreshConfig.default.languageCode is nil, resets the refresh bundle cache and posts CYLRefreshDidChangeLanguage (Localization.swift:58-66). Chinese resolution: explicit Hans wins over region ("zh-Hans-HK" is Simplified), "zh_TW" now Traditional (:120-126). The same rule in NSBundle+CYLRefresh (:134-143): Traditional only for a Hant script or TW/HK/MO without Hans; plain "zh", zh-CN, zh-SG are Simplified (fixes the old refresh-2 lead). Refresh text language order: CYLRefreshConfig.languageCode, else CYLPlaceholderLocalization.language, else preferred language, else English (NSBundle+CYLRefresh.swift:109). Stale: the file header comment at NSBundle+CYLRefresh.swift:11,14 still says "languageCode, else preferred language".

**Other.** UITableView+CYLTableViewPlaceHolder.swift and CYLRefreshConfig.swift comments now name cyl_placeholderView / cyl_installDefaultRefreshControls (selector rename in docs only). CYLPlaceholderScenario.swift only changes the line-icon color mechanism.

**Coverage of this run (area ios-placeholder).** New files read in full; the other changed files read as diffs with 1 to 2 lines of context (not full files); unchanged parts keep the section 4 reading of 1ab14227.
