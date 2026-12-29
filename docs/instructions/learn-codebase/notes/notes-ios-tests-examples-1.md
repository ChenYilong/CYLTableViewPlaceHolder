> Read at commit 2ee30e88 (origin/master), 2026-12-16, mode weekly. UNVERIFIED: nothing was built, run or tested; defect claims are leads. Files re-read in this run are those changed since 1ab14227; areas not changed keep the notes of 1ab14227.

# Notes: iOS tests + examples (part 1) — worktree <repository root> (read-only)

## Progress: all 59 files read in full

## Per file / group
### Examples/Example-Scenarios (Swift app on CYLTabBarController; tabs from CYLScenarioExample.bundle/TabBar/tabbar.json)
- AppDelegate: UIScene; window.cyl_setRootViewControllerProvider -> CYLScenarioTabBarController.makeForDemo (rebuild after CYLSetLocalizationLanguage); -localizationCheck bypass.
- TabBarController: [CHANGED since 1ab14227: 5 view controllers, 4 tabs + the plus button page (scenarios, animations, flows, feed, publish); the Refresh page is now an entry of the scenario list, see update below] via CYLTabBarPageRegistry; plus button a11y id "plusButton" applied in viewDidLayoutSubviews until it exists. CYLPublishViewController: .uploading then .success after 1.5s, Done -> tab 0.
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
[CHANGED since 1ab14227: consumed through a local Swift package, no Podfile; see update below] ### Example-SwiftUI: SwiftUIIntrospect @_spi(Advanced) open range; installs CYLRefresh once (header==nil && footer==nil); -reproduce-1628 reinstalls each introspect -> "Lost refresh". UI tests: repro, survive, pull gesture, represented footer teardown x5.
[CHANGED: local Swift package, no Podfile] ### Example-objc-01 (all Swift despite name): issue 1575 SceneDelegate collection refresh; UI test only checks title Refreshing->Finished (no inset assertion).
[CHANGED: local Swift package, no Podfile; load duration 20 s -> 40 s] ### Example-objc-02: launch args -paging -pagingAutoFooter -pagingNoGrowth -noMoreData -sections -slowLoad -localizationCheck. MJRefresh #1523/#1506/#1483, #1430, #1610, PR #1444. ids issue1523Collection, item-N, page-N, section-N, row-s-r, pagingTable, sectionsTable. CYLObjC02Localization duplicates Scenario localization self-check.

## Suspected defects / stale docs (running)
- Examples/Example-objc-01/Sources/CYLViewController.swift:83 declares collectionView(_:layout:preferredSizeForItemAt:) with layout: UICollectionViewFlowLayout; UICollectionViewDelegateFlowLayout's method is sizeForItemAt, so this is never called (dead; items use default size).
- CYLEasyRefreshDemoViewController.swift:125-126 stale/misplaced doc line (paging comment sits above scrollModes).
- CYLRefreshStylesDemoViewController.swift:147-149 Rive doc lines sit above svgaScenePath() instead of riveStyle().
[MOOT: the commented tab line was removed in 2ee30e88] - CYLScenarioTabBarController.swift:36 comment lists GIF/Lottie/PAG/Rive, SVGA also shown (minor).
- Example-SwiftUI file headers say ContentView.swift / Color+Extension.swift (stale names, trivial).
- CYLScenarioDetailViewController.swift:100-110 "Clear" during 1.2s retry delay is undone: completion sets rows=12 anyway (minor).
- CYLStatusBarViewController.swift:153-154 mode mapping from file maps .statusBar -> barOnly (rows 0) never barAndList (may be intended).
[PARTLY MITIGATED since 1ab14227: with languageCode nil the refresh texts now follow CYLPlaceholderLocalization.language (NSBundle+CYLRefresh.swift:109), so they no longer revert to the system language; page file itself not re-read] - CYLRefreshWebViewController.swift:150-153 leaving i18n page sets CYLRefreshConfig.default.languageCode=nil, discarding the language set by CYLScenarioLanguage.select (CYLScenarioLanguage.swift:63)  ; CYLRefresh/NSBundle+CYLRefresh.swift:105 falls back to NSLocale.preferredLanguages.first when nil -> refresh texts revert to system language while core/example texts keep the chosen one (read, not run).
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

## Update at 2ee30e88 (2026-12-16; diffs of changed files, new files in full)
**Example-Scenarios** (Podfile still CocoaPods, iOS 15 platform :1; pins moved to CYLTabBarController ca4caa27 with subspecs 'Core','CYLFlatDesignTabBar' for CYLTabBarController, CYLDeallocBlockExecutor 7c636dde, CollectionViewClassifyMenu d0e3f724 rewritten twin). 
- New Sources/CYLScenarioStyle.swift (232 lines): CYLScenarioStyle (isFlat kept in memory, tagBackgroundStyle .liquidGlass or .flat, tabBarStyle "liquidGlass"/"flatDesign", Palette per appearance: dark from terminal colors 0x00033F to a third toward 0x00FFBC, light 0xA6FEE7 to 0xB8B8CA, status bar style, applyPageLook nav bar appearances, barButtonItem = a label plus UISwitch id "styleSwitch" that rebuilds the root through window.cyl_setRootViewControllerProvider after 0.25 s) and CYLScenarioBackdropView (CAGradientLayer with two Core Animation sine-wave layers, no timer, waves hidden with Reduce Motion, restarted on foreground; replaces CYLTagListBackdropView). Added to the pbxproj.
- TabBarController: Refresh tab removed (five view controllers max, the sixth would go to UIKit's More); config loaded with CYLTabBarController.configuration(withContentsOfFile:) and cylTabBarControllerStyleType overridden by the switch. ScenarioList: left bar button = style switch; new first section with one entry "CYLRefresh" (identifier "refreshExamplesEntry") pushing CYLRefreshExampleViewController. Feed and Refresh pages use applyPageLook and the backdrop as table backgroundView.
- TagListScreen: list now fills the view under the bars with content scroll views set (setContentScrollView top/bottom) instead of the old bottom-constraint math; tag tint default .label; icon color resolved against the current traits and tags reloaded on appearance change. pbxproj resource script lists CYLBadge.bundle and CYLUtils' CYLTabBarController.bundle.
- Lead (unverified): CYLScenarioStyle.isFlat is static and not persisted, by design ("every launch starts in Liquid Glass").
**Example-SwiftUI, Example-objc-01, Example-objc-02**: Podfile, Podfile.lock removed (the files no longer exist); xcodeproj now has XCLocalSwiftPackageReference relativePath ../.. with product CYLTableViewPlaceHolder (SwiftUI also SwiftUIIntrospect exactVersion 26.0.0 from github), the Pods build phases and xcconfigs are gone; the workspaces no longer list Pods/Pods.xcodeproj. So these three examples need SwiftPM, not pod install. SwiftUI: new "Open placeholder" link and a UIViewRepresentable around CYLPlaceholderStackView(scenario: .networkUnavailable); UI test testPlaceholderShowsTextFromTheCoreBundle checks the localized text and no "CYLPlaceholder..." key and can save a screenshot to CYL_SCREENSHOT_DIR; footer-lifecycle UI test uses a push helper that retries once. objc-02: CYLSectionsDuration 20 -> 40 s, UI tests wait 45 s; CollectionAnimation UI test pulls up to 3 times and waits 25 s then until neither refreshing title exists (90 s cap).
**Examples/Example**: preview background .white -> .systemBackground (CYLPlaceholderDemoViewController.swift:27).
**Tests (changed or new)**: Tests/CYLRunLoopWait.swift adds XCTestCase.cylWait(timeout:until:) (counts at most 0.25 s per turn so a frozen CI runner is not charged; logs when giving up) and two tests; about 15 test files replaced their own polling loops with it. New CYLRefreshReviewDefectTests (header trigger rates, held no-more-data footer, HUD shown again while fading, Chinese refresh texts, refresh texts following the core language), CYLRefreshRiveStopTests (animation runner only, real check.riv, hold must end before the 8 s finishTimeout; skips if the file has no trigger input), CYLRefreshFooterLayoutIssueTests (+1 paging footer test), CYLPlaceholderHUDTests (+14 top-bar tests), CYLAutomaticPlaceholderTests (badge tests ported to CYLBadge; Reduce Motion still image; icon color, dark mode and line icon tests), CYLPlaceholderBridgeTests (restart token), CYLPlaceholderScenarioTests (zh-Hans-HK etc.), CYLObjectiveCAPISmokeTests.m (+6 lines for the top bar). SwiftPM-only tests: Tests/CYLTableViewPlaceHolderTests (bundle keeps .lproj, placeholder renders image and text, HUD, scenario catalog, network monitor, refresh strings), Tests/CYLTableViewPlaceHolderObjCTests (bundle selectors, variadic phase lists; both say they were written statically and never built), Tests/CYLTableViewPlaceHolderConsumerTests (tab bar product and placeholder in one graph). AccessibilityHost: badge identifiers now through badgeAnchorView.cyl_badge; toggle button counts taps in its accessibilityValue; accessibility UI test expects "Synced, 3 new messages" and checks the tap count first.
