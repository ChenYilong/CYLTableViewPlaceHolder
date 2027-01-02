# Scripts (`scripts`)

Full text of the `scripts` rule (owner's rule, 2026-12-14). Summary: [instructions.md](../../instructions.md), heading
"Tag: Scripts". Folder: [`scripts/`](../../scripts/). Skill:
[`docs/instructions/skills/cyl-scripts/SKILL.md`](skills/cyl-scripts/SKILL.md). English only.

## The rule

- **Read this file in full before running a script.** Before any script operation (running, editing, writing or
  deleting a file in `scripts/`, or a command that calls one), read this whole tag file, every time, then act. The
  catalog below says what each script is for; the script's own header says its exact arguments.
- **One folder: `scripts/` in the repository root.** Every script file you use in this project is saved there, never
  loose in the root, in `docs/`, in `/tmp` or in the session scratchpad. Platform-local helpers that belong to one
  port stay in that port's own `scripts/` folder (for example `CrossPlatform/harmonyos-cylplaceholder/scripts/build.sh`)
  and are listed under "Port-local scripts" below.
- **Look before you write.** Before creating a script, search this catalog and `ls scripts/` for one that already does
  the job; extend or call it instead of adding a near-duplicate. When you add or remove a script, update the catalog in
  the same change.
- **Run scripts with `bash`, not `zsh`** (tag `macos`, "Running scripts: bash first"): `bash scripts/<name>.sh`;
  Python scripts run as `python3 scripts/<name>.py`. Every shell script starts with a `Usage:` comment line.
- **After the script task, decide: keep or delete.** A script that was only needed once (a migration, a one-off
  conversion, a throwaway probe) is deleted before the commit. A script that later tasks can use (CI, tests, checks,
  releases, syncs) is kept, and the same change records in this file: **when** to use it (which scenario), **how** to run
  it, **which arguments** it takes and what they mean, **how to change it** (the one place to edit, what else must stay
  in step: the workflow that calls it, the document it generates) and **what it prints or returns**.
- **CI and local runs call one script.** When a workflow job and a local dry run need the same steps, put the steps in
  a script under `scripts/` and call it from both (tag `ci`, "Local dry-run CI").
- **Never put a secret in a script.** Read it from the environment or a file outside the repository.

## Catalog

Arguments are in each script's header (`Usage:` line or docstring); the column "Use when" is the scenario.

### Documents and navigation

| Script | What it does | Use when |
|:---|:---|:---|
| `update-docs-navigation.py` | Regenerates (`--check` only verifies) the navigation and binding tables of the bilingual README and docs. | After any change in `README.md` or `docs/`; before every push (`--check`). |
| `check_doc_comments.py` | Checks that every public declaration has a documentation comment directly above it. | After adding or changing public API; before every push. |
| `ios-api-map.py` | Generates (`--check` verifies) `docs/iOS-API-Map.md`, the Android to iOS API map. | After any change to an Android or iOS API comment or signature. |
| `android-api-map.py` | Generates (`--check` verifies) the iOS to Android API map. | Same as above. |
| `ios-android-parity.py` | Generates (`--check` verifies) the iOS to Android parity table. | Same as above. |
| `check_localizations.py` | Checks the localization files against the localization rules. | After adding user-facing text. |
| `check_screenshots.py` | Checks that every screenshot follows the screenshot rules (names, header, footer). | Before every commit that adds an image (never commit images here, tag `assets`). |
| `screenshot_sheet.py` | Stitches screenshots into one portrait sheet with an English header, captions and footer. | When a task shows results as screenshots. |
| `cyl_assets.py` | Module: where the screenshots live (the image repository). Imported by the two scripts above. | Not run by hand. |

### Packages, resources and API surface

| Script | What it does | Use when |
|:---|:---|:---|
| `check_package_licenses.py` | Checks that every published package carries the project license. | Before a release or a package change. |
| `check_resources.py` | Checks (`--sync` copies) that every port's core images equal the iOS core bundle. | After adding, changing or removing an image. |
| `check-target-names.py` | Checks that no example target has the name of a target in a Swift package it uses. | After adding or renaming a target or a package. |
| `spm-api-surface.py` | Compares the podspec's public headers with what the SwiftPM build exposes; `spm-api-surface-accepted.txt` lists accepted differences. | After adding a public header. |
| `ios-public-api.json` | Data file of `ios-api-map.py`. | Not run. |
| `make_svga_scenes.py` | Writes the SVGA twins of the Rive scenes. | When a Rive scene changes. |
| `harmony-l10n-check.js`, `harmony-port-tables.js`, `harmony-quality-score.js`, `harmonyos-center-check.py` | HarmonyOS text keys, port tables, quality score and icon-title centre line. | HarmonyOS work (`node` or `python3`). |

### Lint (every language; `lint/README.md`)

| Script | What it does | Use when |
|:---|:---|:---|
| `check-lint.sh [--update-baseline] [linter...]` | Runs every linter on a clean copy of the working tree and fails (exit 1) on a finding above `lint/baseline.tsv`; exit 2 when a linter cannot run. | Before every push (CI job `Lint`); after editing a rule or a profile. `--update-baseline` only after fixing findings or with the owner's approval. |
| `lint-tool.sh <tool>` | Downloads one pinned linter into `~/.cache/cyl-lint`, checks its SHA-256 and prints its path. | Called by `check-lint.sh`; edit it to change a version. |
| `lint_gate.py copy\|gate ...` | Makes the clean copy and compares reports with the baseline. | Called by `check-lint.sh`, not by hand. |

### Build, test and CI (iOS, macOS)

| Script | What it does | Use when |
|:---|:---|:---|
| `ci-changes.sh <workflow file>` and `ci-docs-only.sh <reference> <head>` | Decide whether a push changed only documents (CI skips). `test-ci-docs-only.sh` tests both on a throwaway repository. | In a workflow's `changes` job; after editing either script. |
| `conflict-gate.sh <base branch>` and `test-conflict-gate.sh` | Merges `origin/<base branch>` into the checked-out head without committing: exit 0 merges, 1 lists the conflicting files, any other git failure keeps git's exit code. The test covers these on a throwaway repository. | First job of `ios.yml`, `android.yml`, `ios15-runtime.yml` (run the gate only on a throwaway checkout); the test in the `shellcheck` job and after editing the gate. |
| `ci-destination.sh [simulator] [min iOS]` | Prints the simulator destination CI uses. | Called by the other `ci-*` scripts. |
| `ci-build-example.sh <demo folder>` | Builds and runs one example's UI tests and screenshot. | Dry run of a `Demo` job. |
| `ci-spm-build.sh`, `ci-spm-package-tests.sh [simulator]` | SwiftPM build and package tests. | Dry run of `SPM build` / `SPM package tests`. |
| `ci-publish-screenshots.sh <folder>` | Publishes CI screenshots to `ChenYilong/ChenYilong` and comments; needs `SCREENSHOT_TOKEN` to push. `FULL_RUN=true` (set by `ios.yml` when every demo succeeded) empties the folder first; otherwise only same-name pictures are replaced. Target repository and branch: `IMAGE_REPO` and `BRANCH` at its top. | In the screenshot job of `ios.yml` only; a fork's pull request publishes nothing. |
| `test-ci-publish-screenshots.sh` | Tests `ci-publish-screenshots.sh` on a throwaway bare repository with a `gh` stub: partial and complete runs, a failed copy pushes nothing and exits 1, the comment links the folder. No GitHub, no token. | After editing the publish script; the `shellcheck` job of `ios.yml` runs `bash scripts/test-ci-publish-screenshots.sh` (bash 4 or later). |
| `framework-build.sh`, `ios15-build.sh`, `unit-tests.sh [simulator]` | Framework build and analyze, iOS 15 deployment build, unit tests. | Dry run of the matching jobs. |
| `accessibility-tests.sh [simulator]`, `animation-tests.sh [static\|dynamic] [PAG\|PAGEnterprise] [simulator]` | Accessibility and animation tests. | Dry run of the matching jobs. |
| `device-tests.sh <UDID> <team ID> [target]` | Tests on a real device. | Only with a device and a team ID. |
| `install-ios15-simulator.sh` | Installs an iOS 15 simulator runtime. | When the machine has none. |
| `pod-lint.sh lib [options]`, `pod-lint.xcconfig` | `pod lib lint` of every subspec with the iOS 15 override. | Podspec changes only (examples and CI use SwiftPM). |
| `test-pod-lint-fallback.sh` | Tests the copy step of `pod-lint.sh xcframework`: the rsync copy and the tar fallback must give the same tree (symlinks kept, no AppleDouble files or extended attributes). Carthage, xcodebuild and the CYLTabBarController build are stubs. | After editing the copy step of `pod-lint.sh`; the `shellcheck` job of `ios.yml` runs `bash scripts/test-pod-lint-fallback.sh`. |
| `cyltabbarcontroller-checkout.sh [--full]`, `cyltabbarcontroller-xcframework.sh [simulator\|all]`, `classifymenu-checkout.sh` | Check out or build the sibling libraries at the pinned commit. | When a build needs them. |
| `resolve-cyltabbarcontroller-commit.sh [--write files]` | Prints the CYLTabBarController commit to use; `CYL_TABBAR_COMMIT` overrides it. | Android CI step `clone-tabbar`; change the pin through the env var, not the script. |
| `codegraph-rebuild.sh [repo root]` | Full CodeGraph rebuild (`init` where missing, `index`, `status`) of the root and each platform project folder; prints files, nodes, edges and parse failures per folder. Default root: the git worktree of the current directory. Adds the `.h` to `objc` mapping to a folder `codegraph.json` when `.h` files with `@class` fail. Change the folder rule in its `FOLDERS` loop and header. | When the CodeGraph indexes are stale or a platform folder is added. |

### Android, HarmonyOS, mini program and releases

| Script | What it does | Use when |
|:---|:---|:---|
| `ci-android-tests.sh <step>...` | Android CI steps (`clone-tabbar`, `clone-classifymenu`, `unit-tests`, `build-example`, `publish`, `rn-tests`, `miniprogram-tests`: Mini Program `sync-example` + `npm test`, needs `clone-tabbar` first and node 22.6 or newer; `rn-ts-tests`: the React Native TypeScript tests, `npm ci --ignore-scripts` then `npm test` (adds the renderer test with react, react-test-renderer and tsx), node 22.6 or newer; `flutter-tests`: `flutter test`, needs the Flutter SDK on PATH; the tests are known to pass on 3.47.9 and 3.50.3; CI pins 3.50.3; `web-tests`: the web element's `npm test` in headless Chrome, `CHROME` sets the browser). Jobs `Mini Program tests`, `React Native TypeScript tests`, `Flutter tests` and `Web tests` of `android.yml` call these steps. | Dry run of `Android unit tests`; keep step names in step with `.github/workflows/android.yml`. |
| `publish-android.sh`, `publish-android-native-to-maven-local.sh`, `publish-platforms.sh` | Publish Android modules and the non-iOS packages. | Releases; owner approval first (tag `ci`). |
| `release-tag.sh <x.y.z>` | Checks, then tags this repository and the SwiftPM mirror. | Owner's release only. |
| `sync-spm-mirror.sh [branch]`, `sync-harmonyos-classifymenu.sh [--check]`, `sync-harmonyos-cylanimateditem.sh [--check]` | Sync the SwiftPM mirror and the HarmonyOS copies. | After changing the synced sources. |
| `spm-mirror-README.md` | Text copied into the mirror. | Not run. |

### Machine care

| Script | What it does | Use when |
|:---|:---|:---|
| `free-ram-macos-lock.sh`, `free-ram-macos-simulators.sh`, `free-ram-macos-display.swift`, `free-ram-windows.ps1`, `free-ram-windows-display.ps1` | Free memory and hold the shared heavy-job lock (`docs/Free-RAM.md`). | Before a heavy local job on a shared machine. |

`scripts/scripts.base` is a vault view of this folder, and `scripts/instructions.md` is the folder's instruction file.

## Port-local scripts

Each port keeps its own scripts in its own folder, with a `Usage:` line: HarmonyOS
`CrossPlatform/harmonyos-cylplaceholder/scripts/build.sh` (ASCII paths only) and
`.../cylanimateditem/tools/cyl_hap_x86_64.py`. Read the port's document before running them.

## Adding a script (checklist)

1. Search this catalog and `ls scripts/`; reuse before writing.
2. Create it in `scripts/` with a `Usage:` line (shell) or a docstring (Python): purpose, arguments, exit codes.
3. Run it once; show the output in the task record (`docs/Task-Log.md`).
4. Decide keep or delete. Keep: add a catalog row here with the scenario, the arguments and how to change it, and
   mention it in `scripts/instructions.md`. Delete: remove the file before the commit.
5. If a workflow calls it, change the workflow in its own branch and pull request (tag `ci`).
