# Notes: iOS tests + examples (part 1) — worktree <repository root> (read-only)

> **Unverified reading notes.** Written by AI agents from reading commit `1ab14227`; nothing was built, run or tested. Defect and difference claims are unchecked leads (some are guesses), except the ones `docs/Task-Log.md` lists as checked again in the source (those were not reproduced either). Check the current code before acting on any of them.

## Progress: all 59 files read in full

## Per file / group
### Examples/Example-Scenarios (Swift app on CYLTabBarController; tabs from CYLScenarioExample.bundle/TabBar/tabbar.json)
- AppDelegate: UIScene; window.cyl_setRootViewControllerProvider -> CYLScenarioTabBarController.makeForDemo (rebuild after CYLSetLocalizationLanguage); -localizationCheck bypass.
- TabBarController: 6 registered pages (scenarios, animations, flows, feed, refresh, publish plus-button) via CYLTabBarPageRegistry; plus button a11y id "plusButton" applied in viewDidLayoutSubviews until it exists. CYLPublishViewController: .uploading then .success after 1.5s, Done -> tab 0.
- Language: sets CYLPlaceholderLocalization.language, CYLRefreshConfig.default.languageCode, CYLSetLocalizationLanguage. Languages en zh-Hans zh-Hant ja ko ru uk.
- Localization: CYLScenarioL10n enum (all keys) in CYLScenarioExample.strings; core bundle separate; CYLScenarioExampleResourceURL rejects "/" prefix and "..". SelfCheck over all keys + "xx" fallback; -localizationCheck / -exitAfterLocalizationCheck; label id CYLLocalizationCheckResult.
- TagListScreen: base list on CollectionViewClassifyMenu CYLTagListView (examples-only dependency); ids default "tag-s-i"; bottom inset for floating tab bar + 40pt plus bulge.
- ScenarioList/Detail: CYLPlaceholderScenarioCatalog; ids scenario-<raw>, configuration-<name>; actions retry/contactSupport/openSettings/goShopping/chooseManually/done; componentViews isTapInteractionEnabled; hintLabel.
- Configuration VC: CYLPlaceholderStackView(contentsOf:actions:) or (configuration:actions:) after replacing "exampleTitleKey" (only for json files containing it).
- AnimationList/Detail: bundledAnimationFileNames, path(forBundledAnimation:), CYLTabBarItemAnimatorRegistry; engines json=Lottie(LottieSwift subspec), pag, riv, svga, gif; riv from example bundle needs options legacy=1; loopsByDefault by substring list (comment says same as Harmony/Android). house.riv -> RiveRooms (stateMachine/numberInput/values options; each play = next value; -CYLRiveRoomsPage, -CYLRiveRoomsLoop).
- PlaybackControls: speed 0.25..3 step .25; installAsRefreshIconControls drives CYLRefreshIconAnimating.iconView (animationSpeed, loopsWhilePlaying, replayAnimation).
- Flow list: block API cylPlaceholderViewBlock vs delegate API (makePlaceHolderView, enableScrollWhenPlaceHolderViewShowing, frameForPlaceHolderViewInTableView:) needing cylReloadData and viewDidLayoutSubviews re-layout (bounds zero in viewDidLoad).
- HUD VC: CYLPlaceholderHUD.shared and (containerView:); show/status/progress/success/error/info/image/components/scenario/popActivity/dismiss(withDelay:).
- MissingResource: cylShowsMissingResources + CYLPlaceholderResourceReporter. StatusBar: cylStatusView, cylSetStatusDisplay(.all/.statusBar/.placeholder), cylShowsStatusViewWhenOffline, cylApplyStatusConfiguration(contentsOf:).
- Refresh: CYLRefreshExampleViewController table of methods (MJRefresh port ex01-21, 31/32/40/41/42, 51-57, i18n, 24+ styles, easy pages) via CYLRefreshExampleRunning.method. DIY controls subclass prepare/placeSubviews/state didSet/pullingPercent didSet. SVGA scene header subclasses CYLRefreshDrawnHeader (onScrolling scrubs, onStatus plays). StylesDemo uses CYLRefreshRiveStyle inputs. IconList: image-seq/bundled/filePath/attributes/config JSON (refresh-icons.json)/Gif aliases. i18n page sets CYLRefreshConfig.default.i18nFilename/Bundle/languageCode, resets only when isMovingFromParent (languageCode reset to nil even if user had chosen an app language via language button -> guess: overrides CYLScenarioLanguage choice).
- EasyRefresh demo: Cupertino, secondary floor (secondaryTriggerOffset/secondaryView/closeSecondary), triggerMode onEdge/anywhere, cylBeginRefreshing(startHeader:), CYLRefreshPaging(header:footer:){page,done(items,total,NSNotFound,error)}, scrollMode move/stretch/front/behind.
### Example-SwiftUI: SwiftUIIntrospect @_spi(Advanced) open range; installs CYLRefresh once (header==nil && footer==nil); -reproduce-1628 reinstalls each introspect -> "Lost refresh". UI tests: repro, survive, pull gesture, represented footer teardown x5.
### Example-objc-01 (all Swift despite name): issue 1575 SceneDelegate collection refresh; UI test only checks title Refreshing->Finished (no inset assertion).
### Example-objc-02: launch args -paging -pagingAutoFooter -pagingNoGrowth -noMoreData -sections -slowLoad -localizationCheck. MJRefresh #1523/#1506/#1483, #1430, #1610, PR #1444. ids issue1523Collection, item-N, page-N, section-N, row-s-r, pagingTable, sectionsTable. CYLObjC02Localization duplicates Scenario localization self-check.

## Suspected defects / stale docs (running)
- Examples/Example-objc-01/Sources/CYLViewController.swift:83 declares collectionView(_:layout:preferredSizeForItemAt:) with layout: UICollectionViewFlowLayout; UICollectionViewDelegateFlowLayout's method is sizeForItemAt, so this is never called (dead; items use default size).
- CYLEasyRefreshDemoViewController.swift:125-126 stale/misplaced doc line (paging comment sits above scrollModes).
- CYLRefreshStylesDemoViewController.swift:147-149 Rive doc lines sit above svgaScenePath() instead of riveStyle().
- CYLScenarioTabBarController.swift:36 comment lists GIF/Lottie/PAG/Rive, SVGA also shown (minor).
- Example-SwiftUI file headers say ContentView.swift / Color+Extension.swift (stale names, trivial).
- CYLScenarioDetailViewController.swift:100-110 "Clear" during 1.2s retry delay is undone: completion sets rows=12 anyway (minor).
- CYLStatusBarViewController.swift:153-154 mode mapping from file maps .statusBar -> barOnly (rows 0) never barAndList (may be intended).
- CYLRefreshWebViewController.swift:150-153 leaving i18n page sets CYLRefreshConfig.default.languageCode=nil, discarding the language set by CYLScenarioLanguage.select (CYLScenarioLanguage.swift:63)  ; CYLRefresh/NSBundle+CYLRefresh.swift:105 falls back to NSLocale.preferredLanguages.first when nil -> refresh texts revert to system language while core/example texts keep the chosen one (read, not run).
- Tests/CYLAutomaticPlaceholderTests.swift:683-684 comment "Swift sees only the instance method" is stale/inconsistent: Tests/CYLAndroidParityTests.swift:167,172, Tests/CYLPlaceholderAnimationRegistryTests.swift:182,199 and core CYLPlaceholderView.swift:1376 call class method CYLTabBarItemAnimatorRegistry.registerAnimator from Swift.
- Checked and NOT a defect: HUD "custom" style row only sets colors; core foregroundColor/hudBackgroundColor setters select .custom (CYLPlaceholderHUD.swift:233-256).
- Test-coverage gaps (not defects): CYLIssue1575UITests asserts only titles; testPlaceholderLocalizationsHaveAllMessageKeys (CYLAutomaticPlaceholderTests.swift:990-993) checks only 10 keys.
- Fragile/hardcoded: CYLAutomaticPlaceholderTests.swift:950 expects exactly 62 bundled animations.

## Other examples / tests (rest of list)
- Examples/Example (main demo, Swift port of ObjC): CYLSceneDelegate (@objc name used by Info.plist); CYLExampleViewController uses delegate API cylReloadData + makePlaceHolderView, random CYLXTNetReloader / CYLWeChatStylePlaceHolder (app-built views, UIImage assets no-wifi / WebView_LoadFail_Refresh_Icon). PlaceholderDemo: block API enable/disable via cylPlaceholderViewBlock(nil), styles, messages, FlatDesign item (code and CYLPlaceholderExample.bundle plist, CYLTabBar* legacy keys accepted per tests), badges dot/number/text. WeChat view uses 0.001s long press as touch. Own localization + self-check (third copy of same code).
- AccessibilityHost + UITests (run-accessibility-tests.rb): badge folded into element value "Synced, 3"; badge separate in container; performAccessibilityAudit iOS17+, retry only when audit errors with zero issues. -CYLShow element|group|buttons.
- CYLAndroidParityTests: cylPlaceholderView, stack hintLabel/button/titleLabel/imageView, text component fontSize/color (0 = default), setAnimationFile returns false when missing/no animator, error domain+codes itemAttributes/stackView, CYLPlaceholderItemImages frames, FlyHeader mountainView/flyView/floatView.
- CYLAutomaticPlaceholderTests: invariants: placeholder updates next main turn; legacy and automatic never overlap; cancel before pending update never calls block; restore block may install replacement; placeholder shrinks above keyboard; follows contentOffset; sits below refresh controls in z-order; footer+trailer hidden while empty (header stays), app-hidden footer stays hidden; selection restores live normal values; badge "105"->"99+", number "0" clears, NaN offset ignored; invalid config -> nil+error; remote GIF URL keeps static image; engine tests under CYL_ANIMATION_ENGINE_AVAILABLE; playback policy (hidden stops, stop sticks across reattach, repeatCount 0 loops); 7 languages. Compiled into library module (uses itemFrame, selectionIndicatorView).
- CYLObjectiveCAPISmokeTests.m (only ObjC test): cyl_ names, factories, variadic isInPhases:/inStatus:, HUD constants, config errors with exact messages for non-dictionary input, KVO safety when moving components. Also CYLPlaceholderStatusViewHeight == misspelled CYLPlaceholderStatusViewHight alias.
- Registry tests: GIF/PAG/Rive/Lottie/SVGA self-register; Lottie fallback (last), only accepts Lottie documents; options via URL fragment.
- Backend playback: PAG via KVC (module import broken in libpag-enterprise 4.4.x-4.5.98); PAG has no speed; SVGA async parse, seek/speed/loop; Rive invalid file falls back to static image; long CI timeouts. Fixtures tab_home.pag, tab_list.svga, icons.riv in test bundle.
- Bridge tests: CYLPlaceholderBridge.placeholderView/stackView/actionHandlers/updatePlaceholderView/updateStackView (stack only restartAnimation); CYLPlaceholderHUDBridge.handle(method:arguments:) show, showWithStatus, setStatus, popActivity, dismiss, dismissWithDelay, showProgress (clamped 0..1), showInfo/Success/ErrorWithStatus, showComponents; "asset:" prefix or bare filename resolves to bundled animation; speed<=0 ignored at creation on item dict but invalid in stack component dict.
- objc-02 UI tests: absolute resting layout (first item = navbar.maxY+20); screenshots to CYL_SCREENSHOT_DIR (scripts/ci-build-example.sh); retries for slow CI; localization test lookups % 8 == 0.

## Cross-platform differences / parity notes (from comments in these files; other platforms NOT verified)
- iOS APIs added to match Android: RecyclerView.cylPlaceholderView <-> cylPlaceholderView; CYLPlaceholderStackView hintLabel etc.; CYLPlaceholderComponent.text(title,sizeSp,color) (sp vs pt with Dynamic Type enlargement); setAnimationFile; CYLPlaceholderConfigurationError; CYLRefreshIconView.IMAGES/DURATION <-> CYLPlaceholderItemImages/AnimationDuration; FlyHeader views.
- Flutter/RN iOS halves call CYLPlaceholderBridge/HUDBridge with same method names/keys as Android bridge (CYLPlaceholderBridgeTests header).
- Example parity claims: loopsByDefault list same as Harmony/Android (CYLAnimationListViewController.swift:164-165); playback controls like Android; SVGASceneHeader sceneHeight 130 as Android SVGASceneHeader.kt; SVGA twins of Rive scenes on other platforms; moonlight.pag black backdrop (docs/HarmonyOS.md Q12).
- iOS-only here: SwiftUI example, ObjC smoke test, VoiceOver audit, keyboard avoidance test.

## Coverage
All files read in full via numbered chunked output of every line (21 chunks, no truncation). Line counts exclude trailing newline.
| File | Total lines | Lines read |
|---|---|---|
| Examples/Example-Scenarios/Sources/CYLAnimationListViewController.swift | 256 | 256 |
| Examples/Example-Scenarios/Sources/CYLConfigurationViewController.swift | 126 | 126 |
| Examples/Example-Scenarios/Sources/CYLEasyRefreshDemoViewController.swift | 355 | 355 |
| Examples/Example-Scenarios/Sources/CYLFeedViewController.swift | 132 | 132 |
| Examples/Example-Scenarios/Sources/CYLFlowListViewController.swift | 378 | 378 |
| Examples/Example-Scenarios/Sources/CYLHUDViewController.swift | 312 | 312 |
| Examples/Example-Scenarios/Sources/CYLMissingResourceViewController.swift | 71 | 71 |
| Examples/Example-Scenarios/Sources/CYLPlaybackControlsView.swift | 159 | 159 |
| Examples/Example-Scenarios/Sources/CYLRefreshCollectionViewController.swift | 241 | 241 |
| Examples/Example-Scenarios/Sources/CYLRefreshDIYControls.swift | 241 | 241 |
| Examples/Example-Scenarios/Sources/CYLRefreshExampleViewController.swift | 213 | 213 |
| Examples/Example-Scenarios/Sources/CYLRefreshIconListViewController.swift | 345 | 345 |
| Examples/Example-Scenarios/Sources/CYLRefreshSVGASceneHeader.swift | 78 | 78 |
| Examples/Example-Scenarios/Sources/CYLRefreshStylesDemoViewController.swift | 325 | 325 |
| Examples/Example-Scenarios/Sources/CYLRefreshTableViewController.swift | 411 | 411 |
| Examples/Example-Scenarios/Sources/CYLRefreshWebViewController.swift | 193 | 193 |
| Examples/Example-Scenarios/Sources/CYLRiveRoomsViewController.swift | 170 | 170 |
| Examples/Example-Scenarios/Sources/CYLScenarioAppDelegate.swift | 54 | 54 |
| Examples/Example-Scenarios/Sources/CYLScenarioDetailViewController.swift | 155 | 155 |
| Examples/Example-Scenarios/Sources/CYLScenarioFeedback.swift | 22 | 22 |
| Examples/Example-Scenarios/Sources/CYLScenarioLanguage.swift | 67 | 67 |
| Examples/Example-Scenarios/Sources/CYLScenarioListViewController.swift | 113 | 113 |
| Examples/Example-Scenarios/Sources/CYLScenarioLocalization.swift | 406 | 406 |
| Examples/Example-Scenarios/Sources/CYLScenarioTabBarController.swift | 151 | 151 |
| Examples/Example-Scenarios/Sources/CYLStatusBarViewController.swift | 177 | 177 |
| Examples/Example-Scenarios/Sources/CYLTagListScreen.swift | 233 | 233 |
| Examples/Example-SwiftUI/Sources/CYLContentView.swift | 116 | 116 |
| Examples/Example-SwiftUI/Sources/CYLExampleSwiftUIApp.swift | 17 | 17 |
| Examples/Example-SwiftUI/Sources/CYLSongInfo.swift | 24 | 24 |
| Examples/Example-SwiftUI/Sources/CYLSongViewModel.swift | 69 | 69 |
| Examples/Example-SwiftUI/Sources/Color+CYLExtension.swift | 35 | 35 |
| Examples/Example-SwiftUI/UITests/CYLExampleSwiftUIUITests.swift | 54 | 54 |
| Examples/Example-objc-01/Sources/CYLAppDelegate.swift | 15 | 15 |
| Examples/Example-objc-01/Sources/CYLSceneDelegate.swift | 18 | 18 |
| Examples/Example-objc-01/Sources/CYLViewController.swift | 86 | 86 |
| Examples/Example-objc-01/UITests/CYLIssue1575UITests.swift | 16 | 16 |
| Examples/Example-objc-02/Sources/CYLAppDelegate.swift | 52 | 52 |
| Examples/Example-objc-02/Sources/CYLCollectionViewController.swift | 121 | 121 |
| Examples/Example-objc-02/Sources/CYLObjC02Localization.swift | 144 | 144 |
| Examples/Example-objc-02/Sources/CYLPagingViewController.swift | 106 | 106 |
| Examples/Example-objc-02/Sources/CYLSectionsViewController.swift | 97 | 97 |
| Examples/Example-objc-02/UITests/CYLCollectionAnimationUITests.swift | 174 | 174 |
| Examples/Example-objc-02/UITests/CYLLocalizationUITests.swift | 22 | 22 |
| Examples/Example-objc-02/UITests/CYLPagingUITests.swift | 164 | 164 |
| Examples/Example-objc-02/UITests/CYLSectionsUITests.swift | 113 | 113 |
| Examples/Example/CYLExampleAppDelegate.swift | 52 | 52 |
| Examples/Example/CYLExampleViewController.swift | 124 | 124 |
| Examples/Example/CYLPlaceholderDemoViewController.swift | 343 | 343 |
| Examples/Example/CYLPlaceholderExampleLocalization.swift | 182 | 182 |
| Examples/Example/PlaceHolderView/WeChatStyle/CYLWeChatStylePlaceHolder.swift | 126 | 126 |
| Examples/Example/PlaceHolderView/XTNetReloader/CYLXTNetReloader.swift | 124 | 124 |
| Tests/AccessibilityHost/CYLAccessibilityHostApp.swift | 123 | 123 |
| Tests/CYLAndroidParityTests.swift | 244 | 244 |
| Tests/CYLAutomaticPlaceholderTests.swift | 1329 | 1329 |
| Tests/CYLObjectiveCAPISmokeTests.m | 274 | 274 |
| Tests/CYLPlaceholderAccessibilityUITests.swift | 109 | 109 |
| Tests/CYLPlaceholderAnimationRegistryTests.swift | 203 | 203 |
| Tests/CYLPlaceholderBackendPlaybackTests.swift | 171 | 171 |
| Tests/CYLPlaceholderBridgeTests.swift | 255 | 255 |

Not fully read: none. Files outside the list consulted only in excerpts/grep (not full reads): CYLPlaceholderHUD.swift (60 lines ~210-269), grep hits in CYLPlaceholderView.swift and CYLRefresh languageCode. .strings, JSON configs, scripts not read.

## Addendum
Additional defects / stale docs:
- CYLScenarioDetailViewController.swift:134 doc says support page shows the No Messages scenario; :141-146 builds custom components (ContactSupport json, .help fallback, hint).
- Bridge speed handling differs (pinned by tests, may be intentional): item dict speed 0 ignored (CYLPlaceholderBridgeTests.swift:94-96); live update refused (:109); stack component rejects whole config (:138).
- CYLRefreshExampleViewController.swift:8 says the last section adds GIF/Lottie/PAG/Rive icons; sections exam6/exam7 follow (:95-107) and SVGA is included (:64).
- CYLAnimationListViewController.swift:173 says the page is black; only the placeholder is (:222-224), view stays systemBackground (:193). (Title color white at :212.)
- CYLPlaceholderAnimationRegistryTests.swift:5-7 header omits SVGA (asserted at :113).
- Example-objc-01 CYLViewController.swift:54 leftover NSLog("!!!...").
- Example-objc-02 CYLAppDelegate.swift:5-8 launch-arg doc omits -slowLoad (CYLCollectionViewController.swift:16) and -localizationCheck (:39).
- CYLPagingUITests.swift:154 log label hardcodes page-7 while :102 passes page-6.
- i18n wipe: CYLRefreshWebViewController.swift:150-153 resets unconditionally when isMovingFromParent, so just visiting and leaving wipes the language set at CYLScenarioLanguage.swift:63.
- The registerAnimator comment staleness is inferred from other call sites (not compiled here).
Gotchas:
- CYLAndroidParityTests.swift:161-165 and CYLAutomaticPlaceholderTests.swift:743-751 assume no GIF animator; CYLPlaceholderAnimationRegistryTests.swift:85-95 assumes it is registered (separate test builds needed).
- objc-02 UI tests wait on English literals without passing -AppleLanguages (guess: CI sets the locale).
- CYLLocalizationUITests.swift:20 %8 hardcodes 7 languages.
- Outside-list excerpt also read: en CYLObjC02Example.strings (grep/cat).
