# Notes: part-miniprogram-flutter-1 (F = CrossPlatform/flutter_cylplaceholder/, W = CrossPlatform/wechat-miniprogram-cylplaceholder/)

> **Unverified reading notes.** Written by AI agents from reading commit `1ab14227`; nothing was built, run or tested. Defect and difference claims are unchecked leads (some are guesses), except the ones `docs/Task-Log.md` lists as checked again in the source (those were not reproduced either). Check the current code before acting on any of them.

## Flutter: barrel, item, native bridge (Dart + Android + iOS)
- F lib/cyl_table_view_place_holder.dart: barrel; re-exports flutter_cyltabbar CYLAnimationView/Controller/animationURLWithOptions. Header doc says "there is no animation engine or native code here" (lines 4-5).
- cyl_placeholder_item.dart: CYLPlaceholderItem = CYLAnimationView + title Text, one Semantics node.
- native_backend.dart: CYLPlaceholderNative (viewType flutter_cylplaceholder/CYLPlaceholderView, hudChannel flutter_cylplaceholder/hud; override flag; enabled = Android/iOS && no FLUTTER_TEST env; platformView -> UiKitView/AndroidView, StandardMessageCodec). CYLNativePlaceholderView: creationParams = item map + animationLoops, animationSpeed, tappable. Per-view channel viewType/<id>: 'update'{name,value} out, 'onTap' in.
- native_stack.dart: CYLNativePlaceholderStack viewType .../CYLPlaceholderStackView; creationParams components[toConfiguration(actionName 'component-i')], backgroundAction 'background'; 'onAction' back; 'update' restartAnimation only.
- Android plugin registers 3 view factories + HUD channel; HUD bridge (com.cyl.placeholder.bridge, outside this slice) lazily per activity on android.R.id.content; dismissed on activity detach (incl. config change). iOS plugin mirrors; HUD bridge cached on first key window root VC view (never re-resolved).
- Android/iOS placeholder & stack views: call CYLPlaceholderBridge; iOS adds default accessibility ids cyl.native.placeholder / cyl.native.placeholderStack (Android views here set none), strips 'tappable' before bridge.

## Flutter native refresh
- native_refresh.dart CYLNativeRefreshIndicator: Dart remains authority; mirrors component into native: drive/release/finishRefresh/noMoreData/openSecondary/closeSecondary; receives onPhase/onRefreshing. creationParams: style, rive*, footer, scrollMode, expandHeight, secondary*, foregroundColor, backgroundColor, loadsAfterNoMoreData. Params fixed at creation.
- Android CYLRefreshPlatformView.kt: CYLRefreshDrivenLayout; fitSlot() on phase, before draw, layout change, calls; dp*density. Applies colors (colorAccent/colorPrimary). Guards emit after dispose; openSecondary guarded by !isRefreshing. enum CYLRefreshSlotMode.
- iOS CYLRefreshDrivenHost.swift (Flutter-free core, unit-tested in library) + thin CYLRefreshPlatformView.swift. updateSlot() uses lastOffset; 'release' resets lastOffset to open/0; behind rewritten to front (line 176).

## Suspected defects / stale docs (running list)
D1. iOS ignores foregroundColor/backgroundColor: Dart sends them (F lib/src/refresh/native_refresh.dart:205-206, doc 16-17 "on both"), Android applies (CYLRefreshPlatformView.kt:106-107,166-167), iOS Params (CYLRefreshDrivenHost.swift:36-80) parses no color key and only rive* entries are passed to CYLRefreshStyleFactory (:71,:109-116). No color use anywhere in the file.
D2. CYLNativePlaceholderView does not push changes of params (title/file/etc.) or onTap null<->non-null after creation: didUpdateWidget only diffs animationLoops/speed/restartToken (native_backend.dart:115-123); 'tappable' fixed in creationParams (:96). Check whether callers key the widget. Updates before onPlatformViewCreated are also dropped (:118).
D3. CYLNativePlaceholderStack: only restart token is pushed; changed components not (native_stack.dart:68-73). Check callers for key.
D4. (minor) F lib/cyl_table_view_place_holder.dart:4-5 "there is no animation engine or native code here" stale: package has Kotlin/Swift plugin halves.
D5. (minor) FlutterCylplaceholderPlugin.swift:6-7 and :10-11 class doc omits the registered refresh view (:28).

## Cross-platform differences (running list)
- Refresh colors: Android applies, iOS ignores (D1).
- Unknown/missing scrollMode: Android -> move slot rule (kt:101-105); iOS keeps style's own scrollMode (swift:73-78, 117).
- openSecondary: Android host guards !isRefreshing (kt:241); iOS host relies on the core guard (CYLRefreshHeader.swift:398, verified for header only): not a behaviour difference for the header.
- iOS 'release' re-drives the layout with open/0 offset (swift:228-231); Android just layout.release().
- Accessibility identifiers set only on iOS native views.

## Flutter placeholder view / stack / HUD
- cyl_placeholder_stack.dart: Component kinds icon,hint,button,separator,item; toConfiguration() = map for native stack/HUD; Controller bumps restart token; StackView uses native if enabled && no component.image, else Column inside scroll view.
- cyl_placeholder_view.dart: CYLPlaceholderStyle (20 icons, iOS order), CYLPlaceholderItemKey (title/colors use CYLTabBar* keys), fromItemAttributes, _usesNative = enabled && image==null && titleStyle==null.
- cyl_placeholder_hud.dart: ChangeNotifier model + CYLPlaceholderHUDHost; native mode mirrors some calls over hudChannel and Host returns child only. Dart state kept in step. displayDuration = clamp(len*0.06+0.5, min, max).
Defects:
D6. Native HUD mode: showImage() never calls native (hud.dart:246), and Host draws nothing when native enabled (:352) => showImage invisible on Android/iOS.
D7. Native HUD mode: no configuration (style, maskType, colors, fontSize, cornerRadius, minimumSize, animation file names, grace/min/max dismiss, fade, haptics) is ever sent natively; only method calls (:90-93, setters are plain fields :95-156). Native visual ignores them; Dart timings may diverge from native timings.
D8. showProgress (:215-220) and showComponents (:249-261) do not cancel _graceTimer (only _showTimed :317 and _dismissDart :288 do): with graceTimeInterval>0, show() then showProgress within grace gets replaced by loading when timer fires (_present :203).
D9. HUD ctor sets handler on the shared static hudChannel (:79-83): a second HUD instance steals actions; dispose (:329-334) neither clears handler nor dismisses native HUD.
D10. toConfiguration() omits message and animationOptions (cyl_placeholder_stack.dart:153-168) although Dart fallback shows message (:262) and passes options (:265): native stack/HUD drop them.
D11. CYLPlaceholderView native path (cyl_placeholder_view.dart:236-248) drops titleColor/iconColor/backgroundColor/imageSize/animationOptions/animationPlaying; doc :229-230 says imageSize/backgroundColor force Dart but _usesNative (:231) checks only image and titleStyle.
D12. :242 always prefixes 'asset:' to animationFile, though docs allow path or URL (:179, stack :121) => URL/path becomes 'asset:https://..' natively (bridge handling outside slice - unverified effect).
D2 confirmed: CYLPlaceholderView builds CYLNativePlaceholderView without key, so title/style/file changes after creation are not shown on native. D3 same for stack (:215).
- Guess/check: HUD 'automatic' picks dark HUD for LIGHT theme (hud.dart:371) while enum doc says "Follows the theme's brightness" (:13) - may be intentional contrast.

## Flutter refresh core
- refresh_types.dart: enums Phase(idle,pullToRefresh,releaseToRefresh,releasing,refreshing,finishing), State, ScrollMode(move,front,behind,locator), TriggerMode, TitleState. No secondary*/willRefresh phases in Dart (native may send them; onPhase passes strings).
- component.dart: CYLRefreshComponent ChangeNotifier state machine: attach/detach(host), beginRefreshing (deferred until attached), _start -> releasing, refreshing, handler; endRefreshing -> finishing -> Timer(finishDuration) -> idle; handlePull/handleRelease; second floor open/close; footer noMoreData; AutoFooter autoTriggerTimes reset on armed release/resetNoMoreData; BackFooter, Trailer, Listener*.
- physics.dart: CYLRefreshPhysics (friction, max pull, spring override via copy, springRebound=false clamps).
- refresh.dart: CYLRefresh state: two _Slot (AnimationController = held extent), _onScroll converts notifications to handlePull; nested via controllers; indicator layout per scrollMode; locators via InheritedWidget. Indicator widget removed when total==0 && !holdsSpace (so native platform view is recreated per pull).
- paging.dart: CYLRefreshPaging<T> sets header/footer refreshingHandler; page/total/totalPage → noMore.
- styles.dart: ClassicStyle mixin + classic header/footer/autofooter; cupertino/material headers/footers; native if supports().
Defects:
D13 (strong). paging.dart:18 footer requests _page+1; before any successful page (_page=0, firstPage=1) that equals firstPage, so :98 treats it as refresh: :116-125 only ends the HEADER; footer.endRefreshing never called => footer stuck refreshing. With firstPage=0 the footer would skip to page 1.
D14. paging.dart:96 '_loading' early return: if header/footer starts while the other is loading (possible with exclusiveWithOtherRefresh=false, or force) its component is never ended (stuck spinner).
D15. styles.dart:101-108 classic _usesNative ignores setTitle texts, titleStyle, noMoreDataImage, showsLastUpdatedTime/lastUpdatedTimeText/Formatter, iconSize/Spacing/trailing; none are sent natively, so they are silently ignored on Android/iOS. Comment :99-100 says "(Android)" only (stale; iOS too).
D16. refresh.dart:136,140 _startActive = refreshOnStartHeader != null even when refreshOnStart=false: start header replaces header until it completes one refresh, though doc :52-54 says used only for first refresh of refreshOnStart.

- drawn_styles.dart: CYLRefreshDrawnFrame/Indicator (CustomPaint + loop while refreshing or armed); painters BezierRadar/Circle, Delivery, Phoenix, Taurus; header+footer classes (BezierCircle has header only), stretchIndicator=true; native if supports().
- rive.dart: CYLRefreshRiveStyle (animationOptions subset for CYLAnimationView; nativeParameters rive* keys); RiveIndicator scrubs via controller; Rive header/DrawnFooter (Dart) and RiveNative header/footer.
D17. CYLRefreshDrawnIndicator state (drawn_styles.dart:100-124) and RiveIndicator state (rive.dart:198-213) have no didUpdateWidget: if the component swaps in the same slot (refreshOnStartHeader -> header, refresh.dart:210-213, same _IndicatorBody/widget type) listener stays on old component. Native indicator moves listener (native_refresh.dart:102-108) but cannot change the native view's creation style/params. (from code; not run)
D18 (minor stale doc) rive.dart:108 orphan doc line "The options of CYLAnimationView this style asks for." sits on pullAnimation.
- component.dart:189-203 openSecondary() while refreshing sets phase idle and silently abandons the refresh (Android native guards it; Dart does not) - behaviour observation.

## Flutter tests (test/*.dart, all read)
- helpers.dart (host/refresh/pullDown/pullUp/frames); hud_test, placeholder_*_test, refresh_*_test (component/drawn/layout/paging/rive/secondary/styles/widget). drawn test writes PNGs only if env CYL_DRAWN_SHOTS.
- native_backend_test.dart: contract test of Dart side with mock channels, both Android+iOS variants; documents creationParams and call order. Comments :407, :609 say "Written, not run". Tests assert colors are SENT (:611-632) but nothing here proves iOS applies them (D1). No test for native-mode showImage (D6), none for footer loading before first page (D13; paging test :50-63 only retries via start()).
- placeholder_view_test.dart:37-46 resets debugDefaultTargetPlatformOverride without try/finally (minor).

## Flutter gradle / podspec / example
- android/build.gradle.kts: library, compileSdk 36, minSdk 24, depends on io.github.chenyilong:cyltableviewplaceholder(+-refresh) ${cylPlaceholderVersion ?: 0.1.0}. podspec: iOS 15, depends Flutter + CYLTableViewPlaceHolder (unversioned). example android: mavenLocal + JitPack (CYLDeallocBlockExecutor forced 43f94ad), adds lottie 6.6.2 and refresh-rive artifact. Runner files and RunnerTests are template stubs.
- example/lib: main.dart (19 pages), demo_pages.dart (ports of flutter_easy_refresh pages; CountedPage), error_placeholder/paging/placeholder_stack/refresh/rive/secondary/styles pages; example/test two widget test files (Dart backend only).
Defects:
D19 (stale) android/build.gradle.kts:60-63 says example's android/settings.gradle.kts includes the repo android build to substitute the coordinate; example/android/settings.gradle.kts:1-26 has no includeBuild of it (only flutter_tools); example/android/build.gradle.kts:5-8 uses mavenLocal + publish script instead.
D20. paging.dart:99-131 completion has no disposed guard (class doesn't override dispose): leaving example PagingPage during the 2s request calls notifyListeners on a disposed ChangeNotifier (:116), setState after unmount via itemsDidChange (paging_page.dart:29 -> :114), and ends disposed components (guarded). From code, not run.
D3 consequence: placeholder_stack_page.dart:3-5 says speed slider and loop switch "apply live"; in native mode only restart token is pushed (native_stack.dart:68-73), so they don't. Its icon message (:31) is also dropped natively (D10). D15 consequence: ChatPage custom title/showsLastUpdatedTime=false (demo_pages.dart:293-295) ignored natively.
- podspec :2-4,:15-16 omit refresh views (cf. D5).
- styles_page.dart:35 'Bezier circle' uses BezierRadar footer (no circle footer exists).

## Verified after cross-checking files OUTSIDE the slice (targeted grep / sed only; those files were NOT read in full)
D21 (most severe). Flutter native placeholder on ANDROID returns no view when a message is set: CYLPlaceholderView sends 'CYLPlaceholderItemMessage': <text> (cyl_placeholder_view.dart:225,238); CYLPlaceholderBridge.kt:31 passes it raw to fromItemAttributes, where a String must be a CYLPlaceholderMessage enum name or it fails (android/placeholder/.../CYLPlaceholderConfiguration.kt:361-366) => null => empty FrameLayout (CYLPlaceholderPlatformView.kt:39-46), no tap either. Known TODO: docs/Refresh-Library-Parity.md:406 ("Android does not accept a text message ... TODO on Android"), still in code. Affects example ErrorPlaceholderPage (error_placeholder_page.dart:64) and CenterRefreshPage (demo_pages.dart:531). CYLPlaceholderBridge.swift:19-24 says "As on Android ... text message becomes title" (stale).
D22. Even without message, Android drops the TITLE and title/icon/background colors from the Dart/iOS key names: Dart title key = 'CYLTabBarItemTitle' (cyl_placeholder_view.dart:77; iOS value CYLPlaceholderViewSupport.m:15) but Android reads literal "CYLPlaceholderItemTitle" (Configuration.kt ~342-343) and no CYLTabBarItem* key exists in android/placeholder/src/main (grep). CYLPlaceholderBridgeTest.kt:34-43 passes CYLTabBarItemTitle but only asserts non-null/loops/speed, so it does not catch it. (Colors are also never put in native params by Dart, D11.) Static reading; not run on a device.
D12 refined: iOS bridge lets the URL key win and moves bare names to asset: paths (CYLPlaceholderBridge.swift:52-62); Android's animationKeys (Configuration.kt:485) do not include CYLTabBarAnimationURL and use Dart's 'asset:'+file, so URL / absolute path forms would break on Android (inference).
D1 verified: no color handling in CYLRefreshStyleFactory.swift or flutter ios/ (grep).

## WeChat mini program (example pages in this slice; component library src/ is outside this slice)
- app.js applyStoredLanguage. app.wxss shared iOS-like table styles + dark mode. custom-tab-bar wraps cyl-tab-bar (generic cyl-lottie), cyl_select(identifier) from pages' onShow (via utils/page showTab), plus -> publish. app.json: 5 tabs, subpackages refresh-engines/ and refresh-demos/.
- animations (list from generated animation_list, Sources -> text-file, row -> refresh-engines/animation-detail); collection-flow (0/18 grid, NoFavorites); configuration (readConfigurationFile, plist shipped as .plist.json, exampleTitleKey resolution, playback-controls); feed (cyl-refresh header animation + auto footer; odd refreshes fail -> RetryButton; one shared this.timer, resetNoMoreData in onRefresh also resets footerState so a cancelled load-more recovers); flow-detail (6 flows; template flow-content; placeholderHeight measured once in onReady; FLOWS.collection entry unused since flows.js routes to collection-flow); flows (menu); hud-lifecycle; hud (SVProgressHUD API demo, stops timers on hide/unload); publish (Uploading->Success 1.5s, successStartedAt for screenshot script); refresh-icons + setups.js (SECTIONS/setupFor; PAG/Rive .bin in refresh-engines subpackage); refresh/menu.js (8 sections of rows {key,vc,method,page}).
- All wxml bind handlers in these pages exist in their js (checked by reading). components/ are gitignored synced copies of src/ (.gitignore:4-10), so component behaviour claims depend on src/ (outside slice).
- cyl-refresh (spot-checked outside slice, src/cyl-refresh/index.js:410-436): footer cannot begin while header refreshing.
Defects / stale:
D23 pages/refresh/menu.js:1-2 says "8 sections, 66 rows"; by regex count the file has 74 rows (header 6 + footer 11 + collection 3 + web 2 + i18n 1 + animations 8 + styles 34 + easy 9). 74-8=66, probably SVGA rows added later (guess).
D24 flow-detail/refresh.wxss:1 "see refresh.wxml" - no refresh.wxml beside it; :2-8 .cyl-refresh* rules appear dead (grep found no use of .cyl-refresh__ outside this file); only .segmented is needed (flow-detail and status.wxss import it).
D25 (minor/partly stale) feed.js:8-9 "no PAG player in the mini program" and pages/hud/hud.js:168 "PAG / Rive have no player" - setups.js:2-4 and refresh-icon-demo.json use cyl-pag / cyl-rive (in the subpackage; may still be true for main package / HUD).

## More cross-platform differences
- Flutter native vs Dart: native mode ignores HUD config & showImage, classic texts, stack message; Android additionally title/message of single placeholder.
- iOS joins message to title (bridge :44-51); Android rejects.
- Mini program mirrors iOS view-controller names; plist configs shipped as .plist.json; custom tab bar and bar buttons emulated under nav bar; collection flow is a separate page.
- Flutter Dart has no bezierCircle footer; Flutter Rive Dart path applies only a subset of CYLRefreshRiveStyle (rive.dart:12-15).

## Coverage
All 97 listed files; counts computed from the line ranges actually returned to me (no truncation seen). Full: 97; not fully read: 0.
| file | total lines | lines read |
|---|---|---|
| CrossPlatform/flutter_cylplaceholder/android/build.gradle.kts | 68 | 68 |
| CrossPlatform/flutter_cylplaceholder/android/settings.gradle.kts | 1 | 1 |
| CrossPlatform/flutter_cylplaceholder/android/src/main/kotlin/com/cyl/placeholder/flutter_cylplaceholder/CYLPlaceholderPlatformView.kt | 61 | 61 |
| CrossPlatform/flutter_cylplaceholder/android/src/main/kotlin/com/cyl/placeholder/flutter_cylplaceholder/CYLPlaceholderStackPlatformView.kt | 59 | 59 |
| CrossPlatform/flutter_cylplaceholder/android/src/main/kotlin/com/cyl/placeholder/flutter_cylplaceholder/CYLRefreshPlatformView.kt | 263 | 263 |
| CrossPlatform/flutter_cylplaceholder/android/src/main/kotlin/com/cyl/placeholder/flutter_cylplaceholder/FlutterCylplaceholderPlugin.kt | 61 | 61 |
| CrossPlatform/flutter_cylplaceholder/example/android/app/build.gradle.kts | 60 | 60 |
| CrossPlatform/flutter_cylplaceholder/example/android/app/src/main/kotlin/com/cyl/placeholder/flutter_cylplaceholder_example/MainActivity.kt | 5 | 5 |
| CrossPlatform/flutter_cylplaceholder/example/android/build.gradle.kts | 40 | 40 |
| CrossPlatform/flutter_cylplaceholder/example/android/settings.gradle.kts | 26 | 26 |
| CrossPlatform/flutter_cylplaceholder/example/ios/Runner/AppDelegate.swift | 16 | 16 |
| CrossPlatform/flutter_cylplaceholder/example/ios/Runner/Runner-Bridging-Header.h | 1 | 1 |
| CrossPlatform/flutter_cylplaceholder/example/ios/Runner/SceneDelegate.swift | 6 | 6 |
| CrossPlatform/flutter_cylplaceholder/example/ios/RunnerTests/RunnerTests.swift | 12 | 12 |
| CrossPlatform/flutter_cylplaceholder/example/lib/demo_pages.dart | 539 | 539 |
| CrossPlatform/flutter_cylplaceholder/example/lib/error_placeholder_page.dart | 73 | 73 |
| CrossPlatform/flutter_cylplaceholder/example/lib/main.dart | 70 | 70 |
| CrossPlatform/flutter_cylplaceholder/example/lib/paging_page.dart | 56 | 56 |
| CrossPlatform/flutter_cylplaceholder/example/lib/placeholder_stack_page.dart | 78 | 78 |
| CrossPlatform/flutter_cylplaceholder/example/lib/refresh_page.dart | 63 | 63 |
| CrossPlatform/flutter_cylplaceholder/example/lib/rive_page.dart | 150 | 150 |
| CrossPlatform/flutter_cylplaceholder/example/lib/secondary_page.dart | 56 | 56 |
| CrossPlatform/flutter_cylplaceholder/example/lib/styles_page.dart | 136 | 136 |
| CrossPlatform/flutter_cylplaceholder/example/test/demo_pages_test.dart | 191 | 191 |
| CrossPlatform/flutter_cylplaceholder/example/test/example_pages_test.dart | 73 | 73 |
| CrossPlatform/flutter_cylplaceholder/ios/Classes/CYLPlaceholderPlatformView.swift | 88 | 88 |
| CrossPlatform/flutter_cylplaceholder/ios/Classes/CYLPlaceholderStackPlatformView.swift | 84 | 84 |
| CrossPlatform/flutter_cylplaceholder/ios/Classes/CYLRefreshDrivenHost.swift | 267 | 267 |
| CrossPlatform/flutter_cylplaceholder/ios/Classes/CYLRefreshPlatformView.swift | 68 | 68 |
| CrossPlatform/flutter_cylplaceholder/ios/Classes/FlutterCylplaceholderPlugin.swift | 62 | 62 |
| CrossPlatform/flutter_cylplaceholder/ios/flutter_cylplaceholder.podspec | 31 | 31 |
| CrossPlatform/flutter_cylplaceholder/lib/cyl_table_view_place_holder.dart | 23 | 23 |
| CrossPlatform/flutter_cylplaceholder/lib/src/cyl_placeholder_item.dart | 106 | 106 |
| CrossPlatform/flutter_cylplaceholder/lib/src/hud/cyl_placeholder_hud.dart | 448 | 448 |
| CrossPlatform/flutter_cylplaceholder/lib/src/placeholder/cyl_placeholder_stack.dart | 293 | 293 |
| CrossPlatform/flutter_cylplaceholder/lib/src/placeholder/cyl_placeholder_view.dart | 293 | 293 |
| CrossPlatform/flutter_cylplaceholder/lib/src/placeholder/native_backend.dart | 145 | 145 |
| CrossPlatform/flutter_cylplaceholder/lib/src/placeholder/native_stack.dart | 95 | 95 |
| CrossPlatform/flutter_cylplaceholder/lib/src/refresh/component.dart | 616 | 616 |
| CrossPlatform/flutter_cylplaceholder/lib/src/refresh/drawn_styles.dart | 527 | 527 |
| CrossPlatform/flutter_cylplaceholder/lib/src/refresh/native_refresh.dart | 212 | 212 |
| CrossPlatform/flutter_cylplaceholder/lib/src/refresh/paging.dart | 133 | 133 |
| CrossPlatform/flutter_cylplaceholder/lib/src/refresh/physics.dart | 149 | 149 |
| CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh.dart | 508 | 508 |
| CrossPlatform/flutter_cylplaceholder/lib/src/refresh/refresh_types.dart | 81 | 81 |
| CrossPlatform/flutter_cylplaceholder/lib/src/refresh/rive.dart | 303 | 303 |
| CrossPlatform/flutter_cylplaceholder/lib/src/refresh/styles.dart | 387 | 387 |
| CrossPlatform/flutter_cylplaceholder/test/helpers.dart | 86 | 86 |
| CrossPlatform/flutter_cylplaceholder/test/hud_test.dart | 156 | 156 |
| CrossPlatform/flutter_cylplaceholder/test/native_backend_test.dart | 774 | 774 |
| CrossPlatform/flutter_cylplaceholder/test/placeholder_stack_test.dart | 104 | 104 |
| CrossPlatform/flutter_cylplaceholder/test/placeholder_view_test.dart | 68 | 68 |
| CrossPlatform/flutter_cylplaceholder/test/refresh_component_test.dart | 158 | 158 |
| CrossPlatform/flutter_cylplaceholder/test/refresh_drawn_test.dart | 105 | 105 |
| CrossPlatform/flutter_cylplaceholder/test/refresh_layout_test.dart | 147 | 147 |
| CrossPlatform/flutter_cylplaceholder/test/refresh_paging_test.dart | 89 | 89 |
| CrossPlatform/flutter_cylplaceholder/test/refresh_rive_test.dart | 49 | 49 |
| CrossPlatform/flutter_cylplaceholder/test/refresh_secondary_test.dart | 98 | 98 |
| CrossPlatform/flutter_cylplaceholder/test/refresh_styles_test.dart | 155 | 155 |
| CrossPlatform/flutter_cylplaceholder/test/refresh_widget_test.dart | 308 | 308 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/app.js | 8 | 8 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/app.wxss | 50 | 50 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/custom-tab-bar/index.js | 25 | 25 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/custom-tab-bar/index.wxml | 2 | 2 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/animations/animations.js | 41 | 41 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/animations/animations.wxml | 20 | 20 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/animations/animations.wxss | 5 | 5 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/collection-flow/collection-flow.js | 28 | 28 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/collection-flow/collection-flow.wxml | 13 | 13 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/collection-flow/collection-flow.wxss | 10 | 10 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/configuration/configuration.js | 80 | 80 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/configuration/configuration.wxml | 15 | 15 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/configuration/configuration.wxss | 7 | 7 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/feed/feed.js | 73 | 73 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/feed/feed.wxml | 24 | 24 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/feed/feed.wxss | 5 | 5 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/flow-detail/flow-detail.js | 132 | 132 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/flow-detail/flow-detail.wxml | 71 | 71 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/flow-detail/flow-detail.wxss | 26 | 26 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/flow-detail/refresh.wxss | 19 | 19 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/flows/flows.js | 47 | 47 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/flows/flows.wxml | 18 | 18 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/flows/flows.wxss | 6 | 6 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/hud-lifecycle/hud-lifecycle.js | 86 | 86 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/hud-lifecycle/hud-lifecycle.wxml | 19 | 19 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/hud-lifecycle/hud-lifecycle.wxss | 8 | 8 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/hud/hud.js | 234 | 234 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/hud/hud.wxml | 16 | 16 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/hud/hud.wxss | 1 | 1 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/publish/publish.js | 22 | 22 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/publish/publish.wxml | 5 | 5 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/publish/publish.wxss | 1 | 1 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/refresh-icons/refresh-icons.js | 20 | 20 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/refresh-icons/refresh-icons.wxml | 15 | 15 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/refresh-icons/refresh-icons.wxss | 1 | 1 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/refresh-icons/setups.js | 92 | 92 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/refresh/menu.js | 61 | 61 |
