# Notes: android part 1

> **Unverified reading notes.** Written by AI agents from reading commit `1ab14227`; nothing was built, run or tested. Defect and difference claims are unchecked leads (some are guesses), except the ones `docs/Task-Log.md` lists as checked again in the source (those were not reproduced either). Check the current code before acting on any of them.

## Notes (incremental)
### build + example basics (chunks 0-1)
- android/build.gradle.kts: root plugins apply false; forces CYLDeallocBlockExecutor useVersion("43f94ad") across subprojects (comment: CYLTabBarController's pin 6aef46d9 not built on JitPack).
- example/build.gradle.kts: app com.cyl.refresh.merged.example, minSdk 23, compile/target 35, JVM17; deps :merged, :merged-rive, :classifymenu, io.github.chenyilong:cyltabbar (included build), lottie/libpag/rive/svgaplayer (reflection-discovered by CYLAnimatedItem).
- AnimationsPage.kt: lists assets by extension (json/pag/riv/svga/gif) from CYLPlaceholderStackView.ANIMATION_FOLDER + assets/Animations; CYLAnimatedItemView detail w/ playback controls; RIVE_OPTIONS fragment after '#'. iOS CYLAnimationListViewController/DetailViewController. Doc claim (unverified): Moonlight.pag dark backdrop same on iOS/Harmony/mini program.
- EasyRefreshPage.kt: port of flutter_easy_refresh demos (iOS CYLEasyRefreshDemoViewController.swift); 9 branches by iOS method string; uses secondaryTriggerOffset/secondaryView/closeSecondary, triggerMode, scrollMode, cyl_beginRefreshingWithStartHeader, CYLRefreshPaging(header,footer){page,done(items,total,?,err)}.
- ExamplePages.kt: RowList (NestedScrollView + CYLPlaceholderStackView NoContent), later(delay) main-handler, PlaceholderPage/LoadMorePage/StoreHousePage (CYLRefreshStoreHouseHeader.newWithString).
- ExamplePlusButton.kt: CYLPlusButtonSubclassing Provider, index 3, raised 0.3, page = Uploading->Success(Done) with generation guard (iOS CYLPublishViewController). Doc claim: tab order same as iOS/Harmony.
- FeedPage.kt: Loading/Loaded/Failed; pull alternates fail; footer no-more at 30 (iOS CYLFeedViewController). cyl_placeholderViewBlock + cyl_reloadData on RecyclerView; list wrapped in FrameLayout so placeholder replaces list.
PROGRESS: chunks 0-1 read fully (build.gradle.kts, example build, AnimationsPage, EasyRefreshPage 1-333, ExamplePages, ExamplePlusButton, FeedPage; FlowPages 1-126). next=2


### Example pages (chunks 2-3)
- FlowPages.kt: enum CYLFlow (6 iOS Flows: switch states, keep table header #17, keep section headers #16, refresh controls, scrollable, collection); FlowRows adapter implements CYLTableViewPlaceHolderDelegate (makePlaceHolderView, enableScrollWhenPlaceHolderViewShowing, frameForPlaceHolderViewInTableView returns Rect below headers). Headers overlay list; paddingTop = header height, then cyl_reloadData. iOS CYLFlowDetailViewController/CYLCollectionFlowViewController. FlowsPage class itself is elsewhere (not in my part, or in later file).
- HudLifecyclePage.kt: own CYLPlaceholderHUD(context, frame); first load fails -> RetryButton placeholder; footer to 45; dismiss on detach (iOS CYLHUDLifecycleViewController). Gotcha: pending later() not cancelled on detach so can show HUD on a detached page.
- HudPage.kt: CYLPlaceholderHUD.sharedHUD(frame); API: show, showWithStatus, showProgress, showSuccess/Error/Info/Image, showComponents(components, actions), showScenario, popActivity, dismiss(WithDelay), style, maskType, backgroundLayerColor, loadingAnimationFileName, hapticsEnabled. Delays in seconds. Note shared HUD settings (style etc) persist after leaving page. Delayed popActivity posts not removed on detach.
- IssueExamplePages.kt: repro pages for MJRefresh #1575, #1523/#1506/#1483, #1430 (iOS Example-objc-01/02); uses endRefreshingWithCompletionBlock, BackNormalFooter, PagerSnapHelper paging.
- MainActivity.kt: registers pages ids placeholder->ScenariosPage, animations, flows, refresh, feed with CYLTabBarPageRegistry; config assets/cyl_tabbar_configuration.json; imageResolver for "system:" names.
- MainExamplePages.kt: iOS Examples/Example ports (main screen random XTNetReloader/WeChat placeholders via delegate, Auto page with cyl_placeholderViewBlock(null) to disable, Styles page, messages page; CYLPlaceholderView.fromItemAttributes/fromItemContentsOfURL("asset:..json")). Android item files JSON vs iOS plist. Hardcoded unlocalized contentDescription "Add".
PROGRESS: chunks 0-3 read. next=4


### Refresh example pages (chunks 4-5)
- PlaybackControls.kt: Play all / speed 12 steps 0.25x-3x / loop switch (docs/Example-Animation-Playback.md).
- RefreshCollectionPage.kt: MJCollectionViewController ports; collectionPage(pinHeader, animatedIcons=example32: CYLRefreshAnimationHeader/BackAnimationFooter setIconAnimationFilePath(url,w,h,state)); footer.setAnimationDisabled(), cyl_autoChangeTransparency; horizontalCollectionPage uses CYLRefreshNormalTrailer.trailerWithRefreshingBlock + list.cyl_trailer. Doc: pinHeader is a TODO in MJRefresh too so identical pages.
- RefreshExamplesPage.kt: MJRefresh example list port (iOS CYLRefreshExampleViewController/TableViewController/DIYControls), examples 01-06,11-21,31,32,40-42,51-57,i18n,styles,easy. Public API used: component.refreshingBlock, setTitle(text,state), stateLabel, lastUpdatedTimeLabel, automaticallyRefresh, autoTriggerTimes, refreshingTitleHidden, refreshEnabled, ignoredScrollViewContentInsetBottom (dp float), addPhaseObserver, component.view.view, didScrollWithOffset, cyl_iconView.{animationSpeed,loopsWhilePlaying,replayAnimation}, setImages(frames[,duration],state), setAnimationImages. DIYViews hides component's own subviews via OnPreDrawListener (never removed).
- RefreshI18nPage.kt: CYLRefreshConfig.defaultConfig.languageCode global; header/footer read texts at construction; reset to null on detach. No Android custom strings table (diff vs iOS).
PROGRESS: chunks 0-5 read (RefreshStylesPage lines 1-60 so far). next=6


- RefreshStylesPage.kt: refreshStyles list of method names -> library headers (Delivery, DropBox, Phoenix, Taurus, BezierRadar, BezierCircle, StoreHouse, WaveSwipe, Original, Material, GameHitBlock, GameBattleCity, Fly) + footers (BackNormal, BezierRadar, Material, Delivery, Phoenix, Taurus, DrawnFooter(wrapping drawn header)); Rive via CYLRefreshRiveHeader.create(context, CYLRefreshRiveStyle{stateMachineName,pullInput,pullInputStart/Min/Max/RefreshingValue,loadingNumber/Boolean,release/finish/restartTrigger,idle/pull/trigger/loadingAnimation,drawnTable,triggerOffset,minimumHeight,fitsWidth}) ; SVGA twins via SVGASceneHeader. control.colorPrimary/colorAccent theme. Unknown rive-create failure falls back to NormalHeader. Style theme: primary 0 = default.
- RefreshWebPage.kt: WebView refresh, ends on pageFinished / main-frame error; example40==41.
- SVGASceneHeader.kt: example-side CYLRefreshDrawnHeader subclass (setUpComponent, onScrollingWithOffset, onStatus(old,new CYLRefreshPhase)); Stretch scroll mode, setExpandHeight(130).
- ScenariosPage.kt: Context.t() localisation via CYLPlaceholderLocalization.localizedContext; StackPage base (push/pop view stack, back callback; row/header/bar/page); ScenariosPage open, FlowsPage subclass (so FlowPages' ScenariosPage.flowPage ext). Language popup sets CYLPlaceholderLocalization.language AND CYLRefreshConfig.defaultConfig.languageCode, recreate (note RefreshI18nPage detach resets languageCode to null, clobbering the app-chosen language). configuration() JSON -> CYLPlaceholderStackView.fromConfiguration; exampleTitleKey -> resource name merged_snake_case. bar's back button text "‹" with contentDescription null (a11y).
- StatusBarActivity.kt: CYLPlaceholderStatusView demo via Activity extensions cyl_placeholderScrollView, cyl_statusView, cyl_setStatusDisplay, cyl_showsStatusViewWhenOffline, cyl_applyStatusConfigurationWithContentsOfURL; CYLPlaceholderNetworkMonitor. In applyFile, display StatusBar always maps to BarOnly (not BarAndList); fine.
PROGRESS: chunks 0-7 read (TagMenu lines 1-87 so far). next=8


### TagMenu, tests, library gradle, rive builder (chunks 8-9)
- TagMenu.kt: MenuItem/MenuSection(title non-blank require), MenuMapping implements CYLMenuDataSource/Delegate, tagMenu() builds CYLTagListView (CollectionViewClassifyMenu) in ScrollView over a gradient backdrop sibling plate; Liquid Glass bg, selection none, TAIL fold, long press callout, 3 default rows. GlyphDrawable for emoji icons. tagListOf() = child(1). iOS CYLTagListScreen.
- EasyScrollModeDemoTest / TagMenuMappingTest: Robolectric sdk 34; string key presence in 7 res languages; mapping & list config.
- library/build.gradle.kts: :merged, api(:placeholder), compileOnly material/recyclerview; maven group io.github.chenyilong artifact cyltableviewplaceholder-refresh version -PcylPlaceholderVersion or 0.1.0. NOTE: header comment says kernel/headers are Apache-2.0 third-party code, but published POM declares only "MIT License" (lines ~87-90).
- rive/build.gradle.kts: :merged-rive api(:merged, rive), consumer-rules.pro, failOnNoDiscoveredTests=false ('no unit tests yet'); artifact ...-refresh-rive.
- CYLRefreshRiveBuilder.kt: class found by reflection by name (CYLRefreshRiveSupport.BUILDER_CLASS) implements CYLRefreshRiveBuilding header/footer; style(): path must be readable or first openable asset candidate; copyFrom copies all keys.
PROGRESS: chunks 0-9 read (CYLRefreshRiveHeader 1-478 of 499). next=10


- CYLRefreshRiveHeader.kt (full 1-499): CYLRefreshRiveStyle(fileURL "asset:"|path) + all drive params; pullValue(offsetDp); CYLRiveHeaderView (SimpleComponent+RefreshHeader; touch passthrough; replay on new surface; clip via drawnFraction; collapseHidden 500ms before finish hold ends); CYLRefreshRiveHeader.create returns null if bytes unreadable or setRiveBytes throws; Stretch mode, expandHeight=triggerOffset; finishingDurationWithSuccess=max(finishTimeout,finishDuration) if playsFinish; all rive calls in runCatching (silent). Rive.init once (flag set even if init fails, no retry - minor). Triggered-anim postDelayed not cancelled (guarded only by rivePlaysRefresh; stale post could fire in next cycle - minor, inferred). Port of iOS RiveSwift/CYLRefreshRiveHeader.swift.
- CYLRefreshCategories.kt: iOS category names: cyl_setStateTitle/StateTitleForState (stored in view tag for stateless), cyl_setAnimationImages, cyl_setBundledIconAnimation(asset from placeholder ANIMATION_FOLDER), cyl_noMoreDataImage.
- CYLRefreshClassics.kt (full): cylLocalizedContext via CYLRefreshConfig.languageCode; CYLClassicsHeaderView/FooterView wrap ClassicsHeader/Footer, finishHold hook; classes CYLRefreshStateHeader > NormalHeader/GifHeader > AnimationHeader; CYLRefreshAutoFooter > AutoStateFooter > AutoNormal/AutoGif>AutoAnimation (autoTriggerTimes per drag, reset on touch down via layout.cylTouchDownListeners); CYLRefreshBackFooter (second floor CYLRefreshSecondaryFloor delegates, noMoreDataDisplayDuration) > BackState > BackNormal/BackGif>BackAnimation. setText NoMoreData is no-op for header. leftTriggerTimes decremented on any Refreshing incl. manual beginRefreshing (line ~446 comment says 'loads the footer starts by itself') - minor mismatch.
- CYLRefreshComponent.kt 5,18: multiple imports joined onto single lines (verified in file; style/merge artifact). KDoc for class (line ~22-28) is orphaned above whenIdle's KDoc (line 33), so class CYLRefreshComponent (43) has no KDoc.
PROGRESS: chunks 0-11 read (CYLRefreshComponent 1-439 of 1083). next=12


- CYLRefreshComponent.kt (full 1-1083): core iOS-named API over CYLRefreshLayout; attach()/detach(), hooks (didAttachToScrollView, willDetach, didScrollWithOffset, phaseDidChangeFrom, refreshDidFinishWithSuccess, finishingDurationWithSuccess), phaseOf(RefreshState), CYLRefreshBridge (one per layout, in view tag R.id.cyl_refresh_bridge; it is the layout's single OnMultiListener -> app calling setOnMultiListener would break forwarding), triggerMode via ScrollBoundaryDecider (replaces any app decider; null when both Anywhere), snapToPage (#1430). CYLRefreshHeader (lastUpdatedTime in SharedPreferences "CYLRefresh", second floor), CYLRefreshFooter (noMoreData flag, loadsAfterNoMoreData 1500ms). Extensions cyl_header/cyl_footer (null disables pull; old view stays in layout), cyl_autoHideRefresh*, cyl_beginRefreshingWithStartHeader, cyl_totalDataCount.
  DEFECT: attach() (lines ~430-446) re-applies only enabled, triggerRate, maxPullDistance, triggersWhenReached(footer), triggerMode. ignoredScrollViewContentInsetTop (612-615), addsRefreshingInset (621+), ignoredScrollViewContentInsetBottom (771-774) set BEFORE attach are only `refreshLayout?.` calls -> silently lost. setExpandHeight (710) likewise. Example example18 (RefreshExamplesPage.kt:284) sets inset before layout.cyl_footer=footer -> no effect. (code-read, not run)
  DEFECT/gap: CYLRefreshPhase.NoMoreData is never produced: phaseOf has no mapping, no setPhase(NoMoreData) anywhere (grep all android .kt: only lines 190, 521). So noticeNoMoreData() fires no phase observer.
- CYLRefreshConst.kt: iOS constants + enums CYLRefreshState/ScrollMode/TriggerMode/Phase + typealiases. KeyPath constants vestigial; CYLRefreshDidChangeLanguageNotification declared (check if used).
- CYLRefreshCupertino.kt: CYLActivityIndicatorView (12 spokes), Cupertino header/footer (footer is Auto footer), CYLDrawnFooterView mirrors a header flipped scaleY=-1, maps footer->header states, noMoreDataLabel uses srl_footer_nothing (doc comment says CYLRefresh.strings equivalent); CYLRefreshDrawnFooter(style) + BezierRadar/Material/Delivery/Phoenix/Taurus footers. Note noMoreDataLabel uses view context, not cylLocalizedContext -> ignores CYLRefreshConfig.languageCode (code-read).
PROGRESS: chunks 0-13 read (CYLRefreshDrawn 1-157 of 432). next=14


- CYLRefreshDrawn.kt (full): CYLRefreshDrawnHeader (open hooks setUpComponent/onStatus/scrollView(didScroll|attached)/onScrollingWithOffset/onStartAnimationWhen{Realeasing,Refreshing}/onRefreshFinishing/onRefreshFinished) wrapping a RefreshHeader; subclasses Material, BezierCircle, BezierRadar, Delivery, DropBox, Fly (wraps content in scene frame, restores on detach), Game*, Phoenix, Taurus, WaveSwipe, Original(enableAutoRefresh), StoreHouse (lineWidth, reverse flash, fade, initLinesWithString/Array).
  DEFECT: onRefreshFinishing(success): Double is documented as returning seconds the finished state shows, but phaseDidChangeFrom (CYLRefreshDrawn.kt ~158) discards the return value; hold comes only from finishingDurationWithSuccess (classic views, Rive).
- CYLRefreshDriven.kt: CYLRefreshDrivenLayout for Flutter host: drive(offset,dragging,startedAtEdge)/release(), holds no-more-data footer in view, ignores touches, shownPull, indicatorExtent, onBeforeDraw; statics slotHeight/anchorShift/behindShift (also RN?).
- CYLRefreshIconView.kt (full): per-state icon through CYLPlaceholderView; attribute keys CYLPlaceholderItemAnimationFilePath/Images/AnimationDuration/ImageSize; animationSpeed/loopsWhilePlaying/replayAnimation/scrubsWhilePulling; extension cyl_iconView (adds observer+preDraw listener once), cyl_setIconAnimationAttributes, cyl_setIconImages (forces 40x40 dp), cyl_updateIconViewVisible etc.
- CYLRefreshPaging.kt: paging(header,footer,loader(page,done(items,total,totalPage,error))). init OVERWRITES header/footer refreshingBlock. isNoMore by totalPage > total > empty page. `loading` guard returns early without ending the control that triggered (could leave a spinner stuck when non-exclusive/manual overlap - inferred). Also CYLRefreshConfig.languageCode setter also sets CYLPlaceholderLocalization.language (including null) ->
  EXAMPLE DEFECT: RefreshI18nPage.kt:56 detach sets languageCode=null, wiping the language chosen with ScenariosPage's language button (ScenariosPage.kt:216-217).
- CYLRefreshRive.kt (1-214 so far): CYLRefreshRiveOptions parse of 'rive*' creation params (shared contract Flutter/RN/iOS), assetCandidates; CYLRefreshRiveDrawnTable piecewise linear; CYLRefreshRiveBuilding/Support (reflection seam, fallback classic with log).
PROGRESS: chunks 0-15 read (CYLRefreshRive 1-214 of 252). next=16


- CYLRefreshRive.kt (full): CYLRefreshRiveSupport builder lookup by class name; make() falls back to classic + onFallback reason; footer via builder.
- CYLRefreshSecondary.kt: second floor host added to parent FrameLayout or android.R.id.content; close on ACTION_UP with swipe >= 80dp (gotcha: any such swipe inside secondary content, incl. scrolling it, closes). GUESS: released() calls finishRefresh(0,..) whose later layout states (None->Idle) may overwrite the SecondaryOpen phase while isOpen stays true. Component detach while open leaves host in parent (no cleanup in this file).
- CYLRefreshStyle.kt: 9 cross-platform style keys classic..rive; newHeader/newFooter/fromKey (same values iOS/Android; used by Flutter).
  *** DEFECT (code-read + grep): CYLRefreshDrawnFooter (CYLRefreshCupertino.kt:262-279) hosts only style.view; the style *component* is never attached and bridge drives the footer, never style.moved/setPhase. So headers whose logic lives in component hooks do nothing as footers: CYLRefreshRiveHeader (onScrollingWithOffset/onStatus -> pull input, triggers, loading anim) via CYLRefreshRiveBuilder.footer (CYLRefreshRiveBuilder.kt:21), CYLRefreshStyle.Rive.newFooter, and example footers RefreshStylesPage.kt:184-185 (SVGA scene never scrubs/plays; Rive never receives inputs). setUpComponent also never runs. View-based styles (Material etc.) work because CYLDrawnFooterView forwards view callbacks (Rive onFinish hold still works).
- CYLRefreshTrailer.kt (1-361): horizontal trailer driving a RecyclerView itself (translationX), states Idle/Pulling/Refreshing, automaticallyRefresh/autoTriggerTimes, fling trigger; cyl_trailer wraps list in FrameLayout. Note Animator.cancel() fires onAnimationEnd, so detach()/endRefreshing during the 250ms begin animation would run refreshingBlock (end callback) - inferred from Android animator semantics.
- classics/Classics.kt: ArrowDrawable, ClassicsAbstract<T> base (third-party Apache-2.0 translation). setPrimaryColors sets then resets flags to false.
- drawable/PaintDrawables.kt: PaintDrawable, ProgressDrawable (12 bars; stop() removes all listeners). PathsDrawable (1-163): SVG paths scaled to bounds, uses Path.computeBounds (Skia fix).
PROGRESS: chunks 0-17 read (CYLRefreshTrailer full incl 362-400; PathsDrawable 1-163 of 228). next=18


- drawable/path/PathParser.kt: SVG path parser (AOSP-derived); transformScale now just matrix-scales (removed pre-API17 reparse). drawable/view/PathsView.kt: view drawing PathsDrawable; string tag parsed on inflate. PathsDrawable (full): translucent drawing via saveLayerAlpha (issues #1405/#1533/#1535). Gotcha: PathsDrawable.onMeasure calls super.setBounds with the OLD bounds origin, so a new left/top passed to setBounds is ignored when onMeasure succeeds.
- footer/BallPulseFooter.kt: three-ball footer (SimpleComponent+RefreshFooter), srl_ball_* strings. footer/ClassicsFooter.kt: classic footer; static REFRESH_FOOTER_* global overrides > localized; XML attrs; setNoMoreData; Issue #1212 accent colour.
PROGRESS: chunks 0-19 read (BezierCircleHeader 1-265 of 402). next=20


- header/BezierCircleHeader.kt, BezierRadarHeader.kt: FixedBehind canvas animations (third-party); radar supports horizontal drag; srl_radar_* a11y strings. BezierCircle detects use as footer by this==refreshLayout.refreshFooter (in CYLDrawnFooterView case the footer is the wrapper, so its self-flip does not apply; wrapper flips instead).
- header/ClassicsHeader.kt (full): classic header; XML attrs; static REFRESH_HEADER_* overrides; safeDateFormat (#1431,#1603); off-main prefs read (#1591) in prefs "ClassicsHeader" keyed LAST_UPDATE_TIME+context class; inside a FragmentActivity with fragments shows now. Mismatch with CYL layer: displayed time comes from this store, while CYLRefreshHeader.lastUpdatedTime/lastUpdatedTimeKey use prefs "CYLRefresh" -> on a fresh header the label and lastUpdatedTime can disagree (code-read). Also async post of setLastUpdateTime can overwrite a custom lastUpdatedTimeText set right after construction (inferred race).
- header/DeliveryHeader.kt: parcel animation from PathsDrawable.
PROGRESS: chunks 0-21 read fully. next=22


- header/DropBoxHeader.kt: box drop animation; custom drawables via srlDrawable1-3/dhDrawable*; animators created on attach, cancelled on detach.
- header/Falsify.kt: FalsifyHeader/Footer (pull w/o refresh). header/FlyRefreshHeader.kt: extends FalsifyHeader; height 0, trigger = measured height; setUp(scene,flyView); finishRefresh anim; toggles setEnableRefresh false/true itself (would re-enable even if app disabled - inferred).
- header/FunGameBattleCityHeader.kt, FunGameHitBlockHeader.kt: games extending fungame.FunGameView (not in my part); XML attrs srlBallSpeed/srlBlockHorizontalNum (+fgh*).
PROGRESS: chunks 0-23 read. next=24


- header/HeaderAccessibility.kt: internal initRefreshAccessibility/updateRefreshAccessibility for animated headers.
- header/MaterialHeader.kt: SwipeRefresh-like circle (+optional bezier wave); uses material.CircleImageView/MaterialProgressDrawable; fixes PR#1095, #1429, #1600, #1547/#1584/#1589 (null kernel). setScrollableWhenRefreshing stores a flag; no read of mScrollableWhenRefreshing in this file. Gradle comment says it reads Material progress colors when app has Material, but nothing in this file reads Material colors (check).
- header/PhoenixHeader.kt: town/sun scene.
- header/StoreHouseHeader.kt (1-428 so far): word from bars; AniController on layout.postDelayed.
  DEFECT: onMeasure sets mDropHeight = measuredHeight/2, overwriting setDropHeight -> CYLRefreshStoreHouseHeader.initLinesWithString(...,padding)/initLinesWithArray(array,padding) (CYLRefreshDrawn.kt ~370-395) and srlDropHeight attr have no effect once measured. Also CYL wrapper lineWidth reports default 2f px while the view default is dp2px(1).
PROGRESS: chunks 0-25 read (StoreHouseHeader 1-428 of 455). next=26


- StoreHouseHeader.kt rest read. TaurusHeader.kt (1-617 all read): plane/clouds/winds; only thPrimaryColor attr. TwoLevelHeader.kt: upstream second-floor wrapper with OnTwoLevelListener (CYL second floor uses CYLRefreshSecondaryFloor instead); overrides equals to equal its wrapped header. WaterDropHeader.kt: water drop + MaterialProgressDrawable.
  mScrollableWhenRefreshing (MaterialHeader.kt:104,123,132,329) is written but never read.
  STALE comment: library/build.gradle.kts 'MaterialHeader reads Material's progress colors when the app has Material' - grep: no com.google.android.material use in MaterialHeader (only layout/util/Utils.kt AppBarLayout).
PROGRESS: chunks 0-27 read (WaveSwipeHeader 1-59 of 305). next=28


- WaveSwipeHeader.kt (rest read): full-screen WaveView + spinner (header/waveswipe/WaveView, not in my part); bigger spinner at >=600dp; setColorSchemeColorIds fix.
PROGRESS: chunks 0-28 read. ALL FILES READ.

## Suspected defects / stale docs (consolidated; from reading code only, nothing built or run)
Paths relative to android/merged/. K=library/src/main/kotlin/com/cyl/refresh/, E=example/src/main/kotlin/com/cyl/refresh/merged/example/
1. K CYLRefreshCupertino.kt:262-279: CYLRefreshDrawnFooter passes only style.view; the style component is never attached/driven, so component hooks never run. Affects Rive footer (rive/.../CYLRefreshRiveBuilder.kt:21, CYLRefreshStyle.newFooter) and E RefreshStylesPage.kt:184 SVGA footer. View-level styles still animate through CYLDrawnFooterView. (Runtime effect inferred.)
2. K header/StoreHouseHeader.kt:177: onMeasure sets mDropHeight = measuredHeight/2, overriding setDropHeight (:251) and XML attrs (:155,:158). So the padding argument at K CYLRefreshDrawn.kt:384-385 and :403-404 is lost on next measure. Also CYLRefreshDrawn.kt:347 lineWidth reports 2f px but the view default is dp2px(1) (initializer does not call setter).
3. K CYLRefreshComponent.kt:431-441: attach() re-applies only enabled, triggerRate, maxPullDistance, triggersWhenReached/triggerMode. Values set before attach for ignoredScrollViewContentInsetTop (:612), addsRefreshingInset (:621), ignoredScrollViewContentInsetBottom (:771), setExpandHeight (:710) are not re-applied here; E RefreshExamplesPage.kt:284 sets the bottom inset before attaching. Verified: the only didAttachToScrollView overrides (CYLRefreshClassics.kt:437, :578, CYLRefreshDrawn.kt:141) set no insets, and the layout inset setters have no other callers. (setExpandHeight callers are in setUpComponent, which runs after attach, so they are fine.)
4. K CYLRefreshComponent.kt:533-543: phaseOf never yields NoMoreData (used only :190, :521); noticeNoMoreData (:829-831) sends no phase change.
5. K CYLRefreshDrawn.kt:105-109 doc/signature: onRefreshFinishing returns hold seconds, :158 discards the result.
6. E RefreshI18nPage.kt:56 detach sets languageCode=null; K CYLRefreshPaging.kt:158-161 setter also overwrites CYLPlaceholderLocalization.language, wiping the choice made at E ScenariosPage.kt:216-217.
7. K header/FlyRefreshHeader.kt:171-172: misleading comment (ending the animator on detach does not re-enable refresh; only the return animation at :241 does). After a detach during the outbound flight (:133-152) refresh stays disabled until the refresh is finished (onFinish :165-166 -> finishRefresh), not permanently.
8. K header/ClassicsHeader.kt:194-198 uses prefs "ClassicsHeader" for shown time; K CYLRefreshComponent.kt:597-605,:734 uses lastUpdatedTimeKey in other prefs; they can disagree (inferred; async post may overwrite custom text, guess).
9. K header/MaterialHeader.kt:104,123,132,329: mScrollableWhenRefreshing written, never read (grep of all android .kt).
10. library/build.gradle.kts:45 comment: MaterialHeader reads app Material progress colors; no such read in MaterialHeader.kt, and a grep of all android .kt (incl. header/material, otherwise unread) for colorAccent/colorPrimary/colorSecondary/MaterialColors theme reads found none there (likely stale).
11. library/build.gradle.kts:4 says kernel is third-party Apache-2.0; POM :91 declares only MIT.
Minor: CYLRefreshComponent.kt:5,:18 multiple imports per line; class KDoc ~:22-28 sits above whenIdle (:33), class :43 undocumented. CYLRefreshClassics.kt:445-447 leftTriggerTimes decremented for any footer Refreshing incl. manual. CYLRefreshPaging.kt:118 returns without ending the triggering control (stuck spinner: inferred); :90-93 overwrites refreshingBlock. CYLDrawnFooterView noMoreDataLabel ignores languageCode. CYLRefreshSecondary.kt:102 any >=80dp swipe closes. CYLRefreshTrailer.kt:148/:187 cancel() also fires onAnimationEnd (:196) (side effect inferred). drawable/PathsDrawable.kt:106-110 with :98: on a size change where onMeasure succeeds, the new left/top passed to setBounds are dropped (:98 reuses the current bounds origin). E MainExamplePages.kt:292 hardcoded "Add" a11y; E ScenariosPage.kt:125 back button contentDescription null; E HudLifecyclePage.kt later() not cancelled on detach.
Guesses only: released()->finishRefresh later states may overwrite SecondaryOpen phase; FlyRefresh onInitialized layout settings not restored by CYLRefreshFlyHeader.unwrapContent.

## Cross-platform differences
- CYLRefresh API and example pages mirror iOS controllers by name (CYLAnimationList, CYLEasyRefreshDemo, CYLPublish, CYLFeed, flow, HUD, CYLRefresh* view controllers).
- Item config: JSON on Android, plist on iOS. Android i18n page has no custom strings table. iOS alternates push/present; Android pushes only; example40 == 41.
- Non-exclusive refresh demo runs one control at a time on Android (iOS both).
- Android layout is vertical only, so the trailer drives a horizontal RecyclerView itself.
- CYLRefreshStyle keys, Rive creation params and drawn-style table are a shared contract (Flutter/RN/iOS); CYLRefreshDrivenLayout exists for Flutter.
- HarmonyOS parity for icon animationSpeed/loopsWhilePlaying/replayAnimation. StoreHouse mReverseFlash/mFadeAnimation mirror iOS enableReverseFlash/enableFadeAnimation.
- Unverified doc claims (other platforms not read): Moonlight.pag dark backdrop same on iOS/HarmonyOS/mini program; plus-button tab order same on iOS/HarmonyOS.
- Android-only additions: header accessibility live region (header/HeaderAccessibility.kt), crash/hang fixes over the Java copy.


## Coverage
66 of 66 listed files read in full (16956 lines). Nothing partially read. Referenced files outside this list (layout kernel, header/fungame, header/material, header/waterdrop, header/waveswipe, header/storehouse etc.) were NOT read; only searched where cited.

| file | total lines | lines read |
|---|---|---|
| android/build.gradle.kts | 16 | 16 |
| android/merged/example/build.gradle.kts | 66 | 66 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/AnimationsPage.kt | 173 | 173 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/EasyRefreshPage.kt | 333 | 333 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/ExamplePages.kt | 131 | 131 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/ExamplePlusButton.kt | 92 | 92 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/FeedPage.kt | 121 | 121 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/FlowPages.kt | 193 | 193 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/HudLifecyclePage.kt | 112 | 112 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/HudPage.kt | 148 | 148 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/IssueExamplePages.kt | 206 | 206 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/MainActivity.kt | 74 | 74 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/MainExamplePages.kt | 403 | 403 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/PlaybackControls.kt | 70 | 70 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/RefreshCollectionPage.kt | 176 | 176 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/RefreshExamplesPage.kt | 626 | 626 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/RefreshI18nPage.kt | 60 | 60 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/RefreshStylesPage.kt | 251 | 251 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/RefreshWebPage.kt | 78 | 78 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/SVGASceneHeader.kt | 92 | 92 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/ScenariosPage.kt | 370 | 370 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/StatusBarActivity.kt | 170 | 170 |
| android/merged/example/src/main/kotlin/com/cyl/refresh/merged/example/TagMenu.kt | 205 | 205 |
| android/merged/example/src/test/kotlin/com/cyl/refresh/merged/example/EasyScrollModeDemoTest.kt | 94 | 94 |
| android/merged/example/src/test/kotlin/com/cyl/refresh/merged/example/TagMenuMappingTest.kt | 122 | 122 |
| android/merged/library/build.gradle.kts | 111 | 111 |
| android/merged/library/rive/build.gradle.kts | 113 | 113 |
| android/merged/library/rive/src/main/kotlin/com/cyl/refresh/rive/CYLRefreshRiveBuilder.kt | 58 | 58 |
| android/merged/library/rive/src/main/kotlin/com/cyl/refresh/rive/CYLRefreshRiveHeader.kt | 499 | 499 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshCategories.kt | 83 | 83 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshClassics.kt | 768 | 768 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshComponent.kt | 1083 | 1083 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshConst.kt | 317 | 317 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshCupertino.kt | 304 | 304 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshDrawn.kt | 432 | 432 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshDriven.kt | 139 | 139 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshIconView.kt | 349 | 349 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshPaging.kt | 174 | 174 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshRive.kt | 252 | 252 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshSecondary.kt | 148 | 148 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshStyle.kt | 59 | 59 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/CYLRefreshTrailer.kt | 400 | 400 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/classics/Classics.kt | 454 | 454 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/drawable/PaintDrawables.kt | 125 | 125 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/drawable/PathsDrawable.kt | 228 | 228 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/drawable/path/PathParser.kt | 423 | 423 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/drawable/view/PathsView.kt | 62 | 62 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/footer/BallPulseFooter.kt | 170 | 170 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/footer/ClassicsFooter.kt | 230 | 230 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/BezierCircleHeader.kt | 402 | 402 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/BezierRadarHeader.kt | 431 | 431 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/ClassicsHeader.kt | 393 | 393 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/DeliveryHeader.kt | 298 | 298 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/DropBoxHeader.kt | 467 | 467 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/Falsify.kt | 38 | 38 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/FlyRefreshHeader.kt | 250 | 250 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/FunGameBattleCityHeader.kt | 326 | 326 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/FunGameHitBlockHeader.kt | 249 | 249 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/HeaderAccessibility.kt | 34 | 34 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/MaterialHeader.kt | 388 | 388 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/PhoenixHeader.kt | 357 | 357 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/StoreHouseHeader.kt | 455 | 455 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/TaurusHeader.kt | 617 | 617 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/TwoLevelHeader.kt | 388 | 388 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/WaterDropHeader.kt | 195 | 195 |
| android/merged/library/src/main/kotlin/com/cyl/refresh/header/WaveSwipeHeader.kt | 305 | 305 |
