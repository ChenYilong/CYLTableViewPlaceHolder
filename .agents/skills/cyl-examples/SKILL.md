---
name: cyl-examples
description: Build example (demo) screens in the CYL projects. Read docs/instructions/examples.md in full first; depend on the <Library>-Swift mirrors. A demo that needs a sectioned list uses CollectionViewClassifyMenu's tag list (titles and icons, a tail fold control (the last tag, icon only), tap = cell tap, long press = subtitle callout, titleMaxLines) and re-tests contact-list reordering.
---

# Example (demo) screens

Full rules: `docs/instructions/examples.md` (tag `examples`), "Sectioned lists in demos use the tag list". The long-press
contract: `docs/tag-long-press-action.md` in CollectionViewClassifyMenu.

## Before you start (owner's rule, 2026-12-09)

1. Read `docs/instructions/examples.md` in full, from the first line to the last, before any example work. Do this in
   every new session and after a context compaction. This skill is a summary and does not replace that file.
2. Depend on the slim SwiftPM mirrors `<Library>-Swift` (for example `CYLTabBarController-Swift`), by version, never on
   the full library repository (CYLTabBarController issue #826). Files that only the full repository has (Android,
   mini program, HarmonyOS, animations) come through `scripts/cyltabbarcontroller-checkout.sh`, which uses a local
   clone first. Rule: `docs/instructions/code.md`, "Depend on the -Swift mirrors".

3. **Running or capturing an example in a local dry run** (build, launch, screenshot): slim your own simulator with `simslim` first (owner, 2026-12-18; `brew install mobai-app/tap/simslim` when missing; `docs/instructions/ci.md`, "Simulator work in a local dry run: simslim (mobai) first").

## When to use

A demo screen needs a table-view-like list with section groups (a table view with sections, a list with section headers,
an inset-grouped list, ArkUI `List` with groups). Build it with the tag list, not with the platform's grouped list.

## How

1. One tag list, one section per group. The section title is the header. A tag shows the **main title and the icon only**.
   Tags use the core's Liquid Glass background style (`backgroundStyle = liquidGlass`). Every section header must have a title (add a localized one for an untitled group). Tags are content-wide: leave
   `numberOfItemsPerRow` at 0 so a row holds as many tags as fit.
2. More than `defaultVisibleRows` rows in a section: fold with the core's TAIL control, icon only: the last tag of the section is the expand / collapse button (`foldControl` position `tail`, content `icon`); no More / Less text, never the header control. The tail control is itself a Liquid Glass tag, and the page behind the list is colourful (a gradient or an image, set in one shared place per example); the library draws the plate itself, one Liquid Glass card per section (sectionStyle insetGrouped, the default, with sectionBackgroundStyle = liquidGlass), the example draws no plate. Long headers use headerMaxLines 2 (a named constant); icon colours are static colours passed through the item style (menuStyleForItem + setIconColor), template images, never .alwaysOriginal.
3. A tap on a tag does what the replaced cell's tap did (open the screen, select the row). Do not leave the tag selected.
4. The secondary line (detail, subtitle) is shown on a **long press** in a small floating callout with an arrow:
   - data: `menuSubtitleForItem` on the data source, `CYLTag.subtitle`, or the item key `subtitle` in a configuration;
   - behavior: `longPressAction = CYLTagLongPressActions.callout`, or `"longPressAction": "callout"` in a configuration;
   - several behaviors: `CYLTagLongPressActions.first([reorder, callout])`; custom: `CYLTagLongPressActions.handler(...)`.
   Never draw a popup in the example.
5. A title that does not fit one line wraps with the style's `titleMaxLines` (default 1). Show every line with the named
   constant `CYLTagTitleMaxLinesUnlimited`; never write a literal such as 0 or 999. The app chooses the number
   (the placeholder example uses 3).
6. The tag list lacks something the example needs: add the API to CollectionViewClassifyMenu first (core first, all
   platforms, documented in `docs/tag-long-press-action.md` or its neighbor), then use it.
7. After the change, **re-test the contact-list long-press reordering** (it is the built-in `reorder` long-press action):
   HarmonyOS `harmony/scripts/unit-test.sh` and `ui-test.sh`, and look at the screen on the emulator.

## A repository that only holds the example

It vendors CollectionViewClassifyMenu's HarmonyOS modules at a pinned commit (the commit is in `CrossPlatform/harmonyos-cylplaceholder/classifymenu.commit`, copied by `scripts/sync-harmonyos-classifymenu.sh`) and
re-pins `cylanimateditem` to the commit those modules need; never edit the vendored copy by hand.

## Liquid Glass first, a flat switch, and the page gradient (2026-11-30)

Full rule: `docs/instructions/examples.md`, "Liquid Glass first, a flat switch, and the page gradient".

1. Tag lists (tags and section boards) and CYLTabBarController start in Liquid Glass; set the style explicitly.
2. Add one switch that a tap flips between flat and Liquid Glass for both; every launch starts in Liquid Glass;
   localize the label, set the style in one shared place. Use the cores' style APIs; a missing one is added to the core first. In flat style check
   that the tab bar hides no content.
3. Give the tab pages one shared two-color gradient per appearance. Principle: pale base in light mode, deep base in
   dark mode, clearly different, so the components can be tested over both. Light: `#a6fee7` to `#b8b8ca` (from the
   owner's reference screenshot). Dark: `#00033f` to `#005769` (a third of the way to `#00ffbc`; the sources are the
   macOS iTerm2 profile's background and foreground, read 2026-11-30). It switches by itself while the app runs: never
   force an appearance, and apply layer colors, static icon colors and cached styles again on every change. Check live
   switches on screen, in Liquid Glass and flat, including a tab hidden during the switch.
4. To read the dark source colors again: only on macOS, and only the profile names and the Background / Foreground Color keys (see
   the full rule for the commands and the limits). On Windows, forward the task to a macOS session.
5. The gradient moves as slow waves in the colors of the current appearance, low on the page, drawn in the same shared place by the
   platform's animation system (no frame timer), restarted after a return from the background, and replaced by the still
   gradient with Reduce Motion (also when it changes while running). See the full rule for the on-screen checks.

## iOS examples use SwiftPM, not CocoaPods (2026-12-04)

Full rule: `docs/instructions/examples.md`, "iOS examples and CI use SwiftPM, not CocoaPods".

1. An iOS example adds the repository's root `Package.swift` (local package) and the packages it needs; it has no `Podfile`,
   no `Podfile.lock`, and CI never runs `pod install`, `pod update` or `pod lib lint`.
2. README and the example `instructions.md` show SwiftPM only (package URL, products, traits).
3. Flutter: try the plugin's SwiftPM support (`ios/<plugin>/Package.swift`), keep the podspec until both paths build. React
   Native stays as it is (no SwiftPM path yet); say so in its documents.
4. A dependency with no SwiftPM version (SVGAPlayerLite, libpag, ...): do not let the demo silently stop animating. Ask the
   advisor; if needed add a thin SwiftPM mirror repository and record it in `docs/Swift-Package-Support.md`; send the
   missing list to the CYLTabBarController session as one prompt.
5. A Windows session writes these files statically; a `Mac…` session builds and runs the examples in one batch.

## Target names (2026-12-04)

Full rule: `docs/instructions/examples.md`, "Target names". Target names: no target of an example project has the name of a target in a Swift package it depends on (name the app target `<Name>-App`). Xcode 26.6 gave both one intermediates folder and failed with `Multiple commands produce`; Xcode 27.2 did not, so a green local build does not clear it. Check after adding or renaming a target or a package. Run `python3 scripts/check-target-names.py`.
