# Folder instructions

This repository contains an Objective-C table-view placeholder library, an
integrated refresh component, and an iOS example. It inherits the vault's root
instructions. Read `AGENTS.md` before changing the project.

Rules are grouped by tag. Each line is a summary; follow its link to `docs/instructions/<tag>.md` for the full rule when
the tag or keyword matches the task. Tags: `behavioral`, `workflow`, `testing`, `ci`, `windows`, `macos`, `harmonyos`, `examples`, `code`, `l10n-a11y`, `scripts`, `docs`, `git`. Agent rules: `AGENTS.md` (same tags).

## Tag: Behavioral guidelines (`behavioral`)

- **Read this file in full before any task (mandatory, owner's rule, 2026-11-22):** [docs/instructions/behavioral.md](docs/instructions/behavioral.md). Its rules (think before
  coding, simplicity first, surgical changes, goal-driven execution) apply to every task; do not skim or summarize it.

## Tag: Task workflow (`workflow`)

Recording tasks, scoring, other sessions, porting another project. Full text: [docs/instructions/workflow.md](docs/instructions/workflow.md).

- [Record every task in docs before starting it](docs/instructions/workflow.md#record-every-task-in-docs-before-starting-it): Before starting any task, write it down in `docs/`, so an interrupted task never loses its context: the next session (or another agent) finds what was asked, why, and how far it got.
  - Subsections: [Before the TODO: check the other sessions first](docs/instructions/workflow.md#before-the-todo-check-the-other-sessions-first), [Re-read the rules a pull changes](docs/instructions/workflow.md#re-read-the-rules-a-pull-changes), [TODO and the branch at the top of the session](docs/instructions/workflow.md#todo-and-the-branch-at-the-top-of-the-session), [Acceptance criteria and scoring](docs/instructions/workflow.md#acceptance-criteria-and-scoring).
- [Translating or porting another project: its open pull requests and issues](docs/instructions/workflow.md#translating-or-porting-another-project-its-open-pull-requests-and-issues): When a document in this repository links to another project's GitHub repository as the source of a translation, a port or a similar task (for example CYLRefresh styles or flutter_easy_refresh in…
- [Questions for the owner go to the advisor first](docs/instructions/workflow.md#questions-for-the-owner-go-to-the-advisor-first) (`ask-owner`): before ending with a question, check the task documents, memory and `Context/`, let the advisor decide from that record, and ask the owner only what it cannot decide.
- [Session roles: Mac sessions for iOS, Win sessions for the other platforms (added 2026-11-19)](docs/instructions/workflow.md#session-roles-mac-sessions-for-ios-win-sessions-for-the-other-platforms-added-2026-11-19): Several agent sessions work on this repository at the same time.

## Tag: Testing scenario (`testing`)

Verification, shared emulators, screenshots. Full text: [docs/instructions/testing.md](docs/instructions/testing.md).

- [Emulator run rules: stop the app and the emulator when the test is over](docs/instructions/testing.md#emulator-run-rules-stop-the-app-and-the-emulator-when-the-test-is-over): read before every emulator or simulator run (owner's rule, 2026-11-25). After a test and its screenshots are finished, immediately kill the app and the emulator process; start the emulator again only when needed; never leave them running after the task is done.
- [Shared emulators: restart a hung emulator](docs/instructions/testing.md#shared-emulators-restart-a-hung-emulator): Several sessions share the Android emulator (`emulator-5556`) and the HarmonyOS emulator (`127.0.0.1:5555`).
- [Screenshots of local builds and CI/CD](docs/instructions/testing.md#screenshots-of-local-builds-and-cicd): These rules cover every screenshot: local simulator or device runs and CI/CD artifacts.
- **Where screenshots live (owner's rule, 2026-12-02): the image repository, not this one; load and store them as the tag `assets` says**.
  - Subsections: [Header and footer on stitched screenshots](docs/instructions/testing.md#header-and-footer-on-stitched-screenshots), [Enforcement: every screenshot passes the checker](docs/instructions/testing.md#enforcement-every-screenshot-passes-the-checker).

## Tag: CI/CD scenario (`ci`)

GitHub workflows and CI screenshots. Full text: [docs/instructions/ci.md](docs/instructions/ci.md).

- [CI results: local first, GitHub CI last](docs/instructions/ci.md#ci-results-local-first-github-ci-last) (owner's rule, 2026-12-01): build on this machine; else forward to a `Mac…` session (iOS) or a `Win…` session (other platforms); wait for GitHub CI only when none can replace the job.
- [Draft pull requests run no CI](docs/instructions/ci.md#draft-pull-requests-run-no-ci) (2026-12-28): after a push to a draft there is nothing to watch.
- [Merge conflict gate](docs/instructions/ci.md#merge-conflict-gate) (2026-12-28): check for merge conflicts before CI; with a conflict no CI job starts, and `iOS 15 runtime` fails.
- [A failed job stops its run](docs/instructions/ci.md#a-failed-job-stops-its-run) (2026-12-28): a failing required job cancels the rest of its own run.
- [While GitHub CI runs: run the local equivalent and fix failures](docs/instructions/ci.md#while-github-ci-runs-run-the-local-equivalent-and-fix-failures) (owner's rule, 2026-12-02): every time a CI result is awaited, run the local equivalent of each job meanwhile, debug and fix failures, push the fixes in one batch, and watch CI for one hour, fixing every new error.
- [Documents-only pushes skip the CI jobs](docs/instructions/ci.md#documents-only-pushes-skip-the-ci-jobs) (owner's rule, 2026-12-02): the `changes` job runs `scripts/ci-changes.sh <workflow file> (reference: the nearest earlier commit with a successful run of the workflow; scripts/ci-docs-only.sh <reference> <head>)` per push; CI runs when the before commit is unknown or has no successful run; never a skip marker; after a documents-only push the checks show `skipped` and there is nothing to watch.
- [Query CI through the GitHub MCP, never an unauthenticated curl](docs/instructions/ci.md#query-ci-through-the-github-mcp-never-an-unauthenticated-curl) (owner's rule, 2026-12-02): `actions_list`, `actions_get`, `get_job_logs`, `pull_request_read`, `list_branches`, `actions_run_trigger` first; curl only with `GH_TOKEN`, at most one request per 60 seconds; an error, 403/429, empty or field-less answer is UNKNOWN, never finished or green; a watcher never decides from a bare curl answer; `gh api` with the job token is fine in workflows.
- [Git transport: HTTP/1.1 first](docs/instructions/ci.md#git-transport-http11-first-also-in-the-git-tag) (owner's rule, 2026-12-02; also tag `git`): read `docs/instructions/git.md` in full before any git operation; run git over HTTP/1.1 (`git -c http.version=HTTP/1.1`, or the `GIT_CONFIG_*` environment variables for tools that start git) because HTTP/2 streams are cancelled on large repositories such as CYLTabBarController.
- [CI/CD](docs/instructions/ci.md#cicd): The default runner environment for iOS on GitHub CI/CD is **macOS 26** (`runs-on: ${{ vars.MACOS_RUNNER || 'macos-26' }}`, the stable image with its default Xcode 26.x); Linux-only jobs (docs,…
- [CI example screenshots](docs/instructions/ci.md#ci-example-screenshots): Every CI run that builds code must provide a screenshot of each example app running.
- [Read this file in full before any CI/CD operation](docs/instructions/ci.md#read-this-file-in-full-before-any-cicd-operation-owners-rule-2026-12-07) (owner's rule, 2026-12-07): read `docs/instructions/ci.md` from first to last line before any CI/CD operation.
- [Release setup is done on this machine](docs/instructions/ci.md#release-setup-is-done-on-this-machine-owners-rule-2026-12-07) (owner's rule, 2026-12-07): `gh` has the `workflow` scope; create the `release` environment and add workflow files on master here.
- [Release version floor](docs/instructions/ci.md#release-version-floor-never-below-cyltabbarcontroller-master-owners-rule-2026-12-16) (owner's rule, 2026-12-16): every release, on every platform, is >= `s.version` on line 3 of CYLTabBarController's `master` podspec; `scripts/check-min-version.sh` runs in `release-tag.sh`, the `version-gate` job of `release.yml` and `publish-platforms.sh`; an unreadable floor refuses the release.
- [pub.dev: first version by hand, then automated publishing](docs/instructions/ci.md#pubdev-first-version-by-hand-then-automated-publishing-owners-rule-2026-12-07) (owner's rule, 2026-12-07): `0.0.1` by hand; automated publishing on (tag pattern `{{version}}`; pub.dev requires the environment `release` (owner, 2026-12-24); the job `pub-dev` names it, the 2.0.4 job was refused because it named none), `PUB_DEV_ENABLED=true`, so `release.yml` publishes on every version tag; pubspec version = tag.
- [Report local CI before GitHub CI](docs/instructions/ci.md#report-local-ci-before-github-ci-owners-rule-2026-12-07) (owner's rule, 2026-12-07): an Item / State table, Local CI row first, then GitHub CI on <commit>.
- [Local dry-run CI before GitHub CI reports, posted on the pull request](docs/instructions/ci.md#local-dry-run-ci-before-github-ci-reports-posted-on-the-pull-request-owners-rule-2026-12-10) (owner's rule, 2026-12-10): read `docs/instructions/ci.md` in full first; dry-run the local equivalent of every job the push starts, alongside the push, and fix it until it is all green before GitHub CI reports; post the Item / State table as a pull request comment; when GitHub CI fails, find out why local CI missed it (steps, inputs, environment) and make the workflow and the local run call one script when steps or inputs differ.
- [After a green local dry run: the advisor reviews the pull request, then fix and reply](docs/instructions/ci.md#after-a-green-local-dry-run-the-advisor-reviews-the-pull-request-then-fix-and-reply-owners-rule-2026-12-10) (owner's rule, 2026-12-10): read `docs/instructions/ci.md` in full first; once the local dry run is all green, the advisor reviews the pull request (without an advisor, the default model writes the review), the review goes on the pull request as comments, then the default model fixes the accepted findings and replies to every finding.
- [Simulator work in a local dry run: simslim (mobai) first](docs/instructions/ci.md#simulator-work-in-a-local-dry-run-simslim-mobai-first-owners-rule-2026-12-18) (owner's rule, 2026-12-18): install `simslim` with `brew install mobai-app/tap/simslim` when missing, slim your own simulator, run the job against it, give back a service a job needs; the example and ci tag files are read in full first (2026-12-09, 2026-12-07).

## Tag: Windows scenario (`windows`)

What Windows sessions (Android, HarmonyOS, mini program) read first. Full text: [docs/instructions/windows.md](docs/instructions/windows.md).

- Windows sessions develop and test Android, HarmonyOS, the mini program, React Native and Flutter; iOS goes to macOS sessions. Read first: [HarmonyOS (owner's rule, 2026-11-16)](docs/instructions/harmonyos.md#harmonyos-owners-rule-2026-11-16), [HarmonyOS: IDE preparation and emulator prerequisites (added 2026-11-16)](docs/instructions/harmonyos.md#harmonyos-ide-preparation-and-emulator-prerequisites-added-2026-11-16), [Shared emulators: restart a hung emulator](docs/instructions/testing.md#shared-emulators-restart-a-hung-emulator), [Session roles: Mac sessions for iOS, Win sessions for the other platforms (added 2026-11-19)](docs/instructions/workflow.md#session-roles-mac-sessions-for-ios-win-sessions-for-the-other-platforms-added-2026-11-19).
- Shells: Git Bash runs `$`/Bash; device paths for `adb` need `MSYS_NO_PATHCONV=1`, and Windows `hdc` reads a forward-slash `C:/...` path as relative: pass native (backslash) paths.
- HarmonyOS builds use `CrossPlatform/harmonyos-cylplaceholder/scripts/build.sh` (ASCII paths only); the x86_64 emulator needs the `emulator` target HAP ([HarmonyOS: IDE preparation and emulator prerequisites (added 2026-11-16)](docs/instructions/harmonyos.md#harmonyos-ide-preparation-and-emulator-prerequisites-added-2026-11-16), item 5).

## Tag: macOS-only scenario (`macos`)

IOS, Xcode, CocoaPods, Swift, zsh vs bash. Full text: [docs/instructions/macos.md](docs/instructions/macos.md).

- macOS sessions own iOS: Xcode, the simulator, CocoaPods (`pod install`, `Podfile.lock`) and arm64-only tests handed over from Windows sessions. Also read: [Depending on CYLTabBarController](docs/instructions/code.md#depending-on-cyltabbarcontroller), [CI/CD](docs/instructions/ci.md#cicd).
- [Xcode and CocoaPods project checks](docs/instructions/macos.md#xcode-and-cocoapods-project-checks): When working on a runnable Xcode project, check its Podfile.
- [Swift examples and a Swift-friendly core](docs/instructions/macos.md#swift-examples-and-a-swift-friendly-core): iOS examples are written in Swift; the library stays Objective-C.
  - Subsections: [Examples](docs/instructions/macos.md#examples), [Making the Objective-C core Swift-friendly](docs/instructions/macos.md#making-the-objective-c-core-swift-friendly), [Examples have the lowest weight (owner's rule, 2026-11-13)](docs/instructions/macos.md#examples-have-the-lowest-weight-owners-rule-2026-11-13).
- [Simulator rules: stop the app and the simulator after a run (owner's rule, 2026-11-25)](docs/instructions/macos.md#simulator-rules-stop-the-app-and-the-simulator-after-a-run-owners-rule-2026-11-25): **Before running a simulator you must read this rule or the text here:** 运行模拟器 测试截图结束后 ，立即杀掉终止app，以及模拟器进程。使用时在重新启动。避免运行后，任务完毕也不关掉app ，也不关闭模拟器进程。 Same rule as [Emulator run rules](docs/instructions/testing.md#emulator-run-rules-stop-the-app-and-the-emulator-when-the-test-is-over) (all platforms). In English: after a simulator run (tests, screenshots) immediately terminate the app and shut down the simulator process (`xcrun simctl terminate` / `shutdown`, your own UDIDs only, never `shutdown all`); boot it again on the next use; never leave the app or the simulator running after the task.
- [Running scripts: bash first](docs/instructions/macos.md#running-scripts-bash-first): **Run scripts with bash, not zsh (added 2026-11-16).** The interactive shell here is zsh, which does not split an unquoted variable into words: `for f in $list`, `cmd $args` or `sips $box` get one…

## Tag: HarmonyOS scenario (`harmonyos`)

The HarmonyOS port, DevEco Studio, the emulator, arm64-only Rive and PAG. Full text: [docs/instructions/harmonyos.md](docs/instructions/harmonyos.md).

- [HarmonyOS (owner's rule, 2026-11-16)](docs/instructions/harmonyos.md#harmonyos-owners-rule-2026-11-16): **Version:** HarmonyOS 6.0.1 (API 21, Release); HarmonyOS SDK 6.0.1.112, `compileSdkVersion` / `targetSdkVersion` and the minimum `compatibleSdkVersion` 5.1.0(18) (lowest the dependencies and APIs…
  - Subsections: [HarmonyOS accessibility and localization (owner's rule, 2026-11-16)](docs/instructions/harmonyos.md#harmonyos-accessibility-and-localization-owners-rule-2026-11-16).
- [HarmonyOS: IDE preparation and emulator prerequisites (added 2026-11-16)](docs/instructions/harmonyos.md#harmonyos-ide-preparation-and-emulator-prerequisites-added-2026-11-16): Before any HarmonyOS work (building, installing or running a HAP, taking emulator screenshots), check these:
  - Subsections: [Rive and PAG: tests that only run on arm64 (owner's rule, 2026-11-22)](docs/instructions/harmonyos.md#rive-and-pag-tests-that-only-run-on-arm64-owners-rule-2026-11-22).

## Tag: Example demos (`examples`)

- **Read the tag file in full first (owner's rule, 2026-12-09):** before any example work, read [docs/instructions/examples.md](docs/instructions/examples.md) from the first line to the last, then start. ([details](docs/instructions/examples.md#read-this-file-in-full-before-any-example-work-owners-rule-2026-12-09))
- **Depend on the -Swift mirrors (owner's rule, 2026-12-09):** examples and the core's sub-components use the slim SwiftPM mirrors `<Library>-Swift` (CYLTabBarController issue #826), never the full repositories; non-iOS files at a pinned commit come through `scripts/cyltabbarcontroller-checkout.sh` (local clone first, else only that commit). ([details](docs/instructions/code.md#depend-on-the--swift-mirrors-owners-rule-2026-12-09))
- **Liquid Glass first (owner's rule, 2026-11-30):** tag lists and CYLTabBarController show Liquid Glass first, a switch changes both to flat and back, and the tab pages have a two-color gradient that follows light and dark mode by itself, a pale base in light mode (colors from the owner's reference screenshot) and a deep base in dark mode (from the running macOS iTerm2 profile, read only by a macOS session; Windows forwards it), moving as slow waves that stop with Reduce Motion. ([details](docs/instructions/examples.md#liquid-glass-first-a-flat-switch-and-the-page-gradient-owners-rule-2026-11-30))
- A demo screen that needs a sectioned list (table view with sections) uses CollectionViewClassifyMenu's tag list: titles and icons only, a tail fold control (the last tag is the expand / collapse button, icon only, itself a Liquid Glass tag), a colourful page behind the list (set in one shared place; the library draws one Liquid Glass card per section, the example draws no plate; long headers use headerMaxLines 2, icon colours are static template colours through menuStyleForItem + setIconColor, never .alwaysOriginal), a tap = the cell's tap, a long press = the subtitle in a callout with an arrow, `titleMaxLines` for wrapping titles (never a magic number), a title on every section header, content-wide tags, and the Liquid Glass tag style (`backgroundStyle`, never faked). ([details](docs/instructions/examples.md))
- **WeChat mini program AppID (owner's rule, 2026-12-01):** use the `appid` of `C:\w\cvcm-b\CrossPlatform\wechat-miniprogram\project.private.config.json` (never print or commit its value); `Mac…` sessions forward mini program development to a `Win…` session. ([details](docs/instructions/examples.md#wechat-mini-program-appid-and-who-develops-it-owners-rule-2026-12-01))

## Tag: Code and architecture (`code`)

Naming, conventions, dependencies, one refresh / HUD / animation component, packages. Full text: [docs/instructions/code.md](docs/instructions/code.md).

- [English naming rules](docs/instructions/code.md#english-naming-rules): Write repository instructions, skill instructions, and new identifier names in English.
- [Code conventions](docs/instructions/code.md#code-conventions): **The core** is the code published to a package registry: CocoaPods (the podspec's sources and resources), Maven / Gradle (the Android library modules), npm (the mini program and React Native…
  - Subsections: [Fix bugs in the core first (owner's rule, 2026-11-17)](docs/instructions/code.md#fix-bugs-in-the-core-first-owners-rule-2026-11-17), [Cross-platform API parity tables and the scoring loop (owner's rule, 2026-11-17)](docs/instructions/code.md#cross-platform-api-parity-tables-and-the-scoring-loop-owners-rule-2026-11-17), [Animation bugs: record, screenshot, fix in CYLTabBarController (owner's rule, 2026-11-17)](docs/instructions/code.md#animation-bugs-record-screenshot-fix-in-cyltabbarcontroller-owners-rule-2026-11-17), [Documentation comments on public API](docs/instructions/code.md#documentation-comments-on-public-api), [Reuse CYLPlaceholderView in the core](docs/instructions/code.md#reuse-cylplaceholderview-in-the-core).
- [Depending on CYLTabBarController](docs/instructions/code.md#depending-on-cyltabbarcontroller): This project always integrates CYLTabBarController through CocoaPods: never Swift Package Manager, Carthage, copied or vendored sources.
  - Subsections: [Not named CYLTabBarController (this project, and every other): by commit](docs/instructions/code.md#not-named-cyltabbarcontroller-this-project-and-every-other-by-commit), [Named CYLTabBarController: local path](docs/instructions/code.md#named-cyltabbarcontroller-local-path), [Integrating CYLTabBarController in the examples](docs/instructions/code.md#integrating-cyltabbarcontroller-in-the-examples).
- [Icon and title: CYLAnimatedItemView; CYLPlaceholderStackView only for what it cannot cover](docs/instructions/code.md#icon-and-title-cylanimateditemview-cylplaceholderstackview-only-for-what-it-cannot-cover): Owner's rule (2026-11-18), for the core and the examples on every platform (iOS, Android, HarmonyOS, the WeChat Mini Program, React Native, Flutter):
- [One refresh library: CYLRefresh](docs/instructions/code.md#one-refresh-library-cylrefresh): `CYLRefresh` is the only refresh library and the only refresh kernel on every platform:
- [One HUD: CYLPlaceholderHUD](docs/instructions/code.md#one-hud-cylplaceholderhud): The HUD follows the same rule as CYLRefresh: `CYLPlaceholderHUD` is the only HUD kernel on every platform, and its code lives in one folder: `CYLTableViewPlaceHolder/CYLPlaceholderHUD/` (iOS),…
- [License in every published package (owner's rule, 2026-11-17)](docs/instructions/code.md#license-in-every-published-package-owners-rule-2026-11-17): Every piece of code published to an external registry carries its license declaration inside the package itself: CocoaPods, Carthage / XCFramework, Gradle / Maven, npm, ohpm, pub.dev and any…
- [Bundled animations](docs/instructions/code.md#bundled-animations): `CYLTableViewPlaceHolder.bundle/Animations/` ships ready-made placeholder animations with Core: Lottie `.json`, PAG `.pag`, Rive `.riv` and GIF `.gif`, named `CYLPlaceholder<Scenario>.<ext>` and…
- [Animation playback controls in examples](docs/instructions/code.md#animation-playback-controls-in-examples): Every example page that shows animations (placeholder animations, refresh icons, tab bar item animations, any Lottie / Rive / PAG / GIF / frame animation) has, next to its one-shot "Play all", a…

## Tag: Localization and accessibility (`l10n-a11y`)

Localization files and accessibility on every platform. Full text: [docs/instructions/l10n-a11y.md](docs/instructions/l10n-a11y.md).

- [Localization](docs/instructions/l10n-a11y.md#localization): Localization is always several files: one per language, often several tables per language.
  - Subsections: [iOS: `.lproj` folders inside a `.bundle`](docs/instructions/l10n-a11y.md#ios-lproj-folders-inside-a-bundle), [The core bundle is permanent](docs/instructions/l10n-a11y.md#the-core-bundle-is-permanent), [Lookup macros: one per layer, at least two per project](docs/instructions/l10n-a11y.md#lookup-macros-one-per-layer-at-least-two-per-project), [Example-level bundles, always with macros](docs/instructions/l10n-a11y.md#example-level-bundles-always-with-macros), [Resource lookups: the same split for files](docs/instructions/l10n-a11y.md#resource-lookups-the-same-split-for-files), [Right-to-left and locale formatting](docs/instructions/l10n-a11y.md#right-to-left-and-locale-formatting), [Other platforms](docs/instructions/l10n-a11y.md#other-platforms).
- [Accessibility (VoiceOver, Voice Control, Switch Control, Dynamic Type)](docs/instructions/l10n-a11y.md#accessibility-voiceover-voice-control-switch-control-dynamic-type): Adapted from CYLTabBarController's rule "Accessibility is required everywhere".

## Tag: Attachments and images (`assets`)

- **Attachments and images (owner's rule, 2026-12-02):** when downloading or loading an attachment, especially an image, use the local path `../ChenYilong/CYLTableViewPlaceHolder/docs/assets/` first, not the GitHub URL; assume the repository `https://github.com/ChenYilong/ChenYilong` is already cloned next to this project. If the file is not there, run `git pull` in that clone and look again; only if it is still missing, load it from the network (`https://github.com/ChenYilong/ChenYilong/blob/master/CYLTableViewPlaceHolder/docs/assets/<file>` or the raw URL). To add one, commit and push it to that repository first, then embed the raw URL; never commit screenshots here. Full text: [docs/instructions/assets.md](docs/instructions/assets.md).

## Tag: Resource files (`resources`)

Every platform ships the same images: the iOS core bundle is the only source, ports keep byte-identical copies in their core packages (with the licenses), and `python3 scripts/check_resources.py` must pass (`--sync` copies). Full text: [docs/instructions/resources.md](docs/instructions/resources.md).

## Tag: Scripts (`scripts`)

Where scripts live, the catalog of what each one is for, keep or delete. Full text: [docs/instructions/scripts.md](docs/instructions/scripts.md).

- **Before any script operation, read [docs/instructions/scripts.md](docs/instructions/scripts.md) in full (owner's rule, 2026-12-14).** Running, writing, editing or deleting a script: read the whole scripts tag file first, every time, then act.
- Every script of this project is saved in the root `scripts/` folder; before creating one, search the catalog there for an existing script.
- After the script task, decide whether to delete the script; a script kept for later tasks (CI, tests, checks) gets a catalog entry saying when to use it, how to run it, its arguments and how to change it. Skill: `cyl-scripts`.

## Tag: Documentation scenario (`docs`)

Bilingual docs, instruction files and their tags. Full text: [docs/instructions/docs.md](docs/instructions/docs.md).

- **Instruction files are organized by tags (owner's rule, 2026-11-22).** Every instruction file (`instructions.md`, `AGENTS.md`, `CLAUDE.md`, each folder `instructions.md`, `.github/copilot-instructions.md`) groups its content under visible `## Tag: <name>` headings (never hidden or collapsed) and stays within 200 lines. When a tag's content would push a file past 200 lines, the overflow moves to `docs/instructions/<tag>.md` (English only, one file per tag, outside the bilingual docs rule and the docs navigation) and the file keeps a one-line summary with a relative link, so the details are read when the tag or keyword comes up. Details: [docs/instructions/docs.md](docs/instructions/docs.md#instruction-files-tags-and-the-200-line-limit).
- [Bilingual documentation (Chinese and English)](docs/instructions/docs.md#bilingual-documentation-chinese-and-english): `README.md` and every document in `docs/` are bilingual: Chinese and English side by side.
  - Subsections: [Reading](docs/instructions/docs.md#reading), [Format](docs/instructions/docs.md#format), [Generated blocks](docs/instructions/docs.md#generated-blocks), [Attachments](docs/instructions/docs.md#attachments), [New features and user-visible changes](docs/instructions/docs.md#new-features-and-user-visible-changes), [Comments in code](docs/instructions/docs.md#comments-in-code), [Before every commit](docs/instructions/docs.md#before-every-commit).

## Tag: Git and commits (`git`)

Commit readiness, Commitizen, branches and pull requests. Full text: [docs/instructions/git.md](docs/instructions/git.md).

- **Before any git operation, read [docs/instructions/git.md](docs/instructions/git.md) in full (owner's rule, 2026-11-22).** Commit, push, pull, branch, merge, rebase, tag, pull request: read the whole git tag file first, every time, then run the git command.
- [Git transport: HTTP/1.1 first](docs/instructions/git.md#git-transport-http11-first-owners-rule-2026-12-02) (owner's rule, 2026-12-02): git runs over HTTP/1.1, not HTTP/2; see also tag `ci`.
- [Commit readiness and TODO tracking](docs/instructions/git.md#commit-readiness-and-todo-tracking): Before every commit, update `.gitignore`:
  - Subsections: [`.gitignore` before every commit](docs/instructions/git.md#gitignore-before-every-commit), [Commitizen defaults](docs/instructions/git.md#commitizen-defaults), [Author line in every commit message](docs/instructions/git.md#author-line-in-every-commit-message), [Commit-message hook before Commitizen commits](docs/instructions/git.md#commit-message-hook-before-commitizen-commits).
- [Commitizen commits](docs/instructions/git.md#commitizen-commits): Before every Commitizen-style (`git cz`) commit, run this first in the repository root:
  - Subsections: [git cz style, English only (owner's rule, 2026-11-16)](docs/instructions/git.md#git-cz-style-english-only-owners-rule-2026-11-16).
- [Committing on branches](docs/instructions/git.md#committing-on-branches): On any branch other than `master` or `main`, commit and push as soon as the work is written, without asking for confirmation.
  - Subsections: [A pull request for every new branch](docs/instructions/git.md#a-pull-request-for-every-new-branch).
