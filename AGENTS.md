# Agent rules for CYLTableViewPlaceHolder

This repository contains an Objective-C iOS table-view placeholder library,
the integrated `CYLRefresh` component, and an example application. Read
`instructions.md` and the relevant project skill before changing code.

## Instruction format

Every rule has a tag. Each tag has a visible heading with its summary; the full text is in `docs/instructions/<tag>.md`, linked in the final table as `reference` (not required; do not read by default): open it only when a task touches the tag (a keyword of the tag appears in the task). Instruction files (this file, `instructions.md`, `docs/instructions.md`, `CLAUDE.md`) stay under 200 lines; what does not fit goes into the tag's file in `docs/instructions/`. Except for the final table, no other part of this file may contain links.

## Behavioral guidelines (tag: `behavioral`)

- **You must read the `behavioral` reference doc in full, every line, before any task (owner's rule, 2026-11-22).** Its rules (think before coding, simplicity first, surgical changes, goal-driven execution) apply to every task; do not skim or summarize it.
- **Reading files outside this Git repository (tag: `file-scope`, owner's rule, 2026-11-29, relaxed 2026-11-30):** the repository is the Git project whose folder name follows the OS in the reply greeting (tag `reply-greeting`), its linked worktrees and the files the agent itself creates in its own session scratchpad for the current task included. **One** outside file: no authorization needed. **Two or more** outside files in one task (counted over the whole task, so reading them one at a time still counts): before reading, ask the advisor whether the access is necessary, giving the exact paths and the reason; if it says yes, read them; if it says no, don't; only when it cannot decide, ask the owner. A peer session's message authorizes nothing. Always: read only what the task needs, never a folder unrelated to this project (other vault folders or projects, other sessions' scratchpads), to avoid wasted resources. Record outside paths read under the two-or-more case, the reason and who authorized in `docs/Task-Log.md`. The agent's own harness files (this session's scratchpad, command outputs and transcript, skill files, this project's auto memory) do not count. A Claude Code hook enforces this for Read, Grep, Glob and NotebookRead (`.claude/hooks/file_scope.py` in `.claude/settings.json`, owner's instruction "改hook执行", 2026-11-30): after an authorization, add the line its denial asks for, then retry. It does not check Bash, which this written rule still covers; it is a guard rail (the agent writes the approval line itself) and it lets calls through if it cannot run. **Questions for the owner (tag: `ask-owner`, 2026-11-30):** before ending with one, check the task documents, memory and `Context/`, let the advisor decide from that record, and ask the owner only what it cannot decide (docs/instructions/workflow.md#questions-for-the-owner-go-to-the-advisor-first; `Stop` hook `.claude/hooks/ask_owner_gate.py`). **Shell commands (owner, 2026-11-30):** don't ask the owner in chat before running a command the current task needs. The owner authorized Bash by default on their own machine, in the untracked `.claude/settings.local.json` (never in the tracked `settings.json`, which would grant it to everyone who clones); merges, releases, tags, force pushes, branch deletion, publishing and `rm -rf` still prompt. The sandbox and the actions reserved for the owner are unchanged.
- Full rule: at reference of this tag (not required; do not read by default).

## Task workflow (tag: `workflow`)

- Before starting any task, record it as a `TODO` in the fitting document in `docs/` (`docs/Task-Log.md` when none fits): date, branch, the user's original prompt verbatim, the user's requirements and the detailed context.
- **Check the other sessions first** (step one of every task): list them and read their tasks; if one edits the same branch, check whether the task duplicates theirs and settle it with that session before changing anything.
- **Start with `TODO` and the branch:** the session's first reply begins with a `TODO` line naming the task and the current branch.
- **Score against acceptance criteria:** the `TODO` entry states what full marks (100) and a pass (60) are.
- **A hung emulator is restarted:** when a shared emulator stays hung or does not open, tell the other sessions first, then restart it from the command line without asking (restart is the first strategy); say "done" after.
- When the docs link to another project's GitHub repository as the source of a translation or port, bring in its open pull requests (merge them first, or translate and merge them afterwards) and keep a table of its open pull requests and issues with their status.
- Use the project skills in `docs/instructions/skills/` (the symlinks `.agents/skills` and `.claude/skills` lead there; open the real folder, a checkout without symlink support has no link; Windows checkouts need `git config core.symlinks true` plus Developer Mode or admin rights, then delete those two text files and `git checkout` them again): `cyl-api-map` (API locations), `cyl-xcode-compat` (project settings), `cyl-verify` (verification), `cyl-docs` (documentation), `cyl-package-licenses` (licenses), `cyl-resources` (resource files), `ios-accessibility` / `accessibility-audit` / `ios-localization`, and `cyl-session-roles` before every task; `cyl-scripts` before running, writing or deleting any script (tag `scripts`, `docs/instructions/scripts.md`, read in full first, owner 2026-12-14); `cyl-ci-wait` before every push that starts CI and whenever a CI result is awaited.
- Before starting a task, check the active session names: `Mac…` sessions (case-insensitive) mainly develop and test iOS, `Win…` sessions the other platforms; give each platform part to the fitting session, or finish alone when none exists.
- Full rule: at reference of this tag (not required; do not read by default).

## Testing scenario (tag: `testing`)

- **Read before any emulator or simulator run (mandatory, owner's rule, 2026-11-25):** Emulator run rules. In short: after a test and its screenshots are finished, immediately kill the app and the emulator process; start the emulator again only when it is needed. Never leave the app or the emulator process running after the task is done (do not kill an emulator another session is using; tell it "done").
- **Screenshots are enforced:** every stitched image is made with `python3 scripts/screenshot_sheet.py`, originals are named `<platform>-...-<commit>-<yyyymmdd>`, and `python3 scripts/check_screenshots.py` must pass before every commit that adds an image. **Where screenshots live (owner's rule, 2026-12-02): the image repository, not this one; load and store them as the tag `assets` says**.
- WeChat DevTools Skills (`https://developers.weixin.qq.com/miniprogram/dev/devtools/Skills.html`): run `wechatide` (WeChat DevTools 2.02.2607032 or later) to install the skill for the agent, authorize the client once, and use it to build, run and screenshot the mini program.
- Screenshots (local and CI/CD): take them at key moments (a `TODO` can go, a pull request can merge, a result meets its expectation), crop to the key detail, and stitch them into a portrait sheet with an English header, captions and a footer.
- Full rule: at reference of this tag (not required; do not read by default).

## CI/CD scenario (tag: `ci`)

- **Draft pull requests run no CI (2026-12-28):** after a push to a draft there is nothing to watch; the local set is every job the ready run would start. CI/CD (`instructions.md`, "CI/CD"): iOS jobs on GitHub run on macOS 26 by default (`vars.MACOS_RUNNER || 'macos-26'`). **A needed CI result (owner, 2026-12-01): local first, GitHub CI last:** build and run it on this machine; if that cannot, forward it to a `Mac…` session (iOS) or a `Win…` session (other platforms); wait for GitHub CI only when none can replace the job. **Every time a CI result is awaited (owner, 2026-12-02): while it runs, run the local equivalent of each job (the job's `run` block) and debug and fix failures; push fixes in one batch; watch CI for one hour and keep fixing errors (owner, 2026-12-02)** (`docs/instructions/ci.md`, skill `cyl-ci-wait`). **A push that changes only documents skips the CI jobs (owner, 2026-12-02):** the `changes` job runs `scripts/ci-changes.sh <workflow file> (reference: the nearest earlier commit with a successful run of the workflow; scripts/ci-docs-only.sh <reference> <head>)`; no run of the before commit with `success` means CI runs; never a skip marker; after such a push the checks show `skipped`, there is nothing to watch (`docs/instructions/ci.md`, "Documents-only pushes skip the CI jobs"). **CI queries go through the GitHub MCP first (owner, 2026-12-02):** `actions_list`, `actions_get`, `get_job_logs`, `pull_request_read`; unauthenticated curl hits the 60-per-hour limit and an error body is UNKNOWN, never "finished" (`docs/instructions/ci.md`, "Query CI through the GitHub MCP"). **Git runs over HTTP/1.1 first (owner, 2026-12-02), after reading `docs/instructions/git.md` in full:** `git -c http.version=HTTP/1.1 ...` or `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1` for tools that start git (`docs/instructions/ci.md`, "Git transport"). **On every commit, check the open pull requests' unfinished runs (owner, 2026-12-04):** tell the owner which runs the commit made useless, with the `! gh run cancel <id>; ...` line, or cancel the superseded runs of the pull request just pushed (`docs/instructions/ci.md`, "Cancel runs a commit made useless"). **iOS CI and examples use SwiftPM, not CocoaPods (owner, 2026-12-04):** no `pod install`, `pod lib lint` or Podfile (`docs/instructions/examples.md`). The merge gate and "never skip CI" are unchanged. **Before any CI/CD operation, read `docs/instructions/ci.md` in full (owner, 2026-12-07); `gh` has the `workflow` scope, so create the `release` environment and add workflow files on master from this machine; pub.dev: first version by hand, then `release.yml` publishes `cyl_table_view_place_holder` (renamed from `flutter_cylplaceholder` in 2.0.3) on each version tag (`PUB_DEV_ENABLED=true`, pattern `{{version}}`, pubspec version = tag); every CI report starts with an Item / State table, Local CI row first, then GitHub CI on <commit>.** **Local dry-run CI (owner, 2026-12-10):** alongside every push, run the local equivalent of every job it starts and fix it until all green before GitHub CI reports; post the table as a pull request comment; when GitHub CI fails, find out why local CI missed it (steps, inputs, environment) and make the workflow and the local run call one script when steps or inputs differ. **Review after a green local dry run (owner, 2026-12-10):** the advisor reviews the pull request (no advisor: the default model writes the review), the review goes on the pull request as comments, then the default model fixes the findings and replies to every one (`docs/instructions/ci.md`). **Simulator work in a local dry run uses `simslim` (mobai) first (owner, 2026-12-18):** install with `brew install mobai-app/tap/simslim` when missing, slim your own simulator, then run the job against it (`docs/instructions/ci.md`, "Simulator work in a local dry run: simslim (mobai) first"). **Release version floor (owner, 2026-12-16):** every release on every platform is >= `s.version` on line 3 of CYLTabBarController's `master` podspec (`scripts/check-min-version.sh`, skill `cyl-release`); an unreadable floor refuses the release.
- Every CI run that builds code must provide a screenshot of each example running (artifacts `example-screenshot-*` from the `Demo` jobs, shown inline by the `Example screenshots` job and its pull request comment).
- Full rule: at reference of this tag (not required; do not read by default).

## Windows scenario (tag: `windows`)

- Windows sessions (Android, HarmonyOS, mini program) read first: HarmonyOS, Testing (shared emulators, screenshots), Session roles.
- Git Bash: `adb` device paths need `MSYS_NO_PATHCONV=1`; Windows `hdc` needs native backslash paths; PowerShell scripts with non-ASCII text are saved as UTF-8 with a BOM.
- The x86_64 HarmonyOS emulator installs only the `emulator` target HAP (no arm64-only Rive / PAG libraries): `scripts/build.sh emulator`, then `cylanimateditem/tools/cyl_hap_x86_64.py install`.
- Full rule: at reference of this tag (not required; do not read by default).

## macOS-only scenario (tag: `macos`)

- macOS sessions own iOS (Xcode, simulator, SwiftPM through `Package.swift` for the core and the iOS examples; the CocoaPods jobs that remain: the podspec, the Podfiles that the test runners in `Tests/` generate, and the Flutter and React Native iOS example Podfiles) and the arm64-only tests handed over by Windows sessions (Rive and PAG rule).
- The library supports iOS 15.0 and later (raised from 12.0 on 2026-11-20, the owner's decision: "raise iOS .spec the minimum to iOS 15"; CHANGELOG.md); the podspec says `15.0`.
- Preserve the Xcode project format: `objectVersion = 46`, `compatibilityVersion = "Xcode 3.2"`, explicit file references, and a shared scheme.
- The main example (`Examples/Example`, Swift) links the `CYLTableViewPlaceHolder` product of the root `Package.swift` and does not require `pod install`; `CYLTableViewPlaceHolderFramework` stays for Carthage.
- Examples contain no Objective-C. When Swift needs a better spelling of a core API, add a Swift naming macro (`NS_SWIFT_NAME`, `NS_REFINED_FOR_SWIFT`, `NS_SWIFT_UNAVAILABLE`) next to the Objective-C declaration; never change the Objective-C API itself for Swift.
- iOS examples are written in Swift (the library stays Objective-C).
- Run `ruby Tests/run-tests.rb` for relevant simulator tests. Use `DESTINATION` to select an installed simulator.
- Xcode 27's simulator SDK requires a deployment target of at least 15.0 during builds.
- **Before running a simulator, read the simulator rules (owner's rule, 2026-11-25; the original wording is in the `macos` reference doc):** the same rule as the emulator run rules on all platforms. After a simulator run (tests, screenshots), immediately terminate the app and shut down the simulator (your own UDIDs only, never `simctl shutdown all`); boot it again on the next use; never leave the app or the simulator running after the task.
- **Run scripts with bash, not zsh (added 2026-11-16).** The interactive shell is zsh, which does not split an unquoted variable into words, so scripts that rely on word splitting break under it:
  - run a script file with `bash script.sh` (shebang `#!/usr/bin/env bash`), never `zsh` or `sh`; run a one-off multi-line command as `bash -c '...'` or a heredoc piped to `bash`.
  - in zsh, when bash is not possible, use arrays (`files=(a b)`, `"${files[@]}"`) or `${=var}` to split on purpose;
  - quote every expansion (`"$var"`) unless splitting is wanted.
- Full rule: at reference of this tag (not required; do not read by default).

## HarmonyOS scenario (tag: `harmonyos`)

- HarmonyOS (HarmonyOS 6.0.1, API 21): the API matches iOS, the example is a 1:1 copy of the iOS example, and the implementation is migrated from the Kotlin source under `android/`.
- HarmonyOS IDE and emulator setup (prerequisites; the region set to China in DevEco Studio's `country.region.xml`, which must say `<countryregion name="CN"/>`): skill `cyl-harmonyos-setup`.
- HarmonyOS accessibility and localization: all HarmonyOS code supports screen readers and localization (add it first where missing); UI tests find controls by accessibility label or localized text before ids.
- Before any HarmonyOS work (building, installing or running a HAP, taking emulator screenshots), check these:
  - **DevEco Studio is installed**: `/Applications/DevEco-Studio.app` (DevEco Studio 6.0).
  - **The region is China.** The emulator (Device Manager, emulator images) is only offered when DevEco Studio's region is China.
  - **An emulator image is installed and the emulator starts**: the Mate 70 Pro image under `~/.Huawei/Emulator/deployed`, started with `Emulator -hvd "Mate 70 Pro"` (full command in the details), with hardware virtualization available.
  - **Signing is not needed on the emulator**: it installs the unsigned `entry-default-unsigned.hap` (`hdc install -r`).
- **x86_64 emulator (arm64-only Rive / PAG):** install the `emulator` target HAP (`scripts/build.sh emulator`, then `cyl_hap_x86_64.py install`); without arm64-v8a, Rive and PAG show their still image and Lottie, SVGA and GIF still play; Option 1 (x86_64 libraries in CYLTabBarController's CYLAnimatedItemView), option 2 and the reporting rule are in the reference of this tag.
- Full rule: at reference of this tag (not required; do not read by default).

## Example demos (tag: `examples`)

- A demo screen that needs a sectioned list (table view with sections) uses CollectionViewClassifyMenu's tag list: titles and icons only, a title on every section header, Liquid Glass tags (the core's `backgroundStyle`), content-wide tags (as many per row as fit), a tail fold control (the last tag is the expand / collapse button, icon only, itself a Liquid Glass tag), a colorful page behind the list (set in one shared place; the library draws one Liquid Glass card per section, the example draws no plate; long headers use headerMaxLines 2, icon colors are static template colors through menuStyleForItem + setIconColor, never .alwaysOriginal), a tap = the cell's tap, a long press = the subtitle in a callout with an arrow, `titleMaxLines` for wrapping titles (never a magic number). Tag lists and CYLTabBarController show Liquid Glass first with a switch to flat; tab pages have a two-color gradient that follows light / dark by itself while running, pale base in light (`#a6fee7` to `#b8b8ca`, from the owner's reference screenshot), deep base in dark (`#00033f` to `#005769`, a third of the way to `#00ffbc`), the two must differ clearly; moving as slow waves, still with Reduce Motion; the dark sources are the running macOS iTerm2 profile's colors, only a macOS session reads them, Windows forwards; that read is authorized for those color keys only.
- **iOS examples and CI use SwiftPM, not CocoaPods (owner, 2026-12-04):** no Podfile, `pod install` or `pod lib lint`; README shows SwiftPM only; Flutter tries SwiftPM, React Native stays as is; a dependency without a SwiftPM version gets a thin mirror repository (ask the advisor; send the list to the CYLTabBarController session); Windows sessions write statically and a `Mac…` session builds (`docs/instructions/examples.md`). Target names: no target of an example project has the name of a target in a Swift package it depends on (name the app target `<Name>-App`). Xcode 26.6 gave both one intermediates folder and failed with `Multiple commands produce`; Xcode 27.2 did not, so a green local build does not clear it. Check after adding or renaming a target or a package. (`python3 scripts/check-target-names.py` checks this repository's own package).
- **Before any example work, read `docs/instructions/examples.md` in full (owner, 2026-12-09).** Examples and the core's sub-components depend on the slim SwiftPM mirrors `<Library>-Swift`, never on the full library repositories (CYLTabBarController issue #826; `docs/instructions/code.md`, "Depend on the -Swift mirrors"). Use the project skill `cyl-examples` in `docs/instructions/skills/` for demo screens. Mini program AppID: use the `appid` of `C:\w\cvcm-b\CrossPlatform\wechat-miniprogram\project.private.config.json` (never print or commit its value); `Mac…` sessions forward mini program development to a `Win…` session.
- Full rule: at reference of this tag (not required; do not read by default).

## Code and architecture (tag: `code`)

- Public headers under `CYLTableViewPlaceHolder/` define the current API.
- `README.md` documents integration and usage; `docs/issue-progress.md` records issue history and known limits.
- **Icon and title: CYLAnimatedItemView only.** A view or page that shows only an icon and a title draws it with CYLTabBarController's `CYLAnimatedItemView` (`cyl-animated-item` in the mini program), not a `CYLPlaceholderStackView`.
- Follow the English naming rules in `instructions.md`: new project-owned classes use `CYL`; UIKit category files use `+CYL`; category methods and properties use `cyl_`, except required system overrides.
- Do not rename existing public symbols, serialized keys, or resources without assessing compatibility and obtaining approval for breaking changes.
- Preserve third-party copyright, license text, and original attribution.
- Public API documentation comments (`instructions.md`, "Code conventions"): every public declaration has one, placed directly above it.
- Reuse `CYLPlaceholderView` in the core (`instructions.md`, "Reuse CYLPlaceholderView in the core"): core features show icons and text through `CYLPlaceholderView`, the packaged icon-and-title view, instead of fully custom views.
- Always search for image-setting code (`setImages`, `setImage`, `.image =`, `animationImages`, `UIImageView`) and prefer `CYLPlaceholderView`'s image API (`CYLPlaceholderItemImage`, `CYLPlaceholderComponent`) over setting images directly.
- CYLTabBarController is a SwiftPM dependency through the mirror `CYLTabBarController-Swift` (`from:` a version tag, `traits: []` unless an engine is needed); CocoaPods pins by `:commit` remain only where no SwiftPM path exists yet (`scripts/resolve-cyltabbarcontroller-commit.sh`, `docs/Swift-Package-Support.md`).
- In the example layer, CYLTabBarController is integrated by default with a PlusButton that opens its own plus child view controller (`plusChildViewController`), initialized from a local configuration file.
- The example's plus button bulges by default: its top edge is above the tab bar's (`CYLPlusButtonCenterYMultiplier` / `CYLPlusButtonCenterYOffset`, tappable through `touchableAreaOutsets`); a flat plus button only when the task asks for it.
- CYLRefresh is the only refresh library and refresh kernel on every platform: no example or core module depends on MJRefresh, SVPullToRefresh, CYLRefreshLayout, android-Ultra-Pull-To-Refresh or easy_refresh; a missing feature is added to CYLRefresh.
- `CYLPlaceholderHUD` is the only HUD kernel on every platform, its code in one folder (`CYLPlaceholderHUD/` on iOS, `hud/` on Android and HarmonyOS, `cyl-placeholder-hud/` in the mini program); no other HUD library.
- Fix bugs in the core first (`instructions.md`, "Fix bugs in the core first"): the core is the code published to a package registry (CocoaPods, Maven / Gradle, npm, ohpm, pub.dev).
- Animation bugs (`instructions.md`, "Animation bugs: record, screenshot, fix in CYLTabBarController"): record the bug first, screenshot it second, and fix it in CYLTabBarController's animation component, not in an example.
- Examples have the lowest weight (`instructions.md`, "Examples have the lowest weight"; `docs/Swift-Migration.md`): when a core change breaks an example, fix the example in the same change; an example is never a reason for a shim or a weaker core API.
- License in every published package (`instructions.md`, "License in every published package"): every package published to an external registry (CocoaPods, Carthage, Maven, npm, ohpm, pub.dev, ...) carries the project's license inside it; `scripts/check_package_licenses.py` checks it.
- Ready-made placeholder animations live in `CYLTableViewPlaceHolder.bundle/Animations/`, named `CYLPlaceholder<Scenario>.<ext>`.
- Animation examples (`instructions.md`, "Animation playback controls in examples"): every example page that shows animations has a "Play all" that restarts them from progress 0, a speed slider and a loop switch, applied live.
- Full rule: at reference of this tag (not required; do not read by default).

## Localization and accessibility (tag: `l10n-a11y`)

- Localization is several files and always needs a file structure: on iOS, `<language>.lproj` folders inside a `.bundle`, never loose `.strings` files or hard-coded user-facing text.
- Accessibility is required everywhere (VoiceOver, Voice Control, Switch Control, Full Keyboard Access, Dynamic Type, Reduce Motion, Bold Text): every control and text is an element with a localized label, trait and value; fix gaps when you meet them.
- Resources follow the localization split: the core reads only its bundle through `CYLPlaceholderResourceBundle()` / `CYLPlaceholderResourceURL(path)`, each example only its own bundle through its own lookup. All platforms ship the iOS core's images unchanged (tag `resources`, in `instructions.md`; skill `cyl-resources`).
- Full rule: at reference of this tag (not required; do not read by default).

## Documentation scenario (tag: `docs`)

- **Instruction files are organized by tags (owner's rule, 2026-11-22).** Every instruction file (`instructions.md`, `AGENTS.md`, `CLAUDE.md`, each folder `instructions.md`, `.github/copilot-instructions.md`) groups its content under visible `## Tag: <name>` headings (never hidden or collapsed) and stays within 200 lines. When a tag's content would push a file past 200 lines, the overflow moves to `docs/instructions/<tag>.md` (English only, one file per tag, outside the bilingual docs rule and the docs navigation) and the file keeps a one-line summary with a relative link, so the details are read when the tag or keyword comes up.
- `README.md` and every document in `docs/` are bilingual (two-column Chinese | English tables, Chinese / English headings, `[CN]` / `[EN]` code comments); read only the English part.
- Update relevant documentation and skills with user-visible changes.
- Full rule: at reference of this tag (not required; do not read by default).

## Git and commits (tag: `git`)

- **Before any git operation, read the `git` reference doc in full (owner's rule, 2026-11-22).** Commit, push, pull, branch, merge, rebase, tag, pull request: read the whole file first, every time, then run the git command.
- **Before every Commitizen-style (`git cz`) commit**, run `touch .git/NO_AUTO_SYNC && mkdir -p .git/hooks && touch .git/hooks/NO_AUTO_SYNC` in the repository root, so the vault's auto sync pauses.
- Before every commit, update `.gitignore`: add the patterns from CYLTabBarController's `.gitignore` that are missing (project name changed to `CYLTableViewPlaceHolder`) and ignore every generated or machine-local file of the change.
- Before a Commitizen-style commit, follow the commit-message hook instructions in `instructions.md`; inspect an existing hook before replacing it.
- Before every commit, audit the changed code and the project's comparison, issue-progress, and implementation-status documents.
- In the most relevant existing document under `docs/`, keep a `TODO` entry for every tracked item below 100% complete and verified.
- Review API design explicitly: record compatibility and migration risks, ambiguous or inconsistent keys, unsupported behavior, and lifecycle or accessibility gaps.
- Update scores only when supported by implementation and test evidence.
- Every commit message contains the owner's line `By @ChenYilong <luohanchenyilong@163.com>` exactly once, on its own line at the end of the body (before trailers such as `Co-Authored-By:`).
- Use an English Conventional Commit subject compatible with Commitizen.
- **git cz style, English only:** every commit uses the `git cz` (Commitizen) format with its default types and emojis, and the whole message (subject, body, scope, merge and cherry-pick messages) is English with no Chinese characters.
- Follow the Commitizen defaults: `{type}{scope}: {emoji}{subject}`, emojis enabled, no predefined scopes, and a 3–64 character message.
- Never commit AppleDouble files named `._*`. Follow the vault's cleanup rule before Git commands and check staged paths before committing.
- Do not overwrite another person's changes or rewrite pushed history.
- On any branch other than `master` or `main`, commit and push as soon as the work is written, without asking the user first.
- Every time you create a branch, open a pull request for it right away, without asking (`instructions.md`, "A pull request for every new branch").
- Commit through a branch and a pull request by default, so CI runs (`docs/CI-CD.md`): branch, `touch .git/NO_AUTO_SYNC`, commit, push and open a pull request against the source branch; never merge without the owner's approval and a green `iOS` workflow.
- Follow the current task's instructions for commits, branches, and pull requests when they differ from the default above.
- **Every branch with commits has an open pull request (added 2026-11-16).** After creating a branch, any commit on it must be in a pull request.
  - **Before every commit**, check that the current branch has an open pull request (`gh pr list --state open --head <branch>`).
  - **Target branch**: the branch of the pull request that was active (open) before this one was created; only when there is none, `master` (or `main`).
  - **More than two open pull requests: ask first.** When more than two pull requests are open, ask the owner before creating another branch and pull request; otherwise keep committing on the current branch.
  - Push only to branches that have an open pull request; do not recreate a branch that was deleted after its pull request was closed or merged.
  - **Commit and push at the end of every turn (added 2026-11-16).** When a turn ends on a branch other than `master` or `main`, commit and push the work right away, without asking.
- Full rule: at reference of this tag (not required; do not read by default).

## Finding the document a prompt refers to (tag: `docs-lookup`)

- When a prompt mentions a related document without naming it, find it in memory and the conversation context first: prefer the file mentioned most often and most recently.
- If it is still unclear which document is meant, create a new document instead of searching for one.
- Never scan the contents of every file under `docs/`, and never read a document under `docs/` in full unless the owner explicitly names that document and asks for a full read, or authorizes it.
- Full rule: at reference of this tag (not required; do not read by default).

## Reply greeting (tag: `reply-greeting`)

- Start every reply with `Hi, <OS>/<folder>:`, then answer. `<OS>` is the session's operating system; `<folder>` is the name of the folder of the Git project you are working in, not of the folder the agent was started in.
- Example: started in a parent folder `workspace`, then `cd` into the Git project `CYLTabBarController`: `Hi, macOS/CYLTabBarController:`, not `Hi, macOS/workspace:`.
- Full rule: at reference of this tag (not required; do not read by default).

## Codebase memory (tag: `memory`)

- **Before running `learn-codebase`, read `docs/instructions/learn-codebase/README.md` in full (owner's rule, 2026-11-29)**; also before changing claude-mem deliverables or `CLAUDE_MEM_MEMORY_WATCH_ROOTS`, or committing the notes.

## Attachments and images (tag: `assets`)

- **Attachments and images (owner's rule, 2026-12-02):** when downloading or loading an attachment, especially an image, use the local path `../ChenYilong/CYLTableViewPlaceHolder/docs/assets/` first, not the GitHub URL; assume the repository `https://github.com/ChenYilong/ChenYilong` is already cloned next to this project. If the file is not there, run `git pull` in that clone and look again; only if it is still missing, load it from the network (`https://github.com/ChenYilong/ChenYilong/blob/master/CYLTableViewPlaceHolder/docs/assets/<file>` or the raw URL). To add one, commit and push it to that repository first, then embed the raw URL; never commit screenshots here. Full rule: at reference of this tag (not required; do not read by default).

## Scripts (tag: `scripts`)

- **Before any script operation, read the `scripts` reference doc in full (owner's rule, 2026-12-14).** Every script of this project is saved in the root `scripts/` folder; search its catalog before creating one; after the task, delete a one-off script or document a kept one (when, how, arguments, how to change it); skill `cyl-scripts`.
- Full rule: at reference of this tag (read first, not optional).

## Tag reference

| Tag | Heading | Reference (not required; do not read by default) |
|:---|:---|:---|
| `behavioral` | Behavioral guidelines | [reference](docs/instructions/behavioral.md) (not required; do not read by default) |
| `workflow` | Task workflow | [reference](docs/instructions/workflow.md) (not required; do not read by default) |
| `testing` | Testing scenario | [reference](docs/instructions/testing.md) (not required; do not read by default) |
| `ci` | CI/CD scenario | [reference](docs/instructions/ci.md) (required before any CI operation: read it in full first, owner 2026-12-07 and 2026-12-10) |
| `windows` | Windows scenario | [reference](docs/instructions/windows.md) (not required; do not read by default) |
| `macos` | macOS-only scenario | [reference](docs/instructions/macos.md) (not required; do not read by default) |
| `harmonyos` | HarmonyOS scenario | [reference](docs/instructions/harmonyos.md) (not required; do not read by default) |
| `examples` | Example demos | [reference](docs/instructions/examples.md) (required before any example work: read it in full first, owner 2026-12-09) |
| `code` | Code and architecture | [reference](docs/instructions/code.md) (not required; do not read by default) |
| `l10n-a11y` | Localization and accessibility | [reference](docs/instructions/l10n-a11y.md) (not required; do not read by default) |
| `docs` | Documentation scenario | [reference](docs/instructions/docs.md) (not required; do not read by default) |
| `git` | Git and commits | [reference](docs/instructions/git.md) (not required; do not read by default) |
| `docs-lookup` | Finding the document a prompt refers to | [reference](docs/instructions/docs-lookup.md) (not required; do not read by default) |
| `reply-greeting` | Reply greeting | [reference](docs/instructions/reply-greeting.md) (not required; do not read by default) |
| `assets` | Attachments and images | [reference](docs/instructions/assets.md) (not required; do not read by default) |
| `scripts` | Scripts | [reference](docs/instructions/scripts.md) (required before any script operation: read it in full first, owner 2026-12-14) |
| `memory` | Codebase memory | [reference](docs/instructions/learn-codebase/README.md) (required before `learn-codebase`) |
