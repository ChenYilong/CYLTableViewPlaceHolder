"""Helper of scripts/check-lint.sh (run it through that script, from its work folder).

    python3 scripts/lint_gate.py copy
    python3 scripts/lint_gate.py gate [--update] <linter>...

The repository is the one this file is in; the work folder is the current directory, with the clean copy in `src/` and
each linter's report in `raw/<linter>.out`. No path is taken from the command line.

`copy` writes the tracked and unignored files into `src/`, without AppleDouble files, with the file modes of the git
index (network and exFAT volumes do not keep them). `gate` reads each linter's report, leaves out vendored copies
(folders with an UPSTREAM_COMMIT file; their findings belong upstream), adds suppression comments without a reason,
and compares the count per (linter, rule, file) with lint/baseline.tsv. Exit codes: 0 nothing new, 1 new findings,
2 a report could not be read or
`copy` found `src/` already there.
"""
import collections
import json
import os
import re
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BASELINE = ROOT / 'lint' / 'baseline.tsv'
# Never baselined: these must be clean.
ZERO = ('ast-grep', 'dart')


def git_list(*arguments):
    output = subprocess.run(['git', 'ls-files', '-z', *arguments], cwd=ROOT, check=True, capture_output=True).stdout
    return [entry for entry in output.decode().split('\0') if entry]


def copy():
    target = Path.cwd() / 'src'
    if target.exists():
        print(f'lint_gate.py: {target} exists; run this through scripts/check-lint.sh, which uses an empty work folder',
              file=sys.stderr)
        sys.exit(2)
    modes = {line.split('\t', 1)[1]: line.split()[0] for line in git_list('-s')}
    for path in git_list('-co', '--exclude-standard'):
        source = ROOT / path
        if source.name.startswith('._') or source.is_symlink() or not source.is_file():
            continue
        destination = target / path
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, destination)
        destination.chmod(0o755 if modes.get(path) == '100755' else 0o644)


# One reader per linter: each yields (rule, file, line, message); `file` is absolute or relative to the copy.
def read_ast_grep(text):
    for item in json.loads(text):
        yield item.get('ruleId') or 'suppression', item['file'], item['range']['start']['line'] + 1, item['message']


def read_swiftlint(text):
    for item in json.loads(text):
        yield item['rule_id'], item['file'], item['line'], item['reason']


def read_detekt(text):
    for element in ET.fromstring(text).iter('file'):
        for error in element.iter('error'):
            yield error.get('source').replace('detekt.', ''), element.get('name'), error.get('line'), error.get('message')


def read_eslint(text):
    for item in json.loads(text):
        for message in item['messages']:
            rule = message['ruleId'] or ('parse-error' if message.get('fatal') else 'unused-disable-directive')
            yield rule, item['filePath'], message.get('line'), message['message']


def read_ruff(text):
    for item in json.loads(text):
        yield item['code'] or 'syntax', item['filename'], item['location']['row'], item['message']


def read_shellcheck(text):
    for item in json.loads(text)['comments']:
        yield f"SC{item['code']}", item['file'], item['line'], item['message']


def read_actionlint(text):
    for item in json.loads(text) or []:
        code = re.search(r'SC\d+', item['message'])
        yield item['kind'] + ('/' + code.group() if code else ''), item['filepath'], item['line'], item['message']


# "info • message • path:line:column • rule"; some Flutter versions write " - " instead of the bullet.
DART_FINDING = re.compile(r'\s*(?:info|warning|error) [•-] (.*) [•-] (\S+):(\d+):\d+ [•-] (\S+)\s*$')


def read_dart(text):
    clean, parsed = {}, set()
    for line in text.splitlines():
        package, _, rest = line.partition('\t')
        clean[package] = clean.get(package, False) or 'No issues found!' in rest
        found = DART_FINDING.match(rest)
        if found:
            message, path, number, rule = found.groups()
            parsed.add(package)
            yield rule, os.path.join(package, path), number, message
    unread = [package for package, is_clean in clean.items() if not is_clean and package not in parsed]
    if unread or not clean:
        raise ValueError(f'neither "No issues found!" nor a finding in the output of {unread or "flutter analyze"}')


def read_arkts(text):
    for item in json.loads(text):
        for message in item.get('messages', []):
            yield message['rule'], item['filePath'], message['line'], message['message']


READERS = {
    'ast-grep': read_ast_grep, 'swiftlint': read_swiftlint, 'detekt': read_detekt, 'eslint': read_eslint,
    'ruff': read_ruff, 'shellcheck': read_shellcheck, 'actionlint': read_actionlint, 'dart': read_dart,
    'arkts': read_arkts,
}

# A suppression comment must name the rule and give a reason after the separator.
SUPPRESSIONS = {
    'swiftlint': (('.swift',), re.compile(r'swiftlint:disable(?::\w+)?(?P<rest>.*)'), ' - '),
    'detekt': (('.kt', '.kts'), re.compile(r'@(?:file:)?Suppress\((?P<rest>.*)'), '//'),
    'eslint': (('.js', '.mjs', '.cjs', '.ts', '.tsx'), re.compile(r'(?://|/\*)\s*eslint-disable(?P<rest>.*)'), ' -- '),
    'ruff': (('.py',), re.compile(r'#\s*noqa(?P<rest>.*)'), ' - '),
    'shellcheck': (('.sh',), re.compile(r'#\s*shellcheck disable=(?P<rest>.*)'), '#'),
    'dart': (('.dart',), re.compile(r'//\s*ignore(?:_for_file)?:(?P<rest>.*)'), '//'),
    'ast-grep': (('.swift', '.kt', '.sh', '.ts', '.tsx', '.js'),
                 re.compile(r'(?://|#)\s*ast-grep-ignore(?P<rest>.*)'), ' -- '),
}


def source_files(src, extensions):
    for path in sorted(src.rglob('*')):
        relative = path.relative_to(src).as_posix()
        # The rule tests under lint/ hold samples, and this file names the comments it looks for.
        if path.is_file() and path.suffix in extensions and not relative.startswith('lint/') and relative != 'scripts/lint_gate.py':
            yield path, relative


def bare_suppressions(linter, src):
    if linter not in SUPPRESSIONS:
        return
    extensions, pattern, separator = SUPPRESSIONS[linter]
    for path, relative in source_files(src, extensions):
        for number, line in enumerate(path.read_text(encoding='utf-8', errors='replace').splitlines(), 1):
            found = pattern.search(line)
            if found and not found.group('rest').partition(separator)[2].strip():
                yield 'suppression-without-reason', relative, number, 'Name the rule and give a reason.'


def collect(linters):
    """The findings outside vendored copies, as {(linter, rule, file): [(line, message)]}."""
    src = (Path.cwd() / 'src').resolve()
    skip = tuple(marker.parent.relative_to(src).as_posix() + '/' for marker in src.rglob('UPSTREAM_COMMIT'))
    current = collections.defaultdict(list)
    for linter in linters:
        report = (Path.cwd() / 'raw' / f'{linter}.out').read_text(encoding='utf-8', errors='replace')
        for rule, path, line, message in [*READERS[linter](report), *bare_suppressions(linter, src)]:
            if os.path.isabs(path):
                path = os.path.relpath(os.path.realpath(path), src)
            path = os.path.normpath(path)
            if not path.startswith(skip):
                current[linter, rule, path].append((line, message))
    return current


def load_baseline():
    baseline = {}
    if BASELINE.exists():
        for line in BASELINE.read_text(encoding='utf-8').splitlines():
            if line and not line.startswith('#'):
                linter, rule, path, count = line.split('\t')
                baseline[linter, rule, path] = int(count)
    return baseline


def write_baseline(baseline, current, linters):
    kept = {key: count for key, count in baseline.items() if key[0] not in linters}
    kept.update({key: len(found) for key, found in current.items() if key[0] not in ZERO})
    with BASELINE.open('w', encoding='utf-8') as handle:
        handle.write('# linter, rule, file, number of findings. Written by: bash scripts/check-lint.sh --update-baseline\n')
        handle.writelines('\t'.join(key) + f'\t{kept[key]}\n' for key in sorted(kept))
    return kept


def report_new(key, found, allowed):
    linter, rule, path = key
    print(f'NEW {linter} {rule} {path}: {len(found)} found, {allowed} in the baseline')
    for line, message in found:
        print(f'    {path}:{line} {message}')
        if os.environ.get('GITHUB_ACTIONS'):
            text = message.replace('\n', ' ')
            print(f'::error file={path},line={line},title={linter} {rule}::{text}')


def summarize(current, baseline, linters):
    for linter in linters:
        mine = {key: found for key, found in current.items() if key[0] == linter}
        total = sum(len(found) for found in mine.values())
        rules = len({key[1] for key in mine})
        print(f'{linter:<10} {total:5} findings, {rules} rules')
    fixed = sum(max(0, count - len(current.get(key, []))) for key, count in baseline.items() if key[0] in linters)
    if fixed:
        print(f'{fixed} baseline findings are gone: lower the baseline with --update-baseline.')


def gate(arguments):
    # The names come from READERS, so no text of the command line reaches a path.
    linters = [name for name in READERS if name in arguments]
    unknown = set(arguments) - set(linters) - {'--update'}
    if unknown:
        print(f'lint_gate.py: unknown linter: {sorted(unknown)}', file=sys.stderr)
        return 2
    try:
        current = collect(linters)
    except (OSError, ValueError, KeyError, ET.ParseError) as error:
        print(f'lint_gate.py: cannot read a report: {error!r}', file=sys.stderr)
        return 2
    baseline = load_baseline()
    if '--update' in arguments:
        baseline = write_baseline(baseline, current, linters)
    failed = 0
    for key in sorted(current):
        allowed = baseline.get(key, 0)
        if len(current[key]) > allowed:
            failed += len(current[key]) - allowed
            report_new(key, current[key], allowed)
    summarize(current, baseline, linters)
    print(f'FAIL: {failed} new findings' if failed else 'OK: no new findings')
    return 1 if failed else 0


if __name__ == '__main__':
    if sys.argv[1] == 'copy':
        copy()
    else:
        sys.exit(gate(sys.argv[2:]))
