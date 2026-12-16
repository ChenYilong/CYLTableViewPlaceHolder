> Read at commit 2ee30e88 (origin/master), 2026-12-16, mode weekly. UNVERIFIED: nothing was built, run or tested; defect claims are leads. Files re-read in this run are those changed since 1ab14227; areas not changed keep the notes of 1ab14227.

# learn-codebase notes: HarmonyOS part 1 (CrossPlatform/harmonyos-cylplaceholder/cylplaceholder)


History: the 1ab14227 notes below were written from a full read of the cylplaceholder core (40 chunks). In this run the changed files were re-read (see the re-read section); sections for unchanged files are kept as they were. Paths are relative to the area root or to cylplaceholder/ as stated in each section.

## [re-read this run] Changed files of cylplaceholder core (commit 2ee30e88). Old line numbers of these files in older notes are obsolete.
### Index.ets (246 lines; was 240) and package
- oh-package: cyl-table-view-place-holder 0.1.0, main Index.ets, deps cyl-animated-item and cyl-badge (file:). Exports CYLPlaceholderVersion = '0.1.0'; placeholder view/stack/list/status/network/HUD/resource reporter, CYLRefresh models + container (:120-133), drawn styles (:216-222), animation API and cyl-animated-item types. Importing the HAR registers only the GIF animator (CYLPlaceholderItemAnimationEngine.ets:33). Lottie, PAG, Rive playback is the app's job: CYLAnimatedItemLottie.register() (or PAG/Rive equivalent) plus CYLAnimatedItemEnginePlaceholderAnimator.registerForType('<Type>') (ItemAnimationEngine.ets:5-9, :18-23); otherwise the static image shows and debug builds log which package to add.
### CYLPlaceholderViewTypes.ets (373 lines)
- enum CYLPlaceholderStyle (50 icon styles + Count) with parallel CYLPlaceholderStyleNames/StyleValues (three lists kept in sync by hand); CYLPlaceholderMessage (9 + Count, *_text keys); TapHighlightStyle Dim/Shrink/None; BadgeStyle; CYLEdgeInsets, CYLOffset; CYLPlaceholderBadgeAppearance.sharedAppearance singleton (contentInsets documented as not applied; cornerRadius -1 = capsule; must be configured before badges show). Helpers: CYLPlaceholderSnakeCase ("HUD" -> "h_u_d"), IconNameForStyle ("wifi_off"), ImageNameForStyle ("CYLPlaceholderWifiOff"), StyleNamed (any case, tolerates CYLPlaceholder/Style prefixes). About 75 CYLPlaceholderItem* attribute keys with iOS values (CYLTabBar*, Lottie/PAG/Rive/GIF variants).
### CYLPlaceholderScenario.ets (859 lines)
- CYLPlaceholderScenario enum (:27) = 35 scenarios + PageLoadFailed (36; documented Android/HarmonyOS only, iOS TODO); Category (5), Permission (9), ButtonStyle Filled/Outlined/Capsule; CYLPlaceholderActions strings with iOS values (Retry, ContactSupport, OpenSettings, GoShopping, Done, ChooseManually). Constants icon 96, illustration 160, accent '#007AFF' (:160). CYLPlaceholderComponent (:187; private ctor; factories componentWithAttributes, componentWithBundledAnimation, iconComponent, textComponent, hintComponentWithText, buttonComponentWithTitle, separatorComponentWithText, componentWithDictionary :379); animationRepeatCount default 1 (0 for spinners via CYLPlaceholderAnimationLoopsByDefault :182 name substrings Loading/Spinner/Progress), showsImageWhenAnimationEnds, animationFileName, imageBundle. CYLPlaceholderScenarioCatalog (:600): allScenarios, scenarioNamed (null if unknown), nameForScenario, actionNamed, localizedTitleForAction, localizedNameForScenario, animationFileNamesForScenario, backgroundActionForScenario (Retry for TapToReload, TapToReconnect, TitleAboveIllustration, TextOnly), permissionForScenario, scenarioForPermission, categoryForScenario, componentsForScenario, componentsForPageLoadFailed(detail) (:731); tables ICON_FILES, VARIANT_FILES, SCREENSHOTS (:518+); staticComponents (:763).
- Checked in source this run: comment :850 says CYLPlaceholderSuccess.json ends on an empty frame (:212 doc says the Success icon turns showsImageWhenAnimationEnds on). Not re-checked: that the Success main file is still .riv. The HUD variant files CYLRefreshMaterialSpinner.json, GradientSpinner.json, Ring.gif and CYLRefreshIcon.riv are still absent from the library rawfile (ls of rawfile/cylplaceholder/animations shows only CYLRefreshActivity.gif and CYLRefreshDoneCircle.json among CYLRefresh*), while NOTICE.animations still lists them (checked by ls this run).
- New leads (unverified): header :1-2 says "35 scenarios (and PageLoadFailed)" (enum has 36); :175-186 two stacked doc blocks leave CYLPlaceholderComponent without its own doc; Success scenario uses icon name 'check_circle' (:851) which is not a CYLPlaceholderStyle (covered by the images table instead).
### CYLPlaceholderView.ets (1382 lines)
- @Observed CYLPlaceholderViewModel (:138): image/text, selected variants, icon/title colors, title decorations, badge (badgeValue, showBadgeWithStyle), performTap, live animationRepeatCount setter, playback API (playPlaceholderAnimation, stopPlaceholderAnimation, showPlaceholderAnimationLastFrame, setPlaceholderAnimationProgress, setPlaceholderAnimationSpeed, setAnimationFile :574); cyl_attachAnimation (:493) tries per-extension factory first, then CYLPlaceholderAnimationViewModel via the registry, else animationFailed. Initializers initWithStyleMessage, initWithStyleText, initWithImageText, initWithItemAttributes(attrs, imageBundle, onError) (:730), initWithItemContentsOfURL, initWithComponent (:831; sets reportsContentSize true). pathForBundledAnimation(name) = cylplaceholder/animations/<name> (:900). Icon drawn by cyl-animated-item CYLAnimatedItemView (isBare, animationBuilder cylPlaceholderAnimatedItemBuilder :1051); model found by URL fragment key cylPlaceholderView=<n> in a module-level ref-counted map (:949-952); fallback CYLPlaceholderOwnAnimatedItemContent; CYLPlaceholderAnimatedItem.attach/detach/animationURL (:1120). @Component CYLPlaceholderView (:1191) draws Item/Hint/Button/Separator, 120 ms tap highlight, a11y text = label or title + badge text; icon hidden from accessibility (no-hide-descendants) and root carries the text (~1362-1366). Black line-art files (CYLScenarioIsLineIcon :106) recolored #999999 or the app icon color; CYLPlaceholderDefaultIconColor = $r app.color.cyl_placeholder_icon (:134: the hosting module must define it, resource not checked).
- Still present (checked in source this run): detach() calls model.cyl_releaseAnimation() and removeSource unconditionally (:1131-1133) next to the ref-counted registration (:949-952): old defect 1 (a second view on a shared model loses the player) is still plausible, unverified at runtime. Also leads: :1361 .id(accessibilityIdentifier) applied with '' by default (cylPartId falls back to "cyl-placeholder" ~1272); :1312 disabled button still announces role BUTTON; shared model's replay/end handlers overwritten by the last view that appears (:949-952, plausible).
### CYLPlaceholderAnimation.ets (1239 lines) and engine glue
- Engine-agnostic layer: @Observed CYLPlaceholderAnimationContentView (~74) + @Component CYLPlaceholderAnimationContent (:107, attaches in aboutToAppear via getUIContext().getHostContext()); @Observed CYLPlaceholderPlayableContentView (:467; didLoad/didEnd/didFail, pendingCommand 1 play, 2 last frame); interfaces CYLPlaceholderItemAnimator/Player/PlayableView, CYLPlaceholderAnimationPlayer; CYLPlaceholderItemViewAnimator; CYLPlaceholderItemAnimatorRegistry (:690; sharedRegistry(); priority then registration order; bindURL; an animator registered in the shared registry auto-registers its extensions as animated-item types :709, a non-shared registry does not); CYLPlaceholderItemAnimationFactory (:872); CYLPlaceholderAnimationViewModel (:999; initWithFileURL(+Options); size 0..1000 vp, Rive duration 0..60; errors InvalidURL=1 .. InvalidOptions=6; contentMode option silently dropped :1071); @Component CYLPlaceholderAnimationView (:1188); CYLPlaceholderRegisterAnimationFactory (:1205; false for "gif"/empty extension), CYLPlaceholderRegisterAnimatedItemType (:1225). URL = rawfile path, absolute sandbox path or file://; options in the fragment (file.riv#artboard=Main&duration=1); CYLPlaceholderAnimationReadFile (async) / ReadFileSync; CYLPlaceholderAnimationSetDefaultContext (:401, HarmonyOS addition; doc :398-399 says every context passed to a read is remembered, code remembers only in async ReadFile: stale doc, still present).
- CYLPlaceholderItemAnimationEngine.ets (33 lines): registerDefaultAnimators registers GIF only (:18-23), run at import (:33). CYLAnimatedItemEnginePlaceholderAnimator.ets (376 lines): bridges cyl-animated-item engine views to placeholder players; registerForType(type, registry?) (Lottie has fallback priority since it also claims .json); canAnimateFileAtURL needs matching extension + hasView + isSupportedOnDevice; pendingCommand re-run for a re-created engine player (2026-11-25 fix); repeatCount > 1 replays on each onEnded, 0 = loop; cyl_supportsAnimationViewSpeed assumes speed support for every non-Rive type until the player exists (~160); applyColors ignores the dark parameter. CYLPlaceholderAnimation.ets:980 vs :1180: setAnimationColors documented false-when-unsupported, view model always returns true (still present).
### hud/CYLPlaceholderHUD.ets (1061 lines; was 818) and CYLPlaceholderHUDView.ets (296; was 198)
- States Hidden/Loading/Progress/Success/Error/Info/Image/Custom; styles Automatic/Light/Dark/Custom; mask None/Clear/Black/Gradient/Custom; NEW progress style Box | TopBar (header says iOS has no equivalent :71): topBarHeight 3, topBarColor #007AFF, progress 1 fills in 200 ms then fades ~150 ms (endTopBar :677), progress 1 while hidden shows nothing; foregroundColor/hudBackgroundColor switch style to Custom (:392+). Module-level shared HUD/presenter/observers (:160-175; issue E5: no @Track, static getter on @Observed class crashed); entry points CYLPlaceholderSharedHUD() (:169), CYLPlaceholderHUDSetPresenter, show, showWithStatus, showProgress, showProgressStatus, setStatus (:705), showInfo/Success/ErrorWithStatus, showImageStatus, showComponentsActions, showScenarioActions, popActivity, dismiss(+Completion/Delay), displayDurationForString, receiveTouch; static forwarders (:836-910); observer API (:823-832). Defaults: cornerRadius 14, minimumSize 100x100, animationSize 40x40, graceTimeInterval 0, dismiss 0.06 s/char + 0.5 clamped 1.5..5, fade 0.15 s, hapticsEnabled false (:270), successAnimationFileName CYLRefreshDoneCircle.json, loading animation CYLRefreshActivity.gif, successImage default 'info' (:456; still the same as infoImage :474: open question).
- HUDView: @Component CYLPlaceholderHUDTopBarView (:39; hud default shared; Progress with hitTest None; a11y text status or localized loading_text; app-owned instance suppresses the window overlay bar :83), @Component CYLPlaceholderHUDView (:111; @ObjectLink hud; box accessibilityGroup + text status :168-169; Black mask #66000000), CYLPlaceholderHUDOverlayPresenter (:224: ComponentContent in containerView.getOverlayManager(), size from display.getDefaultDisplaySync(), colorMode read once at present time :238, vibrator 30 ms success / 60 ms error); CYLPlaceholderHUDInstallOverlayPresenter runs at module load (:296). Without containerView only a console.warn (:226-234).
- Re-check status of old defects 3-4 (timers): the grace logic was rewritten (progressGraceTimer, cancelTimer(graceTimer) at :543,:546,:569,:590,:779,:938); showComponentsActions/showScenarioActions call showContent (:739,:747 -> :952) and whether showContent cancels a pending grace timer was NOT re-verified; fadeTimer is still shared (:327,:624-:1014). Treat defects 3 and 4 as "code changed, status unknown". Leads kept: dark mode read only when presenting (:238); cylChangeListener single slot (:134); vibrator needs a manifest permission not stated in these files.
### locales/ and refresh/drawn/CYLRefreshRiveView.ets, rawfile notices
- CYLPlaceholderStrings{En,Ja,Ko,Ru,Uk,ZhHans,ZhHant}.ets: generated by scripts/import-resources.js ("do not edit"), Record<string,string>, 112 keys each, none missing vs En (checked by the reader); key groups *_text, action_*_title, scenario_*_name/_title/_hint, 8 permission-denied scenarios, status_network_unavailable, resource_missing ("%s (%s)"), resources_missing ("%1$s +%2$d more"). Ko :85 scenario_page_load_failed_title uses formal register unlike neighbours. CYLPlaceholderBadgeWords.ets (:15) is hand-written, 7 languages, mirrors CYLBadge words at the pinned CYLTabBarController commit.
- CYLRefreshRiveView.ets (59 lines, not a view): registry CYLRefreshRiveRegisterViewBuilder(WrappedBuilder<[CYLRefreshScrollViewModel, string]> | null) (:35), CYLRefreshRiveViewBuilder (:42), cylRefreshRiveHeader (:18), cylRefreshRiveCanDraw (:50; warns via CYLAnimatedItemEngines.warnMissingEngine :56); header :1-3 says the core depends on no animation library but :10 imports cyl-animated-item.
- NOTICE.animations (418 lines): provenance (repo, commit, path, license, sha256) of ~70 bundled animations; modified files CYLPlaceholderEmpty.json (:29), CYLPlaceholderLoading.riv (:96), CYLRefreshIcon.riv (:415); iOS wording at :6-7,:275 (file intentionally byte-identical to iOS); does not mention MJRefresh although LICENSE.MJRefresh (19 lines) ships.
- Tests changed in this run (Animation, Core, HUDStatus) are summarised in notes-harmonyos-2.md "Tests batch 1+2".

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


### CYLPlaceholderStatusView.ets
- Model: delegate, placeholderView, tapHandler, backgroundColor; constants ...Hight and ...Height =44; initWithFrame/ItemAttributes (merged over network defaults)/Configuration (rejects "system:" SF Symbols; image must be in CYLPlaceholderImageNames; colors validated). Component: Row Image+Text, uses plain Image not animations.
### CYLPlaceholderStackView.ets
- StackEntry(view, action, spacingBefore, global unique key to avoid ForEach key reuse, E13). StackViewModel: initWithScenario/Components/Configuration/ContentsOfURL, appendComponent(+View), setHandler, componentViewForAction, performAction; getters placeholderView(entries[0]), imageView, titleLabel, hintLabel, button (Android names). Background tap runs backgroundAction.
- CANDIDATE DEFECT L121-129/L231-237/L68: appendComponent drops a component whose image is missing from its imageBundle; if the only/first component is dropped, entries can be empty and placeholderView (entries[0].view) is undefined; if first dropped, the next keeps its non-zero spacingBefore.

## [chunks 8-9 read]
### CYLPlaceholderList.ets (complete)
- @Observed CYLPlaceholderListController(itemCount fn) = UITableView/UICollectionView stand-in: cyl_placeholderViewBlock[BackToNormalBlock], cyl_reloadData (rebuild=true), reloadData (keep), cyl_placeholderHidden, delegate (makePlaceHolderView, enableScroll..., frameFor... only honored when no block, L179-182), refreshScrollView: hides footer/trailer while placeholder shows, restores only ones it hid. @Component CYLPlaceholderList shows content or placeholder (optionally in spring Scroll, optional absolute frame). normalBlock runs only if a placeholder was showing and list non-empty. content() is destroyed while placeholder shows.
- CANDIDATE DEFECT L183-186 + L237-243 + CYLPlaceholderView.ets:1083-1092: for a single-view placeholder (viewPlaceholder), cyl_reloadData swaps in a new model into the same if-branch; CYLPlaceholderView only attaches its model in aboutToAppear (no @Watch on model), so the new model would not be attached (no animation key/player, no replay handler) and aboutToDisappear would detach the new model instead of the old. placeholderGeneration comment (L90) says 'so the component rebuilds it' but build() never reads it (verify by grep at end). Stack rows are safe due to unique ForEach keys. (ArkUI runtime behavior = inference)

### CYLPlaceholderImages.ets
- literal $rawfile table (56ish icons incl check_circle, status_fail), CYLPlaceholderBundledAnimationFileNames, CYLPlaceholderImageBundle (media base64 or lookup), CYLPlaceholderResolveImage.
### CYLPlaceholderLocalization.ets
- 7 tables in ./locales (generated from Android strings; locale files not in my list). language override; AppStorage key; observers; zh Hant/TW/HK/MO mapping. Lookup order: current table -> fallback -> English -> key. GOTCHA: localizedStringForKeyInLanguage (L88-96) does not strip cyl_placeholder_ prefix. System language change does not notify.

## [chunks 12-13 read]
### CYLPlaceholderNetworkMonitor.ets (complete)
- shared monitor on NetworkKit connection default NetConnection; generation guard; Unknown(-1) counts reachable; bearer priority WiFi>cellular>ethernet>other; constrained always false; expensive = no NOT_METERED cap or cellular; block on status change, observers on status/cost change. applyCapabilities public for tests; beginManualMonitoringForTesting. GOTCHA L93-120: started=true set before try, so if createNetConnection throws, later startMonitoring() is a no-op until stopMonitoring. No initial notify guarantee beyond readDefaultNetwork.
### CYLPlaceholderResourceReporter.ets (complete)
- DEBUG-only (BuildProfile.DEBUG) 'missing resource' aggregation by short name with source refcount; text via localized resource_missing/resources_missing with Java-style format(). Sources held strongly. resolve/removeSource clear. 

### CYLPlaceholderCompatibleLottieSupport.ets (complete): pure helpers for compatible Lottie view: loop value (-1 -> true, N -> N-1 or false), duration, progress, keypath color rewrite into JSON (depth cap 64).
### CYLRiveOptions.ets (complete): option helpers; legacy runtime detection; color '#RRGGBB[AA]' -> 0xAARRGGBB (unsigned here; CYLRiveColorInteger returns signed); next number cycling.
### CYLPlaceholderBinaryPropertyList.ets (complete): bplist00 reader (no 0x70?), 8-byte ints signed, dates ISO, data base64, depth cap 512, UTF-8 decoder fallback.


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




## Final verification checks
- placeholderGeneration: declared (CYLPlaceholderList.ets:91) and incremented (:183); never read (re-checked 2026-12-16).
- rawfile/cylplaceholder/animations still lacks CYLRefreshMaterialSpinner.json, CYLRefreshGradientSpinner.json, CYLRefreshRing.gif, CYLRefreshIcon.riv (re-checked 2026-12-16); NOTICE.animations lists them; iOS/Android ship them in the library, HarmonyOS only under entry/.../rawfile/example/core-animations.

## Suspected defects / stale docs (consolidated; paths relative to cylplaceholder/; static reading only; status after the 2026-12-16 re-read)
Status labels: "checked in source" = grep or ls of this run confirmed the line; "not re-checked" = file unchanged since 1ab14227, claim kept from that static reading; "unknown" = code changed.
Defects
1. [checked in source: detach lines] src/main/ets/CYLPlaceholderView.ets:1131-1133 (detach calls cyl_releaseAnimation and removeSource unconditionally) vs ref-counted registration :949-952 (reader, not grepped); a second view on the same model would lose the player (unverified at runtime).
2. [placeholderGeneration checked in source; rest not re-checked] src/main/ets/CYLPlaceholderList.ets:183-186, :237-243 + CYLPlaceholderView.ets (attach only in aboutToAppear): single-view placeholder model swapped in the same if-branch; new model likely never attached. placeholderGeneration is still only declared (List.ets:91) and incremented (:183) (re-checked by grep this run). Same pattern: hud/CYLPlaceholderHUD.ets showContent (:952) + hud/CYLPlaceholderHUDView.ets. (ArkUI runtime behavior = inference.)
3. hud/CYLPlaceholderHUD.ets grace timer vs showProgressStatus/showComponentsActions/showScenarioActions: code rewritten since 1ab14227 (progressGraceTimer :539-596), status unknown.
4. hud/CYLPlaceholderHUD.ets shared fadeTimer (second show during fade-in loses DidAppear; show during fade-out cancels finish()): shared timer still present (:327), behavior not re-verified.
5. [not re-checked, 1ab14227] src/main/ets/refresh/CYLRefreshPaging.ets:148-156 (unchanged file): superseded request ends the control as failed.
6. [not re-checked, 1ab14227] src/main/ets/CYLPlaceholderStackView.ets:121-129, :231-237, :68 (unchanged file): a component with a missing bundle image is dropped; if none remain entries[0].view access; the next row keeps spacingBefore.
7. [not re-checked, 1ab14227] src/main/ets/CYLPlaceholderStatus.ets:157-170 and :244-253 (unchanged file): disabling cyl_showsStatusViewWhenOffline leaves an offline-opened bar; a reachable notification strips a page-opened bar.
8. [not re-checked, 1ab14227] src/main/ets/refresh/drawn/CYLRefreshDrawnShapes.ets:64-294 (unchanged): BezierCircle has no onRefreshFinished / finish animation (iOS CYLRefreshBezierCircleHeader.swift:128, :261 do).
9. [ls checked in source] CYLPlaceholderScenario.ets VARIANT_FILES (:561-562 at 1ab14227; file rewritten, lines moved): HUD variants name four files the HarmonyOS library does not ship (absent in rawfile/cylplaceholder/animations).
Stale / mismatched docs
10. [not re-checked, 1ab14227] refresh/CYLRefreshConst.ets:288 vs :219-224. 11. [comment line checked in source] CYLPlaceholderScenario.ets:850 says Success .json ends on an empty frame; that the main file is .riv was not re-checked. 12. CYLPlaceholderAnimation.ets:980, :1180 (setAnimationColors signature/doc) and :399 (doc comment) are still present; the always-true return and the remember-only-in-async-ReadFile behaviour were NOT re-checked. 13. CYLPlaceholderView.ets button() ignoring title decorations: not re-checked (file rewritten, lines moved).
New this run: CYLPlaceholderScenario.ets header "35 scenarios" vs 36 enum values; orphan doc blocks (Scenario :175-186); CYLPlaceholderAnimation.ets:709 auto-registration only for the shared registry, so animators on a custom registry show still images; :1071 contentMode dropped; CYLPlaceholderCore.test hard-codes 36 scenarios; CYLPlaceholderAnimation.test writes /tmp files in a "host" test.
Minor / gotchas / questions (from 1ab14227, unchanged files): NetworkMonitor.ets:93-120 started=true before try; Component.ets:258-260, :902-905 panTranslationX never set; Scenario componentWithDictionary lacks the validation Configuration.ets:266-325 applies; Configuration.ets:25-29 no numeric XML entities; Localization.ets:88-96 no prefix stripping. HUD: without containerView the state says presented and nothing appears until dismiss (HUDView.ets:226-234). Inherited from iOS: DrawnShapes.ets:19-29 points[0] for t >= (n-1)/n. DrawnHeader.ets:57 virtual call in base ctor.


## Cross-platform differences (mostly from code comments; only items 8, 9 above and the points[0] quirk were checked against counterparts)
- No ArkUI categories: controller objects stand in for UIViewController/UITableView/UIScrollView.
- Configuration ported from Android Kotlin + mini program JS; Scenario from Android + mini program; locale tables generated from Android strings; StackViewModel has Android-named getters.
- scenarioNamed returns null (iOS -1). Status bar rejects "system:" SF Symbols. Network constrained is always false.
- Core ships only the GIF engine; Lottie/PAG/Rive are app engines; Rive/PAG arm64-v8a only; one Rive runtime covers both iOS APIs; Lottie color override rewrites JSON.
- HarmonyOS additions: playbackSpeed, refresh icon speed/loop, SetDefaultContext.
- Refresh: pinnedView strong (iOS weak); horizontal drag not implemented; control does not grow to tallest image; detach re-enables touches (Component.ets:1565); sizes in vp; ScrollViewModel emulates UIScrollView from Scroller offset + reveals with estimated content size.
- BezierCircle start condition animatorHeight <= 0 (iOS dragOffset == 0), and no finish animation.


## Coverage (whole HarmonyOS area, this run, mode weekly incremental)
- Listed files: 202. Read in full: 200 (47115 lines by wc -l, equal to lines read as reported by the 14 slice readers; readers using the Read tool see one extra trailing-newline line for some files). Removed since 1ab14227: classifymenu/src/main/ets/core/CYLTagModel.ets and classifymenu/src/main/ets/tagviews/CYLTagView.ets.
- All 200 existing listed files changed since 1ab14227 (git diff name-status). The reading was delegated to 14 sub-readers (one slice each, 1 to 33 files); one reader (slice 10) used the REPL file reader instead of the Read tool; several Read calls were refused by a PreToolUse hook timeout and repeated.
- Changed since 1ab14227 but not in the list and not read: instructions.md (area root), cylanimateditem/README.md, cylanimateditemrive/README.md, cyldeallocblockexecutor/VENDORED.md; also resource files (string.json for ~34 locales, images, color.json, start_window.json) of cyltabbar and entry. Checked with git diff --name-only minus the list: no other .ets/.ts/.mjs/.sh/.js source changed.
- Not re-read this run (unchanged since 1ab14227, their notes are kept in parts 1 and 2): cylplaceholder refresh/*, drawn/* (except CYLRefreshRiveView.ets), CYLPlaceholderConfiguration, Status, StatusView, StackView, List, Images, Localization, NetworkMonitor, ResourceReporter, BinaryPropertyList, CompatibleLottieSupport, CYLRiveOptions, 11 unchanged test files, entry files not in the list (common/EasyRowKey, Playback, RawFile, Routes; pages RefreshIconsPage, RefreshTestPage, TextFilePage), scripts build.sh and import-*.js. Their per-file coverage rows are in the 1ab14227 table kept in notes-harmonyos-2.md (drawn/tests/entry) and below (core).
- Greps/ls this run outside the list (verification only): cylplaceholder/src/main/ets file listing, Index.ets refresh export lines, HUD timer lines, View detach lines, List placeholderGeneration, rawfile animation names.

| File kept from 1ab14227 (relative to cylplaceholder/) | Total | Read then |
|---|---:|---:|
| hvigorfile.ts | 6 | 6 |
| src/main/ets/CYLPlaceholderBinaryPropertyList.ets | 213 | 213 |
| src/main/ets/CYLPlaceholderCompatibleLottieSupport.ets | 167 | 167 |
| src/main/ets/CYLPlaceholderConfiguration.ets | 331 | 331 |
| src/main/ets/CYLPlaceholderImages.ets | 167 | 167 |
| src/main/ets/CYLPlaceholderList.ets | 290 | 290 |
| src/main/ets/CYLPlaceholderLocalization.ets | 144 | 144 |
| src/main/ets/CYLPlaceholderNetworkMonitor.ets | 248 | 248 |
| src/main/ets/CYLPlaceholderResourceReporter.ets | 214 | 214 |
| src/main/ets/CYLPlaceholderStackView.ets | 328 | 328 |
| src/main/ets/CYLPlaceholderStatus.ets | 315 | 315 |
| src/main/ets/CYLPlaceholderStatusView.ets | 244 | 244 |
| src/main/ets/CYLRiveOptions.ets | 87 | 87 |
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

## Addendum (restores chunk 30-31 details; refines defect 9)
- CYLRefreshComponent.ets:1857 header model resetsFooterAfterRefresh defaults false (applied :2261), while CYLRefreshPaging.ets:26 has a same-named flag defaulting true (applied :181). With Paging, the two are independent.
- CYLRefreshComponent.ets:1863-1864 isCollectionViewAnimationBug is kept with no behavior difference. :2160-2168 setRefreshingInsetTop has a reentrancy guard (updatingRefreshInset).
- Defect 9 refined: the library's NOTICE.animations lists the four files, but they are absent from the library rawfile; iOS and Android ship them inside the library, HarmonyOS only under entry/.../example/core-animations. So either the HAR is missing assets relative to iOS/Android or the NOTICE is stale. VARIANT_FILES is read at CYLPlaceholderScenario.ets:653.

