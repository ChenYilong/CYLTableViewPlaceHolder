#!/usr/bin/env python3
"""Compare the podspec's public headers with what the SwiftPM build exposes (docs/Swift-Package-Support.md, step 1).

For every header a CocoaPods consumer can import (CYLTableViewPlaceHolder/**/*.h, without Drawn/Support, which the podspec makes
private, and without the SwiftPM-only Package/ folder) the script reports one of:
  forwarded  - a header of the same name is in Package/ObjC/include (the C target re-exports it)
  swift      - no forwarding header, but a Swift file of the same stem declares it (an @objc class or a typealias), so Swift
               consumers see it and Objective-C consumers see it through the generated Swift header of the module
  MISSING    - neither: an Objective-C consumer loses this header under SwiftPM
Exit 1 when anything is MISSING and not listed in scripts/spm-api-surface-accepted.txt (one header name per line, # comments).
Run from anywhere: python3 scripts/spm-api-surface.py [--list]
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LIB = ROOT / "CYLTableViewPlaceHolder"
INCLUDE = LIB / "Package" / "ObjC" / "include"
ACCEPTED = ROOT / "scripts" / "spm-api-surface-accepted.txt"


def swift_names():
    """Stems of the Swift files and the names they declare."""
    texts = {p: p.read_text(encoding="utf-8", errors="replace") for p in LIB.rglob("*.swift")}
    stems = {p.stem for p in texts}
    decls = set()
    for text in texts.values():
        decls.update(re.findall(r"\b(?:class|struct|enum|protocol|typealias|extension)\s+(\w+)", text))
    return stems | decls


def accepted_names():
    if not ACCEPTED.exists():
        return set()
    lines = ACCEPTED.read_text(encoding="utf-8").splitlines()
    return {line.split("#")[0].strip() for line in lines} - {""}


def is_checked(rel):
    return not (rel.startswith("Package/") or "CYLRefresh/Custom/Drawn/Support/" in rel)


def classify(header, forwarded, swift):
    if header.name in forwarded:
        return "forwarded"
    return "swift" if header.stem in swift or header.stem.split("+")[0] in swift else "MISSING"


def main() -> int:
    forwarded = {p.name for p in INCLUDE.glob("*.h")}
    swift = swift_names()
    rows = []
    for header in sorted(LIB.rglob("*.h")):
        rel = header.relative_to(LIB).as_posix()
        if is_checked(rel):
            rows.append((classify(header, forwarded, swift), header.name, rel))
    counts = {s: sum(1 for r in rows if r[0] == s) for s in ("forwarded", "swift", "MISSING")}
    if "--list" in sys.argv:
        for status, _, rel in rows:
            print(f"{status:9} {rel}")
    print(f"headers {len(rows)}: forwarded {counts['forwarded']}, swift {counts['swift']}, MISSING {counts['MISSING']}")
    accepted = accepted_names()
    missing = [r for r in rows if r[0] == "MISSING" and r[1] not in accepted]
    for _, _, rel in missing:
        print(f"MISSING (not accepted): {rel}")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
