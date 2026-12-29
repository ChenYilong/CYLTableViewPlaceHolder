# CI/CD scenario (`ci`)

Full text of the `ci` rules (GitHub workflows and CI screenshots), moved verbatim from `instructions.md` and `AGENTS.md` on 2026-11-22 (owner's
rule: instruction files by tag, at most 200 lines each). Summaries: [instructions.md](../../instructions.md) and
[AGENTS.md](../../AGENTS.md), heading "Tag: CI/CD scenario". English only.

## Read this file in full before any CI/CD operation (owner's rule, 2026-12-07)

Before any CI/CD operation (a push that starts CI, a workflow edit, a run, a rerun or cancel, a merge gated on CI, a release tag, a registry
publish, an environment or secret change; added "a push that starts CI" 2026-12-10), read this file from the first line to the last, then act. Do not skim it and
do not act from a summary line in `instructions.md` or `AGENTS.md`. For git commands, `git.md` is read in full too.

## Release setup is done on this machine (owner's rule, 2026-12-07)

`gh` on this Mac is logged in with the `workflow` scope (`gh auth status` lists `workflow`). So the session does the
release setup itself, on this machine, instead of parking it for the owner:

- **Environment:** create or update `release` on `/settings/environments` through the API
  (`gh api -X PUT repos/ChenYilong/CYLTableViewPlaceHolder/environments/release`, reviewer ChenYilong). Done 2026-12-07.
- **Workflow files:** add or change `.github/workflows/*.yml` on `master` with the `gh` login (a pull request, or the
  Contents API when the owner orders it). Do not leave a copy under `docs/todo/` for the owner to move. Done 2026-12-07:
  `publish-platforms.yml`, commit `d91e67c4`.
- If `gh` is unreachable inside the sandbox (TLS error), rerun the same `gh` command outside it; do not switch credentials.

## pub.dev: first version by hand, then automated publishing (owner's rule, 2026-12-07)

pub.dev accepts automated publishing (GitHub OIDC) only for a package that already exists. CYLTabBarController did it
this way for `flutter_cyltabbar` (1.101.0, 2026-12-07); this repository does the same for `flutter_cylplaceholder` and, since 2.0.3 (renamed, 2026-12-08), for `cyl_table_view_place_holder`, which starts again at step 2:

1. Make the package publishable: no `publish_to: none`, no `git:` or `path:` dependency (`flutter_cyltabbar` by its
   pub.dev version), then `cd CrossPlatform/flutter_cylplaceholder && flutter pub publish --dry-run` with no warning.
2. **The first version by hand** on this Mac (pub credentials in `~/Library/Application Support/dart/pub-credentials.json`):
   `cd CrossPlatform/flutter_cylplaceholder && dart pub publish` (the folder keeps its name; the package is `cyl_table_view_place_holder`).
3. **Then turn on automated publishing** on pub.dev. Done by the owner on 2026-12-07 at
   https://pub.dev/packages/flutter_cylplaceholder/admin (for `cyl_table_view_place_holder`: https://pub.dev/packages/cyl_table_view_place_holder/admin, same settings), "Automated publishing": GitHub Actions on, repository
   `ChenYilong/CYLTableViewPlaceHolder`, tag pattern `{{version}}`; pub.dev requires the environment `release` (owner's decision, 2026-12-24); the job `pub-dev` names it, and the 2.0.4 job (run 49388528310) was refused because it named none. The tag now starts a run that waits for the owner's approval; `release.yml` has the concurrency group `release` without cancel, so a later version tag waits until that approval is given or refused (`docs/Publishing-Platforms.md`, Release order, row 2.d).
4. **Switch it on in CI:** the repository variable `PUB_DEV_ENABLED=true` (set 2026-12-07; check with
   `gh variable list -R ChenYilong/CYLTableViewPlaceHolder`). From then on, `release.yml` (job `pub-dev`) publishes
   the package (`cyl_table_view_place_holder` since 2.0.3) on every version tag; `publish-platforms.yml` no longer has a pub.dev job (no double publish).
5. **Version = tag.** The pattern `{{version}}` matches the bare release tag (`2.0.1`), so the version in
   `CrossPlatform/flutter_cylplaceholder/pubspec.yaml` is bumped together with `s.version` (2.0.1 since 2026-12-07,
   `CHANGELOG.md` entry too). The job stops with an error when they differ, and skips a version already on pub.dev.
6. Never publish later versions by hand. pub.dev accepts only a tag push (not `workflow_dispatch`).

## Report local CI before GitHub CI (owner's rule, 2026-12-07)

Every CI report starts with a two-row table, local first, GitHub second; each cell gives counts and names, not "OK":

| Item | State |
| --- | --- |
| Local CI | 16 passed, 1 failed on the network (Example-Rive), Example-PAG running, spm-products and android not started |
| GitHub CI on 3f6ae278d | Still running; it is the gate for the merge |

The GitHub row names the commit it ran on. A job with no local equivalent is named in the Local CI cell.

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
   Localization files is `check_localizations.py`; SPM build is `scripts/ci-spm-build.sh`; Framework build is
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

Skill: `docs/instructions/skills/cyl-ci-wait/SKILL.md`.

## Documents-only pushes skip the CI jobs

Owner's rule, 2026-12-02, in the form of CollectionViewClassifyMenu (`docs/prompts/ci-documents-only.md` and `docs/instructions/ci-cd.md` on its `feat/harmony` branch, PR 32; CYLDeallocBlockExecutor does the same). A push or pull request that changes only documents does not run the CI jobs, never stays pending and leaves the pull request mergeable; a push that changes any code runs all of them.

- **What a document is:** any Markdown file (README, `AGENTS.md`, `CLAUDE.md`, `instructions.md`, every `SKILL.md`), anything under `docs/`, `LICENSE`, the README images in the top-level `assets/` folder and the Obsidian `*.base` files (the last two are this repository's addition to the reference list). Workflows, scripts, sources, resources, build files and lock files are code. Add a path only if it is a pure document, in `scripts/ci-docs-only.sh` and here.
- **`scripts/ci-docs-only.sh <reference> <head>`:** `git diff --no-renames --name-only`, so moving code into `docs/` or renaming it to `.md` still counts as code. An empty, all-zero or unknown reference, or no change at all, gives `docs_only=false`.
- **`scripts/ci-changes.sh <workflow file>`** (copied from CollectionViewClassifyMenu, English only): `code=false` only when every file changed since the reference commit is a document and the reference has a completed successful run of the same workflow. `code=false` needs a commit of the head's history with a successful run of this workflow from which the head differs in documents only, or not at all (the same files): `before`, then the pull request's base (compared from the merge base when the base moved on, and then the base's own run must be green), then up to 50 commits through every parent, and every green one is tried, not only the nearest (a merge's own run may not be green while the pull request head behind its second parent is; found in CYLSearchViewController run 1044, 2026-12-03). `scripts/test-ci-docs-only.sh` tests both scripts and runs in the `shellcheck` job. `workflow_dispatch` always gives `code=true`. No such commit, or code changed since it: CI runs. A documents commit therefore never turns a red, cancelled or unfinished state green, and it does not run the full CI just because the commit before it never finished.
- **The `changes` job:** in every workflow that runs on pushes and pull requests (`ios.yml`, `android.yml`, `ios15-runtime.yml`) the first job after `conflict-gate` ("Merge conflict gate"), ubuntu, `permissions: contents: read, actions: read`, checkout with `fetch-depth: 0`. The first step is `id: decide` and runs `bash scripts/ci-changes.sh <workflow file> >> "$GITHUB_OUTPUT"` with `GH_TOKEN`, `BEFORE`, `HEAD_SHA` and `BASE_SHA` (`github.event.pull_request.base.sha`).
- **Every other job:** `needs: changes` and `if: needs.changes.outputs.code == 'true'` on the job itself, never only on its steps (a job skipped by its job-level `if` needs no runner and reports success, so required checks pass). **Exception: `iOS 15 runtime`** (`ios15-runtime.yml`, job `probe`) needs `conflict-gate` and `changes`; when the gate fails or is cancelled it is not skipped, it runs on `ubuntu-latest` and fails ("Merge conflict gate").
- **Matrix jobs** (`Demo ...`, `Animation ...`): a skipped matrix job is reported under its unexpanded name, which would leave the required checks with the expanded names waiting for ever. Deviation from the reference (which splits the matrix into one job per entry): they are not skipped as a whole; with `code=false` they run on `ubuntu-latest` (no macOS wait, a few seconds) and each step is skipped by its own `if`. Check names stay the same.
- **Concurrency:** no workflow-level `concurrency` in these three workflows (`release.yml` keeps its own). A workflow-level group with `cancel-in-progress: true` cancelled the previous run on every push, so a documents push killed the code run that would have been its green reference, and every later documents push ran the full CI again. The macOS jobs carry a job-level group instead: `group: ${{ needs.changes.outputs.code == 'true' && format('<wf>-{0}-<job>', github.ref) || format('<wf>-skip-{0}-<job>', github.run_id) }}` (matrix jobs add the matrix values) with `cancel-in-progress: false`; a skipped job gets a group of its own run.
- **Never cancel** a documents-only run or the head's run by hand: a cancelled job fails its required check and blocks the merge. Cancel only superseded runs of code commits; re-run a run cancelled by mistake.
- **No skip markers:** never write `[skip ci]`, `[ci skip]`, `[no ci]` or the like in a commit message. The `changes` job is the only way to skip.
- **Waiting for CI after a documents-only push:** there is nothing to watch. The checks show `skipped` and the run is green. Do not wait an hour for it and do not report it as a CI result of the code: the last code run counts.
- **Check on change:** run the decision script on real commits and show the table: documents on top of a green run (false), on top of a cancelled or failed run (true when no earlier green commit), a code change (true), a pull request's first run with only documents (false when the base is green), a script renamed into `docs/` (true), `workflow_dispatch` (true); `shellcheck` on both scripts and `actionlint` on the workflows. After pushing, push one documents-only commit on top of a green code run and show from the GitHub MCP that `Changes` passed and every other job is `skipped` within about a minute, and that the pull request is mergeable.
- **Required checks:** skipped jobs count as passing. The required check names of `master` (19 on 2026-12-02) all belong to `ios.yml` jobs and keep their names, so none is left without a result. Whether to keep only `Changes` required is the owner's decision. **Since 2026-12-05** the job `pod lib lint` is replaced by `SPM build`, and since the same day `master` requires `SPM build` instead of `pod lib lint` (19 required checks, `strict` false; changed with `gh api -X PATCH repos/ChenYilong/CYLTableViewPlaceHolder/branches/master/protection/required_status_checks` on the owner's order). To undo: the same call with the two names swapped.

## A failed job stops its run

Since 2026-12-28 (owner). In `ios.yml` and `android.yml` every job after `changes` except `SPM package tests`, `Example screenshots` and `Lint` (not required
contexts, so their failure must not cancel the required jobs) ends with a `failure()` step that
runs `gh run cancel` on its own run; each of those jobs grants `actions: write` next to `contents: read`, and the workflow
level grants `contents: read` only. It is the one exception to the "Never cancel" rule under "Documents-only pushes skip
the CI jobs" above. It is not tested until a run fails. `ios15-runtime.yml` has one job after `changes`, so it
has nothing to stop; `release.yml` and `publish-platforms.yml` publish, so they are not cancelled half way.

- The failed job may itself show `cancelled` instead of `failure`; its error annotation names it.
- Cancelled jobs have no result: only the local dry run covers them. Required contexts that were cancelled block the
  merge until they are rerun.
- After a failure there is no screenshot comment (`Example screenshots` does not run on a cancelled run).
- `release.yml` `spm-check` needs `SPM build` and `SPM package tests` of the tagged commit to be `success` or `skipped`:
  on a `master` run that cancelled itself they can be `cancelled`, and the gate fails. Rerun the run, or use
  `scripts/release-tag.sh`.
- A job that hits `timeout-minutes` is cancelled, not failed, so it does not stop the run. Other runs are not stopped.
  A fork pull request's token is read-only, so the cancel step is refused there.

## Draft pull requests run no CI

Since 2026-12-28, as in CYLSearchViewController. `ios.yml`, `android.yml` and `ios15-runtime.yml` run on
`pull_request` types `opened`, `synchronize`, `reopened` and `ready_for_review`, and their `changes` job has
`if: github.event_name != 'pull_request' || github.event.pull_request.draft == false`. `conflict-gate` has the same `if`, and every other job needs
`changes` (`iOS 15 runtime` also needs the gate, and both are skipped on a draft), so a draft runs no job. `push` and `workflow_dispatch` are unchanged. A new workflow with a `pull_request` trigger takes
the same two lines.

- Marking the pull request ready starts the run. That run is the first CI result of the branch.
- After a push to a draft there is nothing to watch. The local dry run still happens: its set is every job the ready
  run would start, read from `.github/workflows/*.yml`, not from `gh pr checks` (all `skipped` on a draft).
- A skipped matrix job is reported under its unexpanded name, so a draft does not report the required `Demo ...` and
  `Animation ...` contexts. A draft cannot be merged, and the ready run reports them.
- Converting a pull request back to draft does not cancel a run that already started.

## Merge conflict gate

Owner's instruction (2026-12-28): check for merge conflicts before CI; with conflicts, no CI step starts or goes on.

- **Before a push or any CI step by hand:** check that the branch merges with its base (`git merge-tree --write-tree origin/<base> HEAD`
  exits 0, or `gh pr view <number> --json mergeable`). With a conflict, resolve it first.
- **In CI:** `ios.yml`, `android.yml` and `ios15-runtime.yml` start with the job `conflict-gate`, and `changes` needs it, so
  a failed gate skips every other job, with one exception. On a pull request it checks out the head commit and merges the base branch with
  `--no-commit --no-ff`; a conflict fails it and lists the files.
- **Exception, `iOS 15 runtime`:** its context is required, and a skipped required check counts as passing. So when the gate
  fails or is cancelled, the job `iOS 15 runtime` runs on `ubuntu-latest` and fails in its first step, instead of being
  skipped. It is still skipped when the gate passes and `Changes (iOS 15 runtime)` fails. The other required jobs of
  `ios.yml` are skipped on a failed gate; there only the unreported `Demo ...` and `Animation ...` contexts block a merge.
- **Push and `workflow_dispatch`:** the gate job succeeds with its steps skipped. Do not move that condition to the job:
  a skipped job also skips every job that needs `changes`, because their `if` implies `success()` of all earlier jobs.
- **What GitHub does by itself:** it starts no `pull_request` run for a pull request that already has conflicts, so the gate
  matters for a conflict that appears later (a moved base, a rerun). The gate is not a required context. A workflow with a
  new `pull_request` trigger takes the same job.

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

## Cancel runs a commit made useless (owner's rule, 2026-12-04)

- **On every commit and push**, list the runs of every open pull request that are not finished
  (`gh run list --status queued`, `--status in_progress`, `--status pending`, or `actions_list` in the GitHub MCP). A run is
  useless when a later commit on the same pull request branch already has a run that covers the same code (a push restarts
  the checks; the runs of earlier heads of the same branch cannot change the merge result), when the commit only changes
  documents and the earlier run covered the code, or when the pull request is closed. Look first at the same pull request as
  the commit.
- **Tell the owner and give the command**, as one line they can run: `! gh run cancel <id>; gh run cancel <id>` (ids from the
  list). The assistant may run the cancel itself for runs of the pull request it just pushed (owner's permission, 2026-12-04);
  it never cancels a run of another pull request's newest head, a run of the base branch, or a release run.
- **Say what was cancelled and why**, with the run ids and the commits they belonged to. Never cancel the only run of the
  newest head, and never cancel a run to hide a failure.
- **Scarce macOS runners** make this matter: queued iOS runs of old heads can wait for hours and delay the newest one.

## Run the Docs navigation steps locally before every push (2026-12-08)

Found on PR #59 (run 47944327661, `Docs navigation` failed: `docs/Task-Log.md` out of date). Two gaps let it through:

- **Documents-only pushes skip the only check of documents.** `Docs navigation` has `if: needs.changes.outputs.code == 'true'`, so PR #58 (documents only, a new `Task-Log.md` heading) skipped it and merged stale navigation into `master` (`89361dc3`). The next code pull request inherits the failure.
- **The session's local CI ran only the changed platform** (the Flutter Android build and the pub.dev dry run), not the cheap checks.

Rule: before every push, documents-only pushes included, run every `run:` step of the `Docs navigation` job in `.github/workflows/ios.yml` and push only when all exit 0:

```sh
sed -n '/name: Docs navigation/,/^  [a-z]/p' .github/workflows/ios.yml | grep -E '^\s+- run:' | sed 's/.*- run: //' | while read -r c; do bash -c "$c" >/dev/null 2>&1; echo "rc=$? $c"; done
```

After adding or renaming a heading in `docs/`, run `python3 scripts/update-docs-navigation.py` (without `--check`) first. TODO (owner's decision): run the `Docs navigation` job on documents-only pushes too (it is a cheap ubuntu job), which would change "Documents-only pushes skip the CI jobs" above. Same TODO, found on PR #73 (2026-12-10): the comment above the `localization` job in `ios.yml` says it runs on every pull request, "including documentation-only ones", but the job has the same `if` and GitHub skipped it there; either the comment or the `if` is to be changed (a workflow edit, so not in a documents pull request).

## Local dry-run CI before GitHub CI reports, posted on the pull request (owner's rule, 2026-12-10)

Owner's prompt, 2026-12-10: verbatim in `docs/Task-Log.md`, entry "Read the ci tag file before CI work; local dry-run CI green and posted on the PR". It extends "Read this file in full before any CI/CD operation" (2026-12-07) and "While GitHub CI runs: run the local equivalent and fix failures" (2026-12-02).

1. **Read this file in full first**, before any CI/CD operation as listed in "Read this file in full before any CI/CD operation" above.
2. **The local set.** The local dry run covers the local equivalent of every job GitHub runs for the head, from the job's `run` block (the table in skill `cyl-ci-wait`). Read the jobs from `gh pr checks <number>` right after the push, not from a guess: the `Changes` job decides, and a documents-only push still runs every job when no green reference run exists ("Documents-only pushes skip the CI jobs"; PR #71 on 2026-12-10 is such a case, its base `master` had no finished `iOS` run). The `Docs navigation` steps and the three `Localization files` scripts (`check_localizations.py`, `check_package_licenses.py`, `check_resources.py`) are always in the local set, because GitHub skips those jobs on a documents-only push (seen on PR #73, 2026-12-10), so the local run is then their only check.
3. **Timing.** Start the local dry run together with the push (before or right after it), not after GitHub reports. Before the push the job list does not exist yet: run the always-in checks of step 2 and the jobs of the changed code first, then complete the set from `gh pr checks`. Fix every local failure and rerun until the local set is all green before GitHub CI finishes. Push the fixes in one batch (a push restarts every job).
4. **Not green is never green.** A local failure that also fails on `master`'s code (for example a test that fails only on this Mac) is listed by name as a local-only mismatch, with its analysis (step 6). It is never counted as passing, and the local run is not all green until it is fixed: fix it first (on its own branch if it is not this pull request's code). Only the owner can exempt a named test.
   A job of the set may be left out of the local run for one of two reasons only, each named in the comment: (a) this Mac has no equivalent (for example `iOS 15 runtime` without an iOS 15 simulator runtime): forward it to the fitting session or wait for GitHub, as in "CI results: local first, GitHub CI last"; (b) the job runs only code that is identical to a commit on which the same job passed on GitHub: cite that run and commit.
5. **Post the dry-run result on the pull request** as a comment (`gh pr comment <number> --body-file <file>`), the same Item / State table as every CI report ("Report local CI before GitHub CI"): the head commit it ran on, the toolchain (macOS, Xcode, simulator, JDK), per job the command and the counts, the jobs not run locally and why, and the resolved dependency commits (for example the CYLTabBarController commit). Post a new comment for each new head. The comment is public: no home paths, no AppID, no credentials.
6. **When GitHub CI fails, find out why local CI did not catch it.** Compare in this order:
   - **Same steps?** Is the local command the job's `run` block, or a hand copy that drifted?
   - **Same inputs?** The same dependency commits (a resolver run at another time picks another commit), the same pins and caches.
   - **Same environment?** Runner OS, Xcode, simulator runtime, JDK, network.

   If the steps or the inputs differ, change the workflow YAML or the script so both run one thing: move the job's commands into a script under `scripts/` that the workflow calls and the local run calls the same way. If only the environment differs (timing on a slow runner, a runtime this Mac does not have), record it here or in the Task-Log; no YAML change. Record the analysis in the Task-Log entry of the task.
7. **Workflow edits.** A change to `.github/workflows/*.yml` goes on its own branch and pull request, keeps the job's behaviour (the same resolver, the same retries), and is announced to any session that edited the same file that day.

## Simulator work in a local dry run: simslim (mobai) first (owner's rule, 2026-12-18; provisional)

Provisional: only the `Demo Examples/Example-objc-01` job (2026-12-18) and `Accessibility` (2026-12-21, `scripts/accessibility-tests.sh`, iOS 27.0, 173 of 173 labels disabled, 4 of 4 tests passed, nothing given back) were run on a slimmed simulator. No unit-test or permission job has been tried, so the list of categories to give back (step 5) is a guess until each job type has run once and its result is recorded here.

Owner's prompt, 2026-12-18: verbatim in `docs/Task-Log.md`, entry "Rules: read the example and ci tag files in full; simslim first for simulator work in a local dry run". It confirms two earlier rules and adds one.

- **Confirmed, no change:** read `docs/instructions/examples.md` in full before any example operation ("Read this file in full before any example work", 2026-12-09), and read this file in full before any CI/CD operation (2026-12-07, above). Read them again in each new session and after a context compaction.
- **New rule.** When a job of a local dry run needs a simulator (boot, install, launch, screenshots, tests), use `simslim` (mobai-app) first. It slims a simulator by disabling the background daemons that the job does not need, so more simulators can run on one Mac.
  1. **Install when missing:** `which simslim || brew install mobai-app/tap/simslim` (macOS on arm64, Xcode with an iOS Simulator runtime), then `simslim list` shows the simulators. `simslim 0.18.0` is installed on the owner's Mac (checked 2026-12-18).
  2. **Use your own simulator** (create one, `xcrun simctl create`, or a named one only this session uses), never a shared one, and boot it.
  3. **Slim it:** `simslim on <udid> --no-reboot` (works on every runtime; the state is gone at the next reboot) or `simslim on <udid>`; check with `simslim status <udid>`.
  4. **Run the job against it:** pass its name or id (`CYL_SIMULATOR_NAME=<name>`, or the script's destination argument), and take screenshots with `xcrun simctl io <udid> screenshot <file>` or the script's own screenshot step.
  5. **If a job needs a service that was slimmed** (for example an accessibility audit, a permission dialog or a push test), give it back: `simslim enable <udid> <category or daemon>`, or slim with `--except <category>`; write the category in the CI report. Which jobs need which category is not recorded yet; it is UNVERIFIED until a job fails for that reason.
  6. **After the run:** terminate the app, `simslim off <udid>` when the simulator is kept, and shut down or delete your own simulator ("Simulator rules" in `macos.md`; never `simctl shutdown all`).
- **What it does not change:** GitHub runners are untouched (`simslim` is for this Mac); the job's `run` block stays the definition of the job; a result counts only if the job ran the same script as CI.

## After a green local dry run: the advisor reviews the pull request, then fix and reply (owner's rule, 2026-12-10)

Owner's prompt, 2026-12-10: verbatim in `docs/Task-Log.md`, entry "After a green local dry run, the advisor reviews the PR; then fix and reply to the review". It follows "Local dry-run CI before GitHub CI reports, posted on the pull request" above.

1. **Read this file in full first**, before any CI operation (as in the 2026-12-07 rule).
2. **When:** once the local dry run of the pull request's head is all green (and its result is posted on the pull request).
3. **Who reviews:** the advisor tool. It sees only the conversation, so first print the full diff (`git diff <base>...HEAD`, not truncated), then ask it to review that diff for correctness, the repository's rules and CI parity. If no advisor is available, the default model (the session's own model) writes the review itself, from the diff alone, as a separate pass.
4. **Where the review goes:** on the pull request, so it shows under "Comments" and the review threads: a review with inline comments on the lines it concerns (`gh api repos/<owner>/<repo>/pulls/<n>/reviews` with `event: COMMENT`, or the GitHub MCP `pull_request_review_write` and `add_comment_to_pending_review`), or one comment with one numbered finding per item. Say who reviewed ("Review by the advisor" or "Review by the default model, no advisor available"). GitHub does not let an author approve or request changes on their own pull request, so the event is `COMMENT`. Inline comments can only be attached to lines of the diff; a finding about an unchanged line goes in the review body.
5. **Then fix:** the default model changes the code for each finding it accepts, reruns the affected local jobs until green, and pushes the fixes in one batch.
6. **One more round, then stop.** After the fixes are pushed and the local dry run is green again, the advisor reviews the fix diff once more. A finding still open after that second round goes to the owner; no third round.
7. **Reply to every finding** in its thread (`gh api repos/<owner>/<repo>/pulls/<n>/comments/<id>/replies`, or a comment that quotes the finding's number): "Fixed in <commit>: …", or "Not changed: <reason>". A finding is never left without a reply.
8. **Merging** still needs the owner's approval and a green `iOS` workflow; the review does not replace either.

## Release tags: only `scripts/release-tag.sh` (owner's rule, 2026-12-06; incident 2026-12-15)

Never push a release tag by hand (`git tag` + `git push`). The one exception is `rn-<version>`, the source tag of the React Native podspec, which no script creates and which does not match the `x.y.z` pattern of `release.yml`: `git -c http.version=HTTP/1.1 push origin refs/tags/rn-<version>` after `git tag rn-<version> <commit>` on the release commit (`docs/Publishing-Platforms.md`, Release order, row 2.c). Before `release-tag.sh`, follow `docs/Publishing-Platforms.md`, Release order, row 2 (both Android POMs return 200 first, and nothing is merged to master in between). `scripts/release-tag.sh <x.y.z>` runs the SwiftPM build and package tests on the releaser's Mac, tags the mirror first and this repository second, and `--check` verifies both. A hand-pushed tag on 2.0.4 left the main repository at 2.0.4 and the mirror at 2.0.3 for about an hour, while the macOS `spm-check` of `release.yml` waited for a hosted runner ("not acquired by Runner of type hosted", run 49388528310). Since 2026-12-15 `spm-check` runs on ubuntu and only requires `SPM build` and `SPM package tests` of `ios.yml` to be success or skipped on the tagged commit. If the gate fails or the runner is missing, run `scripts/release-tag.sh <x.y.z>` and check both tags with `git ls-remote --tags`. pub.dev is published only by the `pub-dev` job after the mirror: a skipped job means that version is not on pub.dev (check `gh run view`, never assume).

## Release version floor: never below CYLTabBarController master (owner's rule, 2026-12-16)

Owner's prompt, 2026-12-16: verbatim in `docs/Task-Log.md`, entry "Release version floor". It follows "Read this file in full before any CI/CD operation" (2026-12-07): read this file in full first.

**Rule.** The version number of every release of this project, on every platform (iOS, Android, HarmonyOS, WeChat Mini Program, Flutter, React Native), must be **greater than or equal to** the `s.version` on line 3 of the podspec on the `master` branch of CYLTabBarController (https://github.com/ChenYilong/CYLTabBarController/blob/master/CYLTabBarController.podspec). Example: another project at 1.0 reads `s.version = "1.101.2"` there, so its next release must be 1.101.2 or higher.

**How it is enforced** (one script, `scripts/check-min-version.sh <version> [<label>]`; tests: `scripts/test-check-min-version.sh`, run by the `shellcheck` job of `ios.yml`):

| Where | What happens |
| --- | --- |
| `scripts/release-tag.sh <x.y.z>` | Runs the check on the tag before anything is built or tagged, on both repositories. |
| `release.yml`, job `version-gate` | First job of a tag run (ubuntu). `publish` and `spm-check` need it, and `mirror`, `tags` and `pub-dev` need `spm-check` or `mirror`, so a lower tag publishes nothing. |
| `scripts/publish-platforms.sh` | Checks the package's own version (npm Mini Program, npm React Native, Maven Central Android, pub.dev Flutter) only when a version is about to be uploaded: after the "already published" check and the `blocked` checks, before the dry-run return, so a dry run still flags a too-low new version. A version already on the registry is left alone (the release-tag jobs of unchanged packages stay green), and a blocked package keeps its warning (exit 0 in Actions). A lower new version is exit 1, never the "blocked" warning. HarmonyOS is published by hand (the script only prints the steps): check its version with the script before `ohpm publish`. |

- **Unknown is never allowed.** The floor is read live: the authenticated `gh api` first, then `raw.githubusercontent.com`, three attempts. A failed request, an empty answer or a podspec without an `s.version` line exits 1 and stops the release. Never bypass the script by hand, and never hard-code the floor in a workflow.
- **Numeric comparison** (`sort -V`): 1.9.0 is lower than 1.101.2. Only `x.y` or `x.y.z` is accepted; a suffix such as `-beta` is refused (exit 2).
- **The line number is informative.** The script reads the first `s.version` line and warns when it is not line 3.
- **Consequence for the platform packages (2026-12-23: the owner decided the numbers, see `docs/Task-Log.md`; the packages below were raised to the floor 1.101.2 in the release preparation commit, nothing uploaded).** Each package had its own version (`docs/Publishing-Platforms.md`). The rule covers only a **new** version: a package whose version is already on its registry does nothing on a release tag, and a new version below the floor is refused at upload. On 2026-12-16 these are below the floor 1.101.2, so their next upload is refused until the owner decides their new version: Mini Program 0.2.1, React Native 0.0.1, Android (`cylPlaceholderVersion` in `android/placeholder/build.gradle.kts`), HarmonyOS modules with 0.1.0. iOS 2.0.4 and Flutter 2.0.4 pass. Raising a version is an owner decision (registry versions are permanent); this rule does not change any version number.
- **Run it by hand:** `scripts/check-min-version.sh 2.0.5 "release 2.0.5"`.

Skill: `docs/instructions/skills/cyl-release/SKILL.md`.
