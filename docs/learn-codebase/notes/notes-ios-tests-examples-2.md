> Read at commit 2ee30e88 (origin/master), 2026-12-16, mode weekly. UNVERIFIED: nothing was built, run or tested; defect claims are leads. Files re-read in this run are those changed since 1ab14227; areas not changed keep the notes of 1ab14227.

# Notes: part-ios-tests-examples-2 (iOS tests; list = 31 files)

## 1. Per file

### Tests/CYLPlaceholderHUDTests.swift
CYLPlaceholderHUD: init(containerView:)/shared; show(status:|progress:|image:|components:actions:|scenario:), showSuccess/Error/Info, setStatus, popActivity, dismiss(completion). States hidden/loading/progress/success/error/info/image/custom. activityCount ref-counts shows; results reset it to 0. Negative progress => indeterminate; >1 clamped. Default display = max(min 5s, 0.06*chars+0.5) capped by max. Single icon+title => contentView (CYLPlaceholderView) IS the box, placeholderView nil; multi-component => stack. Same-state show updates in place. graceTimeInterval; maskType none passes touches. Setting foregroundColor => style .custom. 4 notifications with status userInfo. HUD scenario (category .progress) reuses CYLRefresh* animations, repeat 0.

### Tests/CYLPlaceholderLottiePlaybackTests.swift
Lottie via CYLTabBarController animator registry (identifier "Lottie"); only real playable JSON gets animator (upstream PR #814). Animation view read via KVC (isAnimationPlaying, realtimeAnimationProgress, animationSpeed). Colors/DarkColors overrides; appearance change replaces animationView; speed/progress/contentMode survive. setProgress(1.5)/setSpeed(0) rejected. Helpers poll run loop (CI flake history in comments).

### Tests/CYLPlaceholderReactBridgeTests.swift
RN iOS halves w/o RN: CYLPlaceholderStackHostView (components, scenario, backgroundAction, restartToken, onAction body {action}, builds at layout; components win over scenario; restartToken first value = baseline, only increases restart) and CYLPlaceholderHUDController(container:,onAction:).handle(method:arguments:) -> CYLPlaceholderHUDBridge; new host view => new HUD, old dismissed.

### Tests/CYLPlaceholderResourceReporterTests.swift
CYLPlaceholderResourceReporter.shared: isEnabled (#if DEBUG default), report/resolve(resource:reason:source:), dedup by last path segment, text(visibleIn:) "first +N more", per-page filtering by source view; VC flag cylShowsMissingResources (off default) -> red cylStatusView; offline text wins. Network status faked via private selector cyl_setStatus:constrained:expensive:.

### Tests/CYLPlaceholderScenarioTests.swift
Scenario enum (.count = custom), Catalog (components, names round-trip incl. "CYLPlaceholderScenario" prefix, categories, permissions: 8 each own icon + Open Settings), StackView (first = reserved placeholderView; empty list still 1), Component (types icon/hint/button/separator/item; configuration/overrides/JSON/plist; copy), tap interaction/highlight, repeatCount (spinners loop 0, others 1), formats json/pag/riv/gif, 7 languages incl en + zh-Hans/Hant/ja/ko/ru/uk, fallbacks (pt-BR->en), resource lookup rejects ".." traversal, README 43 screenshots mapped once. ObjC `componentWithDictionary:error:` called via runtime. Only .success has showsImageWhenAnimationEnds.

### Tests/CYLPlaceholderStatusViewTests.swift
CYLPlaceholderStatusView (ported from CYLChatKit; height 44), CYLPlaceholderNetworkMonitor (raw notReachable 0, WWAN 1, WiFi 2; unknown counts reachable; same status not re-reported), VC cylStatusDisplay option set (.placeholder default/.statusBar/.all/[]), additionalSafeAreaInsets pushed/restored, cylStatusView nil restores default, cylShowsStatusViewWhenOffline keeps display, cylApplyStatusConfiguration (invalid changes nothing). Non-dictionary config must return error not crash (regression of Swift port a3c02c1). Gotcha: public constant spelled CYLPlaceholderStatusViewHight, with ...Height alias.

### Tests/CYLRefreshConsolidationTests.swift
All state controls share title storage (setTitle(_:for:), stateTitle, nil ignored via setStateTitle); animation controls share images (grow to tallest, usesRefreshIconView); both normal footers show noMoreDataImage only in noMoreData (state changes next runloop turn).

### Tests/CYLRefreshContainerViewTests.swift
RN CYLRefreshContainerView (.m) w/o RN: finds first UIScrollView one wrapper deep; header default CYLRefreshNormalHeader, footer BackNormal only while loadMoreEnabled; props before child applied later; JS-set refreshing/loadingMore/secondaryOpen never echoed as events, even true->false before the block runs (block runs in completion of 0.25s inset animation); headerStyle/footerStyle names, unknown = classic.

### Tests/CYLRefreshDrawnHeaderTests.swift
CYLRefreshDrawnHeader/Footer styles (13 headers; 5 footers BezierRadar/Material/Delivery/Phoenix/Taurus hosting a "style" header). Invariants: no NaN layers (CA drops whole commit); inset restored after removal and mid-refresh scrollMode switch; addsRefreshingInset=false; phase order releasing,refreshing,finishing,idle; beginRefreshing before window works; front-mode styles hitTest nil, hide via layer.mask with autoHideRefresh; hosted footer style never auto-hidden. Snapshot test only with CYL_SNAPSHOT_DIR (otherwise passes vacuously).

## 2. Suspected defects / stale docs
- Tests/CYLRefreshContainerViewTests.swift:5-7: header lists props refreshing/enabled/loadMoreEnabled/loadingMore/noMoreData "and the two events"; same file also tests loadsAfterNoMoreData (:98,:302), headerStyle/footerStyle (:320), secondaryOpen/footerSecondaryOpen + onSecondaryOpen/Close (:211-263). Stale comment.
- Tests/CYLRefreshDrawnHeaderTests.swift:408: leftover NSLog("CYLDEBUG ...") debug line.
- Tests/CYLRefreshDrawnHeaderTests.swift:347: testDrawnFooterSnapshots returns early (passes with no assertions) without CYL_SNAPSHOT_DIR (by design).
- Tests/CYLPlaceholderReactBridgeTests.swift:217-220: no assertion (crash check only).

## 3. Cross-platform differences / parity
- RN iOS stack props mirror Android CYLPlaceholderStackManager; onAction body {action} only "as on Android" (ReactBridge:5-11,114).
- RefreshContainer: no footer until loadMoreEnabled "as on Android" (Container:75); iOS defaults to back footer.
- Flutter DrivenHost follows Android CYLRefreshPlatformView channel (drive/release/finishRefresh/noMoreData), phase names are Android lowerCamel; footer param only boolean true (DrivenHost:5-9,58,93-101).

### Tests/CYLRefreshDrivenHostTests.swift
CYLRefreshDrivenHost (Flutter-free core, Flutter iOS): init(frame:params:eventSink), Params(footer bool only true, style String, expandHeight, scrollMode behind/stretch..., loadsAfterNoMoreData), handle(method:arguments:) -> .success/.error(code,message)/.notImplemented (bad_arguments, not_a_footer); events onPhase{phase,oldPhase}, onRefreshing once. host.layout (CYLRefreshDrivenLayout) inside host.container (slot; header anchored at bottom, footer at top). noMoreData label scrolled into view. Behind mode pinned like front; front header container must not clip. Pixel-count render checks for every CYLRefreshStyle.allCases (Cupertino footer exempt, spinner not captured by layer render).
### Tests/CYLRefreshDrivenLayoutTests.swift
CYLRefreshDrivenLayout: header/footer, drive(offset:dragging:startedAtEdge:), release(). Positive offset=header, negative=footer. Phases idle/pullToRefresh/releaseToRefresh/refreshing; state .pulling at armed; pullingPercent = offset/h/triggerRate. isRefreshEnabled, triggerMode .onEdge, triggersWhenReached, phase observers; auto footer loads once per drag; loadsAfterNoMoreData. Ports of Android CYLRefreshDrivenLayoutTest (footer cases commit b87c5c20).
### Tests/CYLRefreshDrivenStylesTests.swift
8 header and 6 (+Cupertino) footer styles full cycle under driven layout via same KVO as touch; refreshing block runs in completion of 0.25s inset animation.
### Tests/CYLRefreshFastPullTests.swift
Regression MJRefresh#1615 (no stack trace upstream): 19 header kinds, NaN/inf percents, zero height, removal mid-refresh.

### Tests/CYLRefreshFooterLayoutIssueTests.swift
MJRefresh #1583 (empty table back footer in bottom safe area masked by autoHideRefresh; default on iOS 26+), #1595 (pinned flow header stays through load more; back footer offset moves frame by frame since #1627), #1591 (paging table ends on whole page).
### Tests/CYLRefreshIconTests.swift
CYLRefreshIconAnimating: only Animation/Gif header+footers (arrow/spinner controls never create CYLRefreshIconView). Gif classes subclass Animation classes; images render through one CYLPlaceholderView with state text (labels alpha 0, iconView is a11y element). autoHideRefresh masks layer (not isHidden/alpha), default only iOS 26+; cylAutoHideRefresh/Header/Footer. 24 bundled icon names (22 CYLRefresh + 2 placeholder). Vertical trailer text rotated for non-CJK. contentMargin 16 given up only when narrow.
### Tests/CYLRefreshIssueBatch5Tests.swift
MJRefresh #1564 (end offscreen restores inset, completion once), #1540 paging collection, #1535 full-screen rows start loading, #1238 search bar header, #1146 self-sizing rows no jump (offset driver plain vs animated inset grouped). Uses fakeDragging subclass.

### Tests/CYLRefreshIssueBatch6Tests.swift
MJRefresh #1067 (monotonic move, keeps own inset), #1029 large title, #920 section index moves by refresh inset (front scrollMode adds none), #862 beginRefreshing in viewDidLoad starts in place.
### Tests/CYLRefreshPinnedSectionHeaderTests.swift
MJRefresh #1627/#1507 pinned section header (table + flow layout) with back footer; inset returned at once, end completion once; #1568 collection backgroundView stays in place.
### Tests/CYLRefreshRiveDrawnTableTests.swift
Pure CYLRefreshRiveDrawnTable: fraction(forInput:table:) linear, clamps ends, empty=>1; parse sorts/clamps/drops malformed with reason; slack(headerHeight:fraction:). CYLRefreshRiveOptions(dictionary:).drawnTable. RiveRuntime not linked in test target.
### Tests/CYLRefreshRiveFinishLatchTests.swift
CYLRefreshRiveFinishLatch (arm(playsFinish:)/consumeStop()/disarm(), isArmed) ; fake drawn header LatchedFinishingHeader mimics CYLRefreshRiveHeader: arm in onStatus(.finishing), disarm .idle; stale reports/timers must not end next refresh. Not covered: Rive callbacks.
### Tests/CYLRefreshRiveFinishTests.swift
riveFinishTimeout default 1.5 (0/negative/string => default); onRefreshFinishing returns hold seconds; finishAnimationDidEnd() ends early; drawn footer holds for hosted style.
### Tests/CYLRefreshRiveRetractTests.swift
CYLRefreshRiveRetract.keepsArt(pullAnimation && no idle); isOutOfView(both heights <0.5, or elapsed > limit).

### Tests/CYLRefreshRiveStyleTests.swift
CYLRefreshStyle.rive is 9th key; CYLRefreshStyleFactory.riveBuilder looked up by ObjC class name "CYLRefreshRiveBuilder" (test fake declares that name, so it only works if Rive subspec is NOT linked into the test target — otherwise class name collision). CYLRefreshRiveOptions: needs non-empty string riveFile, keeps only rive* keys, typed getters reject NaN; resolvedFileURL (absolute path, flutter_assets, loose resources). Fallback reasons strings: not linked / file not found or unreadable / needs riveFile / unknown refresh style X. RN container headerRive/footerRive props apply only while style == rive, any order.
### Tests/CYLRefreshSecondFloorTests.swift
Second floor (parity row 7): layout.configureSecondary(triggerOffset:dimension:), open/closeSecondary idempotent, phases secondaryArmed/secondaryOpen, opened/closed blocks; trigger 0 = off. Flutter host params secondaryTriggerOffset/Dimension/CloseTriggerOffset (bad->0), events onSecondaryOpened/Closed (sent for programmatic open too). RN container: floor child by accessibilityIdentifier == secondaryViewNativeID; close trigger default 80 (<=0 too); JS-set secondaryOpen not echoed. Push released at rest must close floor (pan state change). Header says written without compiler 2026-11-24.
### Tests/CYLRefreshStyleFactoryTests.swift
9 style names; bezierCircle footer -> classic quietly; unknown -> classic with one report; keys exact lowerCamel; mirrors Android CYLRefreshStyle.

### Tests/CYLRefreshStylesAPITests.swift
CYLRefresh public API: attach(to:target:action:), add/removeTarget, refreshingHandler, triggerRate (<=0 =>1), finishDuration + endRefreshing(success:) -> .finishing, scrollMode move/stretch/front(z=1)/behind(z=-1), colorAccent/Primary, lastUpdatedTime*, phase observers, resetsFooterAfterRefresh, start header (cylBeginRefreshing(startHeader:)), second floor header+footer (close trigger default 80), force begin restores options, succeededImage/noMoreDataImage/iconSize/iconOnTrailingSide, CYLRefreshPaging(header:footer:load(page,done(items,total,totalPage,error))) failed page not committed, auto footer loads via wheel (flutter_easy_refresh #631), beginRefreshingAnimationOnly, scroll observers, canTriggerBlock, CYLRefreshConfig.default creators/initializer, layout options defaults. Many CI-flake comments.
### Tests/CYLRefreshTestHeaders.swift
Recording subclasses CYLStatusRecordingHeader, CYLHookHeader (phaseDidChange deliberately no super), CYLAutoHookHeader.

[NOT in the file list of the 2026-12-16 run; not re-read] ### Tests/PlaceholderTests.swift (all 2093 lines)
Legacy cylReloadData placeholder: delegate beats data source; CYLTableViewPlaceHolderDelegate makePlaceHolderView, enableScrollWhenPlaceHolderViewShowing, optional frameForPlaceHolderViewInTableView:; prior scroll flag restored; any section with rows removes it; default frame follows resize and stays above keyboard; z-order above content/table header, below refresh header/footer (issue #8); section-header frames (#16).
CYLRefresh regressions: bundle/localization (single CYLTableViewPlaceHolder.bundle, 7 languages, 19 keys, unsupported -> en, missing bundle -> value via method swizzle); last-updated time locale aware; .willRefresh until in window, cancellable; inset restore invariants (repeated, hidden header, collection with isCollectionViewAnimationBug, inset reset during refresh MJRefresh#1628, no reentrant inset setter, system inset change PR#1444, #1483 overlap); teardown releases every header/footer/trailer kind (#1630; StoreHouse NSTimer retain); CYLRefreshValueAnimator stops when weak target dies; trailer lifecycle (removal/reparent/stale callbacks/own completions/auto trigger once per drag #1623/bounce restore); exclusivity opt-in isExclusiveWithOtherRefresh + blockedByOtherRefreshBlock (#1587, default off); auto footer float tolerance, header suppresses auto footer; paging footers (#1610, #1430; no override while dragging/decelerating/caller moved); noMoreDataDisplayDuration (#1585). CYLTestTimeout = 120 s (main thread starvation on CI).

### Tests/run-tests.rb
[UPDATED since 1ab14227: see update below] Generates temp xcodeproj (xcodeproj gem). Globs Tests/*.{swift,m} minus Lottie/Backend/AnimationRegistry/AccessibilityUI; HAND-WRITTEN list of core+HUD sources + Flutter CYLRefreshDrivenHost.swift + RN CYLRefreshContainerView.m, StackHostView.swift, HUDController.swift (checked: all 20 core/HUD .swift/.m names appear; new core files must be added by hand); CYLRefresh globbed minus Custom/Rive. PRODUCT_MODULE_NAME=CYLTableViewPlaceHolder, bridging header, CYL_ANIMATION_ENGINE_AVAILABLE; CocoaPods CYLAnimatedItem/Engine (NO animator) at Cartfile SHA + CYLBadge, CYLUtils, CYLDeallocBlockExecutor pins. Env TEST_DEPLOYMENT_TARGET (17.0), DEVELOPMENT_TEAM, CYL_EXTRA_CFLAGS, CYL_TEST_ACTION, DESTINATION, CYL_ONLY_TESTING; pod install retried 4x.
### Tests/run-animation-tests.rb
Only Lottie/Backend playback + AnimationRegistry tests; pods LottieSwift,GIF,PAG(PAG_SUBSPEC),Rive,SVGA; LINKAGE static|dynamic; PAG/RIVE fixtures default to sibling ../CYLTabBarController checkout (env overridable); binding .riv from build/fixtures (scripts/animation-tests.sh); pod install 3 tries.
### Tests/run-accessibility-tests.rb
Host app (Tests/AccessibilityHost/*.swift) + XCUITest CYLPlaceholderAccessibilityUITests.swift; compiles core+CYLRefresh(no Rive)+HUD; links Carthage xcframeworks built by scripts/cyltabbarcontroller-xcframework.sh (a different dependency path from the CocoaPods one in the other two runners).

## 2b. More suspected defects / stale docs
- Tests/CYLRefreshStylesAPITests.swift:357,359: comment cites "CYLRefreshSmartAPITests"; no such file in Tests/ (repo grep matched those comment lines among shown results). Stale name.
- Tests/CYLPlaceholderResourceReporterTests.swift:116-118: "a later load clears the entry" is asserted only if setAnimationFile returns true; core runner installs the engine with no animator (run-tests.rb:101-103,110), so it may be silently skipped (GUESS: depends whether bundled Lottie loads without animator).
- Tests/CYLRefreshIconTests.swift:331-333: speed assertion guarded by "if let lottie"; likely never runs in core runner for the same reason (GUESS).
- Tests/CYLPlaceholderLottiePlaybackTests.swift:177: all playback assertions up to :213 skipped under Reduce Motion (by design).
- Tests/CYLRefreshSecondFloorTests.swift:9-14: "Written without a compiler ... batch run is the first build" is likely out of date now (GUESS).
- Tests/run-accessibility-tests.rb:2: says host app "with Core" but also compiles CYLRefresh and HUD (:51-56). Minor.

- Inconsistency (fact): LottiePlaybackTests:46-49 says an NSPredicate expectation was seen evaluating only once on CI, yet NSPredicate expectations remain at LottiePlaybackTests:128-131 and :240-243, PlaceholderTests:1916-1919, HUDTests:131. Flake risk = GUESS.
- Tests/CYLRefreshStylesAPITests.swift:641-645: justifies a 60 s wait with "the iOS 12 simulator on CI"; run-tests.rb:8-9 says iOS 12 is no longer buildable. Stale rationale (test itself fine).
- setUp makes a visible UIWindow with no tearDown: ContainerViewTests:21-27, DrivenHostTests:20-25, DrivenLayoutTests:17-21, SecondFloorTests:26-33. XCTest retains test case instances until the run ends (known framework behavior), so windows with layouts/headers likely stay alive (impact = GUESS).
- Tests/CYLRefreshRiveStyleTests.swift:22: fake takes ObjC name CYLRefreshRiveBuilder; works only while the Rive subspec is not linked into this test target (run-tests.rb:89 excludes Custom/Rive).

## 3b. More cross-platform
- CYLRefreshStyle enum keys mirror Android CYLRefreshStyle (StyleFactoryTests:91-93); bezierCircle has no drawn footer; Cupertino footer is an auto footer.
- Flutter footer slot: Dart sends no expandHeight for footers (DrivenHost:293) and sizes drawn-style views to the pull (:332-333).
- StylesAPITests option names cite Android SmartRefresh listener names and flutter_easy_refresh options.
- RN secondary floor child is identified by nativeID (iOS: accessibilityIdentifier == secondaryViewNativeID).

## 4. Coverage
All 23 line-aligned chunks (<=24.5k chars each) were printed in full; no output truncation seen. Mechanical check: largest chunk after &<> HTML escaping = 24673 chars (limit ~30,000). Ledger computed from chunk ranges.

| File | Total lines | Lines read | Ranges |
|---|---|---|---|
| Tests/CYLPlaceholderHUDTests.swift | 282 | 282 | 1-282 |
| Tests/CYLPlaceholderLottiePlaybackTests.swift | 252 | 252 | 1-175, 176-252 |
| Tests/CYLPlaceholderReactBridgeTests.swift | 221 | 221 | 1-221 |
| Tests/CYLPlaceholderResourceReporterTests.swift | 180 | 180 | 1-141, 142-180 |
| Tests/CYLPlaceholderScenarioTests.swift | 692 | 692 | 1-365, 366-692 |
| Tests/CYLPlaceholderStatusViewTests.swift | 346 | 346 | 1-48, 49-346 |
| Tests/CYLRefreshConsolidationTests.swift | 80 | 80 | 1-80 |
| Tests/CYLRefreshContainerViewTests.swift | 342 | 342 | 1-44, 45-342 |
| Tests/CYLRefreshDrawnHeaderTests.swift | 455 | 455 | 1-178, 179-455 |
| Tests/CYLRefreshDrivenHostTests.swift | 424 | 424 | 1-147, 148-424 |
| Tests/CYLRefreshDrivenLayoutTests.swift | 343 | 343 | 1-149, 150-343 |
| Tests/CYLRefreshDrivenStylesTests.swift | 179 | 179 | 1-179 |
| Tests/CYLRefreshFastPullTests.swift | 108 | 108 | 1-108 |
| Tests/CYLRefreshFooterLayoutIssueTests.swift | 142 | 142 | 1-25, 26-142 |
| Tests/CYLRefreshIconTests.swift | 452 | 452 | 1-296, 297-452 |
| Tests/CYLRefreshIssueBatch5Tests.swift | 264 | 264 | 1-264 |
| Tests/CYLRefreshIssueBatch6Tests.swift | 236 | 236 | 1-5, 6-236 |
| Tests/CYLRefreshPinnedSectionHeaderTests.swift | 180 | 180 | 1-180 |
| Tests/CYLRefreshRiveDrawnTableTests.swift | 110 | 110 | 1-31, 32-110 |
| Tests/CYLRefreshRiveFinishLatchTests.swift | 208 | 208 | 1-208 |
| Tests/CYLRefreshRiveFinishTests.swift | 168 | 168 | 1-168 |
| Tests/CYLRefreshRiveRetractTests.swift | 38 | 38 | 1-38 |
| Tests/CYLRefreshRiveStyleTests.swift | 261 | 261 | 1-8, 9-261 |
| Tests/CYLRefreshSecondFloorTests.swift | 341 | 341 | 1-199, 200-341 |
| Tests/CYLRefreshStyleFactoryTests.swift | 101 | 101 | 1-101 |
| Tests/CYLRefreshStylesAPITests.swift | 796 | 796 | 1-247, 248-690, 691-796 |
| Tests/CYLRefreshTestHeaders.swift | 105 | 105 | 1-105 |
| Tests/PlaceholderTests.swift | 2093 | 2093 | 1-319, 320-765, 766-1173, 1174-1595, 1596-2031, 2032-2093 |
| Tests/run-accessibility-tests.rb | 86 | 86 | 1-86 |
| Tests/run-animation-tests.rb | 92 | 92 | 1-92 |
| Tests/run-tests.rb | 151 | 151 | 1-102, 103-151 |

Not fully read: none.
Side checks (not part of list, not "read"): Tests/ directory listing, repo grep, source-name glob against run-tests.rb.

## Update at 2ee30e88 (2026-12-16; diffs)
- Tests/run-tests.rb: pods now come from local folders, not a git clone: scripts/cyltabbarcontroller-checkout.sh returns the pinned CYLTabBarController checkout (aborts if CYLUtils.podspec is missing); CYLDeallocBlockExecutor 7c636dde is unpacked from a local clone (CYL_DEALLOC_LOCAL or ../CYLDeallocBlockExecutor) with a :git fallback; pod install retry sleeps attempt*15 s; other_runners also excludes CYLRefreshRiveStopTests; the Flutter source path is now CrossPlatform/flutter_cylplaceholder/ios/cyl_table_view_place_holder/Sources/cyl_table_view_place_holder/CYLRefreshDrivenHost.swift; require 'fileutils' added. Hand-written source list still must be edited for new core files; the new Tests/CYLRunLoopWait.swift is globbed with Tests/*.swift.
- Tests/run-animation-tests.rb: also builds CYLRefreshRiveStopTests; CYL_TEST_ACTION (default test; build-for-testing uses generic/platform=iOS Simulator) and CYL_ONLY_TESTING (-only-testing); dealloc pin 7c636dde.
- Tests/run-accessibility-tests.rb: embeds CYLDeallocBlockExecutor.xcframework too; xcodebuild test runs with -retry-tests-on-failure -test-iterations 3 (comment: a host app could not be terminated between tests on a loaded CI runner).
- Test file changes (about 20 files) swapped fixed spin() waits for cylWait or condition polling (CI-flake fixes); CYLRefreshIssueBatch5/6, ContainerView, PinnedSectionHeader and DrivenHost tests got longer or conditional waits; DrivenHost material header test now counts pixels in the layout frame at deep pulls.
- Lead (unverified): CYLRefreshStylesAPITests.swift calls cylWait with no timeout argument in two places (default 15 s) and uses the return value nowhere; a lost callback fails only through the following assertion.
- Lead (unverified): the SwiftPM test targets CYLTableViewPlaceHolderTests and ObjCTests state "never built"; nothing proves they compile.
