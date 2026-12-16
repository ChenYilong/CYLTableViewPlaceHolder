# learn-codebase notes: HarmonyOS part 1 (CrossPlatform/harmonyos-cylplaceholder/cylplaceholder)

> **Unverified reading notes.** Written by AI agents from reading commit `1ab14227`; nothing was built, run or tested. Defect and difference claims are unchecked leads (some are guesses), except the ones `docs/Task-Log.md` lists as checked again in the source (those were not reproduced either). Check the current code before acting on any of them.

Chunk plan: 40 chunks of ~19K chars built in REPL from the 36 listed files. Coverage section at bottom is final; progress lines mark chunks read.

## [chunks 0-1 read]
### Index.ets (export surface), hvigorfile.ts (stock harTasks)
- Version '0.1.0'. Core depends only on 'cylanimateditem' (CYLTabBarController's CYLAnimatedItemView draws icons), re-exported at Index:200-208. Lottie/PAG/Rive engines are app-side (example entry/src/main/ets/engines); core ships only the GIF engine (CYLPlaceholderItemAnimationEngine registers on import, Index:195-196).
- Groups: localization, view types, images, scenario catalog, PlaceholderView, StackView, Configuration, NetworkMonitor, StatusView, List, Status, ResourceReporter, HUD + HUDView, CYLRefresh (Const/Component/Classics/IconView/Image/Paging/Bundle/View), animation SPI, Rive option helpers, drawn refresh styles (Index:210-233; several drawn files belong to another part).
- Renames: cylPlaceholderAnimatedItemBuilder as CYLPlaceholderAnimatedItemBuilder.
### CYLPlaceholderViewTypes.ets
- enum CYLPlaceholderStyle (iOS order, Count sentinel) + parallel CYLPlaceholderStyleNames and CYLPlaceholderStyleValues (3 parallel lists to keep in sync); Message enum + MESSAGE_KEYS; TapHighlight(Dim/Shrink/None); BadgeStyle; CYLEdgeInsets, CYLOffset; CYLPlaceholderBadgeAppearance.sharedAppearance (mutable singleton).
- IconNameForStyle->snake ("wifi_off"), ImageNameForStyle->"CYLPlaceholderWifiOff", StyleNamed tolerant lookup.
- Item attribute keys (L300-372): values deliberately equal iOS, many are 'CYLTabBar*' strings, some 'CYLPlaceholderItem*'.
### CYLPlaceholderConfiguration.ets (part 1)
- JSON or plist config reader, ported from android CYLPlaceholderConfiguration.kt + miniprogram cyl_configuration.js. Own mini XML PlistReader (decodeEntities handles only 5 named entities, no numeric &#..; / CDATA, L25-29). readFile accepts sandbox path or file://. parsePropertyList refuses text starting 'bplist'. parseData only takes binary route for .plist names (L187).

## [chunks 2-3 read]
### CYLPlaceholderConfiguration.ets (rest)
- configuredText(map, literalName, keyName): key wins (strips cyl_placeholder_ prefix, looks up core string, '\u0000' sentinel), else literal, else raw key. applyComponentFields: interactionEnabled, highlightStyle dim|shrink|none, repeatCount (0..10000|"loop"|"once"), spacingBefore>=0, accessibilityIdentifier; "action" applied only when map has no "type" (L320) via ScenarioCatalog.actionNamed. Mutates component before later fields validate (partial apply on failure).
### CYLPlaceholderStatus.ets
- CYLPlaceholderStatusDisplay bitmask None0/StatusBar1/Placeholder2/All3, default Placeholder. @Observed CYLPlaceholderStatusController (cyl_statusView, cyl_placeholderScrollView=CYLPlaceholderListController, cyl_statusDisplay, cyl_showsStatusViewWhenOffline, cyl_showsMissingResources, cyl_applyStatusConfiguration[WithContentsOfURL]); @Component CYLPlaceholderStatusPage(bar on top). Sets list.cyl_placeholderHidden from Placeholder bit (L236). Network text wins over missing-resource text.
- GOTCHA/candidate defect L157-170: setting cyl_showsStatusViewWhenOffline=false only removes observer; a bar opened because offline stays visible (no re-evaluation, no applyMissingResources).
- GOTCHA L244-253: any network notification while reachable (including the immediate one at enable, L166) strips the StatusBar bit even if the page itself had opened the bar.
- GOTCHA: observers on shared monitor/reporter are only removed by setting flags false; no dispose/disappear hook (L114-118, L163-168).

## [chunks 4-5 read] CYLPlaceholderView.ets L1-1135
- @Observed CYLPlaceholderViewModel = iOS view state; @Component CYLPlaceholderView draws it; icon = cylanimateditem CYLAnimatedItemView. Model found from the global animation builder via URL fragment key 'cylPlaceholderView=N' (cyl_animatedItemURL L354-365; ref-counted maps L834-870).
- cyl_attachAnimation: extension factory first, then CYLPlaceholderAnimationViewModel (animator registry); image stays until ready/forever on fail; missing file reported to ResourceReporter. Playback command memory 0 rest/1 play/2 last/3 seek (L244, L499-511). setAnimationFile rolls back on failure (L461-483). Default animationRepeatCount 1.
- Bundled black line-art set recolored '**.Color' #999999 in initWithComponent (L740-744).
- initWithStyle*/Image/ItemAttributes/ItemContentsOfURL/Component; badgeValue ""->Dot, digits->Number, else Text.
- CYLPlaceholderAnimatedItem.attach/detach for apps' own CYLAnimatedItemView; cylPlaceholderAnimatedItemBuilder falls back to own model.
- CANDIDATE DEFECT L1018-1022 vs L850-859: registration is ref-counted, but detach() calls model.cyl_releaseAnimation() (and removeSource) unconditionally, so detaching one of two views sharing a model drops the player for the remaining one. (static reading, unverified at runtime)
- NOTE L486-497: cyl_releaseAnimation does not reset animationEndedShowsImage (check effect in icon builder).
- NOTE L962-995: OwnAnimatedItemContent builds model only in aboutToAppear; a later context.url change is not watched (guess re effect).

## [chunks 6-7 read]
### CYLPlaceholderView.ets (rest, to L1289)
- icon(): CYLAnimatedItemView isBare, tint = color overlay with BlendMode.SRC_IN shown when tintsIcon and (animation not visible+ready, or animationEndedShowsImage) (L1144-1151). Part ids "<accessibilityIdentifier|cyl-placeholder>-icon/-title" used by scripts/harmonyos-center-check.py. build(): Hint/Button/Separator/Item; button uses accent color only (ignores titleColor/background keys; Title* decoration comment at model L171 says "used by buttons and raw items" but button() L1204-1221 does not read titleBackgroundColor/Border*/MinimumWidth) -> stale comment/defect. contentMargin applied as padding; tap highlight via onTouch.
### CYLPlaceholderStatusView.ets
- Model: delegate, placeholderView, tapHandler, backgroundColor; constants ...Hight and ...Height =44; initWithFrame/ItemAttributes (merged over network defaults)/Configuration (rejects "system:" SF Symbols; image must be in CYLPlaceholderImageNames; colors validated). Component: Row Image+Text, uses plain Image not animations.
### CYLPlaceholderStackView.ets
- StackEntry(view, action, spacingBefore, global unique key to avoid ForEach key reuse, E13). StackViewModel: initWithScenario/Components/Configuration/ContentsOfURL, appendComponent(+View), setHandler, componentViewForAction, performAction; getters placeholderView(entries[0]), imageView, titleLabel, hintLabel, button (Android names). Background tap runs backgroundAction.
- CANDIDATE DEFECT L121-129/L231-237/L68: appendComponent drops a component whose image is missing from its imageBundle; if the only/first component is dropped, entries can be empty and placeholderView (entries[0].view) is undefined; if first dropped, the next keeps its non-zero spacingBefore.

## [chunks 8-9 read]
### CYLPlaceholderList.ets (complete)
- @Observed CYLPlaceholderListController(itemCount fn) = UITableView/UICollectionView stand-in: cyl_placeholderViewBlock[BackToNormalBlock], cyl_reloadData (rebuild=true), reloadData (keep), cyl_placeholderHidden, delegate (makePlaceHolderView, enableScroll..., frameFor... only honored when no block, L179-182), refreshScrollView: hides footer/trailer while placeholder shows, restores only ones it hid. @Component CYLPlaceholderList shows content or placeholder (optionally in spring Scroll, optional absolute frame). normalBlock runs only if a placeholder was showing and list non-empty. content() is destroyed while placeholder shows.
- CANDIDATE DEFECT L183-186 + L237-243 + CYLPlaceholderView.ets:1083-1092: for a single-view placeholder (viewPlaceholder), cyl_reloadData swaps in a new model into the same if-branch; CYLPlaceholderView only attaches its model in aboutToAppear (no @Watch on model), so the new model would not be attached (no animation key/player, no replay handler) and aboutToDisappear would detach the new model instead of the old. placeholderGeneration comment (L90) says 'so the component rebuilds it' but build() never reads it (verify by grep at end). Stack rows are safe due to unique ForEach keys. (ArkUI runtime behavior = inference)
### CYLPlaceholderScenario.ets (L1-511)
- 35 scenarios (parallel ALL_SCENARIOS/SCENARIO_NAMES arrays), Category, Permission, ButtonStyle, Action = string with iOS values (CYLPlaceholderActions), constants icon 96 / illustration 160 / accent #007AFF. ComponentKind Item/Hint/Button/Separator; CYLPlaceholderComponent factories incl componentWithDictionary; spinners loop by filename substring (L173-176).
- GOTCHA L446-451: componentWithDictionary does not validate spacingBefore/repeatCount/interactionEnabled types (negative spacing and junk silently accepted/ignored) unlike applyComponentFields used for overrides (Configuration L266-325). titleKey is looked up raw (L393) whereas status-bar textKey goes through snake/prefix-stripping configuredText.
- L238-258 attributes getter only carries title/image/color/font/animation/a11y id; componentWithAttributes likewise ignores selected/decoration keys.

## [chunks 10-11 read]
### CYLPlaceholderScenario.ets (complete)
- Tables ICON_FILES (main animation per scenario) + VARIANT_FILES (L509-563), README screenshot numbers, BACKGROUND_RETRY (TapToReload, TapToReconnect, TitleAboveIllustration, TextOnly). Catalog: allScenarios/name/scenarioNamed(null if unknown; iOS -1)/actionNamed(unknown passthrough)/titles/permission/category/componentsForScenario (staticComponents + first Item-with-image gets main file).
- STALE COMMENT L824-825: says "CYLPlaceholderSuccess.json ends on an empty frame" but ICON_FILES.Success main file is CYLPlaceholderSuccess.riv (L542); .json is only a variant (L560).
- HUD variants CYLRefreshMaterialSpinner.json/GradientSpinner.json/Ring.gif/Icon.riv (L561-562) are not in CYLPlaceholderBundledAnimationFileNames (Images L69-112) -> check rawfile.
- Non-JSON mains: PullHint.pag, NoFavorites.pag, Uploading.gif, Success.riv, Activity.gif: need app engines except GIF.
### CYLPlaceholderImages.ets
- literal $rawfile table (56ish icons incl check_circle, status_fail), CYLPlaceholderBundledAnimationFileNames, CYLPlaceholderImageBundle (media base64 or lookup), CYLPlaceholderResolveImage.
### CYLPlaceholderLocalization.ets
- 7 tables in ./locales (generated from Android strings; locale files not in my list). language override; AppStorage key; observers; zh Hant/TW/HK/MO mapping. Lookup order: current table -> fallback -> English -> key. GOTCHA: localizedStringForKeyInLanguage (L88-96) does not strip cyl_placeholder_ prefix. System language change does not notify.

## [chunks 12-13 read]
### CYLPlaceholderNetworkMonitor.ets (complete)
- shared monitor on NetworkKit connection default NetConnection; generation guard; Unknown(-1) counts reachable; bearer priority WiFi>cellular>ethernet>other; constrained always false; expensive = no NOT_METERED cap or cellular; block on status change, observers on status/cost change. applyCapabilities public for tests; beginManualMonitoringForTesting. GOTCHA L93-120: started=true set before try, so if createNetConnection throws, later startMonitoring() is a no-op until stopMonitoring. No initial notify guarantee beyond readDefaultNetwork.
### CYLPlaceholderResourceReporter.ets (complete)
- DEBUG-only (BuildProfile.DEBUG) 'missing resource' aggregation by short name with source refcount; text via localized resource_missing/resources_missing with Java-style format(). Sources held strongly. resolve/removeSource clear. 
### CYLPlaceholderAnimation.ets (L1-454)
- Priority (Default 0, Fallback -1000), Rive option names carried in URL fragment, error domain/codes 1..6, @Observed CYLPlaceholderAnimationContentView (WrappedBuilder, cyl_attach/detach) drawn by CYLPlaceholderAnimationContent; Player/ViewFactory/Animator interfaces; BasePlayer holds view via WeakRef; URL helpers (file/ext/options/URLWithOptions/sandbox); FileExists/ReadFileSync/ReadFile async; default context set by app (SetDefaultContext) or remembered from ReadFile (L413; the doc L398-399 says every context passed to a read is remembered, but only async ReadFile does, and only if none set; FileExists/ReadFileSync don't remember) -> STALE DOC.

## [chunks 14-15 read] CYLPlaceholderAnimation.ets (complete)
- @Observed CYLPlaceholderPlayableContentView: ready/failed, pendingCommand, repeatCount, playbackSpeed, didLoad/didEnd/didFail; subclasses = engines. CYLPlaceholderItemViewAnimator (extension match + viewProvider; player forwards cyl_*; supportsProgress always false for these). Registry (shared; priority sort stable; bindURL; attribute keys; registering in shared also registers cylanimateditem types L706-711). ItemAnimationFactory sets cyl_animatorIdentifier/cyl_player. CYLPlaceholderAnimationPlayer interface; CYLPlaceholderAnimationViewModel (size 0..1000, riv duration 0..60, errors BackendUnavailable for known ext vs UnsupportedFormat; backend derived from identifier name). Extension factories (gif refused). RegisterAnimatedItemType via cylAnimatedItemTypeOf.
- DOC MISMATCH L979-980 vs L1180-1183: setAnimationColors documented 'false when unsupported' but ViewModel always returns true.
- NOTE: playable-view players cannot seek (supportsProgress false, L557-600), so setPlaceholderAnimationProgress returns false for engines using CYLPlaceholderItemViewAnimator once player exists but true before (View.ets L560-567).

## [chunks 15-17 read]
### CYLPlaceholderItemAnimationEngine.ets (complete)
- side effect on import: CYLAnimatedItemGIF.register + GIF placeholder animator in shared registry (L33).
### CYLAnimatedItemEnginePlaceholderAnimator.ets (complete)
- bridges cylanimateditem engine views (CYLAnimatedItemEngineViews/State, drivesPlayback=false) to placeholder players. pendingCommand re-run for a re-created engine player (footer GIF fix). repeatCount>1 replays on each onEnded. Lottie priority fallback (claims .json). Supports extensions json/lottie/pag/riv/svga/gif; canAnimate requires view registered + isSupportedOnDevice (Rive/PAG arm64-v8a only). supportsSpeed false for Rive before player exists.
### CYLPlaceholderCompatibleLottieSupport.ets (complete): pure helpers for compatible Lottie view: loop value (-1 -> true, N -> N-1 or false), duration, progress, keypath color rewrite into JSON (depth cap 64).
### CYLRiveOptions.ets (complete): option helpers; legacy runtime detection; color '#RRGGBB[AA]' -> 0xAARRGGBB (unsigned here; CYLRiveColorInteger returns signed); next number cycling.
### CYLPlaceholderBinaryPropertyList.ets (complete): bplist00 reader (no 0x70?), 8-byte ints signed, dates ISO, data base64, depth cap 512, UTF-8 decoder fallback.

## [chunks 18-19 read] hud/CYLPlaceholderHUD.ets (complete)
- @Observed (no @Track; E5 workaround: shared HUD/presenter/observers at module level L139-145). States Hidden/Loading/Progress/Success/Error/Info/Image/Custom; styles; masks; activityCount; grace/min/max dismiss times (0.06s/char+0.5 clamped 1.5..5); presenter + scheduler injectable; view re-render via cylChangeListener because @ObjectLink isn't subscribed in overlay (L231-244). Default loading anim CYLRefreshActivity.gif; success anim CYLRefreshDoneCircle.json (needs Lottie engine).
- DEFECT (static) L438-445 vs L457-472, L506-519, L717-722: with graceTimeInterval>0, a pending grace timer is cancelled only by show/showWithStatus/showTimed/dismiss. showProgressStatus, showComponentsActions, showScenarioActions -> showContent do not cancel graceTimer, so the delayed Loading later replaces them.
- DEFECT (static) L562/L721/L777: fadeTimer shared by fade-in and fade-out; showContent cancels it. A second show within fadeInAnimationDuration drops DidAppear notification (present() doesn't reschedule when already presented L781-784); a show during fade-out cancels finish() so the dismiss completion never runs and no DidDisappear after WillDisappear.
- QUESTION L372: successImage default is 'info' (same as infoImage) although 'check_circle' is bundled (Images L29).

## [chunks 19-21 read]
### hud/CYLPlaceholderHUDView.ets (complete)
- @Component CYLPlaceholderHUDView re-renders via cylTick (model() accessor); presenter uses OverlayManager ComponentContent sized to display px2vp; systemDark read at present time only; installs itself on import (L198). Without containerView: warns, state proceeds (presented=true so it never presents later while stays presented -> GOTCHA: if containerView set after first show, nothing appears until dismissed).
- Related to single-view swap finding: showContent replaces contentView with a NEW model without passing through null (HUD.ets L732-761) and the view keeps 'CYLPlaceholderView({model: contentView})' in same branch (HUDView L62-63), so e.g. Loading->Success likely does not re-run aboutToAppear/attach on the new model (inference).
### refresh/CYLRefreshConst.ets (complete)
- sizes (header 54, footer 44, trailer 60), durations, text keys, enums State(1..5)/ScrollMode(Move,Stretch,Front,Behind)/TriggerMode/Phase/ScrollDirection; pure layout helpers; CYLRefreshConfig (default creators, defaultInitializer, languageCode/i18nFilename/i18nBundle, preferences store 'CYLRefresh' via attachContext else memory); CYLRefreshLocalizedString order custom->builtin->value->English->key; last-updated text. 7 string tables in ./locales (not in my list).
- STALE COMMENT L288: 'also call it after changing CYLPlaceholderLocalization.language' but constructor already subscribes (L219-224) -> would double notify.
### CYLRefreshBundle.ets, CYLRefreshImage.ets (complete): rawfile cylplaceholder/refresh (only Arrows.gif and PullArrow.json mapped as Resources); image type = ResourceStr|PixelMap.
### CYLRefreshPaging.ets (complete)
- header refresh = first page, footer = next; generation guard; ends controls success/fail/noMore.
- CANDIDATE DEFECT L148-156: a superseded (stale generation) request is treated like an error: it calls endRefreshingWithSuccess(false) on its control. With two refresh() calls, the first reply ends the header as failed while the second is in flight; a loadMore during a header refresh makes the header report failure.

## [chunks 22-23 read]
### refresh/CYLRefreshIconView.ets (complete)
- per-state icon (frames / image file / animator view); CYLRefreshIconPlaybackFor policy (Pulling/Refreshing/WillRefresh play; idle pulled scrub or play; else stop); views cached per attributes; speed/loop live; bundled Arrows.gif, PullArrow.json.
### refresh/CYLRefreshView.ets (L1-541)
- ArkUI half; accessor functions by instanceof (state label, arrow, spinner, frames...); CYLRefreshCustomControlView (rebuild via ForEach tick) and CYLRefreshComponentView (tick on model change; draws Rive/drawn/BallPulse/trailer/iconView/classic row). Content must use edgeEffect None.

## [chunks 24-25 read]
### refresh/CYLRefreshView.ets (complete)
- CYLRefreshFooterView = auto footer list item (onVisibleAreaChange -> cyl_visibleRatioDidChange). CYLRefreshContainer: parallel PanGesture, damping 0.5, content translated by revealTop-revealBottom, samples Scroller offset (content size estimated; exact only at end), polls 15x100ms after release; wires sv.animator (animateTo), scrollRequest, cyl_setWindow. Behind mode clip container; second floors. L709 'sv.dataCountProvider = sv.dataCountProvider' self-assignment (check setter side effect in Component).
### refresh/CYLRefreshClassics.ets (L1-438)
- CYLRefreshFrames per-state; StateHeader (titles, last-updated line, success/fail image while Finishing) > NormalHeader (arrow+spinner) / AnimationHeader > GifHeader; CupertinoHeader (h=60).
- Subclasses guard 'this.x === undefined' because base ctor calls hooks before field init.

## [chunks 26-27 read] CYLRefreshClassics.ets (complete)
- AutoState(tap label to load, refreshingTitleHidden) > AutoNormal / AutoAnimation > AutoGif; CupertinoFooter; BackState > BackNormal / BackAnimation > BackGif; StateTrailer (Refreshing uses TrailerPullingText L900) > NormalTrailer. CYLRefreshIconAnimating interface on animation classes. CYLRefreshClassicsConfig export.

## [chunks 28-29 read] refresh/CYLRefreshComponent.ets L1-1279 (no ArkUI dependency, host-testable)
- Base CYLRefreshViewModel (frame, alpha, hidden, change listeners, cyl_setNeedsLayout->placeSubviews+notify); Label/ImageView/ActivityIndicator models.
- CYLRefreshScrollViewModel = UIScrollView stand-in: scroller offset + reveals (revealTop/Bottom/Right); cyl_offsetY=scrollerY-revealTop+revealBottom; insets vs baseInsets -> restTop/Bottom/Right; cyl_header/footer/trailer setters attach/detach; reportScroll/panBegan/panChanged(dragRate)/panEnded->springBack via animator; dispatch recursion capped depth 5 (L816); cyl_installDefaultRefreshControls, cyl_beginRefreshingWithStartHeader, cyl_endRefreshingAfterDelay etc.
- TODO L258-260 & L902-905: panTranslationX never set by container (supportsHorizontalDrag nonfunctional).
- CYLRefreshComponentModel: callbacks order block->handler->targetActions->target->beginCompletion; beginRefreshing (WillRefresh off-window), autoRefresh flag, endRefreshingWithSuccess (finishDuration hold via setTimeout; non-refreshing -> forces Idle, even from NoMoreData), disablesContentWhileRefreshing.

## [chunks 30-31 read] Component.ets L1280-2204
- state setter: updateContentTouches, resets autoRefresh/skipsCallbacks at Idle/NoMoreData, then cyl_stateDidChange. Phase model (cyl_phase/reportPhase; haptic at ReleaseToRefresh), auto-hide, attach by class, cyl_moveToScrollView (language observer add/remove; defaultInitializer once), exclusivity (cyl_holdsBackStartForOtherRefresh), icon layout helpers, chaining, SecondaryFloor class; Header: lastUpdatedTime via CYLRefreshConfig, second floor open/close.
- Note: addObservers pushes languageObserver each attach; removed only when moving to a different scroll view (L1563-1571).

## [chunks 32-33 read] Component.ets L2205-3111
- Header scroll handling (MJRefresh), maxPullDistance, triggerMode, secondary arm; headerEndingAction stores last-updated time even for failed refresh (L2264); optional reset of footer noMore. Footer base (noMore, image view); AutoFooter (visible ratio from footer view; autoTriggerTimes per drag; callbacks run immediately); BackFooter (happen offset, second floor, bottom inset, noMore hold/follow, scrollsContentAfterLoading); Trailer begins.

## [chunks 34-35 read] Component.ets L3112-3220 (DONE), drawn/BallPulse, BallPulseView, DrawnFooters (all DONE), DrawnHeader (DONE, 1-529)
- Trailer: horizontal footer; autoTriggerTimes, refreshGeneration guards. cylAutoFooterItemShown helper.
- BallPulse: auto footer model (60vp, #EEEEEE/#E75946) + pure geometry/scale funcs; View: Circles + 16ms setInterval only while pulsing; listens to scroll view and footer. Headers say "Written, not built".
- DrawnFooters: 5 subclasses overriding newStyle() (Bezier radar, Material from DrawnShapes; Delivery, Phoenix, Taurus from CYLRefreshDrawnVectors, which is not in this list).
- DrawnHeader: HeaderModel + canvas hooks; maps CYLRefresh phase to status (Releasing always before Refreshing; Finishing until retracted); cyl_render frame driver; driven mode. DrawnFooterModel extends BackStateFooter, hosts a driven header. GOTCHA: base constructor calls virtual setUpComponent() (L57) before subclass field initializers run.

## [chunks 36-37 read] DrawnPaths.ets L4-56 (DONE, SVG path constants only), DrawnShapes.ets L1-531
- DrawnShapes: easing helpers, cylFromPoints, shadow helpers; BezierCircle, BezierRadar, Material (start). setUpComponent sets only base props so far.

## [chunks 38-39 read] DrawnShapes.ets L532-1130 (DONE)
- CYLMaterialSpinner (shared trims/rotation), Material (progressSize sets height; scheme used when accent clear), Original (enableAutoRefresh begins refresh mid-drag at full stretch), WaveSwipe (3-phase wave, drop bounce, shadow props). L1087 Math.min(0.1,0.2) constant; L1129-1130 export exists only to keep easeLinear referenced.
- Latent gotcha: setUpComponent runs from the DrawnHeader constructor; none of the shape subclasses assigns its own initialized field there (only base fields), so no visible bug in this file.
- Verified counterparts (partial reads, outside list): cylFromPoints tail returns points[0] for t >= (n-1)/n, same as iOS CYLRefreshValueAnimator.swift (documented as inherited ObjC behavior): BezierCircle/BezierRadar waveHeight jumps back to its initial value late in the rebound before done.



## Final verification checks (read-only grep/ls/partial counterpart reads)
- placeholderGeneration: only declared (CYLPlaceholderList.ets:91) and incremented (:183); never read anywhere under src.
- rawfile/cylplaceholder/animations lacks CYLRefreshMaterialSpinner.json, CYLRefreshGradientSpinner.json, CYLRefreshRing.gif, CYLRefreshIcon.riv (CYLPlaceholderProgress.pag is present). git ls-files shows them in iOS and Android library assets, and for HarmonyOS only under entry/.../rawfile/example/core-animations. NOTICE.animations in the library still lists them.

## Suspected defects / stale docs (consolidated; paths relative to cylplaceholder/; all from static reading, nothing built or run)
Defects
1. src/main/ets/CYLPlaceholderView.ets:1018-1022 vs :850-859: registration ref-counted, but detach() releases the player and source unconditionally; a second view on the same model loses them.
2. src/main/ets/CYLPlaceholderList.ets:183-186, :237-243 + CYLPlaceholderView.ets:1083-1092: single-view placeholder model swapped in the same if-branch; attach is only in aboutToAppear, no @Watch. New model likely never attached, old never detached. (ArkUI behavior is inference; builder's own-model fallback View.ets:937-995 may still show the file but without model commands/colors/repeat.) List.ets:90-91 comment says the generation makes the component rebuild; nothing reads it. Same pattern: hud/CYLPlaceholderHUD.ets:732-761 + hud/CYLPlaceholderHUDView.ets:62-63.
3. src/main/ets/hud/CYLPlaceholderHUD.ets:438-445 vs :457-472, :506-519, :717-722: pending grace timer survives showProgressStatus / showComponentsActions / showScenarioActions; delayed Loading can replace them.
4. src/main/ets/hud/CYLPlaceholderHUD.ets:562, :721, :777-784: shared fadeTimer; second show during fade-in loses DidAppear; show during fade-out cancels finish() (dismiss completion and DidDisappear lost).
5. src/main/ets/refresh/CYLRefreshPaging.ets:148-156: superseded request ends the control as failed.
6. src/main/ets/CYLPlaceholderStackView.ets:121-129, :231-237, :68: component with missing bundle image is dropped; if no entries remain, entries[0].view access; following row keeps spacingBefore.
7. src/main/ets/CYLPlaceholderStatus.ets:157-170: disabling cyl_showsStatusViewWhenOffline leaves an offline-opened bar. :244-253: a reachable notification (including at enable) strips a page-opened bar.
8. src/main/ets/refresh/drawn/CYLRefreshDrawnShapes.ets:64-294: BezierCircle has no onRefreshFinished / finish animation. iOS CYLRefreshBezierCircleHeader.swift:128 (onRefreshFinished: hides ball and ring, starts animatorFinish) and :261 drawFinish exist. Ball/ring likely stay until status returns to Idle. Contradicts header L3-4 ("animator chains are those of the iOS port"). Verified by grep + partial iOS read.
9. src/main/ets/CYLPlaceholderScenario.ets:561-562: HUD variant list names four files the HarmonyOS library does not ship (see check above). Effect depends on the app providing them.
Stale / mismatched docs
10. src/main/ets/refresh/CYLRefreshConst.ets:288 vs :219-224: constructor already follows language changes; following the comment double-notifies.
11. src/main/ets/CYLPlaceholderScenario.ets:824-825 vs :542/:560: comment names Success .json; main file is .riv.
12. src/main/ets/CYLPlaceholderAnimation.ets:979-980 vs :1180-1183: setAnimationColors never returns false in the view model. :398-399 vs :413: only async ReadFile remembers a context, and only if none is set.
13. src/main/ets/CYLPlaceholderView.ets:171 vs :1204-1221: button() ignores title decorations the comment says buttons use.
Minor / gotchas / questions
- NetworkMonitor.ets:93-120 started=true before try. Component.ets:258-260, :902-905 panTranslationX never set (TODO; horizontal drag nonfunctional). refresh/CYLRefreshView.ets:709 self-assignment of a plain field (Component.ets:250) is a no-op.
- Scenario.ets:446-451 componentWithDictionary lacks the validation Configuration.ets:266-325 applies. Configuration.ets:25-29 no numeric XML entities. Localization.ets:88-96 no prefix stripping.
- QUESTION hud/CYLPlaceholderHUD.ets:372 successImage default 'info' though check_circle is bundled. hud: without containerView, state says presented and nothing appears until dismiss (HUD.ets:767-774, HUDView.ets:132-137).
- Inherited from iOS (not port-specific): DrawnShapes.ets:19-29 returns points[0] for t >= (n-1)/n, so BezierCircle/BezierRadar waveHeight jumps back to the initial value late in the rebound (same in CYLRefreshValueAnimator.swift interpolatedValue).
- DrawnHeader.ets:57 setUpComponent runs in base constructor: a subclass assigning its own initialized field there would be overwritten (latent; none in DrawnShapes). DrawnHeader.ets:133-138 start hooks are queued with setTimeout and not cancelled (guess: could run after a same-tick finish).
- Several headers say "Written, not built" (e.g. BallPulse.ets:3, BallPulseView.ets:2).

## Cross-platform differences (mostly from code comments; only items 8, 9 above and the points[0] quirk were checked against counterparts)
- No ArkUI categories: controller objects stand in for UIViewController/UITableView/UIScrollView.
- Configuration ported from Android Kotlin + mini program JS; Scenario from Android + mini program; locale tables generated from Android strings; StackViewModel has Android-named getters.
- scenarioNamed returns null (iOS -1). Status bar rejects "system:" SF Symbols. Network constrained is always false.
- Core ships only the GIF engine; Lottie/PAG/Rive are app engines; Rive/PAG arm64-v8a only; one Rive runtime covers both iOS APIs; Lottie color override rewrites JSON.
- HarmonyOS additions: playbackSpeed, refresh icon speed/loop, SetDefaultContext.
- Refresh: pinnedView strong (iOS weak); horizontal drag not implemented; control does not grow to tallest image; detach re-enables touches (Component.ets:1565); sizes in vp; ScrollViewModel emulates UIScrollView from Scroller offset + reveals with estimated content size.
- BezierCircle start condition animatorHeight <= 0 (iOS dragOffset == 0), and no finish animation.

## Coverage (lines delivered by numbered chunks in full; total checked against awk line count)
| File (relative to cylplaceholder/) | Total | Read |
|---|---:|---:|
| Index.ets | 240 | 240 |
| hvigorfile.ts | 6 | 6 |
| src/main/ets/CYLAnimatedItemEnginePlaceholderAnimator.ets | 376 | 376 |
| src/main/ets/CYLPlaceholderAnimation.ets | 1239 | 1239 |
| src/main/ets/CYLPlaceholderBinaryPropertyList.ets | 213 | 213 |
| src/main/ets/CYLPlaceholderCompatibleLottieSupport.ets | 167 | 167 |
| src/main/ets/CYLPlaceholderConfiguration.ets | 331 | 331 |
| src/main/ets/CYLPlaceholderImages.ets | 167 | 167 |
| src/main/ets/CYLPlaceholderItemAnimationEngine.ets | 33 | 33 |
| src/main/ets/CYLPlaceholderList.ets | 290 | 290 |
| src/main/ets/CYLPlaceholderLocalization.ets | 144 | 144 |
| src/main/ets/CYLPlaceholderNetworkMonitor.ets | 248 | 248 |
| src/main/ets/CYLPlaceholderResourceReporter.ets | 214 | 214 |
| src/main/ets/CYLPlaceholderScenario.ets | 831 | 831 |
| src/main/ets/CYLPlaceholderStackView.ets | 328 | 328 |
| src/main/ets/CYLPlaceholderStatus.ets | 315 | 315 |
| src/main/ets/CYLPlaceholderStatusView.ets | 244 | 244 |
| src/main/ets/CYLPlaceholderView.ets | 1289 | 1289 |
| src/main/ets/CYLPlaceholderViewTypes.ets | 372 | 372 |
| src/main/ets/CYLRiveOptions.ets | 87 | 87 |
| src/main/ets/hud/CYLPlaceholderHUD.ets | 818 | 818 |
| src/main/ets/hud/CYLPlaceholderHUDView.ets | 198 | 198 |
| src/main/ets/refresh/CYLRefreshBundle.ets | 44 | 44 |
| src/main/ets/refresh/CYLRefreshClassics.ets | 948 | 948 |
| src/main/ets/refresh/CYLRefreshComponent.ets | 3220 | 3220 |
| src/main/ets/refresh/CYLRefreshConst.ets | 402 | 402 |
| src/main/ets/refresh/CYLRefreshIconView.ets | 349 | 349 |
| src/main/ets/refresh/CYLRefreshImage.ets | 6 | 6 |
| src/main/ets/refresh/CYLRefreshPaging.ets | 193 | 193 |
| src/main/ets/refresh/CYLRefreshView.ets | 959 | 959 |
| src/main/ets/refresh/drawn/CYLRefreshBallPulse.ets | 97 | 97 |
| src/main/ets/refresh/drawn/CYLRefreshBallPulseView.ets | 140 | 140 |
| src/main/ets/refresh/drawn/CYLRefreshDrawnFooters.ets | 76 | 76 |
| src/main/ets/refresh/drawn/CYLRefreshDrawnHeader.ets | 529 | 529 |
| src/main/ets/refresh/drawn/CYLRefreshDrawnPaths.ets | 56 | 56 |
| src/main/ets/refresh/drawn/CYLRefreshDrawnShapes.ets | 1130 | 1130 |

36 of 36 files, 16299 of 16299 lines. Nothing unread. Outside the list only greps/partial reads were done (iOS BezierCircle and ValueAnimator Swift, HarmonyOS ValueAnimator.ets and DrawnView.ets excerpts); these do not count as full reads.



## Addendum (restores chunk 30-31 details; refines defect 9)
- CYLRefreshComponent.ets:1857 header model resetsFooterAfterRefresh defaults false (applied :2261), while CYLRefreshPaging.ets:26 has a same-named flag defaulting true (applied :181). With Paging, the two are independent.
- CYLRefreshComponent.ets:1863-1864 isCollectionViewAnimationBug is kept with no behavior difference. :2160-2168 setRefreshingInsetTop has a reentrancy guard (updatingRefreshInset).
- Defect 9 refined: the library's NOTICE.animations lists the four files, but they are absent from the library rawfile; iOS and Android ship them inside the library, HarmonyOS only under entry/.../example/core-animations. So either the HAR is missing assets relative to iOS/Android or the NOTICE is stale. VARIANT_FILES is read at CYLPlaceholderScenario.ets:653.

