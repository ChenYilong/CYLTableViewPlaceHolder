#!/usr/bin/env bash
# Usage: bash scripts/check-lint.sh [--update-baseline] [linter...]
# Runs the lint profile of every language (lint/README.md) on a clean copy of the working tree (tracked and unignored
# files; no AppleDouble files; modes from the git index) and fails on any finding above lint/baseline.tsv.
# Linters (default: all): ast-grep swiftlint detekt eslint ruff shellcheck actionlint dart arkts
#   --update-baseline   write the current counts of the linters that ran into lint/baseline.tsv (never for ast-grep, dart)
# Needs: git, python3, curl, java 17 (detekt), npm (eslint), flutter (dart), DevEco Studio (arkts; skipped without it).
# CYL_LINT_RAW=<dir> keeps the raw linter reports there.
# Exit codes: 0 no new finding, 1 new findings or a failed rule test, 2 a linter could not run.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
update=()
[[ "${1:-}" == --update-baseline ]] && { update=(--update); shift; }
linters=("$@")
[[ $# -gt 0 ]] || linters=(ast-grep swiftlint detekt eslint ruff shellcheck actionlint dart arkts)

work="$(mktemp -d "${TMPDIR:-/tmp}/cyl-lint.XXXXXX")"
trap 'rm -rf "$work"' EXIT
src="$work/src"
raw="$work/raw"
mkdir -p "$raw"
broken() { echo "check-lint.sh: $* could not run" >&2; exit 2; }
tool() { local name="$1"; bash "$root/scripts/lint-tool.sh" "$name"; }
(cd "$work" && python3 -I "$root/scripts/lint_gate.py" copy) || broken "lint_gate.py copy"

# run <linter> <highest exit code that means "it ran"> <command...>: its report goes to $raw/<linter>.out.
run() {
  local name="$1" accept="$2" status=0
  shift 2
  "$@" > "$raw/$name.out" 2> "$raw/$name.err" || status=$?
  [[ $status -le $accept ]] || { tail -20 "$raw/$name.err" >&2; tail -20 "$raw/$name.out" >&2; broken "$name (exit $status)"; }
}
files() { (cd "$src" && find . -type f "$@" | sed 's|^\./||' | sort); }

ran=()
for linter in "${linters[@]}"; do
  echo "== $linter" >&2
  cd "$src"
  case "$linter" in
    ast-grep)
      bin="$(tool ast-grep)"
      "$bin" test -c lint/sgconfig.yml --skip-snapshot-tests >&2 || { echo "check-lint.sh: a rule test failed" >&2; exit 1; }
      for rule in lint/rules/*.yml; do
        grep -q '^severity: error$' "$rule" || { echo "check-lint.sh: $rule has no 'severity: error'" >&2; exit 1; }
      done
      run ast-grep 1 "$bin" scan -c lint/sgconfig.yml --error=no-suppress-all --error=unused-suppression --json=compact .
      ;;
    swiftlint)
      bin="$(tool swiftlint)"
      # Without SourceKit on both systems, so macOS and Linux report the same findings.
      run swiftlint 2 env SWIFTLINT_DISABLE_SOURCEKIT=1 "$bin" lint --no-cache --quiet --config lint/swiftlint.yml --reporter json
      ;;
    detekt)
      jar="$(tool detekt)"
      run detekt 2 java -jar "$jar" --input "$src" --build-upon-default-config --report "xml:$raw/detekt.xml"
      mv "$raw/detekt.xml" "$raw/detekt.out"
      ;;
    eslint)
      # node_modules live in the cache, one folder per content of the profile, installed from the lock file.
      key="$(cat lint/eslint/package-lock.json | git hash-object --stdin)"
      es="${CYL_LINT_CACHE:-$HOME/.cache/cyl-lint}/eslint-$key"
      if [[ ! -x "$es/node_modules/.bin/eslint" ]]; then
        mkdir -p "$es"
        cp lint/eslint/package.json lint/eslint/package-lock.json "$es/"
        (cd "$es" && npm ci --ignore-scripts --no-audit --no-fund) >&2 || broken "eslint (npm ci)"
      fi
      cp lint/eslint/eslint.config.mjs "$es/"
      run eslint 1 "$es/node_modules/.bin/eslint" -c "$es/eslint.config.mjs" -f json .
      ;;
    ruff)
      bin="$(tool ruff)"
      run ruff 1 "$bin" check --isolated --no-cache --output-format json .
      ;;
    shellcheck)
      bin="$(tool shellcheck)"
      scripts=()
      while IFS= read -r file; do scripts+=("$file"); done < <(files \( -name '*.sh' -o -name 'commit-msg' -o -name 'commit-msg.chained' \))
      run shellcheck 1 "$bin" -f json1 ${scripts[@]+"${scripts[@]}"}
      ;;
    actionlint)
      bin="$(tool actionlint)"
      shellcheck_bin="$(tool shellcheck)"
      run actionlint 1 "$bin" -shellcheck="$shellcheck_bin" -pyflakes= -format '{{json .}}' .github/workflows/*.yml
      ;;
    dart)
      command -v flutter > /dev/null || broken "dart (no flutter on PATH)"
      # Pinned like every linter, and as in the Lint job of ios.yml: other versions report other findings.
      wanted=3.47.9
      found="$(flutter --version --machine | sed -n 's/.*"frameworkVersion": *"\([^"]*\)".*/\1/p')" || found=""
      [[ "$found" == "$wanted" ]] || broken "dart (needs Flutter $wanted, found ${found:-none})"
      : > "$raw/dart.out"
      for package in CrossPlatform/flutter_cylplaceholder CrossPlatform/flutter_cylplaceholder/example; do
        cd "$src/$package"
        flutter pub get >&2 || broken "dart (flutter pub get in $package)"
        run dart-one 1 flutter analyze --no-pub
        awk -v package="$package" '{ print package "\t" $0 }' "$raw/dart-one.out" >> "$raw/dart.out"
      done
      ;;
    arkts)
      deveco="${DEVECO_HOME:-/Applications/DevEco-Studio.app/Contents}"
      if [[ ! -f "$deveco/plugins/codelinter/run/index.js" ]]; then
        echo "arkts: SKIPPED, no DevEco Studio at $deveco (GitHub runners have no HarmonyOS SDK)" >&2
        continue
      fi
      # The one complete HarmonyOS project. CodeLinter refuses the React Native and Flutter harmony folders (no app
      # project around them: "inspection path is incorrect").
      cd CrossPlatform/harmonyos-cylplaceholder
      run arkts 0 env DEVECO_SDK_HOME="$deveco/sdk" "$deveco/tools/node/bin/node" "$deveco/plugins/codelinter/run/index.js" -f json -o "$raw/arkts.json" .
      [[ -f "$raw/arkts.json" ]] || broken "arkts (no report)"
      mv "$raw/arkts.json" "$raw/arkts.out"
      ;;
    *) broken "$linter (unknown linter)" ;;
  esac
  ran+=("$linter")
done

if [[ -n "${CYL_LINT_RAW:-}" ]]; then
  # Reports of an earlier run are removed; "/." also copes with a run that wrote none.
  mkdir -p "$CYL_LINT_RAW"
  rm -f "$CYL_LINT_RAW"/*.out "$CYL_LINT_RAW"/*.err
  cp -R "$raw"/. "$CYL_LINT_RAW/"
fi
cd "$work"
python3 -I "$root/scripts/lint_gate.py" gate ${update[@]+"${update[@]}"} ${ran[@]+"${ran[@]}"}
