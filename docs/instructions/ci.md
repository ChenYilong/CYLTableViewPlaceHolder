# CI/CD scenario (`ci`)

Full text of the `ci` rules (GitHub workflows and CI screenshots), moved verbatim from `instructions.md` and `AGENTS.md` on 2026-11-22 (owner's
rule: instruction files by tag, at most 200 lines each). Summaries: [instructions.md](../../instructions.md) and
[AGENTS.md](../../AGENTS.md), heading "Tag: CI/CD scenario". English only.

## CI results: local first, GitHub CI last

Owner's rule, 2026-12-01 ("github ci为最差选择": GitHub CI is the worst choice). When a task needs a CI result, get it
in this order and do not wait for GitHub while an earlier step can still produce it:

1. **Build and run it on this machine**, with the same scripts as the workflow (`scripts/`, the job's `run` block).
2. **If this machine cannot, forward the job to the fitting session:** sessions whose names start with `Mac` do the iOS
   jobs, sessions whose names start with `Win` do the other platforms' jobs.
3. **Only when neither can produce a result that replaces the job, wait for the GitHub CI result**, and say which job and
   why.

Record for each job: the command, the result, the commit and which session ran it. A local or peer result counts only
for the code it ran on: rerun the affected jobs after a later change to that code. This rule is about getting results.
It changes nothing else: commits never carry a CI skip marker, GitHub CI still runs on every push, and merging still
needs the owner's approval and a green `iOS` workflow.

## While GitHub CI runs: run the local equivalent and fix failures

Owner's rule, 2026-12-02. It applies **every time a CI result has to be awaited** (a pull request just pushed, a rerun, a
watch for an hour). "CI results: local first, GitHub CI last" above says how to get a result; this rule says what to do in
the meantime: do not idle on the GitHub result.

1. **List the jobs** (`gh pr checks <number>`) and note which are pending and which already failed.
2. **Run the local equivalent of each job while it runs.** The job's `run` block in `.github/workflows/*.yml` is the
   definition: use the same script, not a lookalike. Examples: Docs navigation is `python3 scripts/update-docs-navigation.py --check`,
   `check_doc_comments.py`, `ios-api-map.py --check`, `android-api-map.py --check` and `ios-android-parity.py --check`;
   Localization files is `check_localizations.py`; pod lib lint is `scripts/pod-lint.sh lib`; Framework build is
   `scripts/framework-build.sh`; iOS 15 is `scripts/ios15-build.sh`; Unit tests is `scripts/unit-tests.sh`; Accessibility
   is `scripts/accessibility-tests.sh`; a Demo job is `scripts/ci-build-example.sh <example>`. Cheap checks first, then builds
   and tests on this machine's own simulator.
3. **Debug and fix** every local failure and every GitHub failure: read the job log, reproduce it locally, fix the cause,
   rerun the local equivalent until it is green.
4. **Push the fixes in one batch**: a push restarts every running job. Commits never carry a CI skip marker.
5. **Watch CI for one hour and keep fixing** (owner's rule, 2026-12-02): after the push, poll `gh pr checks <number>` about every minute
   for one hour (a background watcher script is fine; it must keep polling after a failure it has already reported, and
   it must report a job that never starts). On every new failure: read the log, fix, rerun the local equivalent, and push
   the next batch; the hour restarts only if the user asks. Do not report a job as passing unless GitHub shows it passed.
6. **Record** per job the command, the result, the commit and the session; a local result counts only for the code it ran
   on. Say plainly which jobs have no local equivalent or never finished, including jobs still queued when the hour ends.

Skill: `.agents/skills/cyl-ci-wait/SKILL.md`.

## Documents-only pushes skip the CI jobs

Owner's rule, 2026-12-02. A push that changes only documents does not run the CI jobs; a push that changes any code runs all of them.

- **What a document is:** any Markdown file (README, `AGENTS.md`, `CLAUDE.md`, `instructions.md`, every `SKILL.md`), anything under `docs/`, `LICENSE`, the README images in the top-level `assets/` folder and the Obsidian `*.base` files. Workflows, scripts, sources, resources, build files and lock files are code. Add a path to the list only if it is a pure document, in `scripts/ci-docs-only.sh` and here.
- **How the job decides:** the first job of every workflow that runs on pushes and pull requests (`ios.yml`, `android.yml`, `ios15-runtime.yml`) is `changes`. It runs `scripts/ci-docs-only.sh <before> <head>` (`github.event.before` and `github.event.pull_request.head.sha || github.sha`) and publishes `code=true|false`. Every other job has `needs: changes` and `if: needs.changes.outputs.code == 'true'`, so a documents-only push shows them as `skipped`. The decision is per push, never per pull request and never `paths-ignore`: a pull request is compared with its base as a whole, so a documents commit on a pull request that also changes code would still run CI.
- **Matrix jobs** (`Demo ...`, `Animation ...`): a skipped matrix job is reported under its unexpanded name, which would leave the required checks with the expanded names waiting for ever. They are not skipped as a whole: with `code=false` they run on `ubuntu-latest` and each step is skipped by its own `if`.
- **Safety rule (revised 2026-12-02, `scripts/ci-changes-decide.sh`):** `code` is `true` (CI runs) when the before commit is empty, all zeros or not fetchable (first push, force push, manual run) and no ancestor qualifies. The job collects the head commits of the successful runs of the same workflow (`gh api .../runs?status=success`) and takes the nearest one among the before commit and the last 200 ancestors of the head. `code=false` only when everything changed since that green commit is a document. Why: a push that waits for or cancels the previous run (`cancel-in-progress`, hours-long macOS queues) leaves the before commit without a successful run, and the old rule (a green run of exactly the before commit) then ran the full CI after every documents push. A documents commit on top of code that never ran green still runs the CI, so it never turns an unverified state green.
- **No skip markers:** never write `[skip ci]` or the like in a commit message. The `changes` job is the only way to skip.
- **Waiting for CI after a documents-only push:** there is nothing to watch. The checks show `skipped` and the run is green. Do not wait an hour for it and do not report it as a CI result of the code: the last code run counts.
- **Check on change:** test `scripts/ci-docs-only.sh` and `scripts/ci-changes-decide.sh` (with a file of green SHAs) on real commit pairs (documents only gives `docs_only=true`; a workflow, script or source file gives `false`; empty, unknown, all-zero and equal before commits give `false`) and run `shellcheck` and `actionlint`.
- **Required checks:** skipped jobs count as passing. The required check names of `master` (19 on 2026-12-02) all belong to `ios.yml` jobs and keep their names, so none is left without a result.

## Query CI through the GitHub MCP, never an unauthenticated curl

Owner's rule, 2026-12-02. Observed in CYLSearchViewController: a background watcher that polled `https://api.github.com/...` with curl hit the unauthenticated rate limit (60 requests per hour per IP, shared by every session on the machine). It got an error body, and one watcher version read the empty answer as "all finished" and reported a false result. The GitHub MCP is authenticated and was not limited. The same limit broke a branch-protection lookup.

- **MCP first.** To read the state of CI (workflow runs, jobs, job logs, check runs, pull request status, branch protection, rulesets, run cancel or re-run), use the GitHub MCP tools first: `actions_list`, `actions_get`, `get_job_logs`, `pull_request_read` (`get_status`), `list_branches`, `actions_run_trigger`. Do not use curl, WebFetch or the unauthenticated REST API for this.
- **curl only when the MCP cannot answer**, and then with a token (`GH_TOKEN`) and never in a loop faster than one request per 60 seconds. An answer without the expected field (for example no `workflow_runs`), an HTTP 403 or 429, or an empty body means UNKNOWN. UNKNOWN is never "finished", never "green" and never "no failure"; report it and retry through the MCP.
- **Background watchers.** A watcher (Monitor with an until loop) must not decide from a bare curl answer. It may only (a) poll slowly with a token and treat any error as UNKNOWN, or (b) just notify when a time limit has passed, after which the agent asks the MCP. The final answer about a run always comes from an MCP call made in the agent's own turn.
- **Workflow files.** In CI workflow files, `gh api` with `GH_TOKEN: ${{ github.token }}` is fine (the job token has its own limit).
- **Surprising results.** When a result looks surprising (a job "finished" in a minute, a count of zero), check it once through the MCP before reporting.

## Git transport: HTTP/1.1 first (also in the `git` tag)

Owner's rule, 2026-12-02. Git runs over HTTP/1.1 first, not HTTP/2, for every clone, fetch, pull and push of a large repository (CYLTabBarController is the known case), and for every tool that starts git: `pod install`, `carthage`, `swift package resolve`, `xcodebuild` package resolution, and `scripts/*.sh`.

- **Why:** on 2026-12-02 `pod install` of `Examples/Example-Scenarios` failed repeatedly while it downloaded the CYLTabBarController repository over HTTP/2: `error: RPC failed; curl 92 HTTP/2 stream 5 was not closed cleanly: CANCEL (err 8)` and `error: 4760 bytes of body are still expected`. The same command over HTTP/1.1 does not hit the cancelled stream. A failure with these messages is a transport failure, not a pin or code failure: retry over HTTP/1.1 before changing a pin.
- **How:** prefer an environment variable or `-c` for one command, so no global setting changes:
  - `git -c http.version=HTTP/1.1 fetch origin`
  - `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1 pod install` (any tool that starts git inherits it)
  - Changing the global setting (`git config --global http.version HTTP/1.1`) changes the machine for every project: do it only when the owner asks.
- **Priority:** HTTP/1.1 outranks HTTP/2 for git in this repository. Use HTTP/2 again only for a command that is known to work and fast over it.
- **Before any git operation, read the `git` tag file in full** ([git.md](git.md#git-transport-http11-first-owners-rule-2026-12-02), "Read this file in full before any git operation"), then run the command; this section is part of that file's rules.

## CI/CD

The default runner environment for iOS on GitHub CI/CD is **macOS 26**
(`runs-on: ${{ vars.MACOS_RUNNER || 'macos-26' }}`, the stable image with its
default Xcode 26.x); Linux-only jobs (docs, localization, shellcheck) stay on
`ubuntu-latest`.

- Before changing or diagnosing a workflow, always read CYLTabBarController's
  current
  [`.github/workflows/ios.yml`](https://github.com/ChenYilong/CYLTabBarController/blob/master/.github/workflows/ios.yml)
  first, to confirm the runner image and Xcode it uses, and follow it when it
  differs from this repository's `ios.yml`. Last checked: master `4209e37`
  (2026-11-10) uses `macos-26`, overridable with the repository variable
  `MACOS_RUNNER`.
- Jobs that need an older toolchain on purpose keep their own runner (for
  example a build that needs an Xcode other than the runner's newest); say why in a
  comment next to `runs-on`.
- **Local runs ignore this restriction.** A local run does not go through
  GitHub CI/CD: it uses the developer's own Mac directly, where the simulator
  and Xcode can be started for testing. Assume that Mac runs **macOS 27 with
  Xcode 27**, so builds there need the deployment-target override for Xcode 27
  (at least iOS 15.0 for the build; CI builds and tests iOS 15.0 since 2026-11-20, the library's minimum is 15.0 too since 2026-11-20). Run
  the same scripts as CI (`scripts/`, `ruby Tests/run-tests.rb` with
  `DESTINATION`), choosing an installed simulator with
  `xcrun simctl list devices available`.
- Details of every job: `docs/CI-CD.md`.

## CI example screenshots

Every CI run that builds code must provide a screenshot of each example app
running. The `Demo` jobs in `.github/workflows/ios.yml` run
`scripts/ci-build-example.sh <folder>`, which builds the example, installs and
launches it on an iPhone simulator, and saves `build/screenshots/<scheme>.png`.
The workflow uploads it as the artifact `example-screenshot-<folder>` (`.`
becomes `Example`, `/` becomes `-`), and the job summary shows a Screenshot
column. The `Example screenshots` job then shows all of them inline in its
summary and in one pull request comment, from the `ci-screenshots` branch
(`docs/CI-CD.md`). A build that produces no screenshot fails the job. Runs that change only
documentation skip the macOS builds and need no screenshot.

- When reporting CI results for a change that triggers a build, give the run
  link, the screenshot artifact names for every example, and the pull
  request's screenshot comment when there is one. Describe a
  screenshot only if you have actually viewed it; a launch screenshot shows the
  first screen and does not verify interactions or animations.
- If a screenshot cannot be produced, first change the CI script or workflow
  so that it is produced. Only if that still fails, state the concrete reason
  (for example, the runner has no iOS simulator runtime, or the app crashes on
  launch, with the relevant log lines) and record it under Known limits in
  `docs/CI-CD.md`.
- On a Mac, `scripts/ci-build-example.sh <folder>` produces the same
  screenshot locally; `SCREENSHOT_DELAY` (seconds, default 8) waits longer for
  the first frame.

## AGENTS.md: Project and verification

- CI/CD (`instructions.md`, "CI/CD"): iOS jobs on GitHub run on macOS 26 by default
  (`vars.MACOS_RUNNER || 'macos-26'`). Always read CYLTabBarController's
  [`.github/workflows/ios.yml`](https://github.com/ChenYilong/CYLTabBarController/blob/master/.github/workflows/ios.yml)
  first to confirm the runner environment. Local runs (the developer's own Mac,
  not GitHub CI/CD, running the simulator and Xcode directly) ignore this and
  assume macOS 27 with Xcode 27.

- Every CI run that builds code must provide a screenshot of each example
  running (artifacts `example-screenshot-*` from the `Demo` jobs, shown inline
  by the `Example screenshots` job and its pull request comment). Link them
  when reporting CI results. If none can be produced, first fix the CI to
  produce it; if that still fails, state the concrete reason. See "CI example
  screenshots" in `instructions.md`.
