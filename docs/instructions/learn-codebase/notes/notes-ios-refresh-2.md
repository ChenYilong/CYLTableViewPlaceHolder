> Read at commit 2ee30e88 (origin/master), 2026-12-16, mode weekly. UNVERIFIED: nothing was built, run or tested; defect claims are leads. Files re-read in this run are those changed since 1ab14227; areas not changed keep the notes of 1ab14227.

# notes: ios-refresh-2 (all paths under CYLTableViewPlaceHolder/CYLRefresh/)

## Read ledger (chunk ranges)
c0: MaterialHeader.h 1-43; MaterialHeader.swift 1-487
c1: MaterialHeader.swift 488-580; OriginalHeader.h,.swift full; PhoenixHeader.h full; Phoenix.swift 1-25
c2: Phoenix.swift 26-288; StoreHouseHeader.h full; StoreHouse.swift 1-183

## 1. File notes
### Drawn headers (ported 2026-11-19 from third-party MIT ObjC, commit 9319448, to Swift)
Pattern: .h keeps only enums + @class forward decl (ObjC users import umbrella CYLTableViewPlaceHolder.h for generated Swift header). Subclass CYLRefreshDrawnHeader (not in this part). Override points: setUpComponent, onScrolling(withOffset:percent:drag:), onStartAnimationWhenRealeasing (sic), onStartAnimationWhenRefreshing, onRefreshFinished, scrollView(_:attached:/didScroll), onStatus(_:changed:), colorPrimary/colorAccent, draw.
- Material: floating spinner (scrollMode .front, isUserInteractionEnabled false). progressSize Default 40 / Large 56; height=2*circle. colorSchemeColors ignores empty. Scheme cycling only if colorAccent === UIColor.clear (identity). finishDuration 0.2. shapeLayer KVC-readable for tests. CYLRefreshValueAnimator delegate: finishing shrink then infinite refreshing spin. getFastOutSlowValue NaN guard. Gotcha: setUpComponent uses super.colorAccent= (skips override).
- Original: iOS6 drop; enableAutoRefresh (default true) calls beginRefresh() while still dragging when fully stretched (percentage==0 && offset>lastOffset). Spinner started via asyncAfter 0.15 s. minTopPadding 9 > maxTopPadding 5 (names inverted but used consistently).
- Phoenix: SVG path strings rendered via CYLRefreshVectorImage (parserPaths/parserColors/size/render). stretch mode, height 100, refreshing animator 1s linear infinite.
- StoreHouse: line-segment text; setLines(string:/array:); static flashIndex shared across all instances (documented); deinit invalidates timer. (rest in c3)
c3: StoreHouse.swift 184-394; TaurusHeader.h full; Taurus.swift 1-298
- StoreHouse: padding>5 treated absolute else multiplied by text height; height=padding*2+textHeight. block Timer 0.075s weak self in .common mode (leak fix); animatorLoading dims alpha; onRefreshFinishing: fade anim finishDuration*3 but returns finishDuration (documented); enableFadeAnimation sets finishDuration 0.5/0. frame override recentres. progress==0 transform fix (was self.transform). Gotcha: flashIndex static shared => two refreshing StoreHouse headers interleave; position=lines[...] safe because guarded by < count.
- Taurus: clouds+airplane vector; wind lines random (arc4random) in NSMutableDictionary, 10 lines; loading time from animator value*80/6 reverse repeat; finish animator reverse stops refreshing animator at value>=0.95.
c4: Taurus.swift 299-506; WaveSwipeHeader.h full; WaveSwipe.swift 1-304
- WaveSwipe: scrollMode .front, no user interaction, height 120, finishDuration 0.2, systemBlue; waveShadowRadius/Color (color alpha -> shadowOpacity). Stale comment WaveSwipe.swift:222-224: formulas say -19*..+1.3 / -6.5*..+1.1 but code at 225-231 uses -38.4..+0.6 / -19.2..+0.3.
- SUSPECT Phoenix.swift:117-121 colorPrimary setter rebuilds sky colors with second color f3e59c (sun yellow) whereas :87-90 initial is white alpha 0x88; setUpComponent calls setter at :104 after assigning imageSky (:100), so white clouds are overwritten at creation. (Guess: may be inherited from upstream ObjC.)
c5: WaveSwipe.swift 305-821; Support/FlyView.h 1-5
- WaveSwipe animators: droping (1.125s) drives shapeLayer.path from dropCircle/Vertex/Bounce animators (delayed via beginTime); wave reverse (.bounce); refreshing/finishing spin same as Material (duplicated code incl. getFastOutSlowValue; no color cycling). resetAnimator() dead code (:544). highlightLayer created :213 never gets a path.
- GUESS: WaveSwipe.onRefreshFinished (:509-539) stops finishing/refreshing animators but not animatorDroping; if endRefreshing happens within ~1.1s of release, droping frames could redraw the drop after clearing (check animator).
c6: FlyView.h 6-14, FlyView.swift full; GamePlayingScene.swift full; GameStartScene.h/.swift full; MountainView.h full; MountainView.swift 1-268
- FlyView: 30x30 paper plane (VectorImage). image setter calls parserColors BEFORE parserPaths (verify in VectorImage). colorAccent IUO.
- GamePlayingScene (internal, header deleted): title setter never stores (kept quirk). GameStartScene public colors applied in didMove via KVC (colorAccent=background, colorPrimary=text).
- MountainView: Fly landscape; colors mixed from colorPrimary with ARGB overlays; grayscale component fix; macros CYLREFRESH_SCREEN_WIDTH/RATIO_X/Y stay in .h.
c7: MountainView.swift 269-279; StoreHouseLine.h/.swift, StoreHousePath.h/.swift full; ValueAnimator.h full; ValueAnimator.swift 1-128
- StoreHousePath: font for A-Z/a-z(same)/0-9/space/'-', plus Akta & StoreHouse logo point arrays. linesFrom scale*0.25, 57+space advance; unknown chars leave gap. linesFromArray pairs points.
- STALE DOC StoreHouseHeader.swift:96-98 and :147-149 say padding = "points between letters", but :151-154 hardcodes space: 10 and stores padding as vertical margin (updateLinesRect :184-190; <=5 means multiple of text height).
- STALE DOC StoreHouseHeader.swift:82 "common punctuation": StoreHousePath.swift:297-303 only space and '-', and '-' is overwritten with the dot stroke (kept quirk, documented :9, :301).
- ValueAnimator: CADisplayLink-based (rest in c8).
c8: ValueAnimator.swift 129-388; VectorElement.h/.swift, VectorImage.h/.swift full; VectorPathElement.h full; VectorPathElement.swift 1-14
- ValueAnimator: weak target/delegate, hasOwner auto-stop; CADisplayLink added .default+.tracking; INFINITY repeat; reverse mode flips; points interpolation uses count (not count-1) and falls back to points[0] (kept quirk, so last 1/count of time returns first value). interpolatorBlock wins.
- DEFECT ValueAnimator.swift:259-269 + 275-280: with beginTime>0, start() schedules asyncAfter(strong self); stop() before it fires cannot cancel it (startInternal still runs); start() twice during delay creates two display links, first never invalidated. Used by WaveSwipe bounce animators (WaveSwipe.swift:595,603).
- Minor: duration 0 gives percent NaN (:211,:329); StoreHouse with enableFadeAnimation=false sets finishDuration 0 and uses duration 0 (StoreHouse.swift:262-266) (min(1,NaN) yields 1, so likely harmless).
- VectorElement: layer getter returns newLayer() every read while changed (never cleared there, kept quirk => new layer each render). VectorImage.parserColors applies only to existing elements: FlyView.swift:29-30 calls it before parserPaths so the white call is a no-op (harmless since default fill white).
c9: VectorPathElement.swift 15-132; VectorPathsParser.swift 1-351
- PathElement parses SVG data; command per scanner; custom Scanner extension calls deprecated NSScanner selectors via runtime IMP (unsafeBitCast) + KVC scanLocation. cylScanUpToCharacters needed for args: a non-Z command with no args is ignored. newLayer asserts pathForShape.
- Parser internal enum; header deleted.
c10: VectorPathsParser.swift 352-549; VectorUtilities.h/.swift, VectorView.h/.swift full; AutoAnimationFooter.h full; AutoAnimationFooter.swift 1-64
- SUSPECT VectorPathsParser.swift:285-292 readSmoothQuadraticCurvetoArgumentSequence recurses with relativeTo: curve.p even for absolute 'T' (PathElement.swift:104-105 passes .zero), so a 2nd absolute T pair is treated as relative; also no isRelative param. (likely inherited upstream.)
- Parser limits: V/H read only one coordinate (:390-398, :410-418) so repeated args ignored.
- VectorView: centered vector UIView, tintColor fills all elements.
c11: AutoAnimationFooter.swift 65-187; AutoGifFooter, AutoNormalFooter, AutoStateFooter (.h+.swift) full; BackAnimationFooter.h 1-11
### Footers/Headers pattern (Swift since 11-19/20; .h = forward decl; ObjC can't subclass). MJRefresh-derived.
- AutoStateFooter : CYLRefreshAutoFooter: stateLabel, labelLeftInset, setTitle:forState:, tap idle -> beginRefreshingWithoutValidation; finish result text if finishingDuration>0; i18nDidChange reloads texts (overrides custom setTitle texts - by design as MJ).
- AutoNormalFooter: spinner + noMoreDataImage. AutoAnimationFooter: CYLRefreshIconAnimating, images (0.1s each) drawn by icon CYLPlaceholderView; animationView hidden compat; icon visible only when .refreshing. AutoGifFooter = MJ names subclass.
c12: BackAnimationFooter.h 12-44, .swift full; BackGifFooter .h/.swift full; BackNormalFooter.h full; BackNormalFooter.swift 1-204
- BackAnimationFooter like Auto one, but pullingPercent -> showIdleAnimationFrame; icon visible unless noMoreData.
- BackNormalFooter: arrow (bundle CYLRefreshArrow, flipped rotation), spinner, noMoreDataImage, iconSize.
c13: BackNormalFooter.swift 205-215; BackStateFooter, AnimationHeader, GifHeader (.h+.swift) full; NormalHeader.h 1-25
- BackStateFooter: stateLabel/titles for idle,pulling,refreshing,noMoreData; finish result text. AnimationHeader: icon title = state + time lines joined by newline; idle frame by pullingPercent.
c14: NormalHeader.h 26-34, NormalHeader.swift, StateHeader.h full; StateHeader.swift 1-340
- NormalHeader: arrow honors iconOnTrailingSide (BackNormalFooter has no such option); .cylRefreshDefault style = .medium.
- StateHeader: texts idle/pulling/refreshing; time from UserDefaults[lastUpdatedTimeKey]; precedence lastUpdatedTimeText > lastUpdatedTimeFormatter > locale template (gregorian, CYLRefreshConfig.languageCode); titleTimeSpacing; succeeded/failedImage during finish hold.
- SUSPECT StateHeader.swift:230-236 + 254-258: textConfiguration (run again on i18nDidChange) assigns lastUpdatedTimeKey = default, silently discarding a caller's custom key on language change (also resets custom titles, same in footers). Likely inherited from MJRefresh (guess).
c15: StateHeader.swift 341-409; RiveBuilder.swift full; RiveHeader.swift 1-336
### Rive (#if canImport(RiveRuntime); iOS 14+; deprecated legacy Rive API)
- Core finds CYLRefreshRiveBuilder by name (CYLRefreshStyleFactory.riveBuilder) so core links no Rive. riveStyle(options:) maps rive* keys; returns nil if file missing. Footer = CYLRefreshDrawnFooter(style: header).
- CYLRefreshRiveStyle: state-machine inputs or linear animations; drawnTable slack/mask placement; finishTimeout 1.5.
- Doc misplacement RiveHeader.swift:149-153: "pullInput for a pull of offset points" doc block sits above playsFinish; pullValue(:160) undocumented.
c16: RiveHeader.swift 337-465; NormalTrailer, StateTrailer .h/.swift full; NSBundle+CYLRefresh.h 1-48
- Rive: .releasing starts loading (inputs/triggers/anim); .finishing arms finishLatch, holds finishTimeout; .idle -> beginRetract (keeps art until out of view, poll 60Hz, 3s limit) or reset(). onStop from RiveViewModel subclass.
- Trailer: StateTrailer vertical state column (CJK upright else rotated), refreshing uses pulling text; flips handled in placeStateLabel. NormalTrailer arrow (CYLRefreshTrailArrow).
c17: NSBundle+CYLRefresh.h 49-62, .swift full; UICollectionViewLayout+CYLRefresh .h/.swift/Support.m full; UIScrollView+CYLExtension.h full; .swift 1-79
- NSBundle: strings: library CYLRefresh.strings first, then app table i18nFilename of i18nBundle (wins). Caches reset via cylResetLanguageResourceCache (CYLRefreshConfig.languageCode). Resource bundle via CYLPlaceholderResourceBundle(). Languages en, zh-Hans, zh-Hant, ja, ko, ru, uk.
[FIXED since 1ab14227, checked in source: NSBundle+CYLRefresh.swift:134-143, zh and zh-CN are now Simplified, Hant or TW/HK/MO without Hans Traditional; test testChineseWithoutATraditionalScriptOrRegionIsSimplified; not run] - SUSPECT NSBundle+CYLRefresh.swift:134-135 any "zh*" code without "Hans" (e.g. languageCode "zh-CN" or "zh") -> zh-Hant (Traditional). Comment :127 lists only zh-Hant/HK/TW. (likely inherited MJRefresh)
- SUSPECT :107-110 when configured i18nBundle has no lproj for the language, fallback is Bundle.main, not i18nBundle (so app's i18nBundle ignored).
- Layout swizzle: finalizeCollectionViewUpdates exchanged once at +load.
c18: UIScrollView+CYLExtension.swift 80-270, Support.m full; UIScrollView+CYLRefresh.h full; .swift 1-205
- CYLExtension: cyl_insetB/L/R writes go through ObjC writer with depth counter (so Swift CYLRefreshHeader can distinguish side writes vs new top inset, MJRefresh#1483); exceptionGuard for header's top writes. cylInsetT writes contentInset directly. scroll metrics associated object.
- CYLRefresh category: header/footer/trailer inserted at index 0 (associated objects); auto-hide default true only on iOS 26+; trailer has no auto-hide.
c19: UIScrollView+CYLRefresh.swift 206-294; UIView+CYLExtension .h/.swift full  (ALL CHUNKS DONE)
- cylInstallDefaultRefreshControls from CYLRefreshConfig creators; cylBeginRefreshing(startHeader:) swaps header temporarily, copies callbacks, phase observer restores after slowAnimationDuration+0.05.
- UIView ext: cyl_x/y/w/h/size/origin.
(Outside my list, read only excerpts to verify: CYLRefreshDrawnHeader.swift ~185-215, 330-410: start hooks onStartAnimationWhenRealeasing/Refreshing are dispatched async on main (:196-202); onRefreshFinished called from refreshDidFinish :341-345. podspec :9 platform iOS 15.0.)

Purpose lines for small support files: VectorUtilities builds a CAShapeLayer from an element's stroke/fill/opacity/path; StoreHouseLine is the per-stroke model (start,end,middle,alpha,random offset,index,transform); NormalTrailer, GifHeader, GifFooters: see their groups (arrow trailer; MJ-name subclasses exposing gifView/setImages).

## 2. Suspected defects / stale docs (consolidated; nothing was run; "inherited" = my guess)
Paths relative to CYLTableViewPlaceHolder/CYLRefresh/
1. Custom/Drawn/CYLRefreshPhoenixHeader.swift:117-121 vs :87-90,:100-104 - colorPrimary setter replaces the sky's translucent white second color with sun yellow f3e59c, already at setUp. Guess: copy-paste, possibly upstream.
2. Custom/Drawn/CYLRefreshStoreHouseHeader.swift:96-98,147-149 - doc says padding = space between letters; code :152-153 hardcodes space:10, padding is vertical margin (:184-190). :82 "common punctuation" but Support/StoreHousePath.swift:297-303 has only space and '-' ('-' overwritten with dot stroke, documented quirk; class doc :19 "'-'").
3. Custom/Drawn/CYLRefreshWaveSwipeHeader.swift:222-224 stale formulas vs code :225-231.
4. WaveSwipe :509-539 does not stop animatorDroping (started :570-575, ~1.125 s), whose callback :632-662 writes shapeLayer.path without status check. Inference: endRefreshing within ~1.1 s of release can redraw the drop after clearing. Not run.
5. CYLRefreshOriginalHeader.swift:307-309 delayed 0.15 s activity.startAnimating() has no status check; vs :316 stopAnimating. Inference: finish within 0.15 s leaves spinner running.
6. Support/CYLRefreshValueAnimator.swift:259-280 - pending beginTime start can't be cancelled by stop(); double start() during delay creates 2 links. Latent (in-list users WaveSwipe :595,:603 never stop them).
7. Support/CYLRefreshVectorPathsParser.swift:285-292 absolute T with multiple points treated as relative after the first. :390-428 V/H consume one value only. Latent for built-in paths (guess); public API CYLRefreshVectorView.parserPaths accepts any.
8. VectorPathsParser.swift:28 "library supports iOS 12" is stale: CYLTableViewPlaceHolder.podspec:9 is iOS 15.0. UIScrollView+CYLExtension.h:57-58 and .swift:106-107 describe a contentInset fallback that does not exist (:110-111).
9. NSBundle+CYLRefresh.swift:134-135 zh-CN / zh (no "Hans") -> Traditional Chinese.
10. NSBundle+CYLRefresh.swift:107-110 i18nBundle without the lproj falls back to Bundle.main, dropping i18nBundle.
11. Custom/Header/CYLRefreshStateHeader.swift:230-236,254-258 language change resets custom lastUpdatedTimeKey and custom titles (titles also in Back/Auto state footers and StateTrailer textConfiguration).
12. UIScrollView+CYLRefresh.swift:205-219 cylEndLoadingMore ignores 'success' when noMoreData is true (docs :199-200 say ends with success).
13. Custom/Rive/CYLRefreshRiveHeader.swift:346-352 delayed loading-animation closure only checks rivePlaysRefresh, which stays true through .finishing/retract (:356-368); a short refresh can start the loop during finishing (or a stale closure in the next refresh). Inference.
14. RiveHeader.swift:149-153 pullValue doc block misplaced above playsFinish.

15. Custom/Footer/Back/CYLRefreshBackNormalFooter.swift:160-172 vs :186-188 - refreshing->idle sets loadingView.alpha 0 and the completion restores it only if still idle; the .refreshing branch calls startAnimating() without resetting alpha (CYLRefreshNormalHeader.swift:190-193 does reset, with a comment). Inference: a new load before slowAnimationDuration ends spins invisibly. Guess: inherited from MJRefresh.
16. CYLRefreshStateHeader.swift:367-369 hides only spinner/image views, but :375-377 forces alpha 1 on every other subview (clobbers caller-set alpha).
17. UIScrollView+CYLExtensionSupport.m:11 names UIScrollView.cyl_isWritingSideInset; Swift is internal non-@objc cylIsWritingSideInset (UIScrollView+CYLExtension.swift:91). UICollectionViewLayout+CYLRefresh.h:4-5 "iOS 14 and below" bug, but pod floor is 15 and swizzle is unconditional.
[Partly changed: with languageCode nil the core CYLPlaceholderLocalization.language is tried before preferredLanguages.first (NSBundle+CYLRefresh.swift:109); the region-code remark below still applies to preferred languages.] Note on 10: :105 uses preferredLanguages.first as the lproj folder name when languageCode is nil; inference: region-qualified codes like en-US will not match en.lproj, so a custom i18nBundle is then dropped.
GUESS (base ordering not fully read): async unguarded start hooks (CYLRefreshDrawnHeader.swift:196-202) running after onRefreshFinished could make Material (:372-382,:499-508) / WaveSwipe (:494-503) start an infinite spin animator that nothing stops.

## 3. Cross-platform differences / counterparts (from code comments only)
- Material = Android MaterialProgressDrawable (DEFAULT/LARGE, setColorSchemeColors, updateSizes); WaveSwipe = Android WaveSwipeRefreshLayout/WaveView.setShadow; Phoenix/Taurus after Yalantis; StoreHouse after CRefreshLayout.
- flutter_easy_refresh parity: ClassicFooter.noMoreIcon -> noMoreDataImage; iconDimension -> iconSize; succeededIcon/failedIcon; ClassicHeader.reverse -> iconOnTrailingSide (honored by NormalHeader arrow :126 and result image, not BackNormalFooter); Rive style packages; refreshOnStart -> cyl_beginRefreshingWithStartHeader.
- CYLRefreshLayout finishRefresh/finishLoadMore -> cyl_endRefreshing.../cyl_endLoadingMore...
- RiveHeader comment :395-399 mentions Flutter host holding the slot before retract. No other port code was in my list.

## General invariants/gotchas
- ObjC cannot subclass Swift classes. .h files are forward declarations (except enums/macros/typedef); category .h declarations hidden from Swift via __swift__ (NS_SWIFT_NAME there only affects nothing Swift sees).
- State setters all follow CYLRefreshCheckState pattern (return if unchanged, then super).
- Lazy subviews held weak.

## 4. Coverage
All 78 listed files read in full, every line (20 sequential chunks, no truncation seen). Nothing unread.
| file (under CYLTableViewPlaceHolder/CYLRefresh/) | lines | read |
|---|---|---|
| Custom/Drawn/CYLRefreshMaterialHeader.h | 42 | 42 |
| Custom/Drawn/CYLRefreshMaterialHeader.swift | 579 | 579 |
| Custom/Drawn/CYLRefreshOriginalHeader.h | 25 | 25 |
| Custom/Drawn/CYLRefreshOriginalHeader.swift | 333 | 333 |
| Custom/Drawn/CYLRefreshPhoenixHeader.h | 25 | 25 |
| Custom/Drawn/CYLRefreshPhoenixHeader.swift | 287 | 287 |
| Custom/Drawn/CYLRefreshStoreHouseHeader.h | 27 | 27 |
| Custom/Drawn/CYLRefreshStoreHouseHeader.swift | 393 | 393 |
| Custom/Drawn/CYLRefreshTaurusHeader.h | 25 | 25 |
| Custom/Drawn/CYLRefreshTaurusHeader.swift | 505 | 505 |
| Custom/Drawn/CYLRefreshWaveSwipeHeader.h | 28 | 28 |
| Custom/Drawn/CYLRefreshWaveSwipeHeader.swift | 820 | 820 |
| Custom/Drawn/Support/CYLRefreshFlyView.h | 13 | 13 |
| Custom/Drawn/Support/CYLRefreshFlyView.swift | 89 | 89 |
| Custom/Drawn/Support/CYLRefreshGamePlayingScene.swift | 100 | 100 |
| Custom/Drawn/Support/CYLRefreshGameStartScene.h | 13 | 13 |
| Custom/Drawn/Support/CYLRefreshGameStartScene.swift | 102 | 102 |
| Custom/Drawn/Support/CYLRefreshMountainView.h | 30 | 30 |
| Custom/Drawn/Support/CYLRefreshMountainView.swift | 278 | 278 |
| Custom/Drawn/Support/CYLRefreshStoreHouseLine.h | 13 | 13 |
| Custom/Drawn/Support/CYLRefreshStoreHouseLine.swift | 61 | 61 |
| Custom/Drawn/Support/CYLRefreshStoreHousePath.h | 13 | 13 |
| Custom/Drawn/Support/CYLRefreshStoreHousePath.swift | 435 | 435 |
| Custom/Drawn/Support/CYLRefreshValueAnimator.h | 28 | 28 |
| Custom/Drawn/Support/CYLRefreshValueAnimator.swift | 387 | 387 |
| Custom/Drawn/Support/CYLRefreshVectorElement.h | 13 | 13 |
| Custom/Drawn/Support/CYLRefreshVectorElement.swift | 119 | 119 |
| Custom/Drawn/Support/CYLRefreshVectorImage.h | 13 | 13 |
| Custom/Drawn/Support/CYLRefreshVectorImage.swift | 193 | 193 |
| Custom/Drawn/Support/CYLRefreshVectorPathElement.h | 13 | 13 |
| Custom/Drawn/Support/CYLRefreshVectorPathElement.swift | 131 | 131 |
| Custom/Drawn/Support/CYLRefreshVectorPathsParser.swift | 548 | 548 |
| Custom/Drawn/Support/CYLRefreshVectorUtilities.h | 13 | 13 |
| Custom/Drawn/Support/CYLRefreshVectorUtilities.swift | 61 | 61 |
| Custom/Drawn/Support/CYLRefreshVectorView.h | 13 | 13 |
| Custom/Drawn/Support/CYLRefreshVectorView.swift | 156 | 156 |
| Custom/Footer/Auto/CYLRefreshAutoAnimationFooter.h | 43 | 43 |
| Custom/Footer/Auto/CYLRefreshAutoAnimationFooter.swift | 186 | 186 |
| Custom/Footer/Auto/CYLRefreshAutoGifFooter.h | 34 | 34 |
| Custom/Footer/Auto/CYLRefreshAutoGifFooter.swift | 51 | 51 |
| Custom/Footer/Auto/CYLRefreshAutoNormalFooter.h | 33 | 33 |
| Custom/Footer/Auto/CYLRefreshAutoNormalFooter.swift | 129 | 129 |
| Custom/Footer/Auto/CYLRefreshAutoStateFooter.h | 34 | 34 |
| Custom/Footer/Auto/CYLRefreshAutoStateFooter.swift | 173 | 173 |
| Custom/Footer/Back/CYLRefreshBackAnimationFooter.h | 43 | 43 |
| Custom/Footer/Back/CYLRefreshBackAnimationFooter.swift | 201 | 201 |
| Custom/Footer/Back/CYLRefreshBackGifFooter.h | 34 | 34 |
| Custom/Footer/Back/CYLRefreshBackGifFooter.swift | 51 | 51 |
| Custom/Footer/Back/CYLRefreshBackNormalFooter.h | 34 | 34 |
| Custom/Footer/Back/CYLRefreshBackNormalFooter.swift | 214 | 214 |
| Custom/Footer/Back/CYLRefreshBackStateFooter.h | 32 | 32 |
| Custom/Footer/Back/CYLRefreshBackStateFooter.swift | 145 | 145 |
| Custom/Header/CYLRefreshAnimationHeader.h | 43 | 43 |
| Custom/Header/CYLRefreshAnimationHeader.swift | 225 | 225 |
| Custom/Header/CYLRefreshGifHeader.h | 34 | 34 |
| Custom/Header/CYLRefreshGifHeader.swift | 51 | 51 |
| Custom/Header/CYLRefreshNormalHeader.h | 33 | 33 |
| Custom/Header/CYLRefreshNormalHeader.swift | 205 | 205 |
| Custom/Header/CYLRefreshStateHeader.h | 36 | 36 |
| Custom/Header/CYLRefreshStateHeader.swift | 408 | 408 |
| Custom/Rive/CYLRefreshRiveBuilder.swift | 74 | 74 |
| Custom/Rive/CYLRefreshRiveHeader.swift | 464 | 464 |
| Custom/Trailer/CYLRefreshNormalTrailer.h | 32 | 32 |
| Custom/Trailer/CYLRefreshNormalTrailer.swift | 110 | 110 |
| Custom/Trailer/CYLRefreshStateTrailer.h | 34 | 34 |
| Custom/Trailer/CYLRefreshStateTrailer.swift | 181 | 181 |
| NSBundle+CYLRefresh.h | 61 | 61 |
| NSBundle+CYLRefresh.swift | 158 | 158 |
| UICollectionViewLayout+CYLRefresh.h | 32 | 32 |
| UICollectionViewLayout+CYLRefresh.swift | 76 | 76 |
| UICollectionViewLayout+CYLRefreshSupport.m | 32 | 32 |
| UIScrollView+CYLExtension.h | 129 | 129 |
| UIScrollView+CYLExtension.swift | 269 | 269 |
| UIScrollView+CYLExtensionSupport.m | 61 | 61 |
| UIScrollView+CYLRefresh.h | 103 | 103 |
| UIScrollView+CYLRefresh.swift | 293 | 293 |
| UIView+CYLExtension.h | 57 | 57 |
| UIView+CYLExtension.swift | 95 | 95 |


## Update at 2ee30e88 (2026-12-16)
Files of this area that changed since 1ab14227 (AutoFooter, BackFooter, Component, Config, NSBundle+CYLRefresh) are described in notes-ios-refresh-1.md "Update at 2ee30e88". The rest of this note (Custom styles, drawn headers, Rive, trailers) is unchanged in this range and keeps the reading of 1ab14227.
