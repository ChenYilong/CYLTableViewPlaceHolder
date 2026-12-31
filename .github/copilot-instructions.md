# Repository instructions

## Tag: Behavioral guidelines (`behavioral`)

- **Read this file in full before any task (mandatory, owner's rule, 2026-11-22):** [docs/instructions/behavioral.md](../docs/instructions/behavioral.md). Its rules (think before
  coding, simplicity first, surgical changes, goal-driven execution) apply to every task; do not skim or summarize it.

## Tag: Task workflow (`workflow`)

Read and follow `instructions.md` and `AGENTS.md` at the repository root.
Use the relevant project skill under `docs/instructions/skills/`. Project-owned classes
use the `CYL` prefix, and new UIKit category selectors use `cyl_`. Preserve
required third-party copyright and license notices.

Rules are grouped by tag in `instructions.md` and `AGENTS.md`; full texts in `docs/instructions/<tag>.md`.

- **Where screenshots live (owner's rule, 2026-12-02): the image repository, not this one; load and store them as the tag `assets` says**.

## Tag: CI/CD scenario (`ci`)

- **Every time a CI result has to be awaited (owner's rule, 2026-12-02):** while it runs, run the local equivalent of each job (the job's `run` block in `.github/workflows/`), debug and fix failures, push the fixes in one batch, and watch CI for one hour, fixing every new error. Full text: [docs/instructions/ci.md](../docs/instructions/ci.md); skill `cyl-ci-wait`.
- **Documents-only pushes skip the CI jobs (owner's rule, 2026-12-02):** the `changes` job runs `scripts/ci-changes.sh <workflow file> (reference: the nearest earlier commit with a successful run of the workflow; scripts/ci-docs-only.sh <reference> <head>)` per push (documents: Markdown, `docs/`, `LICENSE`, `assets/`, `*.base`); CI runs when the before commit is unknown or has no successful run; never a skip marker; after such a push the checks show `skipped`, nothing to watch (`docs/instructions/ci.md`).
- **Query CI through the GitHub MCP, never an unauthenticated curl (owner's rule, 2026-12-02):** use `actions_list`, `actions_get`, `get_job_logs`, `pull_request_read`, `list_branches`, `actions_run_trigger` first; curl only with `GH_TOKEN` and at most one request per 60 seconds; an error, 403/429, empty or field-less answer is UNKNOWN, never finished or green; the final answer about a run comes from an MCP call in the agent's own turn (`docs/instructions/ci.md`).
- **Simulator work in a local dry run uses `simslim` (mobai) first (owner's rule, 2026-12-18):** `brew install mobai-app/tap/simslim` when missing, slim your own simulator, run the job against it (`docs/instructions/ci.md`, "Simulator work in a local dry run: simslim (mobai) first").
- **Git over HTTP/1.1 first (owner's rule, 2026-12-02):** read `docs/instructions/git.md` in full before any git operation; use `git -c http.version=HTTP/1.1 ...` or `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1` for tools that start git (`pod install`, `swift package resolve`); HTTP/2 streams are cancelled on large repositories (`docs/instructions/ci.md`).
- **CI/CD release rules (owner's rule, 2026-12-07):** read `docs/instructions/ci.md` in full before any CI/CD operation; `gh` has the `workflow` scope, so create the `release` environment and add workflow files on master from this machine; pub.dev: first version by hand, then `release.yml` publishes on each version tag (`PUB_DEV_ENABLED=true`, pattern `{{version}}`, pubspec version = tag); report Local CI before GitHub CI in an Item / State table.

## Tag: Attachments and images (`assets`)

- **Attachments and images (owner's rule, 2026-12-02):** when downloading or loading an attachment, especially an image, use the local path `../ChenYilong/CYLTableViewPlaceHolder/docs/assets/` first, not the GitHub URL; assume the repository `https://github.com/ChenYilong/ChenYilong` is already cloned next to this project. If the file is not there, run `git pull` in that clone and look again; only if it is still missing, load it from the network (`https://github.com/ChenYilong/ChenYilong/blob/master/CYLTableViewPlaceHolder/docs/assets/<file>` or the raw URL). To add one, commit and push it to that repository first, then embed the raw URL; never commit screenshots here. Full text in `docs/instructions/assets.md`.

## Tag: Scripts (`scripts`)

- **Before any script operation, read `docs/instructions/scripts.md` in full (owner's rule, 2026-12-14).** Every script of this project is saved in the root `scripts/` folder; search its catalog before creating one; after the task, delete a one-off script or document a kept one (when, how, arguments, how to change it).
