# Notes: part-miniprogram-flutter-2 (all under CrossPlatform/wechat-miniprogram-cylplaceholder = MP/)

> **Unverified reading notes.** Written by AI agents from reading commit `1ab14227`; nothing was built, run or tested. Defect and difference claims are unchecked leads (some are guesses), except the ones `docs/Task-Log.md` lists as checked again in the source (those were not reproduced either). Check the current code before acting on any of them.

## Example pages (MP/example/miniprogram/pages)
- pages/refresh: menu of CYLRefresh demos; imports ./menu (SECTIONS; not in my list); navigates into subpackage refresh-demos/<page>?method=&vc=&title= (main pkg 2MB limit). Uses cyl-refresh header normal/footer back; ends after 2s.
- pages/scenario-detail: one catalog scenario; handles actions retry(1200ms Loading then 12 rows)/contactSupport/openSettings(wx.openSetting)/goShopping/chooseManually/done. Interaction toggle works by passing components copy with interactionEnabled:false (+ interactive prop). playback-controls -> loop/speed props, playAll(). Imports components via ../../components/... (synced copy of src, see scripts/sync-example.js).
- pages/scenarios: catalog list, sections README/Permissions/Business/Configurations; custom bottom sheet language menu (ActionSheet max 6). Hardcoded CONFIGURATION_FILES list of /configurations.
- pages/status: cyl-placeholder-status bar + placeholder; modes All/StatusBar/Placeholder/List(=StatusBar+12 rows); applies StatusBar/*.json via CYLPlaceholderConfiguration.readConfigurationFile + CYLPlaceholderStatus.parseStatusConfiguration. wxss imports ../flow-detail/refresh.wxss (verify exists).
- pages/support, text-file: static. plist shipped as <name>.plist.json wrapping JSON string.

## refresh-demos
- refresh-collection: grid examples31/32/horizontal(cyl-refresh-trailer). Suspect: onRefresh and onLoadMore share this.timer and clearTimeout it -> one pending end is cancelled if both overlap within 2s (refresh-collection.js:~66-82); depends whether cyl-refresh permits concurrency (check). pages/refresh/refresh.js:28-33 shares this.timer without clearing (only last cleared on unload; minor).
- refresh-easy: flutter_easy_refresh samples via cyl-refresh props header/footer/header-trigger/footer-trigger/secondary-offset/behind/scroll-mode; methods endRefreshing, endFooterRefreshing, endRefreshingWithNoMoreData, resetNoMoreData, beginRefreshing, scrollToBottom, measureContent, get/setScrollTop. onReady setTimeout(scrollToBottom) untracked (minor).
- refresh-i18n: CYLRefresh.registerStrings(code, table|null), setLanguageCode (global; reset on unload).
- refresh-styles: DIY slots header/footer with style-canvas (canvas renderers) or cyl-svga; statechange event {part,state,percent} drives. setupFor(method).
- renderers contract: {height, primary, accent, stretch, triggerRate?, create(), status(mem,old,now,v), draw(ctx,v,mem), animating?(mem,v)}; v = {w,h,expand,percent,status,part,now,dt,primary,accent}. States Idle/Pulling/Release/Releasing/Refreshing/Finishing.
  bezier-circle, bezier-radar (also footer), delivery (VectorImage SVG paths), dropbox, fly, game-battle-city (auto-AI player; reuses game-hit-block SCENE/drawStart/drawPlaying/drawDoors).

- renderers cont.: material (also footer), original (iOS6 drop), phoenix (has layout()), rive.js = canvas stand-ins for 6 Rive packages via forFile(name,height,min); store-house; taurus; wave-swipe; index.js maps RENDERERS (+Rive*; `names` list includes 'Classics' which has no renderer — handled by setupFor fallback).
- style-canvas/index.js: maps cyl-refresh state→status: 'Pulling'(cyl)→'Release', percent>0→'Pulling'; calls status(..,'Releasing') before Refreshing; 'Finishing' passed as old. Canvas removed once Idle&&percent<=0, so finish animations (bezier-radar ripple, taurus finish) likely never visible (inference). Unknown kind falls back to RiveSpace.
- util.js parseColor/alpha/mix/Animator/ease; vector.js SVG path parser + VectorImage (arc flags must be space/comma separated).
- refresh-table: MJRefresh examples 01-57 via exampleSetup; onRefresh & onLoadMore share this.timer with clearTimeout (same pattern as refresh-collection) (see cyl-refresh finding below: only the load-more completion is lost)
- refresh-web: native stand-in for WKWebView demo. refresh-test: blank close page.

## refresh-engines, utils, widgets, scripts
- animation-detail: cyl-animated-item with all 4 engine generics; wasm paths under /refresh-engines/libs; replays every 4s unless loop. imports ../../pages/animations/animation_list.
- refresh-icon-demo: setupFor from pages/refresh-icons/setups; playIconsFromStart(); onRefresh/onLoadMore share this.timer w/ clearTimeout (same pattern).
- utils/l10n: example strings tables + CYLPlaceholderLocalization.setLanguage; setLanguage reLaunches. utils/page showTab/later; tabs.js CYLTabBarController-style config (5 tabs + plus at index 3). widgets/playback-controls: events playall/speedchange/loopchange.
- scripts: import-android-resources (android/placeholder res -> src/cyl-placeholder locales .json/.js, images, cyl_images.js); import-example-strings; import-refresh-strings (iOS CYLRefresh.strings -> src/cyl-refresh/locales); import-example-animations (generates pages/animations/animation_list.js; rmSyncs assets/animations; needs CYLTabBarController checkout for SVGA); sync-cyl-animated-item (git show at Cartfile-pinned commit; copied files never edit); sync-example (src -> example/miniprogram/components; libs; PAG/Rive -> refresh-engines/assets *.bin); success-timing-screenshots (miniprogram-automator).

## src: animation-placeholder, HUD, status
- cyl-animation-placeholder: no-op engine default, emits error once (upstream copy).
- cyl_placeholder_hud.js: pure state machine; states Hidden/Loading/Progress/Success/Error/Info/Image/Custom; styles, masks; activityCount, graceTimeInterval, dismiss timers; displayDuration=clamp(len*0.06+0.5, min1.5, max5); viewState; injectable timers.
  DEFECT: _present (~l.200) cancels only _dismiss, not _grace; showProgress/showScenario/showComponents don't cancel _grace -> pending grace timer from showWithStatus later overwrites them with Loading (check Android parity/test). Also a show before dismiss timer fires drops dismiss completion.
- HUD component: .hud property, events action/touch/appear/disappear; fade timer. status component: bar, showsWhenOffline watches wx network; events statustap/networkchange/configerror.
- cyl_animated_icon.js: cylResolvePath, cylIconSource.

## src/cyl-placeholder core
- cyl_scenario_catalog.js: 35 scenarios (ObjC enum order), actions same strings as iOS/Android; componentsForScenario → plain component objects (icon/text/hint/button/separator); main icon gets first CYLPlaceholder*.json; animationLoopsByDefault word list; scenarioNamed/actionNamed; snake('HUD')='h_u_d'.
- cyl_configuration.js: parse/componentWithDictionary/readConfigurationFile(.json,.plist,.plist.json)/parsePlist; types icon/hint/button/separator/item (NOT 'text', which catalog emits); only .json animation kept (pag/riv/gif silently dropped though cyl-placeholder can play them with engines).
  DEFECT: its snake() maps 'CYLPlaceholderScenarioHUDTitle' -> 'scenario_hud_title' but keys use 'scenario_h_u_d_title' (catalog snake). Same in cyl_status textKey. 
- cyl_status.js: display All/StatusBar/Placeholder/None; statusBarFromConfiguration; parseStatusConfiguration.
- cyl_localization.js: en fallback; resolveLanguage. cyl_placeholder.js: aggregate export + CYLPlaceholderLocalization.
- index.js component: props scenario/components/configuration/animated/loop/speed/restartToken/interactive/compact; events action{action,scenario,index} configerror; methods playAll/restartAnimation/reload; relation ancestor cyl-refresh (hides its footer). repeatCount>1 replay via animationcomplete.

## cyl-refresh core
- cyl_refresh.js: states Idle/Pulling/Refreshing/NoMoreData; sizes 54/44/60; global languageCode+listeners, registerStrings, texts, lastUpdatedText, scrollModeFor, autoFooterLoadsOnDragEnd(slop 10), iconForState.
- index.js component (header normal/animation/cupertino/listener/diy/none; footer auto/back/cupertino/diy/diyBack/none; events refresh/loadmore/secondary/pull/statechange/scroll). Header uses native scroll-view refresher. _beginFooter refuses while header refreshing; _beginHeader does NOT check footer. endRefreshing() ALSO resets a Refreshing footer to Idle (index.js endRefreshing) — differs from MJRefresh (unverified vs iOS); relation hides footer when cyl-placeholder inside.
  => in demos sharing this.timer (refresh-table.js onRefresh, refresh-collection.js, refresh-icon-demo.js), a pull during load-more cancels the load-more completion (rows not appended in collection/icon-demo; NoMoreData/footerHidden never applied).
  DEFECT: endRefreshing with finishDuration schedules _later fold timer never cancelled; beginRefreshing() during the finish phase is then folded (triggered:false,pull:0) by the stale timer while headerState=Refreshing.
  Observation: _autoFooterDragEnd ignores autoTriggerTimes (and automaticallyRefresh, intentional per comment).

## trailer, src/index, tests
- trailer/index.js: horizontal scroller; props height, pagingEnabled, trailerWidth 60, autoEnd; event trailer, statechange.
- src/index.js = cyl_placeholder + cyl_refresh exports (package main).
- tests (node:test): animated_icon (copy matches Cartfile commit; all icons via cyl-animated-item; reads src/*/index.json), animations (animation_list), catalog (parity w/ Android CYLPlaceholderScenario.kt, 35 scenarios, locales), configuration (Android example configs, plist), cyl_animated_item (upstream copy), hud (fake timers; no grace+showProgress case), package (no folder require / no spread require), refresh (texts, drag rule, placeholder relation, wxml regexes; no finishDuration/concurrency/trailer tests), refresh_easy_scroll_mode (loads page with fake Page; reads menu.js), status.

## Suspected defects / stale docs (static reading only, nothing run)
1. src/cyl-refresh/trailer/index.js:46-48,63,69 — _atEnd() returns true while _scrollWidth/_viewWidth unmeasured, so on the first touch _touchX is fixed at touch start and never re-checked; first left swipe from page 0 of >=120px (pull=0.5*dx>=60) in the 5-page pager would arm/fire trailer. (inference from code)
2. src/cyl-refresh/index.js:386 + 355 — finish-phase fold timer not cancelled; beginRefreshing() within finishDuration gets folded (triggered:false,pull:0) by stale timer. Same list also never prunes _timers; footer timer :427 can clear a newer footerFinishing early.
3. src/cyl-placeholder-hud/cyl_placeholder_hud.js:96-136,193-194 — showProgress/showScenario/showComponents don't cancel pending _grace; grace Loading later overwrites. SAME in Android hud/CYLPlaceholderHUD.kt:333-404 (only showTimed:371 and dismiss:424 remove graceRunnable) = shared.
4. refresh-table.js:97,121 / refresh-collection.js:73,82 / refresh-icon-demo.js:38,47 — shared this.timer; header can begin while footer refreshing (cyl-refresh/index.js _beginHeader:355 doesn't check footer), cancelling load-more completion (collection: 5 cells lost; icon-demo: rows lost; table: NoMoreData/footerHidden lost). Footer is not stuck because endRefreshing resets it (index.js:377).
5. cyl_configuration.js:16-21 and cyl_status.js:51-57 — textKey 'CYLPlaceholderScenarioHUDTitle' → 'scenario_hud_title' but resource is scenario_h_u_d_title (locales/en.js; Android strings.xml:84). Android CYLPlaceholderConfiguration.kt:32 snake has same split => shared.
6. cyl_configuration.js:122 comment "Only Lottie files play" drops pag/riv/gif animation, while cyl-placeholder/index.js documents PAG/Rive/SVGA engines + GIF (stale or limitation). Parser rejects 'text' type which catalog emits (catalog :283) — can't round-trip.
7. example pages/refresh/menu.js:1 (NOT in my list, read via cat) says "66 rows"; counted 74 (6+11+3+2+1+8+34+9).
8. cyl-refresh/index.js:49-54 — headerIcons doc comment sits above iconSpeed (two stacked doc blocks).
9. cyl-refresh/index.js:402 autoTriggerTimes limit not applied in _autoFooterDragEnd (:304) — drag-up at end loads past limit (may be intended).
10. style-canvas/index.js:79-82 — canvas hidden/destroyed once Idle&&percent<=0, so renderers' finish effects (bezier-radar ripple, taurus fly-out) likely never visible; onTouch (:163) is dead: no renderer defines touch. (inference)
Minor: status.js:130 display 'none' highlights Placeholder segment; refresh-easy.js onReady setTimeout untracked.

## Cross-platform differences
- Style renderers say the mini program header cannot be pulled past its open height and gets no touches (renderer comments); games auto-play instead of scroll control; Rive styles are canvas stand-ins; PAG/Rive only in subpackage; web-view demo is native mock; ActionSheet 6-item limit, system Cancel not localizable; plist shipped as .plist.json; locales .js twins.
- Only .json animation honored by configuration/catalog main icon (that iOS/Android play PAG/Rive/GIF there is taken from MP comments, not checked).
- cyl-refresh endRefreshing() also ends a refreshing footer (index.js:377) (iOS behaviour not checked).
- Android HUD has progressAnimationFileName/successAnimationFileName/successImage etc.; JS HUD lacks these. Android showProgress coerces negative to 0 (kt:354), JS treats negative as indeterminate.
- Filename note: part is "miniprogram-flutter" but list contains no Flutter files.

## Coverage
All 115 listed files read in full (17 sequential chunks of concatenated full content, no truncation markers). 456,174 chars. Line counts are newline-split counts (a trailing newline adds 1). menu.js, Android HUD kt excerpts etc. were extra spot-checks, not listed files.
| file | total lines | lines read |
|---|---|---|
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/refresh/refresh.js | 35 | 35 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/refresh/refresh.wxml | 21 | 21 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/refresh/refresh.wxss | 3 | 3 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/scenario-detail/scenario-detail.js | 109 | 109 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/scenario-detail/scenario-detail.wxml | 23 | 23 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/scenario-detail/scenario-detail.wxss | 9 | 9 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/scenarios/scenarios.js | 149 | 149 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/scenarios/scenarios.wxml | 36 | 36 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/scenarios/scenarios.wxss | 17 | 17 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/status/status.js | 144 | 144 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/status/status.wxml | 37 | 37 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/status/status.wxss | 17 | 17 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/support/support.js | 20 | 20 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/support/support.wxml | 5 | 5 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/support/support.wxss | 7 | 7 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/text-file/text-file.js | 26 | 26 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/text-file/text-file.wxml | 5 | 5 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/pages/text-file/text-file.wxss | 7 | 7 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-collection/refresh-collection.js | 99 | 99 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-collection/refresh-collection.wxml | 25 | 25 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-collection/refresh-collection.wxss | 17 | 17 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-easy/refresh-easy.js | 252 | 252 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-easy/refresh-easy.wxml | 25 | 25 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-easy/refresh-easy.wxss | 23 | 23 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-i18n/refresh-i18n.js | 89 | 89 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-i18n/refresh-i18n.wxml | 20 | 20 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-i18n/refresh-i18n.wxss | 3 | 3 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/refresh-styles.js | 214 | 214 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/refresh-styles.wxml | 38 | 38 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/refresh-styles.wxss | 17 | 17 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/bezier-circle.js | 216 | 216 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/bezier-radar.js | 193 | 193 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/delivery.js | 97 | 97 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/dropbox.js | 184 | 184 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/fly.js | 228 | 228 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/game-battle-city.js | 147 | 147 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/game-hit-block.js | 160 | 160 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/index.js | 42 | 42 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/material.js | 172 | 172 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/original.js | 154 | 154 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/phoenix.js | 109 | 109 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/rive.js | 228 | 228 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/store-house.js | 125 | 125 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/taurus.js | 250 | 250 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/renderers/wave-swipe.js | 308 | 308 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/style-canvas/index.js | 172 | 172 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/style-canvas/index.wxml | 6 | 6 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/style-canvas/index.wxss | 4 | 4 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/util.js | 74 | 74 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-styles/styles/vector.js | 247 | 247 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-table/refresh-table.js | 149 | 149 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-table/refresh-table.wxml | 35 | 35 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-table/refresh-table.wxss | 13 | 13 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-test/refresh-test.js | 14 | 14 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-test/refresh-test.wxml | 4 | 4 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-test/refresh-test.wxss | 2 | 2 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-web/refresh-web.js | 63 | 63 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-web/refresh-web.wxml | 35 | 35 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-demos/refresh-web/refresh-web.wxss | 33 | 33 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-engines/animation-detail/animation-detail.js | 55 | 55 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-engines/animation-detail/animation-detail.wxml | 21 | 21 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-engines/animation-detail/animation-detail.wxss | 9 | 9 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-engines/refresh-icon-demo/refresh-icon-demo.js | 56 | 56 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-engines/refresh-icon-demo/refresh-icon-demo.wxml | 25 | 25 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/refresh-engines/refresh-icon-demo/refresh-icon-demo.wxss | 5 | 5 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/utils/l10n.js | 83 | 83 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/utils/page.js | 21 | 21 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/utils/tabs.js | 55 | 55 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/widgets/playback-controls/index.js | 52 | 52 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/widgets/playback-controls/index.wxml | 18 | 18 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/example/miniprogram/widgets/playback-controls/index.wxss | 9 | 9 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/scripts/import-android-resources.js | 34 | 34 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/scripts/import-example-animations.js | 166 | 166 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/scripts/import-example-strings.js | 43 | 43 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/scripts/import-refresh-strings.js | 20 | 20 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/scripts/success-timing-screenshots.js | 101 | 101 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/scripts/sync-cyl-animated-item.js | 82 | 82 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/scripts/sync-example.js | 85 | 85 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-animation-placeholder/index.js | 56 | 56 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-animation-placeholder/index.wxml | 3 | 3 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-animation-placeholder/index.wxss | 5 | 5 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder-hud/cyl_placeholder_hud.js | 216 | 216 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder-hud/index.js | 68 | 68 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder-hud/index.wxml | 40 | 40 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder-hud/index.wxss | 27 | 27 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder-status/index.js | 94 | 94 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder-status/index.wxml | 13 | 13 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder-status/index.wxss | 16 | 16 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder/cyl_animated_icon.js | 45 | 45 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder/cyl_configuration.js | 298 | 298 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder/cyl_localization.js | 69 | 69 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder/cyl_placeholder.js | 13 | 13 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder/cyl_scenario_catalog.js | 388 | 388 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder/cyl_status.js | 104 | 104 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder/index.js | 188 | 188 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder/index.wxml | 47 | 47 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder/index.wxss | 30 | 30 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-refresh/cyl_refresh.js | 184 | 184 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-refresh/index.js | 459 | 459 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-refresh/index.wxml | 83 | 83 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-refresh/index.wxss | 37 | 37 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-refresh/trailer/index.js | 91 | 91 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-refresh/trailer/index.wxml | 15 | 15 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-refresh/trailer/index.wxss | 12 | 12 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/src/index.js | 6 | 6 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/test/animated_icon.test.js | 140 | 140 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/test/animations.test.js | 32 | 32 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/test/catalog.test.js | 156 | 156 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/test/configuration.test.js | 101 | 101 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/test/cyl_animated_item.test.js | 255 | 255 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/test/hud.test.js | 140 | 140 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/test/package.test.js | 57 | 57 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/test/refresh.test.js | 185 | 185 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/test/refresh_easy_scroll_mode.test.js | 72 | 72 |
| CrossPlatform/wechat-miniprogram-cylplaceholder/test/status.test.js | 44 | 44 |
Not fully read: none.
