# Notes: android-2 (learn-codebase)

> Read at commit 2ee30e88 (origin/master), 2026-12-16, mode weekly. UNVERIFIED: nothing was built, run or tested; defect claims are leads. Files re-read in this run are those changed since 1ab14227; areas not changed keep the notes of 1ab14227.

## Changes since 1ab14227 (re-read this run at 2ee30e88; line refs checked in source)
- CYLPlaceholderScenario.kt (747 lines): new PageLoadFailed scenario (enum entry near :193; category LoadFailed per StackViewTest:53); CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(context, detail) (:737) = icon + title + optional hint (the caller's detail, left out when empty) + Retry (test: StackViewTest:36-55; the empty-detail list has 2 components); allScenarios (:355) = enum entries; scenarioNamed (:380) accepts "pageLoadFailed", "retrybutton" and the full "CYLPlaceholderScenarioRetryButton"; actionNamed (:391) maps "retry" to the constant, unknown names pass through; localizedNameForScenario (:423) builds the string key by name and reads it with getIdentifier on context.packageName (app resource shrinking could drop those strings: lead, not tested); animationLoopsByDefault word list (:473): spinners loop, other bundled files play once (StackViewTest:181-199); Success icon showsImageWhenAnimationEnds = true (:722), the only one (test :67-76).
- CYLPlaceholderStackView.kt (349 lines): constructors (context, scenario, actions?) and (context, components, actions?) with @JvmOverloads (:37-46); new restartAnimation (:71-73); ANIMATION_FOLDER = "CYLPlaceholderAnimations" (:340); background action sets a button-class accessibility delegate (:251-258); icon actions get a contentDescription (:287-288); view contentDescription = localized scenario name (:142).
- CYLPlaceholderStatus.kt (414 lines): CYLPlaceholderLocalization (supportedLanguages en, zh-Hans, zh-Hant, ja, ko, ru, uk at :30; language :36; effectiveLanguage :42-55 where an explicit script beats the region, tested in StatusTest:48-62; localizedContext :61; localizedStringForKey :72); CYLPlaceholderNetworkMonitor.sharedMonitor(context) (:187; the KDoc at :103 says ACCESS_NETWORK_STATE comes from the library manifest, the manifest was not in this list); status banner uses new R.drawable.cyl_placeholder_status_fail (:277) and a polite live region (:260); Activity extensions cyl_statusView, cyl_placeholderScrollView, cyl_statusDisplay, cyl_setStatusDisplay, cyl_showsStatusViewWhenOffline, cyl_placeholderHidden; calls CYLPlaceholderResourceMonitor.refresh (:400).
- CYLPlaceholderView.kt (1046 lines): extends CYLAnimatedItemView; registerAnimationFactory(factory, extension) (:1000) registers an engine animator with priority 1000; setAnimationFile(path) accepts "asset:...", "file:///android_asset/..." and "#options" (:829) and reports a missing file to CYLPlaceholderResourceMonitor (:836); placeholderBadgeValue (:558) goes through CYLBadge (number cap 99+, "0" hides, "" is a dot; ViewTest:118-127, :43-56); setAnimationImages (:878); accessibilityLabel (:657) and accessibilityText override (:763); reportsContentSize (:533); imageForStyle by getIdentifier (:1022); localizedTextForMessage (:1032); sharedAppearance badge (:241). Without Lottie/libpag/rive on the classpath the view shows the still image (ViewTest:288-308).
- CYLPlaceholderHUD.kt (702 lines, package com.cyl.placeholder though in hud/): constructor (context, containerView?) is a FrameLayout; enums Style (Automatic, Light, Dark, Custom), MaskType (None, Clear, Black, Gradient, Custom), ProgressStyle (Box, TopBar; :64-74), State (:79-96); companion sharedHUD(containerView) (:660, keyed by context identity) and class-level calls that silently do nothing until sharedHUD was called (:666-700). Properties: style, maskType, progressStyle, topBarHeight 3 dp, foregroundColor, hudBackgroundColor, backgroundLayerColor, font, fontTypeface, cornerRadius 14, minimumSize 100x100, animationSize 56, offsetFromCenter, loading/progress/successAnimationFileName, success/error/infoImage, graceTimeInterval 0, minimumDismissTimeInterval 1.5, maximumDismissTimeInterval 5, fade durations 0.15, hapticsEnabled false (:166-249). Methods: show, showWithStatus, showProgress(progress[, status]), setStatus, showInfo/Success/ErrorWithStatus, showImage, showComponents(components, actions), showScenario, popActivity (counts show calls), dismiss, dismissWithCompletion, dismissWithDelay. Host choice: hostFor() walks up to the nearest FrameLayout/RelativeLayout/ConstraintLayout/CoordinatorLayout (:314-323); box width capped at min(260 dp, container - 32 dp) (:373-375); box background alpha-white or dark (:282); accessibility: hudView live region polite (:122) and contentDescription = status (:380), TopBar is a horizontal ProgressBar whose label is the status or the localized "Loading" (:478-482). TopBar: touches reach the page, no box, fills to 100% then fades, progress >= 1 while hidden shows nothing, a new progress during the fill cancels the end (tests HUDTest:150-288).
- bridge/CYLPlaceholderBridge.kt (150 lines): placeholderView(context, params) reads the iOS item keys ("CYLTabBarItemTitle" etc. map to CYLPlaceholderItem*, the Android key wins; free-text "CYLPlaceholderItemMessage" becomes the title or a second line; "animationLoops", "animationSpeed" > 0), updatePlaceholderView (animationLoops, animationSpeed, restartAnimation), stackView(context, configuration, onAction), updateStackView (restartAnimation); CYLPlaceholderHUDBridge(context, container, onAction).handle(method, arguments) with methods show, showWithStatus, showProgress (progress clamped 0..1), setStatus, showInfo/Success/ErrorWithStatus, showComponents, popActivity, dismiss, dismissWithDelay; unknown method returns false. Not supported by the bridge: showScenario, showImage, topBar progressStyle (checked in source).
- Strings: cyl_placeholder_strings.xml has 112 keys in values/ (116 lines) and each of the six translations (zh-Hans, zh-Hant, ja, ko, ru, uk) has the same 112 keys (parity checked by program). Header says "Generated by android/scripts/import-ios-resources.py from the iOS en.lproj. Do not edit." New keys include cyl_placeholder_scenario_page_load_failed_name/title, cyl_placeholder_resource_missing(%1$s %2$s), cyl_placeholder_resources_missing(%1$s +%2$d), cyl_placeholder_status_network_unavailable.
- CYLRefreshComponent.kt (1089 lines) and CYLRefreshLayout.kt (2600 lines): header triggersWhenReached now calls layout.cylRefreshNow after ReleaseToRefresh (Component:512-514; Layout cylRefreshNow :1164-1166); the layout implements CYLPlaceholderLoadMoreHost.cyl_placeholderDidChange (:1693-1705): load more is switched off while a list's placeholder shows and restored afterwards; new cylTouchDownListeners (:691) and cylDragStartListener (:697, called at :799) used by trigger mode OnEdge; accessibility actions srl_action_refresh / srl_action_load_more (:960-975); onFinishInflate throws RuntimeException for more than 3 children (:273); easter-egg toast removed (JavaApiTest:238-247); CYLRefreshHeader preferences name "CYLRefresh" (Component:745); CYLRefreshBridge (Component:868-1009) is the layout's single OnMultiListener (:1003), one per layout, tag R.id.cyl_refresh_bridge; cyl_header / cyl_footer setters (:1020-1044), null disables pull (ComponentTest:90-100); cyl_totalDataCount (:1082). Minor (checked): class KDoc at Component:23-28 sits above whenIdle (:33), class at :43 undocumented.
- Tests: placeholder tests HUDTest (315 lines), StackViewTest (219), StatusTest (127), ViewTest (379), BridgeTest (155), all Robolectric sdk 34; library tests described in android part 1. No test of showScenario with an unsupported-action path or of dismiss racing a later show (lead for item 3 below).
New leads from this run (unverified)
- CYLPlaceholderHUD.sharedHUD (:660-664): a second Activity gets a new HUD and replaces the shared one; the first Activity's HUD stays attached but unreachable by class-level calls (checked in source, not reproduced).
- HUD TopBar is not exposed through CYLPlaceholderHUDBridge (no progressStyle argument): Flutter / React Native hosts cannot use it yet (checked in source).

## merged/library: third-party refresh headers (Kotlin translation, com.cyl.refresh.header.*)
- Every file says: translated from third-party Apache-2.0 Java; "JVM signatures match the Java version" (hence @JvmField protected, companion @JvmStatic).
- FalsifyAbstract: base of empty header/footer; draws only in edit mode; onReleased drives kernel setState(None) then RefreshFinish.
- FlyView (PathsView paper plane), MountainSceneView (FlyRefresh hills; updatePercent/setPrimaryColor; comment at :228 says now remembers bend factor).
- FunGameBase: while Refreshing, intercepts touches and moves spinner (rubber band y=M(1-100^(-x/H))); adds topMargin to content view while playing; onFinish returns Int.MAX_VALUE while finger down. FunGameView: curtain+status text; reads legacy srl* attrs then fgh* attrs (fgh wins).
- OnTwoLevelListener fun interface. MaterialDrawables: CircleImageView + MaterialProgressDrawable(Animatable via view Animation; isRunning checks parent.animation === mAnimation, issue #1600).
- StoreHouseBarItem/StoreHousePath (letters A-Z/a-z, 0-9, space, -, .; 57 units advance). Circle/WaterDropView (software layer). DropBounceInterpolator/WaveView (by amyu, software layer).
- Minor (observed): StoreHousePath comments "// 0f".."// 9f" are translation artifacts for digit labels (StoreHousePath.kt:223-292). DropBounceInterpolator.kt:27-29 comment formula (-19.., -6.5.., amplitudes 1.3/1.1) does not match code (:31-32 uses -38.4/+0.6 and -19.2/+0.3). FalsifyAbstract.kt:51 uses `bottom - d` instead of height-d (edit-mode only).

## CYLRefreshLayout.kt (core engine, 2600 lines at 2ee30e88) + layout/api, constant, listener, simple
- ViewGroup implementing RefreshLayout, NestedScrollingParent, com.cyl.placeholder.CYLPlaceholderLoadMoreHost. Java field names kept. Max 3 XML children (:273); content/header/footer inference :270-306; default creators + initializer are static (companion).
- spinner = signed pull px (+header, -footer). RefreshState enum (role header/footer, dragging/opening/finishing/twoLevel flags; toFooter/toHeader rely on enum order). mState vs mViceState (intended state while another is open). RefreshKernelImpl.setState/moveSpinner drive transitions and component callbacks; animSpinner with duration=0 means canceled (listeners check it, :1336, :1096, :1165).
- Rates <10 are multiples of height, >=10 px (:262-264). DimensionStatus ranks sources of header/footer height. SpinnerStyle Translate/Scale(deprecated)/FixedBehind/FixedFront/MatchLayout.
- Issue-fix comments throughout: reattach keeps Refreshing/Loading (:558-612), auto-open animator not interrupted by touch (:1020-1022), late listener adoption cancels auto-finish (3s refresh/2s load w/o listener) (:1851-1890), followReplacedAnimator (#1455), obtainLike multi-pointer, computeScroll AIOOBE guard, accessibility actions refresh/load more (:949-968).
- CYL hooks: cyl_placeholderDidChange disables load more while a list placeholder shows, restores after (:1677-1698); cylTouchDownListeners (:691); cylRefreshNow (:1157).
- Component API: RefreshComponent (onInitialized/onMoving/onReleased/onStartAnimator/onFinish->delay ms or Int.MAX_VALUE/onStateChanged/onAutoRefresh/autoOpen). SimpleComponent wraps views or flips header<->footer, maps states; cylSpinnerStyle override setter; SimpleBoundaryDecider; SimpleMultiListener.

### Defects/gotchas (layout)
- finishRefresh(delayed)/finishLoadMore(delayed): only low 16 bits are caller delay, sign-extended (CYLRefreshLayout.kt:1981-1982, 2060-2061 (checked in source: `delayed shl 16 shr 16`)): delay >32767 ms becomes negative => runs immediately; >=65536 spills into the "animation delay" half. Api.kt:499 documents plain "after delayed milliseconds". (Upstream behaviour.)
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
- build.gradle.kts: ns com.cyl.placeholder, compileSdk 35, minSdk 23; api deps io.github.chenyilong:cyl-animated-item and :cyl-badge (build :66, :69), version from -PcylAnimatedItemVersion or the s.version of the CYLTabBarController podspec of an included build or a :cylanimateditem project (:44-54), unversioned when neither is found; recyclerview compileOnly (:74) and testImplementation (:75); maven artifact cyl-table-view-place-holder (:118), version 0.1.1 (:95) (checked in source at 2ee30e88; was cyltableviewplaceholder:0.1.0 at 1ab14227).
- CYLPlaceholderComponent: kinds Item/Hint/Button/Separator; spacingBefore defaults 12/4/20/14 dp; factories with iOS names; bundled animation path asset:CYLPlaceholderAnimations/<file>, repeat 1 unless spinner (animationLoopsByDefault).
- CYLPlaceholderConfiguration.kt: JSON/plist parsing, componentWithDictionary, StackView/StatusView/PlaceholderView fromConfiguration, Activity.cyl_applyStatusConfiguration (atomic: validates before applying). String keys mapped via snake_case to Android resources (resource lookup by getIdentifier).
- Differences: no SF Symbols ("system:" refused), no image bundle, font size only (no UIFont).
- Doc nit: fromContentsOfURL doc (:294) says ".json" file; readConfigurationFile also takes .plist (:110-123); same for fromItemContentsOfURL (:375).

## ResourceMonitor, Scenario catalog, StackView (part 1)
- CYLPlaceholderResourceMonitor: debuggable-app-only (enabled override); one status bar per activity listing missing animation resources; offline bar wins; hooks the CYLAnimatedItem engine by reflection (installEngineListener/attach) - Proguard keep rules needed per doc.
- CYLPlaceholderScenario enum (36 scenarios per CYLPlaceholderStackViewTest.kt:82: the 35 iOS ones in iOS order plus Android PageLoadFailed), Category, Permission (permissionScenarios index == Permission ordinal), ButtonStyle, action string constants (iOS values), catalog: components per scenario, bundled animation file lists, animationLoopsByDefault by filename substring.
- Orphan KDoc: CYLPlaceholderScenario.kt:455-457 "Every animation file name..." sits above another KDoc (belongs to allAnimationFileNames :478) (line numbers from 1ab14227, not re-checked at 2ee30e88; unverified).
- StackView: FrameLayout of centered LinearLayout; items are CYLPlaceholderView; actions->handlers; backgroundAction makes whole view a button; attaches first playable bundled animation from assets/CYLPlaceholderAnimations.
- DEFECT (confirmed below): CYLPlaceholderStackView.kt:267-272 (checked in source at 2ee30e88) components with usesItemAttributes (componentWithBundledAnimation, componentWithAttributes with extra keys) return the fromItemAttributes view early: component.animationRepeatCount / animationSpeed / imageSide / tinted / showsImageWhenAnimationEnds are not applied (itemComponents not recorded). componentWithBundledAnimation bakes repeat count into extraAttributes (Component.kt:181) so a later repeatCount/animationLoops (incl. config dictionary, Configuration.kt:155-168) is ignored, contradicting Component.kt:83-86 "a value set here wins".

## CYLPlaceholderStatus.kt
- CYLPlaceholderLocalization (en, zh-Hans, zh-Hant, ja, ko, ru, uk), NetworkMonitor singleton (ConnectivityManager callback; posts to main only on status change), CYLPlaceholderStatusView banner (horizontal CYLPlaceholderView), CYLPlaceholderStatusDisplay bit flags, Activity extensions (state stored in decorView tag): cyl_statusView, cyl_statusDisplay, cyl_setStatusDisplay, cyl_showsStatusViewWhenOffline, cyl_placeholderHidden, cyl_placeholderScrollView.
- StackView early-return checked in source at 2ee30e88 (viewFor :267-272 returns before :273-290; not run). Also tinted=false ignored: componentWithBundledAnimation(..., Empty, ...) sets tinted=false (Component.kt:177, line from 1ab14227) but the view keeps default tintsIcon=true (CYLPlaceholderView.kt:403, line from 1ab14227), so colored Empty illustration fallback gets tinted (from code reading, not run).
- DEFECT Status.kt:389-404 (checked in source at 2ee30e88): shared monitor has ONE status block; a second Activity enabling cyl_showsStatusViewWhenOffline replaces the first's; block captures Activity and is never cleared on false/destroy (leak); if monitor already knows offline, newly enabling activity gets no callback (update returns early :166 (line from 1ab14227), startMonitoring returns early :136) so bar not shown until next change.
- LIKELY DEFECT Status.kt:138-145 (checked in source: onLost at :141 calls update(null)): registerNetworkCallback for ALL internet networks; onLost of any one -> NotReachable even if another network remains (runtime effect unverified).

## CYLPlaceholderView / CYLTableViewPlaceHolder / Bridge / HUD
- CYLPlaceholderStyle (51), Message(9), TapHighlight, Badge style+shared appearance, CYLPlaceholderAnimationPlayer + factory (adapted into CYLAnimatedItem engine as animator, priority 1000). CYLPlaceholderView extends external CYLAnimatedItemView (imageView=iconView, textLabel=titleView); drivesAnimationPlayback=false; repeat count: engine only loops, GIF replayed by timer; image sequences; badge; selection colors; '?'->'#' option rewrite for local paths; reportsContentSize.
- CYLTableViewPlaceHolder.kt: RecyclerView extensions cyl_placeholderViewBlock/cyl_reloadData/cyl_placeholderHidden/cyl_placeholderView; delegate on adapter; swaps list GONE with sibling host (NestedScrollView if scroll enabled); notifies nearest CYLPlaceholderLoadMoreHost ancestor. Invariants: list must already have parent (:114); adapter swap noticed only on next update/cyl_reloadData (observe() :92); LayoutParams copy via reflection with plain fallback (:135, may lose parent-specific params - guess).
- CYLPlaceholderBridge / HUDBridge: map/string entry points for Flutter & React Native.
- HUD: FrameLayout overlay; states; mask types; grace time; activityCount; timed display clamp 1.5..5s, 0.06s/char+0.5; hostFor picks overlaying ancestor; max width 260dp.
- DEFECT HUD.kt:613-626 (checked in source at 2ee30e88): dismissWithDelay posts an anonymous lambda that nothing can cancel (showContent :338 removes only dismissRunnable). dismiss() (even delay 0) followed by show*/showContent before it runs, or during fade-out (present() :325-335 neither resets alpha nor cancels the animator when parent != null), removes the new HUD. (from code; not run)
- DEFECT HUD.kt:390-401 vs :411-440 and :586-595 (checked in source at 2ee30e88): pending graceRunnable is cancelled by showTimed (:562) and dismissWithDelay (:615); showProgress (own grace path :423-437, cancelGrace :426-427), and showComponents/showScenario during a spinner grace get overwritten by the spinner later (not run).
- DEFECT (parity gap, verified against iOS CYLPlaceholderHUD.swift:327-335) HUD.kt:219 and :576 (checked in source at 2ee30e88): showSuccessWithStatus default icon is CYLPlaceholderStyle.Info (same as info), though R.drawable.cyl_placeholder_check_circle exists (Scenario.kt:696, line from 1ab14227).
- LIKELY DEFECT Bridge.kt:86-95 (checked in source at 2ee30e88): handlers registered only for actions named in configuration "components"/"backgroundAction". A {"scenario":"RetryButton"} config (or action set via "overrides") gets no handler, so onAction never fires, contrary to the stackView KDoc (:80-84) (BridgeTest at 2ee30e88: only "components" actions are tested, :89-104, :138-154).

## placeholder tests (part)
- ConfigurationTest, HUDTest (no test of show-right-after-dismiss), ResourceMonitorTest (fake engine objects), StackViewTest (asserts 36 scenarios, :82), StatusTest, ViewTest.
- ConfigurationTest.kt:56 (file not in this run, from 1ab14227) asserts only component.animationRepeatCount==0 for LoadFailed animation + repeatCount "loop"; it never checks the stack view's repeat count, so the StackView early-return defect is untested.
- Test TODO: CYLPlaceholderViewTest.kt:241-243 (at 2ee30e88) is now TODO(PR #824): re-add `aPlaceholderViewDoesNotLetTheItemBaseClassDrivePlayback` together with an explicit `drivesAnimationPlayback = false` in the view init, once CYLTabBarController 82b85e064 is in every resolvable commit; the 1ab14227 note that init already sets it (View.kt:639) was not re-checked (unverified).


## Additional findings (view / stack / table / HUD)
- LIKELY MAJOR DEFECT CYLTableViewPlaceHolder.kt:114,139: when the RecyclerView is the DIRECT content of CYLRefreshLayout, the placeholder host is added to the CYLRefreshLayout itself. Its onMeasure (CYLRefreshLayout.kt:382-505) and onLayout (:506-555 on) handle only header/content/footer, and onViewAdded (:920) ignores a child once content exists, so the host would get no size while the list is GONE. CYLRefreshPlaceholderLoadMoreTest.kt:60 wraps the list in a FrameLayout and checks only parent != null; TableViewPlaceHolderTest uses LinearLayout only. Not run.
- Table minor: doc :172-173 "null stops it", but a delegate adapter still shows its placeholder; a changed viewBlock while shown keeps the old view until cyl_reloadData; LayoutParams fallback (:135-136) drops margins/weights.
- DEFECT StackView: component.accessibilityIdentifier is applied to no view (grep: no use in CYLPlaceholderStackView.kt), contrary to Component.kt:62-65. interactionEnabled=false only affects Button (:305) and tap highlight (:189); an item with an action still gets the click listener (:212), contrary to Component.kt:77-80. [unverified lead]
- HUD: show() with no status and no icon creates no placeholderView (HUD.kt:358 condition), so a later setStatus("x") (:551-558) stores but displays nothing (checked in source at 2ee30e88; the TopBar has no status text by design, :174).
- fromItemAttributes (Configuration.kt:368) uses the image constructor, so CYLPlaceholderItemStyle Empty stays tinted; only the style constructors (View.kt:371-381) turn tint off for Empty.
- CYLPlaceholderBadge: property named placeholderBadgeValue because the engine class has a final badgeValue.

## android/scripts/import-ios-resources.py (read only, not run) and settings.gradle.kts
- Script: copies 53 bundle PNGs to drawable-xhdpi (cyl_placeholder_<snake>), converts 7 lproj Localizable.strings to cyl_placeholder_strings.xml (%@ to %s, %lu/%ld/%d to %d), copies CYLPlaceholder*.json/.gif + LICENSE/NOTICE to assets/CYLPlaceholderAnimations. Never deletes stale outputs. The script copies no .pag/.riv, yet the assets folder contains some (e.g. CYLPlaceholderLoading.pag/.riv), so those (and apparently the CYLRefresh* files) are maintained by some other path and re-running the script would not refresh them (source of them not checked).
- settings: modules :placeholder, :merged (merged/library), :merged-rive, :merged-example, :classifymenu (external checkout; the throw at :68-73 (checked at 2ee30e88) fires when it is missing, and the settings run bash scripts/classifymenu-checkout.sh at :57-66 when -PcylClassifyMenuDir is absent, so every Gradle invocation needs it); composite build of CYLTabBarController Example-Android with substitutions cyl-tab-bar-controller, cyl-animated-item and cyl-badge (:91-121). Configuration phase may run bash checkout scripts (network side effect). Google Maven Central mirror first; JitPack restricted by group.
- Note (checked at 2ee30e88): :50-51 still says only :merged-example uses classifymenu, yet every Gradle invocation needs it (design gotcha). The :51 comment names commit c8e913ff, equal to android/classifymenu.commit:1, so the 9b62c229 mismatch of 1ab14227 is gone.

## Suspected defects / stale docs: consolidated index (details above; all from reading, nothing run)
1. CYLTableViewPlaceHolder.kt:114,139 direct list in CYLRefreshLayout (likely, major; file not re-read in this run, unverified, not run).
2. CYLPlaceholderStackView.kt:267-272 (checked in source) early return drops repeat/speed/size/tint settings; Component.kt:177,181 vs :83-86.
3. CYLPlaceholderHUD.kt (checked in source at 2ee30e88, not reproduced): dismissWithDelay (:613-626) posts an anonymous Runnable that show*/showContent never cancel (:338 removes only dismissRunnable), so a later show can be dismissed; showWithStatus grace runnable (:390-401) can replace a progress or custom content shown meanwhile; showSuccessWithStatus uses the Info icon (:576); setStatus (:551-558) changes nothing visible when no placeholderView (e.g. TopBar).
4. CYLPlaceholderStatus.kt:389-404 (checked in source: one setNetworkStatusChangeBlock capturing the Activity, block kept when the value is set false) single status block, Activity leak, no initial offline callback; :141 onLost calls update(null) for any network (likely, multi-network).
5. bridge/CYLPlaceholderBridge.kt:86-95 (checked in source): handlers are built only from configuration["components"] actions and "backgroundAction", so a {"scenario": ...} configuration gets no handler and onAction is never called for its buttons.
6. CYLPlaceholderStackView interactionEnabled ignored for click; accessibilityIdentifier unused (1ab14227 reading, line :212 shifted; unverified at 2ee30e88).
7. CYLRefreshLayout.kt:1981-1982, 2060-2061 (checked in source: `delayed shl 16 shr 16`) delay >32767 ms truncation; :1693-1705 cyl_placeholderDidChange saves and restores mEnableLoadMore/mManualLoadMore, so a setEnableLoadMore call made while a placeholder shows is overwritten when it goes (checked in source, not reproduced); :1078/:1460 double auto-finish and :1151-1156 orphan KDoc (line numbers from 1ab14227, not re-checked).
8. Docs/comments: Configuration.kt:294,:375; Scenario.kt:455-457; Utils.kt:30-37; Constants.kt:97-102; DropBounceInterpolator.kt:27-32; CYLPlaceholderViewTest.kt:241-243 TODO(PR #824) says to re-add a drivesAnimationPlayback test once CYLTabBarController 82b85e064 is resolvable (whether still needed not checked); DrivenSlotTest.kt:18 (staleness is a guess).

## Cross-platform differences
- Table and collection are both RecyclerView extensions on Android.
- "system:" SF Symbols refused (Configuration.kt:315); drawables by name instead of an image bundle; font is sp size, not UIFont.
- iOS string/image keys map to snake_case Android resources; badge is placeholderBadgeValue.
- Animation goes through CYLTabBarController's animateditem engine (reflection; libraries optional, static fallback); a bundled animation replaces the static icon.
- HUD success defaults differ (verified): iOS successImage is a checkmark and successAnimationFileName is "CYLRefreshDoneCircle.json" (iOS CYLPlaceholderHUD.swift:327, :332-335); Android successAnimationFileName defaults to null (HUD.kt:219) and the icon falls back to Info (HUD.kt:576).
- HUD max width 260 dp mirrors iOS 260 pt.
- Refresh: third-party easter-egg toast removed; CYLRefreshDrivenLayout (Flutter driven mode) and CYLPlaceholderBridge/HUDBridge (Flutter/React Native) are Android bridge surfaces; Rive style falls back to classic without :merged-rive.

## Coverage (59/59 listed files read in full, 17197 lines; files changed since 1ab14227 were re-read at 2ee30e88, the rest keep the reading of 1ab14227)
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
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/CYLRefreshLayout.kt | 2600 | 2600 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/api/Api.kt | 627 | 627 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/constant/Constants.kt | 302 | 302 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/listener/Listeners.kt | 145 | 145 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/simple/Simple.kt | 220 | 220 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/util/Utils.kt | 252 | 252 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/layout/wrapper/Wrappers.kt | 267 | 267 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshComponentTest.kt | 858 | 858 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshDrivenLayoutTest.kt | 320 | 320 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshDrivenModeSpikeTest.kt | 50 | 50 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshDrivenSlotTest.kt | 143 | 143 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshIconPlaybackTest.kt | 72 | 72 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshPagingSnapTest.kt | 62 | 62 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshPlaceholderLoadMoreTest.kt | 86 | 86 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshRiveTest.kt | 208 | 208 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshStyleTest.kt | 50 | 50 |
| android/merged/library/src/test/kotlin/com/cyl/refresh/CYLRefreshTrailerTest.kt | 142 | 142 |
| android/placeholder/build.gradle.kts | 172 | 172 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderComponent.kt | 224 | 224 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderConfiguration.kt | 501 | 501 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderResourceMonitor.kt | 252 | 252 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderScenario.kt | 747 | 747 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderStackView.kt | 349 | 349 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderStatus.kt | 414 | 414 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLPlaceholderView.kt | 1046 | 1046 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/CYLTableViewPlaceHolder.kt | 216 | 216 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/bridge/CYLPlaceholderBridge.kt | 150 | 150 |
| android/placeholder/src/main/kotlin/com/cyl/placeholder/hud/CYLPlaceholderHUD.kt | 702 | 702 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderConfigurationTest.kt | 219 | 219 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderHUDTest.kt | 315 | 315 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderResourceMonitorTest.kt | 196 | 196 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderStackViewTest.kt | 219 | 219 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderStatusTest.kt | 127 | 127 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLPlaceholderViewTest.kt | 379 | 379 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/CYLTableViewPlaceHolderTest.kt | 121 | 121 |
| android/placeholder/src/test/kotlin/com/cyl/placeholder/bridge/CYLPlaceholderBridgeTest.kt | 155 | 155 |
| android/scripts/import-ios-resources.py | 80 | 80 |
| android/settings.gradle.kts | 121 | 121 |

Not fully read: none. Files outside the list that were only grepped or not opened: external CYLTabBarController animateditem, resources/assets, example apps.

Verification of the interaction/identifier defect: search of all placeholder main sources shows component.accessibilityIdentifier is only declared (Component.kt:65) and set (Configuration.kt:179), never read (the item-attribute key CYLPlaceholderItemAccessibilityIdentifier does set view.tag, Configuration.kt:481, a separate path). StackView never sets tapInteractionEnabled from the component; performAction (StackView.kt:231-235) checks only for a handler, and CYLPlaceholderView.performClick (:788-791) always runs the click listener. DEFECT stands. iOS file also read in part for the HUD comparison (not a listed file). [unverified lead]
| android/placeholder/src/main/assets/CYLPlaceholderAnimations/NOTICE.animations | 418 | 418 |
| android/placeholder/src/main/res/values/cyl_placeholder_strings.xml | 116 | 116 |
| android/placeholder/src/main/res/values-b+zh+Hans/cyl_placeholder_strings.xml | 116 | 116 |
| android/placeholder/src/main/res/values-b+zh+Hant/cyl_placeholder_strings.xml | 116 | 116 |
| android/placeholder/src/main/res/values-ja/cyl_placeholder_strings.xml | 116 | 116 |
| android/placeholder/src/main/res/values-ko/cyl_placeholder_strings.xml | 116 | 116 |
| android/placeholder/src/main/res/values-ru/cyl_placeholder_strings.xml | 116 | 116 |
| android/placeholder/src/main/res/values-uk/cyl_placeholder_strings.xml | 116 | 116 |
