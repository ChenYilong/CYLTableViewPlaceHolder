# Example demo scenario (`examples`)

Full text of the `examples` rules. Summaries: [instructions.md](../../instructions.md) and [AGENTS.md](../../AGENTS.md),
heading "Tag: Example demos". English only. The same rule lives in CollectionViewClassifyMenu
(`docs/instructions/examples.md`, "Sectioned lists in demos use the tag list") and its contract for the long press is in
`docs/tag-long-press-action.md` there.

## Sectioned lists in demos use the tag list (owner's rule, 2026-11-25)

- When an example (demo) screen needs a list with section groups, such as a table view with sections, a list with
  section headers or an inset-grouped list, build it with CollectionViewClassifyMenu's tag list (`CYLTagListView`,
  `CYLTagListState` on HarmonyOS) instead of the platform's own grouped list:
  - One tag list; one section per group; the section title is the section header.
  - A tag shows only the **main title and the icon**; the secondary line (detail, subtitle) is not drawn in the tag.
  - **Tags use the Liquid Glass style**: set the style's background style to the core's Liquid Glass value
    (`style.backgroundStyle = CYLTagBackgroundStyle.liquidGlass` on HarmonyOS; the same style key on the other platforms). The core
    draws glass where the device supports it and falls back to a flat tag elsewhere; never fake glass in an example. Set the style
    in one shared place per example, and make the glass visible in captures (a colorful background behind the list when the page
    background is plain).
  - **Every section header has a title**: a group without a natural title gets a localized one (never an empty header).
  - **Colourful page, library plate.** The page behind the list is colourful (a gradient or an image, set in one shared place per example; on a page behind a CYLTabBarController it is the two-color gradient of "Liquid Glass first, a flat switch, and the page gradient" below). The library draws the plate itself, one Liquid Glass card per section (sectionStyle insetGrouped, the default, with sectionBackgroundStyle = liquidGlass); the example draws no plate.
  - **Headers and icon colours.** Long headers use headerMaxLines 2 (a named constant); icon colours are static colours passed through the item style (menuStyleForItem + setIconColor), template images, never .alwaysOriginal.
  - **The tail fold control is itself a Liquid Glass tag**, icon only (the same tag background style as the other tags).
  - **The board is Liquid Glass too, on a gradient page.** The example's tag list sets, in ONE place (its style builder):
    tag background style `liquidGlass`, section (board) background style `liquidGlass` (`sectionBackgroundStyle`, the rounded card
    of the default look), a CLEAR list background and an explicit `tintColor` for the built-in header and fold views when the page
    behind is a fixed color. The whole demo page background is a GRADIENT behind the list, to test the see-through of the glass.
  - **Fold with the tail control, icon only.** A section with more rows than `defaultVisibleRows` folds with the core's **tail**
    fold control: the last tag of the section is the expand / collapse button and shows only the chevron icon, with no More / Less
    text (`foldControl` position `tail`, content `icon`: `CYLMenuFoldControlPosition.tail` + `CYLMenuFoldControlContent.icon`,
    JSON `"foldControl": {"position": "tail", "content": "icon"}`). Never use the header trailing More / Less control in an example.
  - A tap on a tag does exactly what a tap on the replaced cell did (open the screen). The tag does not stay selected.
  - A **long press** shows the secondary line in a small floating callout with an arrow, through the tag list's
    long-press action API (`menuSubtitleForItem` / item key `subtitle`, `longPressAction` `"callout"`). Never draw a popup
    in the example.
  - **Tag width is adaptive**: leave `numberOfItemsPerRow` at 0 so a tag is as wide as its content and a row holds as many
    tags as fit; never fix a number of tags per row in a demo.
  - A title that does not fit one line wraps with the style's `titleMaxLines` (default 1; any number; every line shown with the
    named constant `CYLTagTitleMaxLinesUnlimited`, never a literal such as 0 or 999). The app picks the number; the
    placeholder example uses 3.
- If the tag list lacks an API the example needs, add it to CollectionViewClassifyMenu first (core first), then use it.
- This repository holds only the example: it vendors CollectionViewClassifyMenu's HarmonyOS modules at a pinned commit
  (the commit is in `classifymenu.commit` and in the copy's `UPSTREAM_COMMIT`, copied by `scripts/sync-harmonyos-classifymenu.sh`; never edit the copy by hand) and keeps `cylanimateditem` at the commit those modules need.
- After a change like this, ask for (or run) the contact-list long-press reordering check in CollectionViewClassifyMenu:
  reordering is the tag list's built-in `reorder` long-press action and must stay unchanged.

## Liquid Glass first, a flat switch, and the page gradient (owner's rule, 2026-11-30)

- **Tag lists use Liquid Glass first**: tags and section boards use the core's Liquid Glass background style.
- **CYLTabBarController uses its Liquid Glass style first**: set the style explicitly (`tabBarStyleType = .liquidGlass`,
  configuration value `"liquidGlass"`, or the platform's equivalent), never rely on the default.
- **A switch changes between flat and liquid.** An example that has a tag list or a CYLTabBarController offers a switch
  that a tap flips between flat and Liquid Glass. **Liquid is shown first** (the state of a first launch). One switch
  changes the tag lists and the tab bar together, and its label is localized. The choice lasts until the app is closed:
  every launch starts in Liquid Glass. Set
  the style in one shared place per example. Use each core's own style API; if a core cannot switch, add it to the core
  first (CYLTabBarController or CollectionViewClassifyMenu); never imitate either style in an example. Flat style must
  not hide content under the tab bar.
- **The page behind CYLTabBarController is a two-color gradient**, defined in one shared place per example and used by
  its tab pages, with one pair of colors for light mode and one for dark mode.
  - **Principle: light mode has a pale base, dark mode a deep base (owner's rule, 2026-11-30).** The two backgrounds must
    differ clearly. Otherwise the components cannot be tested over both: how they look on top of a light and of a dark
    background is the point of the page.
  - **Switch by itself:** when the system switches between light and dark while the app runs, the background changes at
    once, without a restart or a tap, and so do the waves, status bar, navigation bar, text, icons and tab bar. Never
    force one appearance on these pages. Colors that do not follow the appearance by themselves (layer colors, static
    icon colors, cached styles) are applied again when it changes.
  - **Light mode:** `#a6fee7` (mint) at the top left to `#b8b8ca` (gray lavender) at the bottom right, both measured on
    2026-11-30 from the light screens of the owner's reference screenshot (its lowest visible point reads `#b6becc`; the
    end color is extrapolated to the corner). The owner chose the screenshot over the app icon's colors, which were asked
    for first. The values are recorded here; the screenshot is not part of this repository.
  - **Dark mode:** from `#00033f` to `#005769`. The sources are the custom colors of the iTerm2 profile that the iTerm2
    running on macOS uses (read 2026-11-30): `#00033f` (Background Color) and `#00ffbc` (Foreground Color). The gradient
    starts at the first and ends **a third of the way** to the second: ending at the full foreground color leaves the
    lower half of the page bright, which breaks the deep-base principle.
  - **Check on screen:** switch the appearance while the app runs, on a tag list page, a plain list and the plus page, in
    Liquid Glass and in flat style, including a tab that was hidden during the switch.
  - **The background moves, as waves (owner's rule, 2026-11-30):** visible wave shapes travel across the gradient and
    loop without a seam. Use the colors of the current appearance, partly transparent (light: its two gradient colors;
    dark: the two source colors, faint enough to keep the base deep), keep the crests in the lower part so the title and
    the status bar stay on the plain gradient, and move slowly (several seconds for one wavelength). Draw them in the
    same shared place as the gradient. Let the platform's animation system run them (iOS: Core Animation, one wavelength
    per loop; no frame timer or display link), only while the page is on screen, and **start them again when the app
    returns from the background**. **With Reduce Motion (or the platform's equivalent) show the still gradient without
    waves**, also when the setting changes while the app runs. Check on screen: two frames at different times differ,
    the waves still move after a return from the background, and nothing moves with Reduce Motion.
  - **Only a macOS session reads the dark mode source colors.** A session on Windows (or any machine without that iTerm2) **forwards the task to
    a macOS session** and uses the values recorded here; it never invents or samples colors itself.
  - **How to read them (macOS):** take this session's profile name from the running iTerm2 (`it2 session get-var
    profileName --session <the id in ITERM_SESSION_ID>`; the `ITERM_PROFILE` environment variable can be out of date),
    then read only that profile's Background Color and Foreground Color keys (`~/Library/Preferences/com.googlecode.iterm2.plist`,
    `New Bookmarks`; or its file in iTerm2's `DynamicProfiles` folder).
  - **Reading outside the repository:** this rule is the owner's authorization (tag `file-scope`) for those profile names
    and color keys only. Do not read, print or commit anything else from those files, and do not put profile names in
    documents. Read them again when the owner asks for the current colors, then update the values here.

## WeChat mini program AppID and who develops it (owner's rule, 2026-12-01)

- **Where the AppID is (the owner's Windows machine):** the `appid` field of
  `C:\w\cvcm-b\CrossPlatform\wechat-miniprogram\project.private.config.json`.
- **How to use it:** copy only that field into the git-ignored `project.private.config.json` of the mini program package
  (`CrossPlatform/wechat-miniprogram-cylplaceholder/`). Keep `touristappid` in the committed `project.config.json`.
- **Reading outside the repository:** this rule is the owner's authorization (tag `file-scope`) for that one file's
  `appid` field only. Do not print the value, commit it, or write it into documents, logs or messages; crop DevTools
  captures to the simulator so that no panel shows it. Read nothing else from that folder.
- **Who develops it:** mini program development and WeChat DevTools runs belong to a `Win…` session. A `Mac…` session
  forwards such a task to a `Win…` session, with this rule.
- **If DevTools still answers `APPID_ERROR`:** follow the error guide of the `wechatide` skill (retry once with the same
  parameters), then stop and tell the owner; open the project from a long path, not an 8.3 short path, with a
  configuration file that has no byte order mark.

## The cover on the first tab shows the app's own icon (owner's rule, 2026-12-01)

- **What it replaces:** every resource named `home_select_cover` (the round "淘" image that covers the first
  CYLTabBarController tab) is replaced by a copy of that app's own icon, under the same resource name; the "淘" image is
  removed. Keep each file's pixel size per scale, and the size, position and round shape on screen. Where a copy is
  synced from another folder, change the source and run the sync script. A newer prompt of the same day: it replaces the
  first wording, which asked for the platform's logo (Apple, Android robot, HarmonyOS).
- **Light and dark:** each icon has at least two images, one for light and one for dark appearance. The right one shows
  on the first frame after launch, and the cover changes by itself when the system appearance changes while the app
  runs, without a restart or a tap. On iOS the owner suggests observing the change with CYLDeallocBlockExecutor; if
  another way is used, say why.
- **Core first:** if CYLTabBarController's API cannot do this, add it to the core, usable from initialization, with
  both forms: (1) a pair of images, light and dark; (2) one image with a tint for each appearance. An example never
  works around the core, and a copied or vendored core module is never edited by hand.
- **Source and license:** record where every image comes from, as the license rules ask; do not guess.
- **Check on screen:** each platform, light and dark, with the appearance switched while the app runs.
- **Who:** the core and its examples are CYLTabBarController work: `Mac…` sessions for iOS, `Win…` sessions for
  Android and HarmonyOS. No example in this repository covers a tab, and no `home_select_cover` is tracked here (checked
  2026-12-01); the copies under the ignored `Carthage/Checkouts` belong to the dependency and are never edited there.

