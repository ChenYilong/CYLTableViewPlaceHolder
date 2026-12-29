#!/usr/bin/env python3
"""Checks the repository's localization files against the rules in instructions.md ("Localization").

- `.strings`, `.stringsdict` and `.xcstrings` files live only in `<language>.lproj` folders inside a `.bundle`.
- Every table of a bundle has the same keys in every language as in `en`, no duplicates, no empty values, and the
  same format specifiers (`%ld`, `%@`) as `en`.
- A localization header next to a bundle (`#define <Prefix>L10n<Name> @"<key>"`) names only keys of its table, and
  every key of the table has a macro. A Swift example's `*Localization.swift` next to a bundle does the same with
  the cases of its `<Prefix>L10n` key enum (`case name = "<key>"`), as Swift cannot use function-like macros.
- Every layer (a bundle with `.lproj` folders) has its own lookup macro next to the bundle: a function-like
  `#define <Prefix>LocalizedString(` in a `*Localization.h`, or a Swift `func <Prefix>LocalizedString(` in a
  `*Localization.swift`; and the repository has at least two different lookup macros (instructions.md, "Lookup
  macros: one per layer, at least two per project").
- Example layers (a Swift `<Prefix>L10n` enum next to a bundle): every key the example's code uses
  (`<Prefix>LocalizedString(.case)`, `<Prefix>LocalizedFormat(.case, ...)`, `<Prefix>L10n.case`, in the Swift and
  Objective-C sources of the example's folder) is a case of the enum and exists in every language of the table; the
  bundle has every language of the core bundle (the core's seven); and the lookup follows
  `CYLPlaceholderLocalization.effectiveLanguage`, so one language switch changes both layers. The run-time half is each
  example's `<Prefix>LocalizationSelfCheck()` (`-localizationCheck`, run by scripts/ci-build-example.sh and the
  Example-objc-02 UI test `CYLLocalizationUITests`).

Usage: python3 scripts/check_localizations.py [repository root]. Exits 1 and lists every problem otherwise.
"""
import collections
import pathlib
import re
import sys

ROOT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else pathlib.Path(__file__).resolve().parent.parent)
# Carthage/ and android/.classifymenu/ hold third-party checkouts (CYLTabBarController, CollectionViewClassifyMenu; both
# git-ignored, made by local builds), checked by their own repositories. A local run failed on the second (2026-12-09).
SKIP = {'.git', 'Pods', 'build', 'DerivedData', 'node_modules', 'Carthage', '.classifymenu'}
ENTRY = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')
FORMAT = re.compile(r'%(?:\d+\$)?[-+ #0]*\d*(?:\.\d+)?(?:hh|h|ll|l|q|z|t|j)?[@dDiuUxXoOfeEgGcCsSp]')
MACRO = re.compile(r'^\s*#define\s+\w+L10n\w+\s+@"([^"]+)"', re.MULTILINE)
SWIFT_ENUM = re.compile(r'^\s*enum\s+\w+L10n\b[^{]*\{(.*?)^\}', re.MULTILINE | re.DOTALL)
SWIFT_CASE = re.compile(r'^\s*case\s+\w+\s*=\s*"([^"]+)"', re.MULTILINE)
SWIFT_NAMED_CASE = re.compile(r'^\s*case\s+(\w+)\s*=\s*"([^"]+)"', re.MULTILINE)
SWIFT_ENUM_NAME = re.compile(r'^\s*enum\s+(\w+L10n)\b', re.MULTILINE)
CORE_BUNDLE = 'CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.bundle'
LOOKUP_MACRO = re.compile(r'^\s*#define\s+(\w+LocalizedString)\s*\(', re.MULTILINE)
LOOKUP_FUNC = re.compile(r'^\s*(?:public\s+|internal\s+)?func\s+(\w+LocalizedString)\s*\(', re.MULTILINE)
problems = []


def visible(path):
    return not any(part in SKIP or part.startswith('._') for part in path.relative_to(ROOT).parts)


def parse(path):
    text = re.sub(r'/\*.*?\*/', '', path.read_text(encoding='utf-8'), flags=re.DOTALL)
    entries = []
    for number, line in enumerate(text.splitlines(), 1):
        if not line.strip() or line.strip().startswith('//'):
            continue
        match = ENTRY.match(line)
        if not match:
            problems.append(f'{path.relative_to(ROOT)}:{number}: not a "key" = "value"; line')
            continue
        if not match.group(2):
            problems.append(f'{path.relative_to(ROOT)}:{number}: empty value for {match.group(1)}')
        entries.append(match.groups())
    duplicates = [key for key, count in collections.Counter(k for k, _ in entries).items() if count > 1]
    for key in duplicates:
        problems.append(f'{path.relative_to(ROOT)}: duplicate key {key}')
    return dict(entries)


def android_asset_table(path):
    """An Android example's `assets/Localization/<language>.lproj/*.strings`: the layout CYLTabBarController's Android
    configuration reader expects (instructions.md, "Integrating CYLTabBarController in the examples"), not an iOS
    bundle."""
    parts = path.relative_to(ROOT).parts
    return (parts[0] == 'android' and path.parent.suffix == '.lproj' and path.parent.parent.name == 'Localization'
            and path.parent.parent.parent.name == 'assets')



def example_root(bundle):
    """The example folder of a bundle: the nearest folder above it that holds an .xcodeproj, else its parent."""
    for folder in [bundle.parent, *bundle.parent.parents]:
        if folder == ROOT:
            break
        if any(folder.glob('*.xcodeproj')):
            return folder
    return bundle.parent


def check_example_usage(bundle, source, table, reference):
    """Every key an example's code uses is a case of its key enum and is in every language of the table."""
    text = source.read_text(encoding='utf-8')
    enum = SWIFT_ENUM_NAME.search(text)
    lookup = LOOKUP_FUNC.search(text)
    if not enum or not lookup:
        return 0
    cases = {name: key for body in SWIFT_ENUM.findall(text) for name, key in SWIFT_NAMED_CASE.findall(body)}
    prefix = lookup.group(1)[:-len('LocalizedString')]
    uses = re.compile(rf'\b(?:{re.escape(prefix)}Localized(?:String|Format)\(\s*\.(\w+)|{re.escape(enum.group(1))}\.(\w+))')
    used = {}
    root = example_root(bundle)
    for path in sorted(p for p in root.rglob('*') if p.suffix in {'.swift', '.m'} and visible(p) and p.is_file()):
        for number, line in enumerate(path.read_text(encoding='utf-8', errors='replace').splitlines(), 1):
            for match in uses.finditer(line):
                name = match.group(1) or match.group(2)
                if name in {'allCases', 'init', 'rawValue'}:
                    continue
                used.setdefault(name, f'{path.relative_to(ROOT)}:{number}')
    languages = sorted(bundle.glob('*.lproj'))
    tables = {d.name: parse(d / f'{table}.strings') for d in languages if (d / f'{table}.strings').exists()}
    for name, where in sorted(used.items()):
        key = cases.get(name)
        if key is None:
            problems.append(f'{where}: {enum.group(1)}.{name} is not a case of {enum.group(1)} in {source.relative_to(ROOT)}')
            continue
        for language, entries in sorted(tables.items()):
            if key not in entries:
                problems.append(f'{where}: key {key} ({enum.group(1)}.{name}) is missing in {language}/{table}.strings')
    if 'CYLPlaceholderLocalization.effectiveLanguage' not in text:
        problems.append(f'{source.relative_to(ROOT)}: the lookup does not follow CYLPlaceholderLocalization.effectiveLanguage')
    core = ROOT / CORE_BUNDLE
    if core.is_dir():
        missing = sorted({d.name for d in core.glob('*.lproj')} - {d.name for d in languages})
        if missing:
            problems.append(f'{bundle.relative_to(ROOT)}: missing the core languages {", ".join(missing)}')
    return len(used)

for path in sorted(p for p in ROOT.rglob('*') if p.suffix in {'.strings', '.stringsdict', '.xcstrings'} and visible(p)):
    if android_asset_table(path):
        continue
    if path.parent.suffix != '.lproj' or path.parent.parent.suffix != '.bundle':
        problems.append(f'{path.relative_to(ROOT)}: localization file outside <language>.lproj in a .bundle')

bundles = sorted(p for p in ROOT.rglob('*.bundle') if p.is_dir() and visible(p) and any(p.glob('*.lproj')))
lookups = set()
for bundle in bundles:
    layer_lookups = set()
    for header in bundle.parent.glob('*Localization.h'):
        layer_lookups |= set(LOOKUP_MACRO.findall(header.read_text(encoding='utf-8')))
    for source in bundle.parent.glob('*Localization.swift'):
        layer_lookups |= set(LOOKUP_FUNC.findall(source.read_text(encoding='utf-8')))
    if not layer_lookups:
        problems.append(f'{bundle.relative_to(ROOT)}: this layer has no lookup macro (a *Localization.h with '
                        f'#define <Prefix>LocalizedString( or a *Localization.swift with func <Prefix>LocalizedString( '
                        f'next to the bundle)')
    lookups |= layer_lookups
    tables = sorted({f.stem for f in bundle.glob('*.lproj/*.strings')})
    for table in tables:
        reference_path = bundle / 'en.lproj' / f'{table}.strings'
        if not reference_path.exists():
            problems.append(f'{reference_path.relative_to(ROOT)}: missing English table')
            continue
        reference = parse(reference_path)
        for language_dir in sorted(bundle.glob('*.lproj')):
            if language_dir.name == 'en.lproj':
                continue
            path = language_dir / f'{table}.strings'
            if not path.exists():
                problems.append(f'{path.relative_to(ROOT)}: missing table')
                continue
            entries = parse(path)
            for key in sorted(reference.keys() - entries.keys()):
                problems.append(f'{path.relative_to(ROOT)}: missing key {key}')
            for key in sorted(entries.keys() - reference.keys()):
                problems.append(f'{path.relative_to(ROOT)}: key {key} is not in en')
            for key in sorted(reference.keys() & entries.keys()):
                if sorted(FORMAT.findall(reference[key])) != sorted(FORMAT.findall(entries[key])):
                    problems.append(f'{path.relative_to(ROOT)}: format specifiers of {key} differ from en')
        for header in sorted(bundle.parent.glob('*Localization.h')):
            source = header.with_suffix('.m')
            text = header.read_text(encoding='utf-8') + (source.read_text(encoding='utf-8') if source.exists() else '')
            macros = set(MACRO.findall(text))
            if not macros or f'@"{table}"' not in text:
                continue  # This header belongs to another table.
            for key in sorted(macros - reference.keys()):
                problems.append(f'{header.relative_to(ROOT)}: macro key {key} is not in {table}.strings')
            for key in sorted(reference.keys() - macros):
                problems.append(f'{header.relative_to(ROOT)}: no macro for {table}.strings key {key}')
        for source in sorted(bundle.parent.glob('*Localization.swift')):
            text = source.read_text(encoding='utf-8')
            cases = {key for body in SWIFT_ENUM.findall(text) for key in SWIFT_CASE.findall(body)}
            if not cases or f'"{table}"' not in text:
                continue  # This file belongs to another table.
            for key in sorted(cases - reference.keys()):
                problems.append(f'{source.relative_to(ROOT)}: key {key} is not in {table}.strings')
            for key in sorted(reference.keys() - cases):
                problems.append(f'{source.relative_to(ROOT)}: no case for {table}.strings key {key}')
            used = check_example_usage(bundle, source, table, reference)
            print(f'{source.relative_to(ROOT)}: {used} key(s) used in code, each in all '
                  f'{len(list(bundle.glob("*.lproj")))} languages')
    print(f'{bundle.relative_to(ROOT)}: {len(tables)} table(s), '
          f'{len(list(bundle.glob("*.lproj")))} language(s)')

if bundles and len(lookups) < 2:
    problems.append(f'only {len(lookups)} lookup macro(s) ({", ".join(sorted(lookups)) or "none"}); the project needs '
                    f'the core macro and at least one example macro, each reading its own bundle')
print(f'Lookup macros: {", ".join(sorted(lookups))}')

if problems:
    print('\n'.join(problems))
    sys.exit(1)
print('Localization files are consistent.')
