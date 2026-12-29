# Lint

One profile per language, run by one script, as a SonarCloud quality profile and quality gate work: the profile is the
rule list of each tool, the gate is **no new findings**. Method: CYLDeallocBlockExecutor's
[Lint-Rules-Research](https://github.com/ChenYilong/CYLDeallocBlockExecutor/blob/master/docs/Lint-Rules-Research.md).

```bash
bash scripts/check-lint.sh                 # everything; exit 0 clean, 1 new findings, 2 a linter could not run
bash scripts/check-lint.sh ast-grep ruff   # some linters
```

CI job: `Lint` in `.github/workflows/ios.yml`.

## Profiles

| Linter | Version | Languages | Profile | Gate |
|:---|:---|:---|:---|:---|
| ast-grep | 0.51.4 | Swift, Kotlin, Bash | `lint/rules/*.yml` (own rules) | zero findings |
| SwiftLint | 0.65.1 | Swift | default rules, without SourceKit (`lint/swiftlint.yml`) | baseline |
| detekt | 1.23.8 | Kotlin, KTS | default configuration, no type resolution | baseline |
| ESLint + typescript-eslint | 9.39.1 + 8.48.0 | TypeScript, TSX, JavaScript | `lint/eslint/eslint.config.mjs` | baseline |
| Ruff | 0.17.8 | Python | `--isolated` defaults | baseline |
| ShellCheck | 0.12.0 | every tracked `.sh` and commit-msg hook | defaults (the older `shellcheck` job stays) | baseline |
| actionlint | 1.7.12 | GitHub workflows | defaults plus ShellCheck on `run` blocks | baseline |
| `flutter analyze` | Flutter's analyzer 3.47.9 (pinned in the `Lint` job) | Dart | the packages' `analysis_options.yaml` | zero findings |
| HarmonyOS CodeLinter | DevEco Studio's | ArkTS (`harmonyos-cylplaceholder`) | CodeLinter defaults | baseline, **local only** |

## The gate and the baseline

`lint/baseline.tsv` holds the number of findings per linter, rule and file when the gate was introduced. A higher number
fails; a lower one prints a reminder. Fix findings, then run `bash scripts/check-lint.sh --update-baseline <linter>` and
commit the smaller baseline. Never raise a count to make a change pass without the owner's approval.

Limit: counts, not lines. Replacing one finding by another of the same rule in the same file passes.

Vendored copies (folders with an `UPSTREAM_COMMIT` file) are not counted: fix those upstream.

## Own rules

| Rule | Language | Past bug |
|:---|:---|:---|
| `bash-empty-array-nounset` | Bash | `db2f05aa`: an empty array stopped a `set -u` script on macOS bash 3.2 |
| `bash-npm-install-scripts` | Bash | `59916a29`: `npm ci` ran install scripts (SonarCloud `shell:S6505`) |
| `kotlin-restart-token-grows` | Kotlin | `eebe071e`: `!=` replayed the animation on a token reset |
| `swift-interpolator-nan` | Swift | `9d7683e1`: NaN passed `input <= 0` in the refresh interpolators |

Each rule reports on the commit before its fix and is silent on the fixed lines.

To add one: write `lint/rules/<id>.yml` with `severity: error` and a `files` glob, write `lint/tests/<id>-test.yml` with
at least one `valid` and one `invalid` sample, run it on the commit before the fix and on the fix, then read every
finding on the current tree.

## Suppressions

Name the rule and give a reason, or `check-lint.sh` reports `suppression-without-reason`.

| Linter | Form |
|:---|:---|
| ast-grep | `# ast-grep-ignore: <id> -- reason` |
| SwiftLint | `// swiftlint:disable:next <rule> - reason` |
| detekt | `@Suppress("<Rule>") // reason` |
| ESLint | `// eslint-disable-next-line <rule> -- reason` |
| Ruff | `# noqa: <code> - reason` |
| ShellCheck | `# shellcheck disable=SC0000  # reason` |
| Dart | `// ignore: <rule> // reason` |

## Versions

`scripts/lint-tool.sh` pins each download and the file it runs by SHA-256 (macOS arm64, Linux x86_64). ESLint is pinned
by `lint/eslint/package-lock.json`. Dart needs Flutter 3.47.9 (the script refuses another version) (npm marks ESLint 9.39.1 as no longer supported; moving to 10 changes the counts).
`lint/eslint/package.json` is private and not published. Findings differ between versions: after a bump, rewrite the baseline and compare.

## Not covered

- **Objective-C**: the existing `Framework build and analyze` job runs the Xcode static analyzer on the framework target
  and fails on a warning. No style linter; `.m` files outside that target (tests, the React Native iOS bridge) are not analyzed.
- **ArkTS in CI**: GitHub runners have no HarmonyOS SDK. The React Native and Flutter harmony folders are refused by
  CodeLinter (no app project around them).
- **Android lint** (needs a Gradle build), detekt rules that need types, ktlint (the repository does not use it).
- **TypeScript types**: ESLint runs without type information; `npm run typecheck` is not part of this gate.
- **Flutter 3.50**: the `Flutter tests` job runs 3.50.3, whose analyzer reports 39 `deprecated_member_use` (the
  `material.dart` / `cupertino.dart` imports move to packages) in 26 files. Raising the `Lint` job needs that migration.
- **Java**: one file (`android/merged/r8-check`); detekt does not read Java.
- **Ruby, PowerShell**, XML, JSON, WXML / WXSS, Markdown.
