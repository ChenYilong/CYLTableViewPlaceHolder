# Resource files (`resources`)

Full text of the `resources` rule (owner's rule, 2026-11-30). Summary: [instructions.md](../../instructions.md), heading
"Tag: Resource files". Check: [`scripts/check_resources.py`](../../scripts/check_resources.py). Skill:
[`.agents/skills/cyl-resources/SKILL.md`](../../.agents/skills/cyl-resources/SKILL.md). English only.

## The rule

- **Every platform ships the same images.** The iOS core bundle,
  `CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.bundle`, is the only source. A port never
  redraws, re-exports, recompresses or substitutes one of its images (no text glyph, system symbol or hand-drawn path in
  place of an image iOS ships).
- **The copies live in each port's core**, in the resource files that are published with the package, not only in an
  example app. Copies are byte-identical.
- **A new, changed or removed iOS image is carried to every port in the same change.** Run
  `scripts/check_resources.py --sync`, then add what the script cannot do (asset declarations, code that draws the
  image, licenses). A removed or renamed image is removed from the ports by hand; the check reports it as unknown.
- **The license travels with the image.** A package that carries third-party images also carries their license and
  notice files (tag `code`, "License in every published package").
- **A difference is either fixed or listed** in "Exceptions" or "Known gaps" below, with its reason. Exceptions that are
  mechanical are also encoded in the check script.
- Lookups follow the localization split (tag `l10n-a11y`): a core reads only its own resources, and an example only its
  own.

## Where the copies are

`<name>` is the iOS file name without `CYLPlaceholder` and the scale suffix, in snake case:
`CYLPlaceholderBatteryAlert@2x.png` is `battery_alert`.

| Platform | Placeholder icons | Refresh arrows (`CYLRefreshArrow`, `CYLRefreshTrailArrow`) | Animations |
| --- | --- | --- | --- |
| Android | `android/placeholder/src/main/res/drawable-xhdpi/cyl_placeholder_<name>.png` (`@3x` files in `drawable-xxhdpi`) | see "Known gaps" | `android/placeholder/src/main/assets/CYLPlaceholderAnimations/` (all) |
| HarmonyOS | `CrossPlatform/harmonyos-cylplaceholder/cylplaceholder/src/main/resources/rawfile/cylplaceholder/images/<name>.png` | `.../rawfile/cylplaceholder/refresh/<iOS name>@2x.png` | `.../rawfile/cylplaceholder/animations/` (placeholder animations) |
| WeChat Mini Program | `CrossPlatform/wechat-miniprogram-cylplaceholder/src/cyl-placeholder/images/<name>.png` | `.../src/cyl-refresh/images/<iOS name>.png` | `.../src/cyl-placeholder/animations/` (Lottie JSON) |
| Flutter | `CrossPlatform/flutter_cylplaceholder/assets/images/<name>.png` | `.../assets/images/<iOS name>.png` | none (the app passes the file) |
| Web | `CrossPlatform/web-cylplaceholder/src/images/<name>.png` | none (no refresh component) | none (no player) |
| React Native | none: the JavaScript API takes the app's own `image`, and the native halves use the native cores | none | none |

`refresh_activity.gif` in the HarmonyOS and mini program icon folders is iOS `Animations/CYLRefreshActivity.gif`.

## Exceptions

- **`CYLPlaceholderStatusFail@3x.png`** is the second resolution of `status_fail`. Android ships both densities; the other
  ports ship one file per icon, the `@2x` one.
- **HarmonyOS refresh animations:** only the ones its refresh components load are shipped (in `refresh/` and
  `animations/`).
- **Mini program animations:** only Lottie JSON placeholder animations. The package has no PAG or Rive player and a
  WeChat main package is limited to 2 MB (see the package README).
- **Android resource names** are lower case with a `cyl_placeholder_` prefix, because Android requires it.

## Known gaps (TODO)

- **TODO, Android refresh arrow:** `android/merged` draws its classic arrow with the vector `ArrowDrawable` and the
  trailer arrow with a path, not with the iOS PNGs. Switching changes how tinting and `setArrowDrawable` defaults work
  in the refresh kernel, so it needs its own change with screenshots.
- **TODO, Flutter arrow size:** iOS draws `CYLRefreshArrow` at 15 x 40 points; the Flutter indicator fits it into its
  square `iconSize` box (20), so it is half that size.
- **TODO, Flutter state marks:** the refresh finish marks and the HUD still draw Material symbols; they have not been
  compared with what iOS draws. When the native switch is on, Android and iOS draw with the native cores' images.
- **TODO, mini program arrow color and size:** both arrows are tinted `#666666`, the light state label color; they do not
  follow the trailer label's dark-mode color (`#c7c7cc`), and the footer arrow is 12 x 32 where iOS draws 15 x 40.
- **TODO, not seen on screen:** the mini program arrows and the Flutter icons are covered by tests only.
