#!/usr/bin/env python3
"""No target of an example Xcode project has the name of a target or product in a Swift package of this repository.

Xcode 26.6 puts a target of the project and a same-named target of a package it depends on into one intermediates folder and
fails with "Multiple commands produce"; Xcode 27.2 does not, so a green local build proves nothing (docs/instructions/examples.md,
"Target names"). This is a static check of the root Package.swift against every project.pbxproj; packages that come from other
repositories (read their Package.swift) are not checked here. Run: python3 scripts/check-target-names.py
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent


def package_names():
    text = (ROOT / "Package.swift").read_text(encoding="utf-8")
    names = set(re.findall(r'\bname:\s*"([^"]+)"', text))
    return names | set(re.findall(r'let package = Package\(\s*name:\s*"([^"]+)"', text))


def project_targets(pbxproj):
    text = pbxproj.read_text(encoding="utf-8", errors="replace")
    block = re.findall(r"isa = PBXNativeTarget;(.*?)\n\t\t\};", text, re.DOTALL)
    return {m.group(1).strip('"') for b in block for m in [re.search(r"\bname = ([^;]+);", b)] if m}


def uses_root_package(pbxproj):
    """True when the project has a local package reference that resolves to this repository's root."""
    text = pbxproj.read_text(encoding="utf-8", errors="replace")
    start = text.find("Begin XCLocalSwiftPackageReference section")
    end = text.find("End XCLocalSwiftPackageReference section")
    if start < 0 or end < start:
        return False
    for rel in re.findall(r"relativePath = ([^;]+);", text[start:end]):
        if (pbxproj.parent.parent / rel.strip('"')).resolve() == ROOT:
            return True
    return False


def main() -> int:
    packages = package_names()
    bad = 0
    for pbx in sorted(ROOT.glob("**/*.xcodeproj/project.pbxproj")):
        rel = pbx.relative_to(ROOT).as_posix()
        if "/node_modules/" in rel or "/Pods/" in rel:
            continue
        clashes = sorted(project_targets(pbx) & packages)
        for target in clashes:
            if uses_root_package(pbx):
                print(f"CLASH {rel}: target {target} has the name of a Swift package target or product")
                bad += 1
            else:
                print(f"note  {rel}: target {target} shares a name with the root package but the project does not use it")
    print(f"checked against {len(packages)} package names, {bad} clash(es)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
