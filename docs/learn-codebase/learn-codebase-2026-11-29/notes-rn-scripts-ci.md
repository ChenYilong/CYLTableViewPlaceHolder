# Notes: RN port, scripts, CI (repo <repository root>, read-only)

> **Unverified reading notes.** Written by AI agents from reading commit `1ab14227`; nothing was built, run or tested. Defect and difference claims are unchecked leads (some are guesses), except the ones `docs/Task-Log.md` lists as checked again in the source (those were not reproduced either). Check the current code before acting on any of them.

## CI (.github) [read in full: files 0-5]
- dependabot.yml: monthly grouped github-actions updates.
- hooks/commit-cleaner.py: generated commit-msg hook ("do not edit"; source plugins/commit-cleaner/patterns.py + install.py). Strips Anthropic co-author / Claude Code attribution lines (regex L26-32); extra patterns via git config commitcleaner.patterns / .defaults; never empties message; 5s SIGALRM (POSIX only). Gotcha: this hook, if installed, removes the Co-Authored-By Anthropic trailer.
- android.yml: ubuntu unit-tests job: clones CYLTabBarController at LATEST commit across branches (resolve-cyltabbarcontroller-commit.sh; non-reproducible by design) and CollectionViewClassifyMenu at android/classifymenu.commit (sparse android/merged/library); tests :placeholder :merged :merged-example, compile :merged-rive (not tested); retries only on download errors; builds :merged-example; publishToMavenLocal; runs RN android tests (separate gradle build, AGP differs). concurrency special-cases branch feat/android-refresh-port-followup. Path filters: android/**, RN android/**, itself (NOT scripts/resolve-... ).
- ios.yml: jobs changes (docs-only PR skips mac steps), shellcheck scripts/*.sh, localization (check_localizations + check_package_licenses), docs-navigation (update-docs-navigation --check, check_doc_comments, ios-api-map/android-api-map/ios-android-parity --check), lint (pod-lint.sh lib), framework, ios15, unit-tests, accessibility, animation matrix (PAG static/dynamic, PAGEnterprise; CYLTabBarController pinned to Cartfile SHA), carthage xcframework, examples matrix (5 demos), screenshots (ci-screenshots branch). No job for RN JS tests / HarmonyOS / Flutter / mini program in these workflows.
- ios15-runtime.yml: tries install-ios15-simulator.sh, else newest iPhone with ::warning:: (job still green). No code-change gate; no push trigger.
- release.yml: tag X.Y.Z -> check-tag, pod trunk push, gh release, xcframework upload. Only CocoaPods/Carthage; no Android/npm publish.
- ios.yml L350 comment ok; L34 changes job uses checkout@v4 while android.yml uses checkout@v6/setup-java@v5.

## RN Android (files 6-15) [read: 6-14 full; 15 up to line 399]
- build.gradle.kts: standalone lib build, AGP 9.1.1, compileSdk 36, minSdk 24, api io.github.chenyilong:cyltableviewplaceholder-refresh:${cylPlaceholderVersion ?: 0.1.0} from mavenLocal; react-android compileOnly 0.76.9.
- CYLPlaceholderHUDModule: CYLPlaceholderHUDController (testable) wraps core CYLPlaceholderHUDBridge over android.R.id.content; new HUD when activity changes; native module CYLPlaceholderHUD.call(method,args) on UI thread; event CYLPlaceholderHUDAction; return value of handle discarded.
- Package: HUD module + CYLRefreshContainerManager + CYLPlaceholderStackManager.
- StackManager/HostView: props components, scenario, backgroundAction, restartToken(defaultInt 0), command restartAnimation (map id 1; receiveCommand String), event topAction->onAction{action}. HostView rebuilds only in applyPendingConfiguration (onAfterUpdateTransaction); components take precedence over scenario. restartToken: grows & stack!=null => replay.
  - restartCount++ even if stack null on command (restartAnimation L50-53).
  - possible: StackHostView adds children programmatically in RN; no manual measure/layout (requestLayout swallowed by RN root) -> GUESS, check whether core handles.
- RefreshContainerManager: props refreshing, enabled(def true), loadingMore, noMoreData, loadMoreEnabled, loadsAfterNoMoreData, headerStyle, footerStyle, headerRive, footerRive, secondary{TriggerOffset,Dimension,CloseTriggerOffset(80),Open}, footerSecondary*; events onRefresh,onLoadMore,onSecondaryOpen,onSecondaryClose (body {edge:'footer'} only for footer). Children: react child list kept separately; nativeID cyl.refresh.secondary(.footer) becomes secondaryView, not a layout child.
- RefreshContainerView extends CYLRefreshLayout; askedByJs flags suppress events; applyStyles replaces header/footer only when (style key, rive map) changes; dispatchDraw clips.
  - Gotcha: installHeader (L84-94) re-applies secondary offsets but NOT current refreshing state; a style change while refreshing loses it (JS prop 'refreshing' unchanged so not re-sent). Footer: noMoreData also not re-applied in installFooter (L96-112) - inference from code, core may or may not carry state.
  - setSecondaryOpenFromJs sets openAskedByJs then openSecondary(); if openSecondary no-ops, flag stays and swallows next user event (GUESS depends on core).
  - removeReactChildAt of non-floor uses removeView; addReactChild uses addView(child) ignoring index.

## RN example (16-35) [read 16-34 full, 35 to L72]
- App.tsx: in-memory menu of 8 pages; gated on isCYLRefreshContainerAvailable. Comment L16-18 / titles "(iOS)" claim "the Android native container does not take the style and floor props yet" -> STALE: CYLRefreshContainerManager.kt L77-153 has headerStyle/footerStyle/rive/secondary* props. (Also comment grammar "(iOS: the Android ... not yet)") Same stale for RefreshStylesPage.tsx L33/37, SecondFloorPage L8 "on iOS".
- android example: MainApplication adds CYLPlaceholderPackage manually (autolinking off in react-native.config.js); cyl-rn module compiles ../../../android sources with -Xskip-metadata-version-check; example build.gradle kotlinVersion 1.9.25.
- ios: RCTAppDelegate + SceneDelegate (iOS 27 UIScene); make-project.rb generates xcodeproj, target 15.1, includes Rive Bow file from flutter example.
- pages: Paging uses CYLRefreshPaging with useSyncExternalStore(paging.subscribe.bind(paging)) (new function each render -> resubscribes each render); busy cleared inside loader (setBusy(null)). RefreshPage/others use setTimeout w/o cleanup.
- ErrorPlaceholderPage: first load only on tap/pull, though header comment says "first load fails" (initial state shows empty style until user acts) -> minor doc mismatch.

- SecondFloorPage: controlled secondaryOpen from events; edge=footer variant.
- react-native.config.js: android autolinking null.

## RN iOS (37-45) [read in full]
- HUDController(container closure,onAction) wraps CYLPlaceholderHUDBridge; rebuild when host view changes; foregroundContainer = topmost presented VC view. HUDModule: RCTEventEmitter, call() on main; no startObserving override.
- ReactBridge.m: RCT_EXTERN_REMAP_MODULE for Stack manager + HUD. StackHostView: mirrors Android; applies in layoutSubviews; onAction({action}). restartAnimation returns early if no stack (Android increments restartCount anyway - diff). Sets accessibilityIdentifier cyl.native.placeholderStack.
- CYLRefreshContainerView.{h,m}+Manager.m: UIView; finds first UIScrollView descendant in layoutSubviews, attaches cyl_header/cyl_footer; floor by nativeID/accessibilityIdentifier; styles via CYLRefreshStyleFactory; counters _opensAskedByJS etc.; CYLRefreshShouldReport requires phase Refreshing; re-applies latest secondaryOpen after a JS-requested close; style change re-applies refreshing/loading/noMoreData via applyState.
  - Android differences: Android uses boolean askedByJs flags, no phase check (true->false before block runs sets askedByJs=false at CYLRefreshContainerView.kt:313 then late block could call onRefresh - guess depends on core), no re-apply after close, installHeader does not restore refreshing/noMoreData, secondaryOpen not gated by enabled.
- STALE: CYLRefreshContainerView.h:48,51,54,57,84 say "iOS only"/"Android has no such prop yet" for loadsAfterNoMoreData, headerStyle, footerStyle, headerRive, footer second floor; Android has them (CYLRefreshContainerManager.kt:74-153). Manager.m:9-11 CN doc omits second floor (EN lists).
- podspec: source tag rn-<version>; depends React-Core + CYLTableViewPlaceHolder (unversioned); iOS 15; license file LICENSE (verify exists).

## RN JS (46-55 full)
- index.tsx exports refresh, reactIndex, placeholder, hud; item.tsx separate entry 'react-native-cylplaceholder/item' (optional peer react-native-cyltabbar: CYLPlaceholderItem, renderCYLAnimation). STALE index.tsx:2 "and, later, the placeholder view" (already exported L7-10).
- CYLPlaceholderHUD/hudBase: stateless forwarder with Flutter method names; showComponents maps fn actions to 'component-N'; single native event 'CYLPlaceholderHUDAction'.
  - DEFECT hudBase.ts:65-72: names component-N are per index, not per instance; every instance that has listened receives every event, so two CYLPlaceholderHUD instances (both having called showComponents) both run their component-N on one tap (one native HUD).
  - dismissWithDelay completion is a JS setTimeout (L95), not cancelled by dispose/new show.
- CYLPlaceholderStack: native or null; availability read at module load; imperative restartAnimation via dispatchViewManagerCommand.
- components.ts builders (icon,hint,button,separator; type 'item' has no builder). attributes.ts: styles (20), glyphs, CYLTabBar* keys; toColor numeric = ARGB so 0xRRGGBB number -> alpha 0.
- CYLPlaceholderView pure JS; a11y.
- CYLRefresh (JS impl) render-prop; pulls via negative offsets (iOS only for pull); host.isOtherRefreshing exclusive; announces; sets global hapticImpact; empty onLayout.

## RN refresh core (56-67 full)
- CYLRefreshContainer.tsx: requireNativeComponent or null; props mirror native; maps secondary events via cylSecondaryEdge. STALE L81 "iOS only: footerSecondaryDimension" (Android: CYLRefreshContainerManager.kt:140-141).
- notifier(version for useSyncExternalStore); component.ts: phases idle/pullToRefresh/releaseToRefresh/releasing/refreshing/finishing; host for exclusivity; beginRefreshing before attach deferred (begins); Footer noMoreData; AutoFooter autoTriggerTimes=1; BackFooter; Listener variants. styles.ts classic header/footer/autofooter w/ English titles only (no l10n). 
- paging.ts: header/footer handlers set; totalPage > total > empty rule; ends components itself. pagingContainer.ts maps to native props + host.
- DEFECT candidates:
  a) paging.ts:127-129 load() silently returns if loading, but header already started (component.ts:408-409) -> header stuck refreshing when exclusivity off (CYLRefresh exclusiveWithOtherRefresh={false}, force, or component option false) while footer load in flight.
  b) pagingContainer.ts:18,33,39: header-less paging: enabled true, onRefresh loads directly but refreshing prop stays false -> native header (already refreshing from pull) never told to end. Same if header.beginRefreshing refused. (by code; not run)
  c) component.ts:522,538,551-556: autoTriggerTimes=1; autoTriggered only reset by armed release or resetNoMoreData. On Android (no overscroll offsets, per CYLRefresh.tsx:83-85) JS auto footer auto-loads once per reset, contradicting "auto footer works everywhere".
  d) CYLRefresh.tsx:105/136-139 vs 201-202: refreshOnStartHeader is attached and started but no Indicator rendered / not in contentInset -> invisible.
  e) component.ts:114-117 says openDuration/openOverOffset "read by CYLRefresh"; CYLRefresh.tsx never reads them (nor scrollMode, maxPullDistance, resetsFooterAfterRefresh on header) - verify by grep.

  VERIFIED by grep of src: openDuration/openOverOffset/scrollMode/maxPullDistance are only declared/assigned in component.ts; header.resetsFooterAfterRefresh (component.ts:428) never read (paging uses its own, paging.ts:34).
- tests (68-74): node:test with --experimental-strip-types (package.json scripts test, typecheck=tsc). No CI workflow runs them. refresh_paging_container.test.ts:104-108 only checks final refreshing false with no header (doesn't cover native header ending -> supports defect b). secondary_edge.test.ts:10 "(Android sends none)" imprecise (Android sends edge for footer).
- package.json description still says only "a placeholder item ... over CYLAnimationView" (stale; not in list).

- usage.typecheck.tsx: tsc-only usage.

## scripts
- accessibility-tests.sh -> Tests/run-accessibility-tests.rb, ci-destination min iOS 17.
  - (note) set -euo + set +e then STATUS=$? after pipeline with pipefail ok.
- android-api-map.py: parses iOS public headers (+ frozen scripts/ios-public-api.json snapshot), merges android/merged/api-map.json -> docs/Android-API-Map.md; --check/--list; reuses update-docs-navigation. Rows from snapshot never removed (removed headers symbols persist; so "--check fails when symbol of JSON no longer exists" in docstring L8-9 is not true for snapshot symbols: problems_of compares against inventory() which includes frozen snapshot). Unused var done L254/266. PRIVATE list includes headers.
- animation-tests.sh: linkage, PAG subspec, fixtures w/ pinned sha256; Tests/run-animation-tests.rb; min iOS 15.
- check_doc_comments.py: enforces /*! for ObjC headers, /** swift; excludes PRIVATE_HEADERS (2 names + Drawn/Support); note android-api-map PRIVATE lists 3 (includes CYLLottiePlaceholderItemAnimator.h) - lists differ.
- check_localizations.py (part).

- check_localizations.py (full): .strings only in lang.lproj in .bundle; key/format parity vs en; header macros / Swift L10n enum parity; per-layer lookup macro; >=2; example usage keys; follows effectiveLanguage. Runs in ios.yml.
- check_package_licenses.py: byte-identical LICENSE copies in 10 packages, third-party, vendored harmony cylanimateditem UPSTREAM_COMMIT, 6 manifests declare MIT.
- check_screenshots.py: sheet metadata rule for docs/assets (top-level only), legacy list; needs Pillow; NOT invoked by any workflow.
- ci-build-example.sh: pod install + xcodebuild + sim screenshot + UI tests (ObjC02, SwiftUI) + -localizationCheck. L37-44 would rewrite a Podfile to pin CYLDeallocBlockExecutor to newest commit, but only if it pins CYLTabBarController/AnimatedItem by :commit and lacks that pod; grep: the 4 Examples/*/Podfile in the CI matrix already pin it (4276a6d) and root Podfile has no matching line -> branch currently dead for CI.
- ci-destination.sh: first iPhone on newest runtime >= min (17 default); named device must also meet min.
- ci-publish-screenshots.sh: force-less push to ci-screenshots branch with retries, PR comment w/ marker.
- classifymenu-checkout.sh: sparse clone at android/classifymenu.commit. Comment L4-5 says 9b62c229 on claude/android-tag-badge-rename; android.yml:59-60 says c0b183de feat/glass-backdrop -> one stale (verify file).
- cyltabbarcontroller-checkout.sh / -xcframework.sh: Cartfile pin; builds CYLTabBarController (+CYLAnimatedItem, CYLBadge, CYLUtilsKit) xcframeworks, stamp cache, Xcode>=26.
- device-tests.sh: Tests/run-tests.rb on device.
- framework-build.sh: build+analyze; fail on own-source warnings; CYLRefresh warnings reported only.
- free-ram-windows.ps1: kills dev tools. DEFECT L62: '^(devecostudio64|Emulator|hdc)$' with -match (case-insensitive) also matches Android's emulator.exe, regardless of -KeepEmulator (L84-91 intent). L61 'wechat' also matches the WeChat chat app process (guess about process name).
- harmony-l10n-check.js: t('key') present in 7 languages of ExampleStrings.ets; not in CI.

- harmony-port-tables.js: regenerates docs/HarmonyOS.md tables (iOS API from Android-API-Map.md + Swift API regex, demos from WeChat mp example); keeps hand-written col 2 keyed by col1 only (L133-141,164: same key in two groups would share one value - possible). harmony-quality-score.js: Q rows score between markers. Neither in CI.
- harmonyos-center-check.py: hdc uitest dumpLayout; ids <name>-icon/-title/-item; exit 0/1/2; default hdc Windows path.
- install-ios15-simulator.sh, ios15-build.sh (build-for-testing, -Werror=unguarded-availability).
- ios-android-parity.py: table B docs/iOS-Android-Parity.md, floor score; imports android-api-map + ios-api-map.
- ios-api-map.py: Kotlin decl scan of android/placeholder + merged/library -> docs/iOS-API-Map.md; ios-map.json override > reverse api-map > KDoc citation heuristic > TODO. STALE: L5-6 and generated text L287/L290 claim "with its Lottie / PAG / Rive animators" while L32-33 says those modules are gone. Score uses round() (L274,332; also android-api-map.py:233) so can show 100 with TODOs left, contradicting "No TODO is 100" (parity script floors deliberately, :137-138).

- make_svga_scenes.py: dependency-free SVGA 2.x (protobuf+zlib) writer; 6 vector scenes 375x150@30fps 60 frames.
- pod-lint.sh: lib/spec/check-tag/push/xcframework; dealloc_commit hardcoded 4276a6d (L31, matches example Podfiles). L50-51 says push FAILS until CYLAnimatedItem is on trunk -> by that comment release.yml would stop at publish step and never create GitHub release/XCFramework.
- publish-android-native-to-maven-local.sh: publishes placeholder, merged, merged-rive + CYLTabBarController cylutils/cylbadge/cylanimateditem at Cartfile commit. Header CN (L10-11) omits :merged (stale/minor).
- resolve-cyltabbarcontroller-commit.sh: newest committer date on any branch; --write Cartfile/pubspec/Podfile.
- screenshot_sheet.py: stitched sheets with header/captions/footer, PNG text metadata; 1 or 2 columns.
- sync-harmonyos-classifymenu.sh / -cylanimateditem.sh: vendor modules at pinned commit, --check. Gotcha: classifymenu L18-19 and cylanimateditem L28-29: with set -e + pipefail a non-matching grep exits before the error message can print.
- unit-tests.sh: Tests/run-tests.rb, min iOS 15. update-docs-navigation.py: regenerates nav/binding tables in README.md + docs/*.md (top level), --check in CI.

## Suspected defects / stale docs (consolidated; evidence from code; nothing was run)
Behaviour (RN):
1. hudBase.ts:65-72 action names are per-index and one shared native event: two HUD instances that used showComponents both run their component-N on one tap.
2. pagingContainer.ts:33,39: header-less CYLRefreshPaging: pull calls loader directly but refreshing stays false, so native header gets no end signal (container enabled=true). Also if header.beginRefreshing is refused. Test refresh_paging_container.test.ts:104-108 does not cover it. (Inference about native: controlled prop unchanged => no setter.)
3. paging.ts:127-129 + component.ts:408-409: header starts, load() returns silently while footer load in flight -> header stuck (needs exclusivity off or force).
4. component.ts:522,538,551-562: JS auto footer re-arms only via armed release or resetNoMoreData; on Android (no overscroll) it auto-loads once per reset; CYLRefresh.tsx:83-85 says auto footer works everywhere.
5. CYLRefresh.tsx:105,136-139 vs 201-202: refreshOnStartHeader started but never rendered, no contentInset.
6. No-op public options: scrollMode, maxPullDistance, openDuration/openOverOffset ("read by CYLRefresh", component.ts:114-117), CYLRefreshHeader.resetsFooterAfterRefresh (component.ts:427-428). Verified by grep of src.
7. Android secondary-floor: CYLRefreshContainerView.kt:189-199/227-238 lacks iOS's re-apply after close (CYLRefreshContainerView.m:108-110,149-151): secondaryOpen=true sent while closing is a no-op (isOpen still true, core CYLRefreshSecondary.kt:129-142) and lost. closeSecondary while already closing leaves closeAskedByJs set and swallows that close event.
8. (inference) Android installHeader/installFooter (kt:84-112) don't re-apply refreshing/noMoreData after style change; iOS applyState does (.m:263-275,328-342). Android refreshing block has no phase check (kt:86) unlike .m:78-80.
Scripts/CI:
9. free-ram-windows.ps1:62 case-insensitive '^(devecostudio64|Emulator|hdc)$' also matches Android emulator.exe, ignoring -KeepEmulator. L61 'wechat' unanchored (guess: also matches WeChat chat app).
10. ios-api-map.py:274,332 and android-api-map.py:233 use round(): can show 100 with TODO left.
11. check_screenshots.py, harmony-l10n-check.js, RN npm test/typecheck, sync --check: not referenced in .github (grep for first three).
Stale docs:
12. android.yml:59-60 says classifymenu pin c0b183de (feat/glass-backdrop); android/classifymenu.commit is 9b62c229 (verified), as classifymenu-checkout.sh:4 says.
13. "iOS only / Android has no such prop": CYLRefreshContainerView.h:48,51,54,57,84; CYLRefreshContainer.tsx:81; example App.tsx:15-18,22-24; RefreshStylesPage.tsx:33-38; SecondFloorPage.tsx:8 (implies). Contradicted by CYLRefreshContainerManager.kt:74-153.
14. index.tsx:2 "later, the placeholder view"; package.json description; secondary_edge.test.ts:10 "Android sends none".
15. ios-api-map.py:5-6,287,290 still mention Lottie/PAG/Rive animator modules which L32-33 say are gone.
16. android-api-map.py:8-9 says check fails when JSON symbol no longer in headers; frozen snapshot ios-public-api.json symbols still pass (L184-213).
17. Cartfile header says always newest CYLTabBarController commit; ci-build-example.sh:31-33 / ios.yml:222 say pinned (android.yml uses newest).

## Cross-platform differences
- Android refresh container extends CYLRefreshLayout with RN child bookkeeping; iOS is UIView that finds first UIScrollView and sets cyl_header/cyl_footer; detaches on disabled/loadMore off.
- JS-initiated suppression: Android boolean flags; iOS counters + phase check + reapply.
- Default footer: Android auto footer (no second floor unless footerStyle); iOS via style factory classic (back footer per .h:13-15).
- secondaryOpen gated by enabled on iOS (.m:249) not Android. noMoreData while idle: Android noticeNoMoreData, iOS endRefreshingWithNoMoreData (.m:300).
- Secondary event body: Android header sends {}; iOS {edge:'header'}.
- StackHostView restartCount: Android increments even without a stack (kt:50-52), iOS guards (swift:88). Empty scenario string ignored on iOS only. iOS sets accessibilityIdentifier.
- HUD host: Android activity android.R.id.content; iOS topmost presented VC view.
- JS CYLRefresh pull gestures need iOS overscroll.
- CI: Android uses newest CYLTabBarController; iOS pinned.

## Architecture (brief)
RN package = pure TS refresh engine (component/paging/styles + CYLRefresh view) + pure TS placeholder view/attributes + thin bridges to native cores (CYLRefreshContainer, CYLPlaceholderStack, CYLPlaceholderHUD), old architecture only; item.tsx separate entry for CYLAnimationView.

## Coverage
All 108 listed files read in full (every line printed, in 21 contiguous chunks; none truncated). Outside-list peeks (partial, not counted): package.json (full cat), android/classifymenu.commit, Cartfile, Podfile greps, bits of android core CYLRefreshSecondary.kt.

| File | Total lines | Lines read |
|---|---|---|
| .github/dependabot.yml | 11 | 11 |
| .github/hooks/commit-cleaner.py | 172 | 172 |
| .github/workflows/android.yml | 136 | 136 |
| .github/workflows/ios.yml | 372 | 372 |
| .github/workflows/ios15-runtime.yml | 72 | 72 |
| .github/workflows/release.yml | 67 | 67 |
| CrossPlatform/react-native-cylplaceholder/android/build.gradle.kts | 49 | 49 |
| CrossPlatform/react-native-cylplaceholder/android/settings.gradle.kts | 8 | 8 |
| CrossPlatform/react-native-cylplaceholder/android/src/main/kotlin/com/cyl/placeholder/reactnative/CYLPlaceholderHUDModule.kt | 73 | 73 |
| CrossPlatform/react-native-cylplaceholder/android/src/main/kotlin/com/cyl/placeholder/reactnative/CYLPlaceholderPackage.kt | 18 | 18 |
| CrossPlatform/react-native-cylplaceholder/android/src/main/kotlin/com/cyl/placeholder/reactnative/CYLPlaceholderStackManager.kt | 62 | 62 |
| CrossPlatform/react-native-cylplaceholder/android/src/main/kotlin/com/cyl/placeholder/reactnative/CYLPlaceholderStackView.kt | 74 | 74 |
| CrossPlatform/react-native-cylplaceholder/android/src/main/kotlin/com/cyl/placeholder/reactnative/CYLRefreshContainerManager.kt | 185 | 185 |
| CrossPlatform/react-native-cylplaceholder/android/src/main/kotlin/com/cyl/placeholder/reactnative/CYLRefreshContainerView.kt | 367 | 367 |
| CrossPlatform/react-native-cylplaceholder/android/src/test/kotlin/com/cyl/placeholder/reactnative/CYLPlaceholderStackAndHUDTest.kt | 161 | 161 |
| CrossPlatform/react-native-cylplaceholder/android/src/test/kotlin/com/cyl/placeholder/reactnative/CYLRefreshContainerViewTest.kt | 494 | 494 |
| CrossPlatform/react-native-cylplaceholder/example/App.tsx | 81 | 81 |
| CrossPlatform/react-native-cylplaceholder/example/android/app/build.gradle | 120 | 120 |
| CrossPlatform/react-native-cylplaceholder/example/android/app/src/main/java/com/cylexample/MainActivity.kt | 22 | 22 |
| CrossPlatform/react-native-cylplaceholder/example/android/app/src/main/java/com/cylexample/MainApplication.kt | 45 | 45 |
| CrossPlatform/react-native-cylplaceholder/example/android/build.gradle | 32 | 32 |
| CrossPlatform/react-native-cylplaceholder/example/android/cyl-rn/build.gradle | 30 | 30 |
| CrossPlatform/react-native-cylplaceholder/example/android/settings.gradle | 11 | 11 |
| CrossPlatform/react-native-cylplaceholder/example/babel.config.js | 3 | 3 |
| CrossPlatform/react-native-cylplaceholder/example/index.js | 9 | 9 |
| CrossPlatform/react-native-cylplaceholder/example/ios/CYLExample/AppDelegate.swift | 40 | 40 |
| CrossPlatform/react-native-cylplaceholder/example/ios/CYLExample/SceneDelegate.swift | 26 | 26 |
| CrossPlatform/react-native-cylplaceholder/example/ios/make-project.rb | 38 | 38 |
| CrossPlatform/react-native-cylplaceholder/example/metro.config.js | 18 | 18 |
| CrossPlatform/react-native-cylplaceholder/example/pages/ErrorPlaceholderPage.tsx | 68 | 68 |
| CrossPlatform/react-native-cylplaceholder/example/pages/HUDPage.tsx | 67 | 67 |
| CrossPlatform/react-native-cylplaceholder/example/pages/PagingPage.tsx | 82 | 82 |
| CrossPlatform/react-native-cylplaceholder/example/pages/PlaceholderStackPage.tsx | 76 | 76 |
| CrossPlatform/react-native-cylplaceholder/example/pages/RefreshPage.tsx | 93 | 93 |
| CrossPlatform/react-native-cylplaceholder/example/pages/RefreshStylesPage.tsx | 125 | 125 |
| CrossPlatform/react-native-cylplaceholder/example/pages/SecondFloorPage.tsx | 126 | 126 |
| CrossPlatform/react-native-cylplaceholder/example/react-native.config.js | 7 | 7 |
| CrossPlatform/react-native-cylplaceholder/ios/CYLPlaceholderHUDController.swift | 69 | 69 |
| CrossPlatform/react-native-cylplaceholder/ios/CYLPlaceholderHUDModule.swift | 36 | 36 |
| CrossPlatform/react-native-cylplaceholder/ios/CYLPlaceholderReactBridge.m | 32 | 32 |
| CrossPlatform/react-native-cylplaceholder/ios/CYLPlaceholderStackHostView.swift | 130 | 130 |
| CrossPlatform/react-native-cylplaceholder/ios/CYLPlaceholderStackManager.swift | 26 | 26 |
| CrossPlatform/react-native-cylplaceholder/ios/CYLRefreshContainerManager.m | 59 | 59 |
| CrossPlatform/react-native-cylplaceholder/ios/CYLRefreshContainerView.h | 104 | 104 |
| CrossPlatform/react-native-cylplaceholder/ios/CYLRefreshContainerView.m | 408 | 408 |
| CrossPlatform/react-native-cylplaceholder/react-native-cylplaceholder.podspec | 22 | 22 |
| CrossPlatform/react-native-cylplaceholder/src/hud/CYLPlaceholderHUD.ts | 28 | 28 |
| CrossPlatform/react-native-cylplaceholder/src/hud/hudBase.ts | 104 | 104 |
| CrossPlatform/react-native-cylplaceholder/src/index.tsx | 12 | 12 |
| CrossPlatform/react-native-cylplaceholder/src/item.tsx | 74 | 74 |
| CrossPlatform/react-native-cylplaceholder/src/placeholder/CYLPlaceholderStack.tsx | 76 | 76 |
| CrossPlatform/react-native-cylplaceholder/src/placeholder/CYLPlaceholderView.tsx | 141 | 141 |
| CrossPlatform/react-native-cylplaceholder/src/placeholder/attributes.ts | 180 | 180 |
| CrossPlatform/react-native-cylplaceholder/src/placeholder/components.ts | 70 | 70 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/CYLRefresh.tsx | 212 | 212 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/CYLRefreshClassicIndicator.tsx | 67 | 67 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/CYLRefreshContainer.tsx | 190 | 190 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/CYLRefreshPagingContainer.tsx | 32 | 32 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/component.ts | 582 | 582 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/index.ts | 8 | 8 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/notifier.ts | 37 | 37 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/paging.ts | 169 | 169 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/pagingContainer.ts | 60 | 60 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/reactIndex.ts | 5 | 5 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/refreshTypes.ts | 79 | 79 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/secondaryEdge.ts | 11 | 11 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/styles.ts | 192 | 192 |
| CrossPlatform/react-native-cylplaceholder/src/refresh/useCYLRefreshComponent.ts | 15 | 15 |
| CrossPlatform/react-native-cylplaceholder/test/placeholder_attributes.test.ts | 60 | 60 |
| CrossPlatform/react-native-cylplaceholder/test/placeholder_hud.test.ts | 91 | 91 |
| CrossPlatform/react-native-cylplaceholder/test/refresh_component.test.ts | 226 | 226 |
| CrossPlatform/react-native-cylplaceholder/test/refresh_paging.test.ts | 93 | 93 |
| CrossPlatform/react-native-cylplaceholder/test/refresh_paging_container.test.ts | 109 | 109 |
| CrossPlatform/react-native-cylplaceholder/test/secondary_edge.test.ts | 16 | 16 |
| CrossPlatform/react-native-cylplaceholder/test/usage.typecheck.tsx | 108 | 108 |
| scripts/accessibility-tests.sh | 16 | 16 |
| scripts/android-api-map.py | 355 | 355 |
| scripts/animation-tests.sh | 49 | 49 |
| scripts/check_doc_comments.py | 262 | 262 |
| scripts/check_localizations.py | 200 | 200 |
| scripts/check_package_licenses.py | 101 | 101 |
| scripts/check_screenshots.py | 105 | 105 |
| scripts/ci-build-example.sh | 144 | 144 |
| scripts/ci-destination.sh | 28 | 28 |
| scripts/ci-publish-screenshots.sh | 84 | 84 |
| scripts/classifymenu-checkout.sh | 26 | 26 |
| scripts/cyltabbarcontroller-checkout.sh | 26 | 26 |
| scripts/cyltabbarcontroller-xcframework.sh | 106 | 106 |
| scripts/device-tests.sh | 21 | 21 |
| scripts/framework-build.sh | 42 | 42 |
| scripts/free-ram-windows.ps1 | 126 | 126 |
| scripts/harmony-l10n-check.js | 48 | 48 |
| scripts/harmony-port-tables.js | 198 | 198 |
| scripts/harmony-quality-score.js | 55 | 55 |
| scripts/harmonyos-center-check.py | 108 | 108 |
| scripts/install-ios15-simulator.sh | 43 | 43 |
| scripts/ios-android-parity.py | 199 | 199 |
| scripts/ios-api-map.py | 337 | 337 |
| scripts/ios15-build.sh | 19 | 19 |
| scripts/make_svga_scenes.py | 335 | 335 |
| scripts/pod-lint.sh | 87 | 87 |
| scripts/publish-android-native-to-maven-local.sh | 22 | 22 |
| scripts/resolve-cyltabbarcontroller-commit.sh | 68 | 68 |
| scripts/screenshot_sheet.py | 190 | 190 |
| scripts/sync-harmonyos-classifymenu.sh | 48 | 48 |
| scripts/sync-harmonyos-cylanimateditem.sh | 71 | 71 |
| scripts/unit-tests.sh | 17 | 17 |
| scripts/update-docs-navigation.py | 130 | 130 |

Not fully read: none of the listed files.
