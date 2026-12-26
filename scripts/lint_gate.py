"""Helper of scripts/check-lint.sh (run it through that script).

    python3 scripts/lint_gate.py copy <repository> <folder>
    python3 scripts/lint_gate.py gate <repository> <copy> <raw reports> [--update] <linter>...

`copy` writes the tracked and unignored files into <folder>, without AppleDouble files, with the file modes of the git
index (network and exFAT volumes do not keep them). `gate` reads each linter's report, leaves out vendored copies
(folders with an UPSTREAM_COMMIT file; their findings belong upstream), adds suppression comments without a reason,
and compares the count per (linter, rule, file) with lint/baseline.tsv. Exit codes: 0 nothing new, 1 new findings,
2 a report could not be read.
"""
import collections
import json
import os
import re
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET

# Never baselined: these must be clean.
ZERO = ('ast-grep', 'dart')

# A suppression comment must name the rule and give a reason after it.
SUPPRESSIONS = {
    'swiftlint': (('.swift',), re.compile(r'swiftlint:disable(?::\w+)?(?P<rest>.*)'), ' - '),
    'detekt': (('.kt', '.kts'), re.compile(r'@(?:file:)?Suppress\((?P<rest>.*)'), '//'),
    'eslint': (('.js', '.mjs', '.cjs', '.ts', '.tsx'), re.compile(r'(?://|/\*)\s*eslint-disable(?P<rest>.*)'), ' -- '),
    'ruff': (('.py',), re.compile(r'#\s*noqa(?P<rest>.*)'), ' - '),
    'shellcheck': (('.sh',), re.compile(r'#\s*shellcheck disable=(?P<rest>.*)'), '#'),
    'dart': (('.dart',), re.compile(r'//\s*ignore(?:_for_file)?:(?P<rest>.*)'), '//'),
    'ast-grep': (('.swift', '.kt', '.sh', '.ts', '.tsx', '.js'), re.compile(r'(?://|#)\s*ast-grep-ignore(?P<rest>.*)'), ' -- '),
}


def copy(root, target):
    listed = subprocess.run(['git', '-C', root, 'ls-files', '-z', '-co', '--exclude-standard'], check=True,
                            capture_output=True).stdout.decode().split('\0')
    staged = subprocess.run(['git', '-C', root, 'ls-files', '-z', '-s'], check=True,
                            capture_output=True).stdout.decode().split('\0')
    modes = {line.split('\t', 1)[1]: line.split()[0] for line in staged if line}
    for path in listed:
        source = os.path.join(root, path)
        if not path or os.path.basename(path).startswith('._') or os.path.islink(source) or not os.path.isfile(source):
            continue
        destination = os.path.join(target, path)
        os.makedirs(os.path.dirname(destination), exist_ok=True)
        shutil.copyfile(source, destination)
        os.chmod(destination, 0o755 if modes.get(path) == '100755' else 0o644)


def read(path):
    with open(path, encoding='utf-8', errors='replace') as handle:
        return handle.read()


def findings(linter, src, raw):
    """Yields (rule, file, line, message); `file` is absolute or relative to the copy."""
    text = read(os.path.join(raw, linter + '.out'))
    if linter == 'ast-grep':
        for item in json.loads(text):
            yield item.get('ruleId') or 'suppression', item['file'], item['range']['start']['line'] + 1, item['message']
    elif linter == 'swiftlint':
        for item in json.loads(text):
            yield item['rule_id'], item['file'], item['line'], item['reason']
    elif linter == 'detekt':
        for element in ET.fromstring(text).iter('file'):
            for error in element.iter('error'):
                yield error.get('source').replace('detekt.', ''), element.get('name'), error.get('line'), error.get('message')
    elif linter == 'eslint':
        for item in json.loads(text):
            for message in item['messages']:
                rule = message['ruleId'] or ('parse-error' if message.get('fatal') else 'unused-disable-directive')
                yield rule, item['filePath'], message.get('line'), message['message']
    elif linter == 'ruff':
        for item in json.loads(text):
            yield item['code'] or 'syntax', item['filename'], item['location']['row'], item['message']
    elif linter == 'shellcheck':
        for item in json.loads(text)['comments']:
            yield f"SC{item['code']}", item['file'], item['line'], item['message']
    elif linter == 'actionlint':
        for item in json.loads(text) or []:
            code = re.search(r'SC\d+', item['message'])
            yield item['kind'] + ('/' + code.group() if code else ''), item['filepath'], item['line'], item['message']
    elif linter == 'dart':
        clean, parsed = {}, set()
        for line in text.splitlines():
            package, _, rest = line.partition('\t')
            clean[package] = clean.get(package, False) or 'No issues found!' in rest
            # "info • message • path:line:column • rule"; some Flutter versions write " - " instead of the bullet.
            found = re.match(r'\s*(?:info|warning|error) [•-] (.*) [•-] (\S+):(\d+):\d+ [•-] (\S+)\s*$', rest)
            if found:
                message, path, number, rule = found.groups()
                parsed.add(package)
                yield rule, os.path.join(package, path), number, message
        unread = [package for package, is_clean in clean.items() if not is_clean and package not in parsed]
        if unread or not clean:
            raise ValueError(f'neither "No issues found!" nor a finding in the output of {unread or "flutter analyze"}')
    elif linter == 'arkts':
        for item in json.loads(text):
            for message in item.get('messages', []):
                yield message['rule'], item['filePath'], message['line'], message['message']


def vendored(src):
    return tuple(os.path.relpath(folder, src) + os.sep for folder, _, names in os.walk(src) if 'UPSTREAM_COMMIT' in names)


def bare_suppressions(linter, src):
    if linter not in SUPPRESSIONS:
        return
    extensions, pattern, separator = SUPPRESSIONS[linter]
    for folder, _, names in os.walk(src):
        for name in names:
            path = os.path.relpath(os.path.join(folder, name), src)
            # The rule tests under lint/ hold samples, and this file names the comments it looks for.
            if not name.endswith(extensions) or path.startswith('lint' + os.sep) or path == 'scripts/lint_gate.py':
                continue
            for number, line in enumerate(read(os.path.join(src, path)).splitlines(), 1):
                found = pattern.search(line)
                if found:
                    after = found.group('rest').split(separator, 1)
                    if len(after) < 2 or not after[1].strip():
                        yield 'suppression-without-reason', path, number, 'Name the rule and give a reason.'


def gate(root, src, raw, arguments):
    update = '--update' in arguments
    linters = [argument for argument in arguments if argument != '--update']
    skip = vendored(src)
    real = os.path.realpath(src)
    baseline_path = os.path.join(root, 'lint', 'baseline.tsv')
    baseline = {}
    if os.path.exists(baseline_path):
        for line in read(baseline_path).splitlines():
            if line and not line.startswith('#'):
                linter, rule, path, count = line.split('\t')
                baseline[linter, rule, path] = int(count)

    current = collections.defaultdict(list)
    for linter in linters:
        try:
            found = list(findings(linter, src, raw))
        except (OSError, ValueError, KeyError, ET.ParseError) as error:
            print(f'lint_gate.py: cannot read the {linter} report: {error!r}', file=sys.stderr)
            return 2
        for rule, path, line, message in found + list(bare_suppressions(linter, src)):
            if os.path.isabs(path):
                path = os.path.relpath(os.path.realpath(path), real)
            path = os.path.normpath(path)
            if not path.startswith(skip):
                current[linter, rule, path].append((line, message))

    if update:
        kept = {key: count for key, count in baseline.items() if key[0] not in linters}
        kept.update({key: len(found) for key, found in current.items() if key[0] not in ZERO})
        with open(baseline_path, 'w', encoding='utf-8') as handle:
            handle.write('# linter, rule, file, number of findings. Written by: bash scripts/check-lint.sh --update-baseline\n')
            handle.writelines('\t'.join(key) + f'\t{kept[key]}\n' for key in sorted(kept))
        baseline = kept

    failed = 0
    for key in sorted(current):
        linter, rule, path = key
        extra = len(current[key]) - baseline.get(key, 0)
        if extra <= 0:
            continue
        failed += extra
        print(f'NEW {linter} {rule} {path}: {len(current[key])} found, {baseline.get(key, 0)} in the baseline')
        for line, message in current[key]:
            print(f'    {path}:{line} {message}')
            if os.environ.get('GITHUB_ACTIONS'):
                text = message.replace('\n', ' ')
                print(f'::error file={path},line={line},title={linter} {rule}::{text}')
    fixed = sum(max(0, count - len(current.get(key, []))) for key, count in baseline.items() if key[0] in linters)
    for linter in linters:
        total = sum(len(found) for key, found in current.items() if key[0] == linter)
        rules = len({key[1] for key in current if key[0] == linter})
        print(f'{linter:<10} {total:5} findings, {rules} rules')
    if fixed:
        print(f'{fixed} baseline findings are gone: lower the baseline with --update-baseline.')
    print(f'FAIL: {failed} new findings' if failed else 'OK: no new findings')
    return 1 if failed else 0


if __name__ == '__main__':
    if sys.argv[1] == 'copy':
        copy(sys.argv[2], sys.argv[3])
    else:
        sys.exit(gate(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5:]))
