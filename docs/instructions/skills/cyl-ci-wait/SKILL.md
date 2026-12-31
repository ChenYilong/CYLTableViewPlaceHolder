---
name: cyl-ci-wait
description: Use before every push that starts CI and every time a GitHub CI result has to be awaited: read docs/instructions/ci.md in full, dry-run the local equivalent of each job on this machine until it is all green, post the result on the pull request, have the advisor review the pull request and reply to the review, and when GitHub CI fails find out why local CI missed it; query CI through the GitHub MCP, never an unauthenticated curl.
---

# While waiting for CI: run the local equivalent and fix failures

Rule (owner, 2026-12-02), tag `ci`; full text: `docs/instructions/ci.md`, "While GitHub CI runs: run the local equivalent and fix failures".

0. **Read `docs/instructions/ci.md` in full first** (owner, 2026-12-07): before any CI/CD operation, every line, not a summary; then do the operation. Release tags also publish to pub.dev (`release.yml`, job `pub-dev`, when `PUB_DEV_ENABLED` is `true`): check that the Flutter pubspec version equals the tag first.
A draft pull request runs no CI (`docs/instructions/ci.md`, "Draft pull requests run no CI"): after a push there is nothing to watch, and the local set is every job the ready run would start, read from `.github/workflows/*.yml`, not from `gh pr checks`. Marking it ready is the owner's decision.

1. **List the jobs** of the pull request: `gh pr checks <number>`. Note which are pending and which already failed.
2. **Map each job to its local equivalent.** Use the job's `run` block in `.github/workflows/*.yml`; the same script, not a lookalike. Common mappings:

   | CI job | Local equivalent |
   | --- | --- |
   | Docs navigation | `python3 scripts/update-docs-navigation.py --check`, `scripts/check_doc_comments.py`, `scripts/ios-api-map.py --check`, `scripts/android-api-map.py --check`, `scripts/ios-android-parity.py --check` |
   | Localization files | `python3 scripts/check_localizations.py`, `python3 scripts/check_package_licenses.py`, `python3 scripts/check_resources.py` |
   | shellcheck | `shellcheck scripts/*.sh`, then `bash scripts/test-ci-docs-only.sh` |
   | Lint | `bash scripts/check-lint.sh` (JDK 17, npm, flutter; DevEco Studio adds the ArkTS check, which CI skips) |
   | SPM build (replaced pod lib lint, 2026-12-05) | `scripts/ci-spm-build.sh` |
   | Framework build and analyze | `scripts/framework-build.sh` |
   | Animation (3 matrix jobs) | `CYL_FIXTURES_ROOT=<root of a CYLTabBarController checkout at the Cartfile pin; a sparse checkout of Example-SwiftUI-Rive/AnimatedApp/RiveAssets is enough> scripts/animation-tests.sh <static\|dynamic> <PAG\|PAGEnterprise>` (the workflow's "Animation fixtures" step first; without it the job stops with "Missing animation fixture") |
   | Carthage | `scripts/pod-lint.sh xcframework`, then the two `unzip -l ... \| grep -q` checks of the job |
   | SPM package tests | `scripts/ci-spm-package-tests.sh` |
   | iOS 15 deployment build | `scripts/ios15-build.sh` |
   | Unit tests | `scripts/unit-tests.sh` |
   | Accessibility | `scripts/accessibility-tests.sh` |
   | Demo jobs | `scripts/ci-build-example.sh <example>` |
   | Android unit tests | `bash scripts/ci-android-tests.sh all` (JDK 17; the workflow calls the same script step by step; `CYL_TABBAR_COMMIT=<sha>` repeats a GitHub run's tab bar commit) |

3. **Run them while CI runs**, cheap checks first, then the builds and tests on this machine's own simulator (never shut down all simulators). Do not idle on the GitHub result. **Simulator first choice (owner, 2026-12-18):** `which simslim || brew install mobai-app/tap/simslim`, boot your own simulator, `simslim on <udid> --no-reboot`, run the job against it, `simslim enable <udid> <category>` if a job needs a slimmed service, `simslim off <udid>` afterwards (`docs/instructions/ci.md`, "Simulator work in a local dry run: simslim (mobai) first").
4. **Debug and fix** every local failure and every GitHub failure: read the job log (`gh api --allow-escape-sequences repos/<owner>/<repo>/actions/jobs/<id>/logs`), reproduce it locally, fix the cause, rerun the local equivalent until it is green.
5. **Push the fixes in one batch.** A push restarts every running job, so collect the fixes first. Never use a CI skip marker.
6. **Watch CI for one hour and keep fixing** (owner, 2026-12-02): poll `gh pr checks <number>` about every minute for one hour after the push; on every new failure read the log, fix, rerun the local equivalent, push the next batch. The watcher must keep polling after a reported failure and must report a job that never starts. Never call a job passing unless GitHub shows it passed.
7. **Record** per job: the command, the result, the commit, the session. A local result counts only for the code it ran on.
8. **Say plainly** which jobs have no local equivalent or never finished, including jobs still queued when the hour ends.
9. **After a documents-only push there is nothing to watch** (owner, 2026-12-02). The `changes` job (`scripts/ci-changes.sh <workflow file> (reference: the nearest earlier commit with a successful run of the workflow; scripts/ci-docs-only.sh <reference> <head>)`) skips every other job, the checks show `skipped` and the run is green; that does not prove the code, the last code run does. The jobs run when the push touches any code, when the before commit is unknown, and when no run of the before commit succeeded. Never skip with a commit-message marker. Full text: `docs/instructions/ci.md`, "Documents-only pushes skip the CI jobs".

## Query CI through the GitHub MCP, never an unauthenticated curl

Owner's rule, 2026-12-02. Observed in CYLSearchViewController: a background watcher that polled `https://api.github.com/...` with curl hit the unauthenticated rate limit (60 requests per hour per IP, shared by every session on the machine). It got an error body, and one watcher version read the empty answer as "all finished" and reported a false result. The GitHub MCP is authenticated and was not limited. The same limit broke a branch-protection lookup.

- **MCP first.** To read the state of CI (workflow runs, jobs, job logs, check runs, pull request status, branch protection, rulesets, run cancel or re-run), use the GitHub MCP tools first: `actions_list`, `actions_get`, `get_job_logs`, `pull_request_read` (`get_status`), `list_branches`, `actions_run_trigger`. Do not use curl, WebFetch or the unauthenticated REST API for this.
- **curl only when the MCP cannot answer**, and then with a token (`GH_TOKEN`) and never in a loop faster than one request per 60 seconds. An answer without the expected field (for example no `workflow_runs`), an HTTP 403 or 429, or an empty body means UNKNOWN. UNKNOWN is never "finished", never "green" and never "no failure"; report it and retry through the MCP.
- **Background watchers.** A watcher (Monitor with an until loop) must not decide from a bare curl answer. It may only (a) poll slowly with a token and treat any error as UNKNOWN, or (b) just notify when a time limit has passed, after which the agent asks the MCP. The final answer about a run always comes from an MCP call made in the agent's own turn.
- **Workflow files.** In CI workflow files, `gh api` with `GH_TOKEN: ${{ github.token }}` is fine (the job token has its own limit).
- **Surprising results.** When a result looks surprising (a job "finished" in a minute, a count of zero), check it once through the MCP before reporting.

## Git transport: HTTP/1.1 first

When a local equivalent of a CI job downloads a large repository (`pod install`, `carthage`, `swift package resolve`), run it with `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1`; `curl 92 HTTP/2 stream ... CANCEL` is a transport failure, not a pin failure. Before any git operation read `docs/instructions/git.md` in full. Full text: `docs/instructions/ci.md`, "Git transport: HTTP/1.1 first".

## On every commit: cancel the runs it made useless (2026-12-04)

Full rule: `docs/instructions/ci.md`, "Cancel runs a commit made useless".

1. After each commit or push, list the unfinished runs of every open pull request (`gh run list --status queued`,
   `--status in_progress`, `--status pending`), starting with the pull request of the commit.
2. A run is useless when a later head of the same branch already has a run covering the same code, when the commit changed
   documents only and the earlier run covered the code, or when the pull request is closed.
3. Tell the owner, with a ready line: `! gh run cancel <id>; gh run cancel <id>`. You may run the cancel yourself for the
   superseded runs of the pull request you just pushed; never cancel the only run of the newest head, a run of the base
   branch, a release run, or a run to hide a failure.
4. Report the ids cancelled and the commits they belonged to.

## Report format (owner, 2026-12-07)

Every CI report starts with this table, local first:

| Item | State |
| --- | --- |
| Local CI | 16 passed, 1 failed on the network (Example-Rive), Example-PAG running, spm-products and android not started |
| GitHub CI on 3f6ae278d | Still running; it is the gate for the merge |

Counts and job names in each cell; the GitHub row names its commit.

## Before every push: local dry-run CI, posted on the pull request (owner, 2026-12-10)

Full rule: `docs/instructions/ci.md`, "Local dry-run CI before GitHub CI reports, posted on the pull request".

1. Read `docs/instructions/ci.md` in full, first line to last.
2. Pick the local set from `gh pr checks <number>` right after the push: the local equivalent of every job GitHub runs for the head (table above). A documents-only push still runs every job when no green reference run exists. The Docs navigation steps and the three Localization files scripts are always in the set: GitHub skips both jobs on a documents-only push. A job may be left out only when this Mac has no equivalent (forward it or wait) or when it runs only code identical to a commit where it passed on GitHub (cite the run).
3. Start it together with the push. Fix and rerun until all green before GitHub CI finishes; push the fixes in one batch.
4. A local failure that also fails on `master` is listed by name as a local-only mismatch, never counted as green; fix it first (own branch if needed). Only the owner can exempt a named test.
5. Post the Item / State table on the pull request: `gh pr comment <number> --body-file <file>`. Include the head commit, the toolchain (macOS, Xcode, simulator, JDK), per job the command and counts, the jobs not run locally and why, and the resolved dependency commits. A new comment per new head. Public: no home paths, no AppID, no credentials.
6. GitHub CI failed: compare same steps, same inputs (dependency commits, pins), same environment. Steps or inputs differ: make the workflow and the local run call one script under `scripts/` (own branch and pull request for the YAML, behaviour kept). Only the environment differs: record it. Write the analysis in the task's Task-Log entry.

## After a green local dry run: review, fix, reply (owner, 2026-12-10)

Full rule: `docs/instructions/ci.md`, "After a green local dry run: the advisor reviews the pull request, then fix and reply".

1. Read `docs/instructions/ci.md` in full.
2. Local dry run all green and posted? Print the full diff (not truncated), then call the advisor to review it. No advisor: write the review yourself, as a separate pass over the diff only.
3. Post the review on the pull request: a review with inline comments (`event: COMMENT`; an author cannot approve their own pull request; inline comments attach only to diff lines) or one comment with numbered findings. Name the reviewer.
4. Fix each accepted finding, rerun the affected local jobs until green, push in one batch.
5. After the fix push and a green local run, one more advisor review of the fix diff; anything still open goes to the owner (no third round).
6. Reply to every finding: "Fixed in <commit>: …" or "Not changed: <reason>".
