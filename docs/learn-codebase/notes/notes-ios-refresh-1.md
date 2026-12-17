> Read at commit 2ee30e88 (origin/master), 2026-12-16, mode weekly. UNVERIFIED: nothing was built, run or tested; defect claims are leads. Files re-read in this run are those changed since 1ab14227; areas not changed keep the notes of 1ab14227.

# Notes: iOS CYLRefresh part 1 (paths relative to CYLTableViewPlaceHolder/CYLRefresh/)

Line counts below are "real" lines (without trailing newline element); the listing-derived count is one higher.

## Footers (Base)
- Base/*Footer.h (AutoFooter, BackFooter): forward declaration only; class is Swift (migrated 2026-11-20, docs/Swift-Migration.md step 11). ObjC cannot subclass.
- AutoFooter.swift: footer after content, loads when visible (contentOffset KVO, triggerAutomaticallyRefreshPercent, only when offset increases), on release at end (pan .ended, FP tolerance 64*ulp), short content loads if loadsWhenContentNotFull. Adds cylH to bottom inset while shown (willMove/isHidden). Stored defaults are 0/false but prepare() (107-118) sets percent 1.0, loadsWhenContentNotFull true, auto true, autoTriggerTimes 1. triggerByDrag/leftTriggerTimes: count consumed on ->idle/noMore; -1 unlimited. beginRefreshingWithoutValidation bypasses count. drivenDragBegan/drivenReleased for DrivenLayout. Paging alignment alignPageAfterLoading (MJRefresh#1610). No loads while header refreshing. When paging, endRefreshingCompletionBlock deferred to animation completion.
- BackFooter.swift: pull-up/release; state setter opens bottom inset while refreshing, restores (restoreBottomInsetAfterRefresh) on idle/noMore from refreshing; holds for noMoreDataDisplayDuration (token guarded) or followsContentWhenNoMoreData (until state changes). Props: noMoreDataDisplayDuration(0), followsContentWhenNoMoreData(NO), scrollsContentAfterLoading(YES), second floor (secondaryTriggerOffset 0=off, secondaryDimension 0=visible height, secondaryCloseTriggerOffset default 80, secondaryView, secondaryVelocity, open/closeSecondary, opened/closed blocks, phase overrides secondaryArmed/Open/Closing). dragStartedAtEdge for triggerMode (also set by DrivenLayout). happenOffsetY internal (used by DrawnFooter). CYLRefreshOffsetDriver (CADisplayLink) used by BackFooter+Header when pinned headers/backgroundView (isNeeded) (#1627/#1507).

## Suspected defects / stale docs (running)
[FIXED since 1ab14227, checked in source: BackFooter.swift ~173-181 now lets a drag past the held footer end the hold when loadsAfterNoMoreData; test testAPullPastAHeldNoMoreDataFooterLoadsAgain; not run] - (GUESS, verify) BackFooter.swift:173 returns while holdingNoMoreData; with followsContentWhenNoMoreData hold has no timeout so loadsAfterNoMoreData pull path at :207 unreachable by pull until state changes.
- (GUESS, verify) AutoFooter.swift:179 returns before .began resetTriggerTimes (:205-206) when state != idle or !canTrigger().

## Cross-platform
- BackFooter docs cite flutter_easy_refresh (secondary floor) and CYLRefreshLayout setters setEnableLoadMoreWhenContentNotFull / setEnableFooterFollowWhenNoMoreData / setEnableScrollContentWhenLoaded (Android SmartRefreshLayout-style API).

### CYLRefreshOffsetDriver (BackFooter.swift:634-706)
CADisplayLink ease-in-out; stop() runs completion (also on drag); retarget(). The link targets self -> retained by runloop until stop.

## Component headers
- CYLRefreshComponent.h: enums CYLRefreshState(Idle=1,Pulling,Refreshing,WillRefresh,NoMoreData), ScrollMode(Move,Stretch,Front,Behind), TriggerMode(Anywhere,OnEdge), Phase(Idle=1..SecondaryClosing), block types (3 deprecated), UILabel(CYLRefresh) cyl_label/cyl_textWidth for ObjC.
- +CYLPhaseList.h: ObjC-only variadic isInPhases: (0-terminated), guarded on generated Swift header.

## CYLRefreshComponent.swift (1..)
- KVO private context; CYLRefreshTargetAction weak target, objc_msgSend-like send. init: autoHide true on iOS26 before prepare(); state=.idle after prepare, durations .25/.4 (so durations set in prepare are overwritten); init?(coder) no prepare.
- executeRefreshingCallback order: refreshingBlock, handler, targetActions, refreshingTarget, beginRefreshingCompletionBlock. skipsCallbacks (beginRefreshingAnimationOnly).
- beginRefreshing: holdsBackStartForOtherRefresh; autoRefresh when not user; window nil -> .willRefresh. state setter dynamic; async setNeedsLayout.

- Component (lines 170-1536): endRefreshing(success:) hops main, finishing hold w/ generation, !isRefreshing -> state=.idle (note: also clears noMoreData). beginRefreshing(duration:overOffset:force:). autoHide via empty layer.mask (+accessibilityElementsHidden), default on iOS26+. Options: refreshEnabled, triggersWhenReached, triggerMode, haptic, maxPullDistance, notifiesWhenHidden, phase/scroll observers, canTriggerBlock, exclusiveWithOtherRefresh, disablesContentWhileRefreshing, dragRate, reboundAnimationOptions, insetStart, pinnedView, translationView, supportsHorizontalDrag. willMove: willDetach/removeObservers/addObservers; didMoveToSuperview: defaultInitializer once, didAttach. didMoveToWindow willRefresh -> refreshing w/o animation (MJRefresh#862). KVO ignored when component isUserInteractionEnabled NO; contentSize/inset handled even if hidden. attach(to:) assigns cylHeader/Footer/Trailer. disablesContent sets scrollView.isUserInteractionEnabled=true on end (unconditionally restores YES).
- init?(coder:) leaves storedRefreshEnabled=false, state raw 0 (triggerRate is now 1 by default since Component.swift:109) (storyboard controls); comment says prepare not called as before.

- Component 1537-1859: CYLRefreshIconLayout (refreshIconView @objc cyl_iconView, applyIconAnimation attrs, placeIconView(title:labels:) fades labels alpha, image sequences -> CYLPlaceholderView attrs; showIconImageFrame writes imageView directly), state titles, chaining setters, UILabel cylLabel (duplicates CYLRefreshConst.h macros as literals)/cylTextWidth.
- ComponentSupport.m: variadic isInPhases:.
## DrivenLayout.swift (full)
Host-fed pull (Flutter/RN), like Android CYLRefreshDrivenLayout. Private scrollview with overridden isDragging, contentSize=bounds. drive(offset:dragging:startedAtEdge:) positive=header, negative=footer; release() (ObjC releaseDrivenPull); configureSecondary; open/close; forwardSecondaryBlocks overwrites components' secondaryOpenedBlock/ClosedBlock on header/footer set (clobbers user blocks on component) .

## Footer.swift/.h (full)
Base footer: factories (Swift inits; ObjC +footerWith... via objcFooter), endRefreshingWithNoMoreData / resetNoMoreData (main hop), loadsAfterNoMoreData, ignoredScrollViewContentInsetBottom, deprecated automaticallyHidden (no effect), noMoreData image extension; auto-hide when below bottom bars.
- Footer.h doc says "cyl_footer"; Swift says cylFooter (check CYLRefreshConst/UIScrollView extension for ObjC name).

## Header.swift lines 1-831 (and Header.h full: forward decl, doc says cyl_header)
- insets: setRefreshingInsetTop guarded by updatingRefreshInset via UIScrollView.cylRefreshPerform (@try/@finally in UIScrollView+CYLExtensionSupport.m). resetInset (PR #1444), contentInset change during refresh = new baseline (#1628), skip when UIScrollView.cylIsWritingSideInset (#1483). scrollModes move/stretch/behind/front (layer.zPosition, clipsWhenBehind mask uses layer.mask - NOTE shares layer.mask with autoHideRefresh autoHideMask, check). Second floor: secondaryArmed, openSecondary w/ secondaryShouldOpenBlock veto, closeSecondary; secondaryAnimationDuration. lastUpdatedTime in UserDefaults.
- Suspect: Header.swift:780 saves last-updated time on every ending (also endRefreshing(success:false)), doc :129-136 says "last successful refresh".
- Suspect(inferred): Header.swift:399-403 veto only clears secondaryArmed, leaves state .pulling and no reportPhaseChange; the next offset change when not dragging hits :701-703 beginRefreshing(), so vetoed pull refreshes, comment says "header stays as it is".
- Suspect: clipsWhenBehind (:566-573) writes layer.mask, which autoHideRefresh (Component.swift:844-855) also owns: it would reuse autoHideMask (black background makes the empty mask visible?) -- verify: :567 'layer.mask ?? CALayer()' may mutate autoHideMask object; and :571 clears autoHide mask when clipsWhenBehind false in behind mode.

- Header.swift 833-994: isCollectionViewAnimationBug path: bounds CAAnimation instead of inset anim, strong delegate; disables scrollView.isUserInteractionEnabled and unconditionally re-enables. headerRefreshingAction: offsetDriver path (#1568) / UIView / bounds anim; front mode no inset.
## IconView.h/.swift (full)
CYLRefreshIconView draws via CYLPlaceholderView; per-state item attributes, fallback state->idle->any; playback policy (idle stop/scrub, pulling+refreshing loop, noMore stop); title laid out horizontally; animationSpeed, loopsWhilePlaying, replayAnimation; CYLRefreshIconAnimating ObjC protocol (iconView/usesIconView getters vs Component's cyl_iconView — check adopter mapping).

## Paging.h/.swift (full)
CYLRefreshPaging (final): header/footer weak, replaces their refreshingBlock; generation guards stale loads; commit only on success; noMore: total first, else totalPage; resetsFooterAfterRefresh default YES; isEmpty (doc says scroll view placeholder shows when isEmpty -- class itself does nothing about placeholder, only property; check). loader completion any queue -> onMain.
## RiveOptions.swift (full, 265)
CYLRefreshRiveOptions (riveFile required, rive* keys, resolvedFileURL searches bundles incl Flutter App.framework), CYLRefreshRiveBuilding protocol implemented by Rive subspec class "CYLRefreshRiveBuilder", pure helpers DrawnTable/Retract/FinishLatch. finishTimeout default 1.5. (guess) bool(): NSNumber(1) as? Bool also succeeds despite "only boolean true" doc.
## StyleFactory.swift (full)
CYLRefreshStyle 9 values (same as Android); newHeader/newFooter; bezierCircle footer = classic; cupertino footer = auto; ObjC factory CYLRefreshStyleFactory header/footer(style:options:onFallback:). iOS-only. 
- StyleFactory.swift:221-224 reportMissingRiveFile uses FileManager path check on raw 'file' (may be asset name/relative) so a found-but-unreadable bundled asset is reported "file not found".
- Cross-platform: Android has no style factory (Android Flutter view ignores 'style' key per comment :8-11) -- possibly stale; verify with Android reader.
## Trailer.h (full)

## Trailer.swift (full)
Horizontal: pull past end + release; automaticallyRefresh (only if content wider, moving toward end, header/footer not refreshing, autoTriggerTimes per drag); right inset while refreshing; refreshGeneration guards completion; willMove restores bounces; expandHeight=cylW.
- DEFECT: Trailer.swift:139-203 never checks isRefreshEnabled, canTrigger()/canTriggerBlock, triggerMode, triggersWhenReached, maxPullDistance; Component docs :864-869 (refreshEnabled NO: pulling never arms) and :1036-1039 (subclasses check canTrigger before arming).
## Umbrella CYLRefresh.h / Config / Const (full)
CYLRefresh.h imports UIScrollView categories + all styles. Config (final, private init): languageCode (posts notification, Bundle reset), i18nFilename, i18nBundle, defaultHeader/FooterCreator, defaultInitializer. Const.h: heights 54/44/60, durations .25/.4, KVO keypaths, l10n keys, macros (CYLRefreshCheckState, MsgSend - remnants for ObjC subclasses), CYLRefreshExchangeImplementations.
- Const.h:234-240 CYLRefreshCheckState macro for [super setState:] is only usable in ObjC subclasses, which headers say are impossible (leftover; minor).
## Cupertino (4 files)
CupertinoFooter: AutoFooter + spinner only while .refreshing. CupertinoHeader: height 60, alpha/rotate with pull.

## BezierCircle / BezierRadar (h+swift, full)
Third-party port (MIT, LICENSE.refresh-third-party.txt), subclass CYLRefreshDrawnHeader, CYLRefreshValueAnimator; hooks setUpComponent/onScrolling/onStartAnimationWhenRealeasing(sic)/onRefreshFinished/onStatus/draw. stretch mode, finishDuration .8/.3.
- Minor: BezierCircle.swift:255-257 and BezierRadar.swift:213-215 NSLog from draw() whenever height<=0 (release builds too).
- VERIFY: BezierRadar.swift:180-190 starts infinite animatorRadarAnimator; onStatus(oldStatus .refreshing) :119-129 never stops it (check DrawnHeader / ValueAnimator for global stop).

## Delivery (h/swift full)
SVG-path vector images (CYLRefreshVectorImage), infinite animator self-stops when status leaves refreshing/finishing; context transform left rotated intentionally.
## DrawnFooter (h/swift full)
Hosts a CYLRefreshDrawnHeader (styleClass) in a BackStateFooter, driven via beginDriven(host:)/driveFrame/driveOffset/driveStatus/driveFinished; label only for noMore. 5 subclasses (BezierRadar, Material, Delivery, Phoenix, Taurus) + BallPulseFooter (AutoFooter, CADisplayLink via weak ticker, normal/animating colors, Android parity). header .h comment lists them.
## DrawnHeader h/CYLStatusList.h (full), swift 1-310
setUpComponent in prepare (colorAccent default darkGray), hooks onStatus/onScrolling/onStartAnimationWhenRealeasing(typo is public API)/onStartAnimationWhenRefreshing/onRefreshFinished/onRefreshFinishing; status forced through releasing and finishing; isUserInteractionEnabled override forces YES + passesTouches; colorPrimary keeps bg clear.

- DrawnHeader 311-405 + Support.m: beginRefresh/finishRefresh aliases; endRefreshing(success:) routes through finishRefresh(withSuccess:); driven API internal; finishAnimationDidEnd ends host hold. ObjC -inStatus: variadic.
## DropBox (h/swift full)
- DEFECT: DropBoxHeader.swift:140-150 unconditional NSLog debug ("onAnimation:finished = TRUE!  RUN!!!") every animation frame while finished flag set (release builds).
- Also :237 NSLog from draw. DropBox imageSize only updated via height setter (:121-128), not setExpandHeight (minor).
## Fly (h/swift full)
Always open (addsRefreshingInset=false, adds permanent top inset 150 on attach, removes on detach); mountainView/flyView/floatView Android names; CAAnimation paths.

## DrawnHeader remaining styles (full)
- Fly: see above. GameBattleCity: SpriteKit tank game subclass of GameHeader via internal makePlayingScene(). GameHeader (h/swift): SKView + start/playing scenes created lazily; scrollMode .front while refreshing, .move when finishing; finishRefresh defers super while user drags until didScroll sees !isDragging (guess: if offset never changes after lift, didScroll is not called because DrawnHeader :237 requires an offset change). HitBlock: brick breaker; paddle deliberately gets the end-line category (:133-134); NSLog in deinit/start (:60, :180; header says logs preserved).
- internal makePlayingScene means external subclasses cannot supply a custom game scene.

## Suspected defects / stale docs (FINAL; all from static reading, nothing built or run)
D1 BezierRadar leaks a running animator per refresh: Custom/Drawn/CYLRefreshBezierRadarHeader.swift:180-190 starts animatorRadarAnimator with repeatCount .infinity, target self, no delegate; no .stop() anywhere (grep: only refs :42,:148,:190); :119-129 (end of refresh) does not stop it. Support/CYLRefreshValueAnimator.swift step() (read ~:314-351) auto-stops only when target and delegate are gone. So CADisplayLinks accumulate while the header lives; the latest one keeps calling setNeedsDisplay (:148-150).
D2 Trailer ignores gating options: Base/CYLRefreshTrailer.swift:139-203 never checks isRefreshEnabled, canTrigger(), triggersWhenReached (triggerMode/maxPullDistance/dragRate are documented as headers+back footers only, so by design); base beginRefreshing (Component.swift:246-278) does not check either. Contradicts Component.swift:864-871 (NO => pull never arms) and :1035-1043 (subclasses check canTrigger before arming).
[FIXED since 1ab14227, see the BackFooter note above; not run] D3 followsContentWhenNoMoreData blocks loadsAfterNoMoreData on a back footer: BackFooter.swift:300 sets holdingNoMoreData with no timeout; :173 returns early while holding, so :207 (pull to reload) is unreachable and no pan-state path resets (:504-525). DrivenLayout.drive (:116-118) is unaffected.
D4 Vetoed second floor still refreshes: Header.swift:399-403 only clears secondaryArmed (state stays .pulling, no reportPhaseChange); caller :676-678 returns; next non-dragging offset change falls to :701-703 beginRefreshing(). Comment :400 says header stays as is. Velocity path :479-481 similar if state is .pulling.
D5 behind scroll mode vs autoHideRefresh (default ON iOS 26): both own layer.mask. Header.swift:571-572 removes any mask in .behind when !clipsWhenBehind, including Component's autoHideMask (:850-852); applyScrollMode runs right after updateAutoHideVisibility (:634-635). accessibilityElementsHidden stays true after removal. With clipsWhenBehind, :567-570 mutates autoHideMask itself (black bg, new frame).
D6 Header.swift:780 writes last-updated time on every end (success or failure); doc :135 says last successful refresh (header :129 too).
D7 Stale: StyleFactory.swift:8-11 says iOS-only, Android has no factory and its Flutter view ignores 'style'. Android CYLRefreshStyle.kt has newHeader/newFooter/fromKey and flutter CYLRefreshPlatformView.kt:96-97 reads 'style'.
D8 Not DEBUG-gated NSLog ships: CYLRefreshDropBoxHeader.swift:140-150 in the animator tick when finished==true. Rate is inferred: on the main thread finishRefresh should reach onStatus(.finishing) and stop animators synchronously, so these logs are expected mainly when endRefreshing is called off-main (async hop Component.swift:725-730). Also draw() NSLog when height<=0: BezierCircle:255-257, BezierRadar:213-215, Delivery:182-184, DropBox:236-238.
D9 AutoFooter.swift:179 returns before .began -> resetTriggerTimes (:205-206) when state != idle / header refreshing / !canTrigger, so a drag starting during a load does not reset the count (edge; may be inherited upstream - guess).
D10 minor: StyleFactory.swift:221-224 tests the raw riveFile string as a path, so an unreadable bundled/relative asset is reported "file not found".
Minor/gotcha: Component init?(coder:) leaves refreshEnabled=false, triggerRate=0, prepare not called (:147-149) so nib controls are inert-ish (comment says as before). endRefreshing(success:) when not refreshing sets .idle, clearing noMoreData (:732-735). DrivenLayout.forwardSecondaryBlocks (:239-246) overwrites components' secondaryOpened/ClosedBlock when header/footer/blocks are set; with a header present, footer second floor is ignored (:165-169, :190-199). CYLRefreshCheckState macro (Const.h:234-240) is leftover given ObjC cannot subclass. Header second floor arming (:671-680) does not check isRefreshEnabled/canTrigger/triggerMode. RiveOptions.bool (guess): NSNumber 1 also bridges to Bool true.
(Earlier "GUESS/VERIFY" entries above are superseded by this list; "cyl_header" in .h docs is correct: UIScrollView+CYLRefresh.h:30.)

## Cross-platform differences (FINAL)
- bezierCircle footer: iOS = classic back footer (StyleFactory.swift:100); Android wraps CYLRefreshBezierCircleHeader in CYLRefreshDrawnFooter (CYLRefreshStyle.kt newFooter). Both docs describe their own behavior.
- Same nine style keys on both. iOS adds ObjC CYLRefreshStyleFactory with onUnknownStyle/onFallback.
- API provenance: MJRefresh core; flutter_easy_refresh options (second floor, paging, triggerWhenReach, maxOverOffset); CYLRefreshLayout (SmartRefreshLayout-style) setters (autoRefresh, finishRefresh delayed, dragRate, scroll boundary decider, default creators).
- DrivenLayout mirrors Android; ObjC release selector is releaseDrivenPull.
- Second-floor veto: iOS secondaryShouldOpenBlock (header only); Android OnTwoLevelListener.onTwoLevel (TwoLevelHeader.kt, grep only).
- IconView animationSpeed ignored by PAG on iOS only.

## Architecture summary
CYLRefreshComponent (KVO of contentOffset/Size/Inset/pan.state; state setter; phases; options) -> Header / Footer(-> AutoFooter, BackFooter) / Trailer. Header -> CupertinoHeader, DrawnHeader (-> BezierCircle, BezierRadar, Delivery, DropBox, Fly, GameHeader -> BattleCity, HitBlock). DrawnFooter(BackStateFooter) hosts a DrawnHeader in driven mode. DrivenLayout feeds header/footer from outside. Paging, Config, IconView, StyleFactory/RiveOptions are helpers. Swift since 2026-11-19/20; .h files keep forward declarations/enums; variadics in .m.

## Coverage (52 listed files; paths relative to CYLTableViewPlaceHolder/CYLRefresh/)
All read in full through sequential line-numbered chunks; chunk boundaries checked contiguous. One cut occurred in the first chunk (AutoFooter.swift middle), re-read with slice lines 280-322. Line counts exclude the trailing-newline element.
| file | total lines | lines read |
|---|---|---|
| Base/CYLRefreshAutoFooter.h | 36 | 36 |
| Base/CYLRefreshAutoFooter.swift | 349 | 349 |
| Base/CYLRefreshBackFooter.h | 36 | 36 |
| Base/CYLRefreshBackFooter.swift | 706 | 706 |
| Base/CYLRefreshComponent+CYLPhaseList.h | 43 | 43 |
| Base/CYLRefreshComponent.h | 208 | 208 |
| Base/CYLRefreshComponent.swift | 1859 | 1859 |
| Base/CYLRefreshComponentSupport.m | 34 | 34 |
| Base/CYLRefreshDrivenLayout.swift | 247 | 247 |
| Base/CYLRefreshFooter.h | 39 | 39 |
| Base/CYLRefreshFooter.swift | 264 | 264 |
| Base/CYLRefreshHeader.h | 40 | 40 |
| Base/CYLRefreshHeader.swift | 994 | 994 |
| Base/CYLRefreshIconView.h | 111 | 111 |
| Base/CYLRefreshIconView.swift | 436 | 436 |
| Base/CYLRefreshPaging.h | 45 | 45 |
| Base/CYLRefreshPaging.swift | 230 | 230 |
| Base/CYLRefreshRiveOptions.swift | 265 | 265 |
| Base/CYLRefreshStyleFactory.swift | 246 | 246 |
| Base/CYLRefreshTrailer.h | 37 | 37 |
| Base/CYLRefreshTrailer.swift | 389 | 389 |
| CYLRefresh.h | 43 | 43 |
| CYLRefreshConfig.h | 28 | 28 |
| CYLRefreshConfig.swift | 99 | 99 |
| CYLRefreshConst.h | 285 | 285 |
| CYLRefreshConst.m | 44 | 44 |
| Custom/Cupertino/CYLRefreshCupertinoFooter.h | 33 | 33 |
| Custom/Cupertino/CYLRefreshCupertinoFooter.swift | 64 | 64 |
| Custom/Cupertino/CYLRefreshCupertinoHeader.h | 34 | 34 |
| Custom/Cupertino/CYLRefreshCupertinoHeader.swift | 88 | 88 |
| Custom/Drawn/CYLRefreshBezierCircleHeader.h | 25 | 25 |
| Custom/Drawn/CYLRefreshBezierCircleHeader.swift | 409 | 409 |
| Custom/Drawn/CYLRefreshBezierRadarHeader.h | 25 | 25 |
| Custom/Drawn/CYLRefreshBezierRadarHeader.swift | 305 | 305 |
| Custom/Drawn/CYLRefreshDeliveryHeader.h | 26 | 26 |
| Custom/Drawn/CYLRefreshDeliveryHeader.swift | 228 | 228 |
| Custom/Drawn/CYLRefreshDrawnFooter.h | 44 | 44 |
| Custom/Drawn/CYLRefreshDrawnFooter.swift | 415 | 415 |
| Custom/Drawn/CYLRefreshDrawnHeader+CYLStatusList.h | 42 | 42 |
| Custom/Drawn/CYLRefreshDrawnHeader.h | 36 | 36 |
| Custom/Drawn/CYLRefreshDrawnHeader.swift | 405 | 405 |
| Custom/Drawn/CYLRefreshDrawnHeaderSupport.m | 31 | 31 |
| Custom/Drawn/CYLRefreshDropBoxHeader.h | 25 | 25 |
| Custom/Drawn/CYLRefreshDropBoxHeader.swift | 364 | 364 |
| Custom/Drawn/CYLRefreshFlyHeader.h | 27 | 27 |
| Custom/Drawn/CYLRefreshFlyHeader.swift | 250 | 250 |
| Custom/Drawn/CYLRefreshGameBattleCityHeader.h | 26 | 26 |
| Custom/Drawn/CYLRefreshGameBattleCityHeader.swift | 270 | 270 |
| Custom/Drawn/CYLRefreshGameHeader.h | 26 | 26 |
| Custom/Drawn/CYLRefreshGameHeader.swift | 192 | 192 |
| Custom/Drawn/CYLRefreshGameHitBlockHeader.h | 26 | 26 |
| Custom/Drawn/CYLRefreshGameHitBlockHeader.swift | 227 | 227 |
| TOTAL | 10756 | 10756 |
Not fully read: none of the listed files.
Outside the list (partial only, used to check findings): Custom/Drawn/Support/CYLRefreshValueAnimator.swift (80 lines from line 272 + grep hits); flutter CYLRefreshPlatformView.kt (20 lines from 92); android CYLRefreshStyle.kt (lines 1-75 slice); grep hits in UIScrollView+CYLRefresh.h, TwoLevelHeader.kt, Tests.

## Late additions
[FIXED since 1ab14227, checked in source: Component.swift:109 stored default is 1 and prepare() no longer gets overwritten; test testAHeaderKeepsTheTriggerRateItSetsWhilePreparing; not run] D11 Style triggerRate silently reset to 1: Component.init calls prepare() (Component.swift:132) and afterwards writes storedTriggerRate = 1 (:138). DrawnHeader.prepare (DrawnHeader.swift:61-68) calls setUpComponent(), so DeliveryHeader.swift:91 triggerRate = 0.7 and FlyHeader.swift:75 triggerRate = 0.5 are overwritten (also for DrawnFooter-hosted Delivery). Grep of CYLRefresh/ shows these are the only prepare-time writes to triggerRate/durations/isRefreshEnabled; grep of Tests shows no assertion of 0.7/0.5.
D7 addendum: StyleFactory.swift:16-17 (same nine values as Android's CYLRefreshStyle) contradicts :8-11.
D12 (doc) Paging.swift:21 says the scroll view's placeholder shows when isEmpty; the class only exposes the property (:85-88), no placeholder call (it may rely on the app's reload plus the library's reload hook; not verified).
Parity gap (not a defect): iOS bezierCircle footer falls back to classic citing no subclass (StyleFactory.swift:20-22), but DrawnFooter.init(style:) (DrawnFooter.swift:47-51) could wrap it as Android does.
Resolved: IconAnimating adopters (AutoAnimationFooter, BackAnimationFooter, AnimationHeader :35/:43) declare iconView/usesIconView themselves.

## Update at 2ee30e88 (2026-12-16; diff since 1ab14227, read as diffs, not full files)
- CYLRefreshAutoFooter.swift (+22/-1): alignPageAfterLoading no longer gives up while the scroll view is dragging or decelerating; it calls alignPageAfterScrollingStops, which re-checks every 0.1 s and aligns (animated with slowAnimationDuration) once scrolling has stopped, unless a new load started, the footer is hidden, paging is off or the view left the window (MJRefresh#1610; test testPagingAutoFooterLoadEndingWhileDeceleratingAlignsAfterTheStop). Lead (unverified): the recheck loop has no upper bound while the view stays in the window and keeps moving.
- CYLRefreshBackFooter.swift (+8/-1): see FIXED note on loadsAfterNoMoreData; the pull is measured against restingOffsetY + footer height * triggerRate and only while isDragging.
- CYLRefreshComponent.swift (+1/-2): storedTriggerRate default 1 (Component.swift:109). The setter still maps non-finite or <= 0 to 1 (:623). Headers that set their own rate in prepare() keep it (Delivery 0.7, Fly 0.5 in tests).
- CYLRefreshConfig.swift: doc comments rename the category method to cyl_installDefaultRefreshControls (docs only).
- NSBundle+CYLRefresh.swift: language order is now languageCode, CYLPlaceholderLocalization.language, preferred language (:109); Chinese mapping reads script and region (:134-143). Stale: header comment lines 11 and 14 still describe only languageCode.
