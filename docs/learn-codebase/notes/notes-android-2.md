# Notes: android-2 (learn-codebase)

> **Unverified reading notes.** Written by AI agents from reading commit `1ab14227`; nothing was built, run or tested. Defect and difference claims are unchecked leads (some are guesses), except the ones `docs/Task-Log.md` lists as checked again in the source (those were not reproduced either). Check the current code before acting on any of them.

## merged/library: third-party refresh headers (Kotlin translation, com.cyl.refresh.header.*)
- Every file says: translated from third-party Apache-2.0 Java; "JVM signatures match the Java version" (hence @JvmField protected, companion @JvmStatic).
- FalsifyAbstract: base of empty header/footer; draws only in edit mode; onReleased drives kernel setState(None) then RefreshFinish.
- FlyView (PathsView paper plane), MountainSceneView (FlyRefresh hills; updatePercent/setPrimaryColor; comment at :228 says now remembers bend factor).
- FunGameBase: while Refreshing, intercepts touches and moves spinner (rubber band y=M(1-100^(-x/H))); adds topMargin to content view while playing; onFinish returns Int.MAX_VALUE while finger down. FunGameView: curtain+status text; reads legacy srl* attrs then fgh* attrs (fgh wins).
- OnTwoLevelListener fun interface. MaterialDrawables: CircleImageView + MaterialProgressDrawable(Animatable via view Animation; isRunning checks parent.animation === mAnimation, issue #1600).
- StoreHouseBarItem/StoreHousePath (letters A-Z/a-z, 0-9, space, -, .; 57 units advance). Circle/WaterDropView (software layer). DropBounceInterpolator/WaveView (by amyu, software layer).
- Minor (observed): StoreHousePath comments "// 0f".."// 9f" are translation artifacts for digit labels (StoreHousePath.kt:223-292). DropBounceInterpolator.kt:27-29 comment formula (-19.., -6.5.., amplitudes 1.3/1.1) does not match code (:31-32 uses -38.4/+0.6 and -19.2/+0.3). FalsifyAbstract.kt:51 uses `bottom - d` instead of height-d (edit-mode only).

## CYLRefreshLayout.kt (core engine, 2593 lines) + layout/api, constant, listener, simple
- ViewGroup implementing RefreshLayout, NestedScrollingParent, com.cyl.placeholder.CYLPlaceholderLoadMoreHost. Java field names kept. Max 3 XML children (:273); content/header/footer inference :270-306; default creators + initializer are static (companion).
- spinner = signed pull px (+header, -footer). RefreshState enum (role header/footer, dragging/opening/finishing/twoLevel flags; toFooter/toHeader rely on enum order). mState vs mViceState (intended state while another is open). RefreshKernelImpl.setState/moveSpinner drive transitions and component callbacks; animSpinner with duration=0 means canceled (listeners check it, :1336, :1096, :1165).
- Rates <10 are multiples of height, >=10 px (:262-264). DimensionStatus ranks sources of header/footer height. SpinnerStyle Translate/Scale(deprecated)/FixedBehind/FixedFront/MatchLayout.
- Issue-fix comments throughout: reattach keeps Refreshing/Loading (:558-612), auto-open animator not interrupted by touch (:1020-1022), late listener adoption cancels auto-finish (3s refresh/2s load w/o listener) (:1851-1890), followReplacedAnimator (#1455), obtainLike multi-pointer, computeScroll AIOOBE guard, accessibility actions refresh/load more (:949-968).
- CYL hooks: cyl_placeholderDidChange disables load more while a list placeholder shows, restores after (:1677-1698); cylTouchDownListeners (:691); cylRefreshNow (:1157).
- Component API: RefreshComponent (onInitialized/onMoving/onReleased/onStartAnimator/onFinish->delay ms or Int.MAX_VALUE/onStateChanged/onAutoRefresh/autoOpen). SimpleComponent wraps views or flips header<->footer, maps states; cylSpinnerStyle override setter; SimpleBoundaryDecider; SimpleMultiListener.

### Defects/gotchas (layout)
- finishRefresh(delayed)/finishLoadMore(delayed): only low 16 bits are caller delay, sign-extended (CYLRefreshLayout.kt:1973-1975, 2053-2054): delay >32767 ms becomes negative => runs immediately; >=65536 spills into the "animation delay" half. Api.kt:499 documents plain "after delayed milliseconds". (Upstream behaviour.)
- cyl_placeholderDidChange (:1686-1697): setEnableLoadMore called by app WHILE placeholder shows is overwritten by the saved pair on hide; also during showing mEnableLoadMore=false can be re-enabled by that call. `list` param ignored (several lists in one layout share one saved pair).
- Auto load more with no listeners posts auto-finish twice (:1078 via setStateDirectLoading(false) and again :1460).
- Stale/duplicate KDoc: :1151-1156 "Opens the header and starts refreshing." orphaned above cylRefreshNow; Utils.kt:30-37 two stacked KDocs on coordinatorLayoutAvailable.
- Constants.kt:97-102 DeadLockUnNotify and DeadLock both ordinal 10 (comment says later source replaces earlier; likely upstream quirk).

## layout/util/Utils.kt, wrapper/Wrappers.kt
- DesignUtil hooks CoordinatorLayout/AppBarLayout (Material is compileOnly; availability checked by reflection). CYLRefreshUtil: viscous-fluid interpolator, canRefresh/canLoadMore recursion honoring srl_tag fixed/fixed-top/fixed-bottom, isPager by class name (no hard dependency), fling, dp2px (system density).
- RefreshContentWrapper finds scrolling view (BFS), translates content or translation views, wraps in FrameLayout for fixed header/footer with Space placeholder (issue #1138). RefreshHeaderWrapper/RefreshFooterWrapper wrap arbitrary views.

## merged/library tests (Robolectric sdk 34)
- ComponentTest: iOS-named API (CYLRefreshHeader/Footer, cyl_header/cyl_footer, paging, secondary floor, drawn headers, trigger modes, triggersWhenReached, autoTriggerTimes (reflects private fields mScrollBoundaryDecider/mEnableAutoLoadMore), exclusive refresh).
- DrivenLayoutTest/SpikeTest/SlotTest: CYLRefreshDrivenLayout (Flutter driven mode: drive(offset,dragging,startedAtEdge)/release, slotHeight/anchorShift/behindShift, drawn footer no-more-data label). SlotTest header says "Written, not run (docs/Task-Log.md ...)" (CYLRefreshDrivenSlotTest.kt:18) - status may be stale (guess). SpikeTest asserts classic text does NOT follow setPhase without layout.
- IconPlayback, PagingSnap (RecyclerView+PagerSnapHelper), PlaceholderLoadMore (cross-module hook), Rive (fallback to classic w/ one log line; module :merged-rive absent), Style (9 keys), Trailer (horizontal).

## android/placeholder: build + Component + Configuration
- build.gradle.kts: ns com.cyl.placeholder, compileSdk 35, minSdk 23; api dep on cyltabbarcontroller-animateditem (version from -PcylAnimatedItemVersion or CYLTabBarController podspec of included build); recyclerview compileOnly; maven artifact io.github.chenyilong:cyltableviewplaceholder:0.1.0.
- CYLPlaceholderComponent: kinds Item/Hint/Button/Separator; spacingBefore defaults 12/4/20/14 dp; factories with iOS names; bundled animation path asset:CYLPlaceholderAnimations/<file>, repeat 1 unless spinner (animationLoopsByDefault).
- CYLPlaceholderConfiguration.kt: JSON/plist parsing, componentWithDictionary, StackView/StatusView/PlaceholderView fromConfiguration, Activity.cyl_applyStatusConfiguration (atomic: validates before applying). String keys mapped via snake_case to Android resources (resource lookup by getIdentifier).
- Differences: no SF Symbols ("system:" refused), no image bundle, font size only (no UIFont).
- Doc nit: fromContentsOfURL doc (:294) says ".json" file; readConfigurationFile also takes .plist (:110-123); same for fromItemContentsOfURL (:375).

## ResourceMonitor, Scenario catalog, StackView (part 1)
- CYLPlaceholderResourceMonitor: debuggable-app-only (enabled override); one status bar per activity listing missing animation resources; offline bar wins; hooks the CYLAnimatedItem engine by reflection (installEngineListener/attach) - Proguard keep rules needed per doc.
- CYLPlaceholderScenario enum (35 scenarios, iOS order), Category, Permission (permissionScenarios index == Permission ordinal), ButtonStyle, action string constants (iOS values), catalog: components per scenario, bundled animation file lists, animationLoopsByDefault by filename substring.
- Orphan KDoc: CYLPlaceholderScenario.kt:455-457 "Every animation file name..." sits above another KDoc (belongs to allAnimationFileNames :478).
- StackView: FrameLayout of centered LinearLayout; items are CYLPlaceholderView; actions->handlers; backgroundAction makes whole view a button; attaches first playable bundled animation from assets/CYLPlaceholderAnimations.
- DEFECT (confirmed below): CYLPlaceholderStackView.kt:263-266 components with usesItemAttributes (componentWithBundledAnimation, componentWithAttributes with extra keys) return the fromItemAttributes view early: component.animationRepeatCount / animationSpeed / imageSide / tinted / showsImageWhenAnimationEnds are not applied (itemComponents not recorded). componentWithBundledAnimation bakes repeat count into extraAttributes (Component.kt:181) so a later repeatCount/animationLoops (incl. config dictionary, Configuration.kt:155-168) is ignored, contradicting Component.kt:83-86 "a value set here wins".

## CYLPlaceholderStatus.kt
- CYLPlaceholderLocalization (en, zh-Hans, zh-Hant, ja, ko, ru, uk), NetworkMonitor singleton (ConnectivityManager callback; posts to main only on status change), CYLPlaceholderStatusView banner (horizontal CYLPlaceholderView), CYLPlaceholderStatusDisplay bit flags, Activity extensions (state stored in decorView tag): cyl_statusView, cyl_statusDisplay, cyl_setStatusDisplay, cyl_showsStatusViewWhenOffline, cyl_placeholderHidden, cyl_placeholderScrollView.
- StackView early-return CONFIRMED (viewFor :263-266 returns before :268-285). Also tinted=false ignored: componentWithBundledAnimation(..., Empty, ...) sets tinted=false (Component.kt:177) but the view keeps default tintsIcon=true (CYLPlaceholderView.kt:403), so colored Empty illustration fallback gets tinted (from code reading, not run).
- DEFECT Status.kt:383-398: shared monitor has ONE status block; a second Activity enabling cyl_showsStatusViewWhenOffline replaces the first's; block captures Activity and is never cleared on false/destroy (leak); if monitor already knows offline, newly enabling activity gets no callback (update returns early :166, startMonitoring returns early :130) so bar not shown until next change.
- LIKELY DEFECT Status.kt:135-139: registerNetworkCallback for ALL internet networks; onLost of any one -> NotReachable even if another network remains (runtime effect unverified).

## CYLPlaceholderView / CYLTableViewPlaceHolder / Bridge / HUD
- CYLPlaceholderStyle (51), Message(9), TapHighlight, Badge style+shared appearance, CYLPlaceholderAnimationPlayer + factory (adapted into CYLAnimatedItem engine as animator, priority 1000). CYLPlaceholderView extends external CYLAnimatedItemView (imageView=iconView, textLabel=titleView); drivesAnimationPlayback=false; repeat count: engine only loops, GIF replayed by timer; image sequences; badge; selection colors; '?'->'#' option rewrite for local paths; reportsContentSize.
- CYLTableViewPlaceHolder.kt: RecyclerView extensions cyl_placeholderViewBlock/cyl_reloadData/cyl_placeholderHidden/cyl_placeholderView; delegate on adapter; swaps list GONE with sibling host (NestedScrollView if scroll enabled); notifies nearest CYLPlaceholderLoadMoreHost ancestor. Invariants: list must already have parent (:114); adapter swap noticed only on next update/cyl_reloadData (observe() :92); LayoutParams copy via reflection with plain fallback (:135, may lose parent-specific params - guess).
- CYLPlaceholderBridge / HUDBridge: map/string entry points for Flutter & React Native.
- HUD: FrameLayout overlay; states; mask types; grace time; activityCount; timed display clamp 1.5..5s, 0.06s/char+0.5; hostFor picks overlaying ancestor; max width 260dp.
- DEFECT HUD.kt:422-434: dismissWithDelay posts an anonymous lambda that nothing can cancel (showContent :285 removes only dismissRunnable). dismiss() (even delay 0) followed by show*/showContent before it runs, or during fade-out (present() :276 doesn't reset alpha/cancel animator when parent != null), removes the new HUD. (from code; not run)
- DEFECT HUD.kt:335-346 vs 350-404: pending graceRunnable is cancelled only by showTimed/dismiss; showProgress/showComponents/showScenario during grace get overwritten by the spinner later.
- DEFECT (parity gap, verified against iOS CYLPlaceholderHUD.swift:327-335) HUD.kt:179,385: showSuccessWithStatus default icon is CYLPlaceholderStyle.Info (same as info), though R.drawable.cyl_placeholder_check_circle exists (Scenario.kt:696).
- LIKELY DEFECT Bridge.kt:55-63: handlers registered only for actions named in configuration "components"/"backgroundAction". A {"scenario":"RetryButton"} config (or action set via "overrides") gets no handler, so onAction never fires, contrary to doc :51-52 (checked BridgeTest: only "components" actions are tested, :62-77 and :121-127).

## placeholder tests (part)
- ConfigurationTest, HUDTest (no test of show-right-after-dismiss), ResourceMonitorTest (fake engine objects), StackViewTest (asserts 35 scenarios), StatusTest, ViewTest.
- ConfigurationTest.kt:56 asserts only component.animationRepeatCount==0 for LoadFailed animation + repeatCount "loop"; it never checks the stack view's repeat count, so the StackView early-return defect is untested.
- STALE TODO: CYLPlaceholderViewTest.kt:113-115 says to re-add the test "together with the explicit drivesAnimationPlayback = false in the view's init" but init already has it (CYLPlaceholderView.kt:639).


## Additional findings (view / stack / table / HUD)
- LIKELY MAJOR DEFECT CYLTableViewPlaceHolder.kt:114,139: when the RecyclerView is the DIRECT content of CYLRefreshLayout, the placeholder host is added to the CYLRefreshLayout itself. Its onMeasure (CYLRefreshLayout.kt:382-505) and onLayout (:506-555 on) handle only header/content/footer, and onViewAdded (:920) ignores a child once content exists, so the host would get no size while the list is GONE. CYLRefreshPlaceholderLoadMoreTest.kt:60 wraps the list in a FrameLayout and checks only parent != null; TableViewPlaceHolderTest uses LinearLayout only. Not run.
- Table minor: doc :172-173 "null stops it", but a delegate adapter still shows its placeholder; a changed viewBlock while shown keeps the old view until cyl_reloadData; LayoutParams fallback (:135-136) drops margins/weights.
- DEFECT StackView: component.accessibilityIdentifier is applied to no view (grep: no use in CYLPlaceholderStackView.kt), contrary to Component.kt:62-65. interactionEnabled=false only affects Button (:305) and tap highlight (:189); an item with an action still gets the click listener (:212), contrary to Component.kt:77-80.
- HUD: show() with no status and no icon creates no placeholderView (HUD.kt:303), so a later setStatus("x") (:360-367) stores but displays nothing.
- fromItemAttributes (Configuration.kt:368) uses the image constructor, so CYLPlaceholderItemStyle Empty stays tinted; only the style constructors (View.kt:371-381) turn tint off for Empty.
- CYLPlaceholderBadge: property named placeholderBadgeValue because the engine class has a final badgeValue.

## android/scripts/import-ios-resources.py (read only, not run) and settings.gradle.kts
- Script: copies 53 bundle PNGs to drawable-xhdpi (cyl_placeholder_<snake>), converts 7 lproj Localizable.strings to cyl_placeholder_strings.xml (%@ to %s, %lu/%ld/%d to %d), copies CYLPlaceholder*.json/.gif + LICENSE/NOTICE to assets/CYLPlaceholderAnimations. Never deletes stale outputs. The script copies no .pag/.riv, yet the assets folder contains some (e.g. CYLPlaceholderLoading.pag/.riv), so those (and apparently the CYLRefresh* files) are maintained by some other path and re-running the script would not refresh them (source of them not checked).
- settings: modules :placeholder, :merged (merged/library), :merged-rive, :merged-example, :classifymenu (external checkout; required even for core-only builds because of the throw at :68-73); composite build of CYLTabBarController Example-Android with substitutions cyltabbar and animateditem. Configuration phase may run bash checkout scripts (network side effect). Google Maven Central mirror first; JitPack restricted by group.
- Note: :50-51 says only :merged-example uses classifymenu, yet every Gradle invocation needs it (design gotcha). :51 comment hardcodes commit 9b62c229 next to the classifymenu.commit pin (may go stale; classifymenu.commit not found at repo root; other locations not searched).

## Suspected defects / stale docs: consolidated index (details above; all from reading, nothing run)
1. CYLTableViewPlaceHolder.kt:114,139 direct list in CYLRefreshLayout (likely, major).
2. CYLPlaceholderStackView.kt:263-266 early return drops repeat/speed/size/tint settings; Component.kt:177,181 vs :83-86.
3. CYLPlaceholderHUD.kt:422-434 delayed dismiss / fade-out can remove a newer HUD; :335-346 grace spinner can overwrite progress/custom; :385 success icon is Info; :303/:360-367 setStatus invisible.
4. CYLPlaceholderStatus.kt:383-398 single status block, Activity leak, no initial offline callback; :135-139 multi-network onLost (likely).
5. bridge/CYLPlaceholderBridge.kt:55-63 scenario/override actions never reach onAction (likely).
6. CYLPlaceholderStackView.kt:212 interactionEnabled ignored for click; accessibilityIdentifier unused.
7. CYLRefreshLayout.kt:1973-1975, 2053-2054 delay >32767 ms truncation; :1686-1697 load-more restore overwrites app setting; :1078/:1460 double auto-finish; :1151-1156 orphan KDoc.
8. Docs/comments: Configuration.kt:294,:375; Scenario.kt:455-457; Utils.kt:30-37; Constants.kt:97-102; DropBounceInterpolator.kt:27-32; CYLPlaceholderViewTest.kt:113-115 stale TODO (init :639 already sets it); DrivenSlotTest.kt:18 (staleness is a guess).

## Cross-platform differences
- Table and collection are both RecyclerView extensions on Android.
- "system:" SF Symbols refused (Configuration.kt:315); drawables by name instead of an image bundle; font is sp size, not UIFont.
- iOS string/image keys map to snake_case Android resources; badge is placeholderBadgeValue.
- Animation goes through CYLTabBarController's animateditem engine (reflection; libraries optional, static fallback); a bundled animation replaces the static icon.
- HUD success defaults differ (verified): iOS successImage is a checkmark and successAnimationFileName is "CYLRefreshDoneCircle.json" (iOS CYLPlaceholderHUD.swift:327, :332-335); Android successAnimationFileName defaults to null (HUD.kt:179) and the icon falls back to Info (HUD.kt:385).
- HUD max width 260 dp mirrors iOS 260 pt.
- Refresh: third-party easter-egg toast removed; CYLRefreshDrivenLayout (Flutter driven mode) and CYLPlaceholderBridge/HUDBridge (Flutter/React Native) are Android bridge surfaces; Rive style falls back to classic without :merged-rive.

## Coverage (51/51 listed files read in full)
| file | total lines | lines read |
|---|---|---|
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/falsify/FalsifyAbstract.kt | 71 | 71 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/flyrefresh/FlyView.kt | 23 | 23 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/flyrefresh/MountainSceneView.kt | 364 | 364 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/fungame/FunGameBase.kt | 215 | 215 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/fungame/FunGameView.kt | 433 | 433 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/listener/OnTwoLevelListener.kt | 15 | 15 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/material/MaterialDrawables.kt | 450 | 450 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/storehouse/StoreHouseBarItem.kt | 115 | 115 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/storehouse/StoreHousePath.kt | 330 | 330 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/waterdrop/Circle.kt | 29 | 29 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/waterdrop/WaterDropView.kt | 227 | 227 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/waveswipe/DropBounceInterpolator.kt | 35 | 35 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/waveswipe/WaveView.kt | 551 | 551 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/CYLRefreshLayout.kt | 2593 | 2593 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/api/Api.kt | 627 | 627 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/constant/Constants.kt | 302 | 302 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/listener/Listeners.kt | 145 | 145 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/simple/Simple.kt | 220 | 220 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/util/Utils.kt | 252 | 252 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/wrapper/Wrappers.kt | 267 | 267 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshComponentTest.kt | 807 | 807 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshDrivenLayoutTest.kt | 320 | 320 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshDrivenModeSpikeTest.kt | 50 | 50 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshDrivenSlotTest.kt | 143 | 143 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshIconPlaybackTest.kt | 72 | 72 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshPagingSnapTest.kt | 62 | 62 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshPlaceholderLoadMoreTest.kt | 86 | 86 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshRiveTest.kt | 208 | 208 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshStyleTest.kt | 50 | 50 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshTrailerTest.kt | 142 | 142 |
| android/placeholder/build.gradle.kts | 133 | 133 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderComponent.kt | 224 | 224 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderConfiguration.kt | 501 | 501 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderResourceMonitor.kt | 252 | 252 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderScenario.kt | 703 | 703 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderStackView.kt | 344 | 344 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderStatus.kt | 408 | 408 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderView.kt | 1026 | 1026 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLTableViewPlaceHolder.kt | 216 | 216 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/bridge/CYLPlaceholderBridge.kt | 119 | 119 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/hud/CYLPlaceholderHUD.kt | 496 | 496 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderConfigurationTest.kt | 219 | 219 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderHUDTest.kt | 140 | 140 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderResourceMonitorTest.kt | 196 | 196 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderStackViewTest.kt | 195 | 195 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderStatusTest.kt | 111 | 111 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderViewTest.kt | 251 | 251 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLTableViewPlaceHolderTest.kt | 121 | 121 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/bridge/CYLPlaceholderBridgeTest.kt | 128 | 128 |
| android/scripts/import-ios-resources.py | 80 | 80 |
| android/settings.gradle.kts | 119 | 119 |

Not fully read: none. Files outside the list that were only grepped or not opened: external CYLTabBarController animateditem, resources/assets, example apps.

Verification of the interaction/identifier defect: search of all placeholder main sources shows component.accessibilityIdentifier is only declared (Component.kt:65) and set (Configuration.kt:179), never read (the item-attribute key CYLPlaceholderItemAccessibilityIdentifier does set view.tag, Configuration.kt:481, a separate path). StackView never sets tapInteractionEnabled from the component; performAction (StackView.kt:231-235) checks only for a handler, and CYLPlaceholderView.performClick (:788-791) always runs the click listener. DEFECT stands. iOS file also read in part for the HUD comparison (not a listed file).
