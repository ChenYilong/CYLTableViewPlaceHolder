#!/usr/bin/env python3
"""Keeps every port's core images identical to the iOS core bundle (instructions.md, tag `resources`).

Usage: scripts/check_resources.py          compare; exit 1 on a missing, different or unknown file
       scripts/check_resources.py --sync   copy the iOS files over every missing or different one, then compare

The iOS core bundle is the only source. Each port keeps byte-identical copies under its own naming; what a port
deliberately does not carry is listed in this script with the reason (and in docs/instructions/resources.md).
"""
import filecmp
import json
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
IOS = ROOT / "CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.bundle"
ANDROID = ROOT / "android/placeholder/src/main"
HARMONY = ROOT / "CrossPlatform/harmonyos-cylplaceholder/cylplaceholder/src/main/resources/rawfile/cylplaceholder"
MINI = ROOT / "CrossPlatform/wechat-miniprogram-cylplaceholder/src"
FLUTTER = ROOT / "CrossPlatform/flutter_cylplaceholder/assets/images"
WEB = ROOT / "CrossPlatform/web-cylplaceholder/src/images"
ARROWS = ("CYLRefreshArrow@2x.png", "CYLRefreshTrailArrow@2x.png")
IMAGE_SUFFIXES = {".png", ".jpg", ".jpeg", ".gif", ".webp"}


def snake(name):
    """CYLPlaceholderBatteryAlert@2x.png -> battery_alert"""
    stem = re.sub(r"@\dx$", "", Path(name).stem)[len("CYLPlaceholder"):]
    return re.sub(r"(?<=[a-z0-9])(?=[A-Z])", "_", stem).lower()


def expected_images():
    """{port file: iOS source} for every image a port core must carry."""
    expected = {}
    for source in sorted(IOS.glob("CYLPlaceholder*.png")):
        name = snake(source.name)
        if source.name.endswith("@3x.png"):
            # Only Android has a density folder for a second resolution; the other ports ship one file per icon.
            expected[ANDROID / "res/drawable-xxhdpi" / f"cyl_placeholder_{name}.png"] = source
            continue
        expected[ANDROID / "res/drawable-xhdpi" / f"cyl_placeholder_{name}.png"] = source
        for folder in (HARMONY / "images", MINI / "cyl-placeholder/images", FLUTTER, WEB):
            expected[folder / f"{name}.png"] = source
    for arrow in ARROWS:
        # Android's classic arrow is still a vector drawable (docs/instructions/resources.md, "Known gaps").
        expected[HARMONY / "refresh" / arrow] = IOS / arrow
        expected[MINI / "cyl-refresh/images" / arrow.replace("@2x", "")] = IOS / arrow
        expected[FLUTTER / arrow.replace("@2x", "")] = IOS / arrow
    # The activity indicator is also an image of the HarmonyOS and mini program icon folders.
    for folder in (HARMONY / "images", MINI / "cyl-placeholder/images"):
        expected[folder / "refresh_activity.gif"] = IOS / "Animations/CYLRefreshActivity.gif"
    return expected


def image_folders():
    """The folders that hold only copies of iOS images."""
    return [ANDROID / "res/drawable-xhdpi", ANDROID / "res/drawable-xxhdpi", HARMONY / "images",
            MINI / "cyl-placeholder/images", MINI / "cyl-refresh/images", FLUTTER, WEB]


# Animation folders: (folder, files that must be there, why the others are not).
ANIMATIONS = [
    (ANDROID / "assets/CYLPlaceholderAnimations", lambda name: True, ""),
    (HARMONY / "animations", lambda name: not name.startswith("CYLRefresh"),
     "refresh animations: HarmonyOS carries only the ones its refresh components load"),
    (MINI / "cyl-placeholder/animations",
     lambda name: name.endswith(".json") and not name.startswith("CYLRefresh"),
     "no PAG / Rive player and a 2 MB main package; refresh animations are not used by the package"),
]


# The mini program cannot recolor a Lottie file at run time, so it ships the iOS line icons (iOS `scenarioLineIcons`) painted in
# iOS' middle gray, which scripts/recolor-line-icons.js writes. The check expects that exact recoloring of the iOS file.
LINE_ICON_GRAY = 0.6
IOS_SCENARIO = ROOT / "CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderScenario.swift"


def line_icon_names():
    text = IOS_SCENARIO.read_text(encoding="utf-8")
    start = text.index("private let scenarioLineIcons")
    return set(re.findall(r'"([A-Za-z0-9]+\.json)"', text[start:text.index("]", start)]))


def gray(color):
    """The gray with the color's own alpha; anything that is not a color list is kept."""
    if not isinstance(color, list):
        return color
    return [LINE_ICON_GRAY] * 3 + [color[3] if len(color) > 3 else 1]


def recolor_color(color):
    """One fill or stroke color property: static, or keyframes with start and end values."""
    if color.get("a") == 1 and isinstance(color.get("k"), list):
        for key in color["k"]:
            for field in ("s", "e"):
                if isinstance(key.get(field), list):
                    key[field] = gray(key[field])
    else:
        color["k"] = gray(color.get("k"))


def recolor(node):
    """The same recoloring as scripts/recolor-line-icons.js: every solid fill and stroke color gets the gray."""
    if isinstance(node, list):
        for item in node:
            recolor(item)
    elif isinstance(node, dict):
        if node.get("ty") in ("fl", "st") and isinstance(node.get("c"), dict):
            recolor_color(node["c"])
        for value in node.values():
            recolor(value)
    return node


def recolored_line_icon(source):
    return recolor(json.loads(source.read_text(encoding="utf-8")))


def expected_matches(target, source, painted):
    """Whether the port's file is what it must be: the iOS file, or its recoloring for a painted line icon."""
    if not target.exists():
        return False
    if painted:
        return json.loads(target.read_text(encoding="utf-8")) == recolored_line_icon(source)
    return filecmp.cmp(source, target, shallow=False)


def write_expected(target, source, painted):
    target.parent.mkdir(parents=True, exist_ok=True)
    if painted:
        text = json.dumps(recolored_line_icon(source), separators=(",", ":"), ensure_ascii=False)
        target.write_text(text, encoding="utf-8")
    else:
        shutil.copyfile(source, target)


def relative(path):
    return path.relative_to(ROOT).as_posix()


def main(arguments):
    if [a for a in arguments if a != "--sync"]:
        print(__doc__)
        return 2
    problems, copies = [], dict(expected_images())
    sources = {p.name: p for p in (IOS / "Animations").iterdir() if not p.name.startswith(("LICENSE", "NOTICE"))}
    for folder, required, _reason in ANIMATIONS:
        for name, source in sources.items():
            # A file a port carries must be identical, whether or not the port has to carry it.
            if required(name) or (folder / name).exists():
                copies[folder / name] = source
        if folder.is_dir():
            problems += [f"unknown animation: {relative(p)}" for p in sorted(folder.iterdir())
                         if p.name not in sources and not p.name.startswith(("LICENSE", "NOTICE"))]
    for name in ("CYLRefreshArrows.gif", "CYLRefreshPullArrow.json"):
        copies[HARMONY / "refresh" / name] = sources[name]
    line_icons = line_icon_names()
    for target, source in sorted(copies.items()):
        painted = target.parent == MINI / "cyl-placeholder/animations" and source.name in line_icons
        if expected_matches(target, source, painted):
            continue
        if "--sync" in arguments:
            write_expected(target, source, painted)
            print(f"copied {relative(target)}")
        else:
            kind = "different" if target.exists() else "missing"
            problems.append(f"{kind}: {relative(target)} (iOS {source.name})")
    for folder in image_folders():
        if folder.is_dir():
            problems += [f"unknown image: {relative(p)}" for p in sorted(folder.iterdir())
                         if p.suffix.lower() in IMAGE_SUFFIXES and p not in copies]
    if problems:
        print("\n".join(problems))
        print(f"error: {len(problems)} resource problem(s); run scripts/check_resources.py --sync", file=sys.stderr)
        return 1
    print(f"{len(copies)} port resource files are identical to the iOS core bundle.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
