# Folder instructions

## Tag: macOS-only scenario (`macos`)

Aggregated placeholder demo, written in Swift: a CYLTabBarController tab bar with a plus button, modeled on
CYLTabBarController's Objective-C demo. It only calls the library's core API; scenario structure, texts and animations
belong to the core.

| Tab | File | What it shows |
| --- | --- | --- |
| Scenarios | `Sources/CYLScenarioListViewController.swift`, `CYLScenarioDetailViewController.swift` | Every `CYLPlaceholderScenario` of `CYLPlaceholderScenarioCatalog` (README screenshots, then business cases); each row pushes `CYLPlaceholderStackView(scenario:actions:)` with handlers for retry, contact support (pushes a page), open settings, go shopping and done. The 🌐 button at the top switches the language. |
| Animations | `Sources/CYLAnimationListViewController.swift` | Every file of `CYLTableViewPlaceHolder.bundle/Animations`, by engine; "Sources" shows `NOTICE.animations`. |
| Flows | `Sources/CYLFlowListViewController.swift` | Switching states (#3), keeping the table header (#17) and section headers (#16), refresh controls (#8), a scrollable placeholder, a collection view (#11). |
| Feed | `Sources/CYLFeedViewController.swift` | Loading, alternately failing refresh with a Retry scenario, load more. |
| Refresh (not a tab: the first entry of Scenarios) | `Sources/CYLRefreshExampleViewController.swift` | MJRefresh's example layer in Swift on the CYLRefresh API. |
| Web (not a tab: section web of Scenarios) | `Sources/CYLWebPlaceholderViewController.swift` | The web version of the placeholder view (`CrossPlatform/web-cylplaceholder`, folder references `src` and `example`) in a WKWebView: empty list, Retry, Clear. Launch argument `-CYLWebPlaceholderPage` opens it. |
| Plus button | `Sources/CYLScenarioTabBarController.swift` (`CYLPublishViewController`) | The plus button's own page (`plusChildViewController`): the Uploading scenario, then Success with a Done button that goes back to Scenarios. |

- Tab bar: created the examples' default way (root `instructions.md`, "Integrating CYLTabBarController in the
  examples") from `Sources/CYLScenarioExample.bundle/TabBar/tabbar.json` with `try CYLTabBarController(configurationFile:)`
  (context `CYLScenarioExample`). The file lists the four tabs in order (`CYLTabBarItemPageIdentifier` scenarios,
  animations, flows, feed) and the plus button (`CYLTabBarControllerPlusButton`: title, the teal image asset `CYLScenarioPlusButton` (an SVG in
  `Sources/Assets.xcassets`, original rendering, so Liquid Glass's stand-in shows the same color when its page is selected),
  page `publish`, `CYLPlusButtonIndexInTabBar` 2, the middle of four tabs, `CYLPlusButtonCenterYOffset` -24 so it
  bulges). Titles are keys of `CYLScenarioExample.strings`, translated by CYLTabBarController
  (`CYLTabBarControllerLocalization` with the example bundle's table) in the language `CYLScenarioLanguage.select(_:)` sets.
  `CYLScenarioTabBarController.registerPages()` registers each page identifier in `CYLTabBarPageRegistry.shared`; code
  only adds what the file cannot hold (the plus button's localized accessibility label and the `plusButton`
  accessibility identifier). **Never add a fifth tab on iOS:** the plus page is a view controller too, an iPhone's
  tab bar shows at most five, and a sixth moves the last tabs into UIKit's More on every style (Feed and Refresh until
  2026-12-11; the owner then chose four tabs). The core cannot show six: a regular horizontal size class does it on iOS
  17.5 but not on iOS 26.5. Android keeps five tabs (`CYLTabBarControllerShowsAllTabs`), HarmonyOS and the mini program
  too. To change a tab, edit the file and its provider together.

- Look (`Sources/CYLScenarioStyle.swift`, the one shared place; rule `examples`, "Liquid Glass first, a flat switch, and
  the page gradient"): the "Liquid Glass" switch at the top of the Scenarios tab is on at every launch; off rebuilds the
  root with flat tags, flat section cards and CYLTabBarController's flat style (`tabbar.json` says `liquidGlass`, the code
  replaces it with `flatDesign`, which needs the `CYLTabBarController/CYLFlatDesignTabBar` subspec). The tag list,
  Feed, Refresh and plus pages have a two-color gradient that follows the appearance while the app runs: light mode
  `#A6FEE7` to `#B8B8CA` with dark content, dark mode `#00033F` to `#005769` with light content (`palette(for:)`,
  `statusBarStyle(for:)`; the rule says where the colors come from). Nothing forces an appearance; the backdrop applies its
  layer colors again in `traitCollectionDidChange`, and the tag list pages restyle their tags (static icon colors).
  `CYLScenarioBackdropView` draws the gradient and two waves over its lower part
  (Core Animation, one wavelength per loop, 9 s and 7 s in opposite directions; added only while in a window and again on
  return from the background; hidden with Reduce Motion). Pushed detail pages and UIKit's More page keep the system background. **Open (flat style
  breaks the rule's "hides no content"):** at the end of the Scenarios list the plus circle covers the bottom ~12 pt of
  the last row, about 22 pt wide on each of its last tag and the fold control (measured 2026-11-30). The owner's "leave
  it" decision was for Liquid Glass, where nothing was visibly covered; it does not cover this. **Decided 2026-12-25 (owner):** "No, only the bar; the button may overlap" (docs/Refresh-Styles.md, "Footer area under a tab bar"), so the overlap is allowed.
- Tag list pages (`Sources/CYLTagListScreen.swift`) fill the whole screen: the list is pinned to the view's edges and
  the safe area, which already includes the tab bar, becomes its content inset. Never shorten the list's frame to stay
  clear of the tab bar or the plus button (it cuts the rows off in a straight line; fixed 2026-11-30). The plus button's
  30 pt bulge above the bar is NOT in the safe area: at the end of a list the section card's bottom padding keeps the
  circle off the last row, but their tap frames overlap by 8 pt (CYLTabBarController's owner chose to leave this as it is, 2026-11-30).
- Open `Example-Scenarios.xcodeproj`; Swift Package Manager resolves everything (no CocoaPods). The project references the
  repository root (`../..`, product `CYLTableViewPlaceHolder`), the mirrors `CYLTabBarController-Swift` (products
  `CYLTabBarController`, `CYLAnimatedItem`) and `CollectionViewClassifyMenu-Swift`, and the local package
  `Packages/CYLScenarioEngines`, which only turns on the engine traits `Lottie`, `Rive`, `PAG` and `SVGA` (an Xcode project
  file cannot name traits on every Xcode this example builds with). GIF needs no trait.
- Language switch (`Sources/CYLScenarioLanguage.swift`): sets `CYLPlaceholderLocalization.language`,
  `CYLRefreshConfig.default.languageCode` and `CYLSetLocalizationLanguage`; the window's
  `cyl_setRootViewControllerProvider` (`CYLScenarioAppDelegate.swift`) rebuilds the whole interface.
- Text: scenario texts come from the core bundle. The demo's own texts live in `Sources/CYLScenarioExample.bundle`
  and are read only through `CYLScenarioLocalizedString(_:)` with a `CYLScenarioL10n` key
  (`Sources/CYLScenarioLocalization.swift`); add a key to the enum and to all seven `.strings` files, then run
  `python3 scripts/check_localizations.py`.
- Configuration files: `Sources/CYLScenarioExample.bundle/Configurations/*.json|plist`, listed in the last section of the
  Scenarios tab and opened by `Sources/CYLConfigurationViewController.swift` with `CYLPlaceholderStackView(contentsOf:actions:)`.
  A file that uses the example's own texts marks them `exampleTitleKey` (a `CYLScenarioL10n` raw value); the example
  resolves them and calls `CYLPlaceholderStackView(configuration:actions:)`. Add a file to add a demo; the format is in
  `docs/Placeholder-Scenarios.md`.
- `Sources/CYLScenarioExample.bundle/Animations/`: animations without a placeholder meaning (a mascot, a scene,
  widget demos), kept out of the core bundle; listed last in the Animations tab and played by file path. Record each
  file in that folder's `NOTICE.animations`.
- The detail page's "Tap: on/off" button sets every component's `tapInteractionEnabled` (each component's own API).
- To add a scenario, add it to the core (`CYLPlaceholderScenario.h/.m`, core strings, tests); the list picks it up.
- The Xcode project (objectVersion 46) lists the Swift files explicitly; add a new file to the `ExampleScenarios`
  target.
- The app icon and launch screen come from CYLTabBarController (MIT); keep `LICENSE.third-party`. Inherit the
  repository instructions.
