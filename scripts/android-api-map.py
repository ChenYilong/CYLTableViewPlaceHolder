#!/usr/bin/env python3
"""[EN] The iOS -> Android API map of CYLTableViewPlaceHolder (adapted from CYLTabBarController's script of the same name,
same author).

Reads every public symbol of the iOS library (its public headers: classes, protocols, methods, properties, constants,
enums and functions), merges the Android status of each one from android/merged/api-map.json, and writes
docs/Android-API-Map.md: one table per header with the iOS API, the Android API, the status and a note, plus the
migration score. `--check` fails when the document is stale, when a symbol of the JSON no longer exists in the headers,
or when the JSON holds an invalid status.

Status values: done (the same behavior), partial (part of the behavior, see the note), planned (not ported yet),
n/a (iOS only: UIKit categories with no Android counterpart, Lottie / PAG / Rive runtimes..., counted out of the score).
Score = (done + 0.5 * partial) / (every symbol that is not n/a), rounded down.

[CN] CYLTableViewPlaceHolder 的 iOS -> Android API 对照表（改编自同一作者 CYLTabBarController 的同名脚本）。

读取 iOS 库的全部公开符号（公开头文件中的类、协议、方法、属性、常量、枚举与函数），合并 每个符号的
Android 状态（android/merged/api-map.json），写出 docs/Android-API-Map.md：每个头文件一张表（iOS API、Android API、状态、说明）以及迁移完成率。`--check` 在文档过期、
JSON 中的符号在头文件中已不存在、或 JSON 中的状态无效时失败。

状态：done（行为相同）、partial（部分行为，见说明）、planned（尚未移植）、n/a（仅 iOS：没有 Android 对应物的 UIKit 分类、
Lottie / PAG / Rive 运行库等，不计入完成率）。完成率 = (done + 0.5 * partial) / (所有非 n/a 的符号)，向下取整。
"""
import importlib.util
import json
import math
import os
import pathlib
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HEADERS_ROOT = os.path.join(ROOT, 'CYLTableViewPlaceHolder')
MAP_PATH = os.path.join(ROOT, 'android', 'merged', 'api-map.json')
DOC_PATH = os.path.join(ROOT, 'docs', 'Android-API-Map.md')
STATUSES = ('done', 'partial', 'planned', 'n/a')
# [EN] Private headers (the podspec's private_header_files), and internal headers that are public only so the module's
#      Swift files can read them (not API; see each header's comment).
# [CN] 私有头文件（podspec 的 private_header_files），以及只为让模块内 Swift 文件读取而公开的内部头文件（不是 API，见各头文件注释）。
PRIVATE = {
    'CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderItemAnimationService.h',
    'CYLTableViewPlaceHolder/CYLPlaceholderAnimation/CYLPlaceholderItemAnimationEngine.h',
    'CYLTableViewPlaceHolder/CYLPlaceholderAnimation/Lottie/CYLLottiePlaceholderItemAnimator.h',
}


def strip_comments(text):
    text = re.sub(r'/\*.*?\*/', '', text, flags=re.DOTALL)
    return re.sub(r'//[^\n]*', '', text)


def selector_of(declaration):
    """[EN] "- (void)foo:(id)a bar:(int)b" -> "-foo:bar:". [CN] 方法声明 -> 选择器。"""
    kind = declaration[0]
    body = declaration[1:]
    # [EN] Remove the parenthesized types, innermost first (no nested quantifiers). [CN] 从最内层起去掉括号中的类型（不用嵌套量词）。
    previous = None
    while previous != body:
        previous = body
        body = re.sub(r'\([^()]*\)', ' ', body)
    parts = re.findall(r'(\w+)\s*(:)?', body)
    selector = ''.join(name + (colon or '') for name, colon in parts if colon) or (parts[0][0] if parts else body.strip())
    return kind + selector


def public_headers():
    headers = []
    for folder, _, files in os.walk(HEADERS_ROOT):
        for name in files:
            path = os.path.relpath(os.path.join(folder, name), ROOT).replace(os.sep, '/')
            if name.endswith('.h') and path not in PRIVATE and not name.startswith('_'):
                headers.append(path)
    return sorted(headers)


MACROS = re.compile(r'\b(NS_\w+|CYL_\w+|DEPRECATED_MSG_ATTRIBUTE\([^)]*\)|API_\w+\([^)]*\)|UI_APPEARANCE_SELECTOR)\b')
TYPEDEF_MARKERS = ('(^', 'NS_TYPED', 'NS_STRING_ENUM')


def property_symbol(line, owner):
    """[EN] The property of an "@property" line, or None. [CN] "@property" 行的属性，或 None。"""
    body = line.split(';')[0]
    body = re.sub(r'^@property\s*\([^)]*\)', '', body)
    # [EN] Deprecation messages hold words that are not names ("... instead."). [CN] 废弃提示中的单词不是名称。
    body = re.sub(r'"[^"]*"', '', body)
    # [EN] Empty-argument macros whose name contains DEPRECATED; one quantifier per token, so no backtracking. [CN] 名称含 DEPRECATED 的空参数宏；每个记号只有一个量词，不会回溯。
    body = re.sub(r'\b(\w+)\s*\(\s*\)', lambda m: '' if 'DEPRECATED' in m.group(1) else m.group(0), body)
    body = re.sub(r'NS_SWIFT_NAME\([^)]*\)', '', body)
    body = MACROS.sub('', body)
    body = re.sub(r'<[^>]*>', '', body)
    block = re.search(r'\(\s*\^\s*(\w+)\s*\)', body)
    names = [block.group(1)] if block else re.findall(r'\w+', body)
    return ('property', owner, names[-1]) if names else None


def extern_symbol(line):
    """[EN] The function or constant of an extern line, or None. [CN] extern 行的函数或常量，或 None。"""
    head = line.split(';')[0]
    call = re.search(r'\b(\w+)\s*\(', head)
    if call and call.group(1) not in ('NS_SWIFT_NAME', 'DEPRECATED_MSG_ATTRIBUTE', 'API_AVAILABLE'):
        return ('function', '', call.group(1) + '()')
    head = re.sub(r'\b(NS_\w+|CYL_\w+|DEPRECATED_MSG_ATTRIBUTE\([^)]*\)|API_\w+\([^)]*\)|const)\b', '', head)
    names = re.findall(r'\w+', head)
    return ('constant', '', names[-1]) if names else None


def typedef_symbol(line):
    """[EN] The enum or typedef of a "typedef" line, or None. [CN] "typedef" 行的枚举或类型，或 None。"""
    m = re.match(r'typedef\s+NS_(ENUM|OPTIONS)\s*\(\s*\w+\s*,\s*(\w+)\s*\)', line)
    if m:
        return ('enum', '', m.group(2))
    block = re.search(r'\(\s*\^\s*(\w+)\s*\)', line)
    if block:
        return ('typedef', '', block.group(1))
    if ';' not in line or not (any(marker in line for marker in TYPEDEF_MARKERS) or line.startswith('typedef NSString')):
        return None
    # [EN] The last name before ";", without the trailing enum macros (no backtracking regex). [CN] ";" 前的最后一个名称，去掉末尾的枚举宏（不用回溯正则）。
    words = re.findall(r'\w+', line.split(';')[0])
    words = [word for word in words if not word.startswith(('NS_TYPED_', 'NS_STRING_ENUM'))]
    return ('typedef', '', words[-1]) if words else None


def owner_symbol(line):
    """[EN] (owner, symbol) of an "@interface" / "@protocol" line, or None. [CN] "@interface" / "@protocol" 行的（所属，符号），或 None。"""
    m = re.match(r'@interface\s+(\w+)\s*(?:\((\w*)\))?', line)
    if m:
        owner = m.group(1) + (f'({m.group(2)})' if m.group(2) is not None else '')
        return owner, ('class' if m.group(2) is None else 'category', owner, owner)
    m = re.match(r'@protocol\s+(\w+)\s*<', line)
    if m:
        return m.group(1), ('protocol', m.group(1), m.group(1))
    return None


def declaration_symbol(line, owner):
    """[EN] The symbol a declaration line declares, or None. [CN] 声明行声明的符号，或 None。"""
    if line.startswith(('-', '+')) and re.match(r'[-+]\s*\(', line):
        return ('method', owner or '', selector_of(line.split(';')[0]))
    if line.startswith('@property') and owner:
        return property_symbol(line, owner)
    if re.match(r'(?:FOUNDATION_EXTERN|UIKIT_EXTERN|extern)\b', line):
        return extern_symbol(line)
    if line.startswith('typedef'):
        return typedef_symbol(line)
    return None


def symbols_of(path):
    """[EN] The public symbols of one header, in order: (kind, owner, name). [CN] 一个头文件的公开符号（kind、所属、名称）。"""
    text = strip_comments(pathlib.Path(ROOT, path).read_text(encoding='utf-8', errors='replace'))
    symbols = []
    owner = None
    pending = ''
    for raw in text.split('\n'):
        line = (pending + ' ' + raw.strip()).strip() if pending else raw.strip()
        pending = ''
        if not line:
            continue
        declared = owner_symbol(line)
        if declared:
            owner = declared[0]
            symbols.append(declared[1])
        elif line.startswith('@end'):
            owner = None
        elif line.startswith(('-', '+')) and re.match(r'[-+]\s*\(', line) and ';' not in line:
            pending = line
        else:
            symbol = declaration_symbol(line, owner)
            if symbol:
                symbols.append(symbol)
    return symbols


SNAPSHOT_PATH = os.path.join(ROOT, 'scripts', 'ios-public-api.json')


def header_inventory():
    rows = []
    for path in public_headers():
        for kind, owner, name in symbols_of(path):
            key = f'{owner} {name}' if owner and kind in ('method', 'property') else name
            rows.append({'header': path, 'kind': kind, 'owner': owner, 'name': name, 'key': key})
    return rows


def inventory():
    """[EN] Every public symbol: the frozen list of scripts/ios-public-api.json (the Objective-C headers before the Swift
    migration, whose declarations move into Swift files and the generated header; the Public API rule keeps all of them),
    plus the symbols declared in the headers since, each after the last symbol of its header.
    [CN] 全部公开符号：scripts/ios-public-api.json 中冻结的清单（Swift 迁移前的 Objective-C 头文件；其声明会移入 Swift 文件与生成的头文件，
    公开 API 规则要求全部保留），加上之后在头文件中新增的符号，各自排在其头文件的最后一个符号之后。"""
    current = header_inventory()
    if not os.path.exists(SNAPSHOT_PATH):
        return current
    with open(SNAPSHOT_PATH, encoding='utf-8') as handle:
        rows = [dict(row) for row in json.load(handle)['symbols']]
    known = {row['key'] for row in rows}
    # [EN] A category renamed later (e.g. to keep a macro from expanding its name) declares the same members: match a
    #      member by its class and name, and drop a renamed category whose members are all known.
    # [CN] 之后改名的分类（例如避免其名称被宏展开）声明相同的成员：成员按类名与名称匹配；成员都已知的改名分类不再列出。
    def member(row):
        return (row['owner'].split('(')[0], row['name']) if row['kind'] in ('method', 'property') else None
    members = {member(row) for row in rows} - {None}
    new_owners = {}
    for row in current:
        if row['key'] not in known and row['kind'] in ('method', 'property'):
            new_owners.setdefault(row['owner'], []).append(member(row) in members)
    renamed = {owner for owner, flags in new_owners.items() if all(flags)}
    for row in current:
        if row['key'] in known or member(row) in members or (row['kind'] == 'category' and row['owner'] in renamed):
            continue
        known.add(row['key'])
        last = max((i for i, other in enumerate(rows) if other['header'] == row['header']), default=len(rows) - 1)
        rows.insert(last + 1, row)
    return rows


def load_map():
    if not os.path.exists(MAP_PATH):
        return {}
    with open(MAP_PATH, encoding='utf-8') as handle:
        return json.load(handle)


def score(rows, mapping):
    counted = 0.0
    total = 0
    for row in rows:
        entry = mapping.get(row['key'], {})
        status = entry.get('status', 'planned')
        if status == 'n/a':
            continue
        total += 1
        counted += {'done': 1.0, 'partial': 0.5}.get(status, 0.0)
    # [EN] Rounded down, so a partial symbol never shows 100 (as ios-android-parity.py). [CN] 向下取整，有 partial 的符号不会显示 100。
    return (math.floor(100 * counted / total) if total else 0), total


def document(rows, mapping):
    out = ['# Android API 对照表 / The Android API map', '', '<!-- bound-classes: none -->', '',
           '<!-- Generated by scripts/android-api-map.py from the public headers and android/merged/api-map.json; do not edit by hand. -->',
           '<!-- 由 scripts/android-api-map.py 根据公开头文件与 android/merged/api-map.json 生成；请勿手动编辑。 -->', '']
    percent, total = score(rows, mapping)
    counts = dict.fromkeys(STATUSES, 0)
    for row in rows:
        counts[mapping.get(row['key'], {}).get('status', 'planned')] += 1
    out += ['| 中文 | English |', '|:---|:---|',
            '| iOS 库的每个公开符号（`CYLTableViewPlaceHolder/` 下公开头文件中的类、协议、方法、属性、常量、枚举、函数，含 CYLRefresh）及其在 `android/merged` 中的 Android 对应项（Kotlin，见 [Android-Port.md](Android-Port.md)）。状态：done 行为相同；partial 部分行为（见说明）；planned 尚未对齐（TODO）；n/a 仅 iOS（没有 Android 对应物的 UIKit 分类、Lottie / PAG / Rive 运行库等），不计入完成率。 | Every public symbol of the iOS library (classes, protocols, methods, properties, constants, enums and functions of the public headers under `CYLTableViewPlaceHolder/`, CYLRefresh included) with its Android counterpart in `android/merged` (Kotlin, see [Android-Port.md](Android-Port.md)). Status: done, the same behavior; partial, part of it (see the note); planned, not aligned yet (TODO); n/a, iOS only (UIKit categories with no Android counterpart, the Lottie / PAG / Rive runtimes...), left out of the score. |',
            '| **迁移完成率：{:d} / 100**（done + 0.5 × partial，向下取整，共 {:d} 个计入的符号；done {:d}、partial {:d}、planned {:d}、n/a {:d}）。 | **Migration score: {:d} / 100** (done + 0.5 × partial, rounded down, over {:d} counted symbols; done {:d}, partial {:d}, planned {:d}, n/a {:d}). |'
            .format(percent, total, counts['done'], counts['partial'], counts['planned'], counts['n/a'], percent, total, counts['done'], counts['partial'], counts['planned'], counts['n/a']),
            '']
    by_header = {}
    for row in rows:
        by_header.setdefault(row['header'], []).append(row)
    for header in sorted(by_header):
        header_rows = by_header[header]
        done = sum(1 for r in header_rows if mapping.get(r['key'], {}).get('status') == 'done')
        out += ['## `{}`'.format(header.replace('CYLTableViewPlaceHolder/', '', 1)), '',
                '| iOS API | Android API | 状态 / Status | 说明 / Note |', '|:---|:---|:---|:---|']
        for row in header_rows:
            entry = mapping.get(row['key'], {})
            status = entry.get('status', 'planned')
            status = 'planned (TODO)' if status == 'planned' else status
            android = entry.get('android', '')
            note = entry.get('note', '')
            ios = '`{}`'.format(row['name']) if row['kind'] in ('class', 'category', 'protocol', 'constant', 'enum', 'typedef', 'function') else '`{}` `{}`'.format(row['owner'], row['name'])
            out.append('| {} | {} | {} | {} |'.format(ios, f'`{android}`' if android else '—', status, note))
        out.append('')
        del done
    return '\n'.join(out)


NAV_BLOCKS = (re.compile(r'<!-- docs-navigation:start -->.*?<!-- docs-navigation:end -->\n*', re.DOTALL),
              re.compile(r'<!-- docs-binding:start -->.*?<!-- docs-binding:end -->\n*', re.DOTALL))


def without_navigation(text):
    """
    [EN] The document without the blocks scripts/update-docs-navigation.py writes.
    [CN] 去掉 update-docs-navigation.py 写入的块。
    """
    for pattern in NAV_BLOCKS:
        text = pattern.sub('', text)
    return re.sub(r'\n+', '\n', text)


def with_navigation_of(existing, text):
    """
    [EN] The text with the navigation and binding blocks of scripts/update-docs-navigation.py, filled the way that script
         fills them (after the `bound-classes` line), so both scripts agree on the document. `existing` is unused and kept
         for the callers.
    [CN] 在 `bound-classes` 一行之后加入 update-docs-navigation.py 的导航块与绑定块，内容与该脚本生成的相同，两个脚本对文档的结果一致。
         `existing` 未使用，为调用方保留。
    """
    spec = importlib.util.spec_from_file_location('update_docs_navigation', os.path.join(ROOT, 'scripts', 'update-docs-navigation.py'))
    navigation = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(navigation)
    marker = re.search(r'<!--\s*bound-classes:.*?-->\n', text)
    if marker and navigation.NAV[0] not in text:
        blocks = f'\n{navigation.NAV[0]}\n{navigation.NAV[1]}\n\n{navigation.BIND[0]}\n{navigation.BIND[1]}\n'
        text = text[:marker.end()] + blocks + text[marker.end():]
    text = navigation.replace_block(text, navigation.NAV, navigation.navigation_rows(text))
    return navigation.replace_block(text, navigation.BIND, navigation.binding_rows(text))


def problems_of(rows, mapping):
    """[EN] Entries of the map that are not public symbols, or have an unknown status. [CN] 不是公开符号或状态未知的条目。"""
    problems = []
    keys = {row['key'] for row in rows}
    for key, entry in mapping.items():
        if key not in keys:
            problems.append(f'api-map.json: {key} is not a public iOS symbol')
        if entry.get('status') not in STATUSES:
            problems.append('api-map.json: {} has the status {!r}; use one of {}'.format(key, entry.get('status'), ', '.join(STATUSES)))
    return problems


def check(rows, mapping, text, problems):
    """[EN] `--check`: the document is up to date and the map is valid. [CN] `--check`：文档是最新的且对照表有效。"""
    current = pathlib.Path(DOC_PATH).read_text(encoding='utf-8') if os.path.exists(DOC_PATH) else ''
    if problems:
        print('\n'.join(problems))
    if current.rstrip('\n') != text.rstrip('\n'):
        problems.append(f'{os.path.relpath(DOC_PATH, ROOT)} is out of date: run python3 scripts/android-api-map.py')
        print(problems[-1])
    if not problems:
        print(f'docs/Android-API-Map.md is up to date ({len(rows):d} symbols, score {score(rows, mapping)[0]:d}).')
    return 1 if problems else 0


def write(rows, mapping, text, problems):
    """[EN] Writes the document, keeping its navigation blocks. [CN] 写入文档，保留其导航块。"""
    if problems:
        print('\n'.join(problems))
        return 1
    existing = pathlib.Path(DOC_PATH).read_text(encoding='utf-8') if os.path.exists(DOC_PATH) else ''
    with open(DOC_PATH, 'w', encoding='utf-8') as handle:
        handle.write(with_navigation_of(existing, text))
    print(f'wrote {os.path.relpath(DOC_PATH, ROOT)}: {len(rows):d} symbols, score {score(rows, mapping)[0]:d}')
    return 0


def main():
    rows = inventory()
    if '--list' in sys.argv:
        for row in rows:
            print('{}\t{}\t{}'.format(row['kind'], row['header'], row['key']))
        return 0
    mapping = load_map()
    problems = problems_of(rows, mapping)
    text = with_navigation_of('', document(rows, mapping))
    if '--check' in sys.argv:
        return check(rows, mapping, text, problems)
    return write(rows, mapping, text, problems)


if __name__ == '__main__':
    sys.exit(main())
