---
name: cyl-ci-wait
description: Use every time a GitHub CI result has to be awaited: while CI runs, run the equivalent of each job on this machine, debug and fix failures.
---

# While waiting for CI: run the local equivalent and fix failures

Rule (owner, 2026-12-02), tag `ci`; full text: `docs/instructions/ci.md`, "While GitHub CI runs: run the local equivalent and fix failures".

1. **List the jobs** of the pull request: `gh pr checks <number>`. Note which are pending and which already failed.
2. **Map each job to its local equivalent.** Use the job's `run` block in `.github/workflows/*.yml`; the same script, not a lookalike. Common mappings:

   | CI job | Local equivalent |
   | --- | --- |
   | Docs navigation | `python3 scripts/update-docs-navigation.py --check`, `scripts/check_doc_comments.py`, `scripts/ios-api-map.py --check`, `scripts/android-api-map.py --check`, `scripts/ios-android-parity.py --check` |
   | Localization files | `python3 scripts/check_localizations.py` |
   | shellcheck | `shellcheck` on the changed `.sh` files |
   | pod lib lint | `scripts/pod-lint.sh lib` |
   | Framework build and analyze | `scripts/framework-build.sh` |
   | iOS 15 deployment build | `scripts/ios15-build.sh` |
   | Unit tests | `scripts/unit-tests.sh` |
   | Accessibility | `scripts/accessibility-tests.sh` |
   | Demo jobs | `scripts/ci-build-example.sh <example>` |
   | Android unit tests | the Gradle command in the job |

3. **Run them while CI runs**, cheap checks first, then the builds and tests on this machine's own simulator (never shut down all simulators). Do not idle on the GitHub result.
4. **Debug and fix** every local failure and every GitHub failure: read the job log (`gh api --allow-escape-sequences repos/<owner>/<repo>/actions/jobs/<id>/logs`), reproduce it locally, fix the cause, rerun the local equivalent until it is green.
5. **Push the fixes in one batch.** A push restarts every running job, so collect the fixes first. Never use a CI skip marker.
6. **Watch CI for one hour and keep fixing** (owner, 2026-12-02): poll `gh pr checks <number>` about every minute for one hour after the push; on every new failure read the log, fix, rerun the local equivalent, push the next batch. The watcher must keep polling after a reported failure and must report a job that never starts. Never call a job passing unless GitHub shows it passed.
7. **Record** per job: the command, the result, the commit, the session. A local result counts only for the code it ran on.
8. **Say plainly** which jobs have no local equivalent or never finished, including jobs still queued when the hour ends.
9. **After a documents-only push there is nothing to watch** (owner, 2026-12-02). The `changes` job (`scripts/ci-docs-only.sh <before> <head>`) skips every other job, the checks show `skipped` and the run is green; that does not prove the code, the last code run does. The jobs run when the push touches any code, when the before commit is unknown, and when no run of the before commit succeeded. Never skip with a commit-message marker. Full text: `docs/instructions/ci.md`, "Documents-only pushes skip the CI jobs".
