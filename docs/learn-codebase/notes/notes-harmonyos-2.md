# Notes: HarmonyOS part 2 (task learn-codebase)

> **Unverified reading notes.** Written by AI agents from reading commit `1ab14227`; nothing was built, run or tested. Defect and difference claims are unchecked leads (some are guesses), except the ones `docs/Task-Log.md` lists as checked again in the source (those were not reproduced either). Check the current code before acting on any of them.

Paths relative to CrossPlatform/harmonyos-cylplaceholder/

## 1. Per file / group
### refresh/drawn/ Support, View, RiveView, Vectors (read full)
- DrawnSupport: CYLRefreshRect (CG rect), CYLRefreshAffineTransform (CG semantics: translate/scale/rotate pre-concat), CYLRefreshDrawnColor (parse #rgb/#rrggbb/#aarrggbb/rgb(); named colors other than transparent/clear parse via digit regex -> black opaque), CYLRefreshDrawnTween (frame-clock tween, duration in s, min 1ms), cylRefreshCubicBezier (bisection). No ArkUI dep.
- DrawnView: Canvas driven by setInterval 16ms per instance (runs while mounted, even when idle; only gate is ready/style/width). cylRefreshDrawnStyle(): drawn header itself or footer.style (syncs colors). Forwards only touches[0]; Cancel mapped to Up. CYLRefreshVectorViewComponent draws a vector model on area change/ready only (no redraw on model change).
- RiveView: core has no Rive dep; app registers WrappedBuilder<[scrollVM, role]> via CYLRefreshRiveRegisterViewBuilder; cylRefreshRiveCanDraw warns once through CYLAnimatedItemEngines.
- DrawnVectors: Delivery/DropBox/Phoenix/Taurus header models extending CYLRefreshDrawnHeaderModel (setUpComponent sets height/colors/Stretch; drawInContext per frame; cyl_now, cyl_frameSeconds, cyl_clock()).

### CYLRefreshFly.ets (full)
FlyViewModel (plane vector), FloatViewModel (circle at x=size*3/4, y=frame bottom), MountainViewModel (3 ridges, 5 trees, colors mixArgb from primary), CYLRefreshFlyHeaderModel: height 150, triggerRate .5, addsRefreshingInset=false; scrollViewAttached adds expandHeight to cyl_insetT once and removes on detach (guard addedInset). Flight = quadratic segments sampled by arc length, 1500ms ease-out. Fly-back only in finishRefreshWithSuccess if flownAway.
### CYLRefreshGame.ets (full)
StartScene/PlayingScene base + HitBlock and BattleCity scenes (box-overlap physics, static random hooks and speeds for tests). CYLRefreshGameHeaderModel: height 100, Move mode, Front while refreshing; defers finishRefreshWithSuccess while sv.isDragging until a later scrollViewDidScroll with !isDragging (gotcha: relies on a post-release scroll callback). Vertical-doors transition 400ms. Touch y moves player. update(dt=cyl_frameSeconds) has no dt clamp here (check DrawnHeader).

### CYLRefreshRiveHeader.ets (full)
CYLRefreshRiveDrawnTable (pairs input->drawn fraction, sanitize/clamp/sort), CYLRefreshRiveStyle (state-machine inputs or linear animations; triggerOffset 180 etc.), CYLRefreshRiveDriver interface, CYLRefreshRiveHeaderModel (Stretch, setExpandHeight(triggerOffset); onRefreshFinishing returns hold = max(finishTimeout, finishDuration) if playsFinish; collapse-hide timer 500ms before end; loadingNumber 30Hz setInterval; attachDriver replays release/finish). initWithStyle returns null if file missing (uses CYLPlaceholderAnimationFileExists); constructor(null) allowed.
Gotcha: loadingTimer/triggerTimer/hideTimer only cleared via status transitions, no detach override (leak if header removed mid-refresh; unverified whether base resets status on detach).

### CYLRefreshStoreHouse.ets, StoreHouseHeader.ets, ValueAnimator.ets (full)
StoreHouse: line segment data (A-Z, 0-9, space, '-' drawn as dot shape [24,60,24,72], '.' not drawn — documented iOS parity), linesFrom/linesFromArray, AKTA & StoreHouse logos; injectable random. Header: enableFadeAnimation sets finishDuration .5/0; onRefreshFinishing returns 0 on failure; finishing animator duration = finishDuration*3 (outlives hold; stops itself once status leaves Finishing); 75ms flash timer self-clears when not refreshing; loading animator self-stops. Custom initLines* recompute height = padding*2+h (padding>5 absolute, else multiple of h).
ValueAnimator: display-timer(16ms) port; injectable clock (s), public cyl_step. repeatCount is consumed (mutated) so a restarted animator needs reset. valueFromPoints (ValueAnimator ~l.200) splits time into i/count windows for count-1 segments, so time >= (count-1)/count (including 1.0) returns points[0], also ignores reversed there — possibly faithful iOS port (guess).

### CYLRefreshVector.ets + VectorPathsParser.ets (full)
VectorLayer/Element (lazy layer rebuild on 'changed')/PathElement/Image (viewport->frame scaling; parserColors last color repeats)/VectorViewModel. Parser: SVGKit port; NSScanner substitute; readCoordinate skips a char on garbage to avoid loops; limitations: V/H take only one value (extra ignored), absolute multi-pair T is made relative to each end (documented iOS parity), compact arc flags ("011") not tokenised separately (guess it matters only for external data). CYLRefreshVectorImage.opacity getter defaults 0 although elements render at 1 (Vector.ets opacityValue=0).

### Tests batch 1: CYLBinaryPropertyList.test, CYLPlaceholderAnimation.test (full)
BinaryPlist: bplist00 fixture, truncated rejection. Animation: URL#fragment options, animator registry (priority, replace-in-place), view animator, factory, ViewModel arg checks (size 1..1000, rive duration 0..60), CYLAnimatedItemView integration, engine content view remount pending play, line-icon gray #999999, fallback, setAnimationFile, HUD animation file names. Tests mutate global registries and clean up manually; setAnimationFile test writes /tmp paths (host-only; guess it fails on Windows host).

### Tests batch 2: Core, PlaybackControls, HUDStatus, ResourceReporter, List.test, SwiftAPI (full)
Core: 7 languages, 35 scenarios, components/styles, E13 unique stack keys. Playback: repeat count clamp, icon speed rejects <=0, frame duration min 16ms. HUDStatus: HUD activity count/grace/timed (1.5..5s)/notifications, configuration JSON/plist, network monitor bearer mapping, status display, list placeholder hides footer/trailer. ResourceReporter: shortName, counting per source, status bar text precedence (network text wins). SwiftAPI: Lottie loop/keypath helpers, Rive options/color, Rive style defaults. List.test registers 14 suites.

### Tests batch 3: RefreshApi, RefreshApiRows, RefreshCore (full)
Drive CYLRefreshScrollViewModel headlessly via cyl_reportScroll/cyl_setWindow/cyl_panBegan/Changed/Ended. ApiRows header comment says tests were "written statically (not built, not run when written)" — may be stale (status unverified). Core: state machine, back/auto footer, followsContentWhenNoMoreData, trailer (revealRight), CYLRefreshPaging, i18n bundle override.

### Tests batch 4: RefreshDrawn, Icons, ScrollMode, Rive (full)
Drawn: ValueAnimator with fake clock (static CYLRefreshValueAnimator.clock is mutated and never restored in the test file), path parser, vector sizing, StoreHouse, drawn footer status relay, style defaults, Fly inset 150, game rules. Weak test: battleCityRules final assertion 'title === Game Over || isGameRunning' (CYLRefreshDrawn.test.ets ~l.360) is almost tautological. goesThroughPoints does not cover the last window of valueFromPoints. Icons: engine selection, playback policy, RTL flips, image bundle, Rive options/numberInput cycling. ScrollMode: Move/Stretch/Front/Behind geometry; Front no inset. Rive: finish hold, drawn table, driver call order, replay on late attach.

### Tests batch done. entry/ common (full)
hvigorfile.ts x2 (stock). EasyRowKey (key includes text so ForEach rebuilds plain rows). L10n (7 langs, preferences, AppStorage generation bump rebuilds UI, %@ formatter; missing args -> ''). Playback (PlaybackControls component, loopsByDefault regex). RawFile (sync helpers returning ''/0/[] on error). RefreshFrames (GIF->PixelMap frames cache, whole-GIF fallback). Routes (NavPathStack names + RouteParam). Ui (colors, InsetTable, TableCell, end insets).
### entry engines/ + EntryAbility (full)
EntryAbility: setDefaultContext, ExampleRegisterAnimationEngines (GIF,SVGA,PAG,Rive,Lottie from CYLTabBarController cylanimateditem modules; placeholder animators; scene builder), loads pages/Index. RiveView implements CYLRefreshRiveDriver on @ohos/rive 1.0.4 (reset re-selects artboard). SVGASceneView: SVGA twin driver on Canvas; inputs ignored; builder picks SVGA or Rive (only if cylRiveIsSupported).
Suspected: CYLRefreshSVGASceneView.ets aboutToDisappear (~l.138-146) sets no disposed flag; if the async read/load resolves later, attachIfPossible (canvasReady stays true, driver null) attaches a driver for a destroyed view (race, from code reading only). RiveView is safe because it nulls riveView.

### entry feed/RefreshSetups + pages Animation*, CollectionFlow, Configuration, Feed, FlowDetail (full)
RefreshSetups: declarative header/footer per icon-list row (used by list, demo, Feed); animationPath maps 4 files to library rawfile, .svga to example/animations, else example/core-animations; has its own RefreshFrames class ($rawfile PNG frames) distinct from common/RefreshFrames.ets; applyRefreshIconConfiguration reads refresh-icons.json. AnimationsTab: hard-coded CORE_FILES list, animationSections shared with detail page. AnimationDetail: CYLAnimatedItemView + PlaybackControls; Rive options table. ConfigurationPage: 7 config files; exampleTitleKey resolved in example. FeedTab: alternating refresh failure; load more to 30. FlowDetail: 5 flows; headerHeight hard-coded 56/84.

### pages batch A: Flows, HUDLifecycle, HUD, Index, Publish, RefreshCollection, RefreshEasy, I18n, IconDemo, Icons, Test, Styles (full)
FlowsTab uses @cyl/classifymenu CYLTagListView (external lib) not a table. HUDPage drives CYLPlaceholderSharedHUD() (field, not getter: E5). HUDLifecycle uses a local HUD via initWithContainerView. Index: Navigation+custom tab bar with plus button; generation watch rebuilds on language change; sets shared HUD containerView; route switch covers all 21 routes. RefreshEasy: 9 easy_refresh samples (floorHeader module global; setUpChat setTimeout ~l.259 not tracked in timers). Styles: makeHeader/makeFooter by method, riveStyle/svgaStyle tables, themes.
Suspected: RefreshStylesPage.ets makeHeader default (~l.215-219) comment says iOS falls back to normal header when Rive file cannot be read, but it calls new CYLRefreshRiveHeaderModel(style) not initWithStyle(), so a missing file gives an empty Rive header (fallback only if riveStyle() returns null). Same for footer ~l.243.

### pages batch B: RefreshTab, RefreshTable, RefreshWeb, RiveInputs, ScenarioDetail, ScenariosTab, StatusBar, Support, TextFile (full)
RefreshTab: menu of demos -> routeFor/routeValue ("vc|method" for collections); preloads GIF frames. RefreshTable: MJRefresh examples 01-06, 11-21, 51-57; DIY controls subclass header/footer models + @Builder slots. RefreshWeb: Web FIT_CONTENT inside Scroll driven by CYLRefreshContainer. RiveInputs: number/boolean/trigger demos through CYLPlaceholderAnimatedItem attach/detach. ScenarioDetail: actions + playback. ScenariosTab: 4 sections; SYMBOLS glyphs; language menu. StatusBar: CYLPlaceholderStatusController + missing resource demo (starts shared network monitor, never stops it).
Suspected: RefreshTablePage.ets chains .contentEndOffset(this.bottomInset).contentEndOffset(PAGE_LIST_END_INSET) (build(), ~l.649-650): the later attribute call overrides the first, so example18's 30 bottom inset (set ~l.386, footer ignoredScrollViewContentInsetBottom=30) is never applied (list always 28). From code + ArkUI last-call-wins semantics; not run.
Stale: RefreshTab.ets header comment "8 sections, 65 rows" and dataCountProvider = () => 65 (~l.150); SECTIONS actually has 6+11+3+2+1+8+34+9 = 74 rows.

### ohosTest, entry/src/test, scripts (full)
ExampleUi.test: finds by accessibility label/text in 7 languages, id fallback; screenshots to filesDir. entry tests: easyRowKey, engine type mapping.
build.sh: mirrors non-ASCII checkout to C:/cylbuild (robocopy /MIR), else builds in place; signed profile only copied into mirror; targets default/emulator/test. emulator-check.sh: install/launch/screenshot/uitest via hdc and cylanimateditem/tools/cyl_hap_x86_64.py. import-*.js: generate ExampleStrings, refresh locales + 2 images/2 animations (from iOS bundle), placeholder locales/images/animations/licences (from wechat package), TabBarStrings (from sibling CYLTabBarController checkout, embeds its git short hash).

## Overall architecture (as seen from this part)
Drawn styles: *HeaderModel extends CYLRefreshDrawnHeaderModel (status Releasing->Refreshing->Finishing->Idle; start hooks deferred by setTimeout 0; cyl_frameSeconds clamped to 0.1 in DrawnHeader.ets:345, so game physics dt is bounded) -> CYLRefreshDrawnView canvas at 16ms -> hosted by CYLRefreshContainer; footers wrap a header via CYLRefreshDrawnFooterModel. Core models are ArkUI-free and host-tested; animation libs are injected by the app (CYLAnimatedItemEngines.register, CYLRefreshRiveRegisterViewBuilder).

## 2. Suspected defects / stale docs (code reading only; nothing run)
1. RefreshTablePage.ets:647-648: .contentEndOffset(this.bottomInset).contentEndOffset(PAGE_LIST_END_INSET); the second call overrides the first (ArkUI last-wins, framework knowledge), so example18's inset 30 (set :397, footer ignores it :398) never applies.
2. RefreshStylesPage.ets:221-223: comment promises fallback to the normal header when the Rive file cannot be read, but uses 'new CYLRefreshRiveHeaderModel(style)' (no file check) instead of initWithStyle(); fallback only when riveStyle() is null. Footer :245 likewise (its non-null check is on the style only).
3. RefreshTab.ets:1 and :147: '8 sections, 65 rows' / dataCountProvider 65; SECTIONS has 8 sections, 74 rows (6+11+3+2+1+8+34+9, counted by hand).
4. scripts/emulator-check.sh:18 always looks in CYL_HARMONY_BUILD_DIR||/c/cylbuild/...; build.sh:15-19 builds IN PLACE for ASCII checkout paths, so emulator-check would find no/stale HAP there.
5. scripts/emulator-check.sh:11-12 header says .png screenshots; shot() saves .jpeg (:23-25).
6. CYLRefreshSVGASceneView.ets:116-160: no disposed flag; aboutToDisappear (:134) does not block a later async load from calling attachIfPossible (:127), which would attach a driver for a destroyed view (race, unverified at runtime).
7. CYLRefreshRiveHeader.ets: loadingTimer (:537) cleared only through Finishing/Idle status paths; no scrollViewAttached/detach override (base detach DrawnHeader.ets:222 only calls the hook). Removing the header mid-refresh may leave a 30Hz interval (guess re runtime).
8. CYLRefreshGame.ets finishRefreshWithSuccess/scrollViewDidScroll: finish requested while dragging runs only on a later didScroll with !isDragging; base calls didScroll only when offset changes (DrawnHeader.ets ~:190). If release causes no offset change it could stay Refreshing (guess).
9. CYLRefreshDrawn.test.ets:368 assertion 'Game Over || isGameRunning' nearly tautological. Same file sets static CYLRefreshValueAnimator.clock (:61,:93,:135) and does not restore it.
10. ExampleUi.test.ets:95-99 openFirstRow clicks ListItem[1]; in InsetTable (Ui.ets:193-219) ListItem 1 is a whole section card, so the click lands at the section centre, not necessarily the first row (guess about hit position).
Quirks that are intentional parity: ValueAnimator.valueFromPoints (ValueAnimator.ets:168-178) returns points[0] for the last 1/count window incl. t=1 and ignores 'reversed' in that return; matches CYLRefreshValueAnimator.swift:293-311 (documented there). Same logic in CYLRefreshDrawnShapes.ets:18-28. StoreHouse '-' draws dot shape, '.' not drawn. Parser absolute T relative to each end.
Minor: CYLRefreshVector.ets:246 image opacity getter defaults 0 though elements render at 1; RefreshEasyPage.ets:259 setTimeout not tracked/cleared; DrawnColor.parse gives opaque black for named colors other than clear/transparent; CYLRefreshDrawnView runs a 16ms interval whenever mounted; RefreshApiRows.test header says "written, not built" (docs/HarmonyOS.md still has such rows; current status unverified).

## 3. Cross-platform differences
- Games: SpriteKit physics replaced by AABB overlap; touch on header also moves the player.
- Drawn styles: per-frame iOS steps scaled by frame time; canvas instead of CALayer.
- Core has no Rive dependency (driver + registered builder); SVGA twin styles drawn by example only; Rive only where cylRiveIsSupported (arm64), else static/placeholder; emulator HAP strips arm64 libs.
- Rive header mirrors Android HIDE_LEAD_MILLIS and riveDrawnTable.
- No HarmonyOS CYLTabBarController: custom ArkUI tab bar with plus button; SF Symbols replaced by glyphs/sys symbols/mini-program SVGs; Flows tab uses CollectionViewClassifyMenu tag list.
- Single NavPathStack: iOS modal present emulated with slide-bottom and hidden back button. RefreshWeb uses Web FIT_CONTENT inside Scroll.
- Resources/strings are imported from the WeChat mini program package (and iOS bundle for refresh images).

## 4. Coverage
All 79 listed files read in full, every line (via REPL slices; no truncated output). 15489 lines. Paths relative to CrossPlatform/harmonyos-cylplaceholder/.
Outside the list, only excerpts/greps used for verification: CYLRefreshDrawnHeader.ets (125-265 + grep), CYLRefreshDrawnShapes.ets (14-40), CYLRefreshValueAnimator.swift (290-314 + grep), greps of docs/HarmonyOS.md. The advisor tool was rate-limited (no review).

| file | total lines | lines read |
|---|---|---|
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshDrawnSupport.ets | 258 | 258 |
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshDrawnVectors.ets | 795 | 795 |
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshDrawnView.ets | 131 | 131 |
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshFly.ets | 440 | 440 |
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshGame.ets | 572 | 572 |
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshRiveHeader.ets | 565 | 565 |
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshRiveView.ets | 59 | 59 |
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshStoreHouse.ets | 167 | 167 |
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshStoreHouseHeader.ets | 214 | 214 |
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshValueAnimator.ets | 277 | 277 |
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshVector.ets | 401 | 401 |
| cylplaceholder/src/main/ets/refresh/drawn/CYLRefreshVectorPathsParser.ets | 613 | 613 |
| cylplaceholder/src/test/CYLBinaryPropertyList.test.ets | 58 | 58 |
| cylplaceholder/src/test/CYLPlaceholderAnimation.test.ets | 559 | 559 |
| cylplaceholder/src/test/CYLPlaceholderCore.test.ets | 147 | 147 |
| cylplaceholder/src/test/CYLPlaceholderHUDStatus.test.ets | 387 | 387 |
| cylplaceholder/src/test/CYLPlaceholderResourceReporter.test.ets | 174 | 174 |
| cylplaceholder/src/test/CYLPlaybackControls.test.ets | 43 | 43 |
| cylplaceholder/src/test/CYLRefreshApi.test.ets | 250 | 250 |
| cylplaceholder/src/test/CYLRefreshApiRows.test.ets | 334 | 334 |
| cylplaceholder/src/test/CYLRefreshCore.test.ets | 349 | 349 |
| cylplaceholder/src/test/CYLRefreshDrawn.test.ets | 374 | 374 |
| cylplaceholder/src/test/CYLRefreshIcons.test.ets | 184 | 184 |
| cylplaceholder/src/test/CYLRefreshRive.test.ets | 288 | 288 |
| cylplaceholder/src/test/CYLRefreshScrollMode.test.ets | 89 | 89 |
| cylplaceholder/src/test/CYLSwiftAPI.test.ets | 108 | 108 |
| cylplaceholder/src/test/List.test.ets | 31 | 31 |
| entry/hvigorfile.ts | 6 | 6 |
| entry/src/main/ets/common/EasyRowKey.ets | 8 | 8 |
| entry/src/main/ets/common/L10n.ets | 110 | 110 |
| entry/src/main/ets/common/Playback.ets | 91 | 91 |
| entry/src/main/ets/common/RawFile.ets | 30 | 30 |
| entry/src/main/ets/common/RefreshFrames.ets | 52 | 52 |
| entry/src/main/ets/common/Routes.ets | 70 | 70 |
| entry/src/main/ets/common/Ui.ets | 247 | 247 |
| entry/src/main/ets/engines/CYLRefreshRiveView.ets | 251 | 251 |
| entry/src/main/ets/engines/CYLRefreshSVGASceneView.ets | 212 | 212 |
| entry/src/main/ets/engines/ExampleAnimationEngines.ets | 40 | 40 |
| entry/src/main/ets/entryability/EntryAbility.ets | 53 | 53 |
| entry/src/main/ets/feed/RefreshSetups.ets | 385 | 385 |
| entry/src/main/ets/pages/AnimationDetailPage.ets | 152 | 152 |
| entry/src/main/ets/pages/AnimationsTab.ets | 162 | 162 |
| entry/src/main/ets/pages/CollectionFlowPage.ets | 86 | 86 |
| entry/src/main/ets/pages/ConfigurationPage.ets | 145 | 145 |
| entry/src/main/ets/pages/FeedTab.ets | 175 | 175 |
| entry/src/main/ets/pages/FlowDetailPage.ets | 298 | 298 |
| entry/src/main/ets/pages/FlowsTab.ets | 199 | 199 |
| entry/src/main/ets/pages/HUDLifecyclePage.ets | 152 | 152 |
| entry/src/main/ets/pages/HUDPage.ets | 263 | 263 |
| entry/src/main/ets/pages/Index.ets | 274 | 274 |
| entry/src/main/ets/pages/PublishPage.ets | 42 | 42 |
| entry/src/main/ets/pages/RefreshCollectionPage.ets | 256 | 256 |
| entry/src/main/ets/pages/RefreshEasyPage.ets | 504 | 504 |
| entry/src/main/ets/pages/RefreshI18nPage.ets | 183 | 183 |
| entry/src/main/ets/pages/RefreshIconDemoPage.ets | 172 | 172 |
| entry/src/main/ets/pages/RefreshIconsPage.ets | 36 | 36 |
| entry/src/main/ets/pages/RefreshStylesPage.ets | 456 | 456 |
| entry/src/main/ets/pages/RefreshTab.ets | 195 | 195 |
| entry/src/main/ets/pages/RefreshTablePage.ets | 662 | 662 |
| entry/src/main/ets/pages/RefreshTestPage.ets | 46 | 46 |
| entry/src/main/ets/pages/RefreshWebPage.ets | 133 | 133 |
| entry/src/main/ets/pages/RiveInputsPage.ets | 299 | 299 |
| entry/src/main/ets/pages/ScenarioDetailPage.ets | 209 | 209 |
| entry/src/main/ets/pages/ScenariosTab.ets | 205 | 205 |
| entry/src/main/ets/pages/StatusBarPage.ets | 213 | 213 |
| entry/src/main/ets/pages/SupportPage.ets | 37 | 37 |
| entry/src/main/ets/pages/TextFilePage.ets | 43 | 43 |
| entry/src/ohosTest/ets/test/ExampleUi.test.ets | 156 | 156 |
| entry/src/ohosTest/ets/test/List.test.ets | 5 | 5 |
| entry/src/test/EasyRowKey.test.ets | 15 | 15 |
| entry/src/test/ExampleEngines.test.ets | 16 | 16 |
| entry/src/test/List.test.ets | 7 | 7 |
| hvigorfile.ts | 6 | 6 |
| scripts/build.sh | 50 | 50 |
| scripts/emulator-check.sh | 59 | 59 |
| scripts/import-example-strings.js | 27 | 27 |
| scripts/import-refresh-resources.js | 34 | 34 |
| scripts/import-resources.js | 36 | 36 |
| scripts/import-tabbar-strings.js | 59 | 59 |

