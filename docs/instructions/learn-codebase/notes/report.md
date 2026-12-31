# learn-codebase: CYLTableViewPlaceHolder (weekly run 2026-12-16, commit 2ee30e88; first full read 2026-11-29, commit 1ab14227)

> **Latest run: 2026-12-16, commit `2ee30e88`, mode weekly.** See `CHANGES.md` for what was re-read and what was only diffed. Notes of unchanged areas keep the text of `1ab14227`. Nothing was built or run.

> **Unverified reading notes.** Written by AI agents from reading commit `1ab14227`; nothing was built, run or tested. Defect and difference claims are unchecked leads (some are guesses), except the ones `docs/Task-Log.md` lists as checked again in the source (those were not reproduced either). Check the current code before acting on any of them.

## 2026-11-29 学习代码库 (已完成) / 2026-11-29 Learn the codebase (DONE)

- **Context:** Windows session, branch `feat/android-refresh-port-followup` (PR #31), head `3b59a829`, read from a separate clean worktree (the main checkout is 66 commits behind and holds four uncommitted CollectionViewClassifyMenu pin files that are not this task's; they are not touched). No active session is named `Mac*` or `Win*`.
- **Prompt (verbatim):** "read AGENTS.md continue learn-codebase"
- **Requirements:** (1) follow `AGENTS.md`; (2) run `learn-codebase`: read every source file in full.
- **Details:** about 900 tracked source files, about 163,000 lines (before excluding vendored or generated files; exclusions are listed here when the task ends). No saved progress exists for this repository (the saved `learn-codebase` list belongs to another repository). No code changes, builds or tests.
- **Acceptance:** 100 = every project-owned source file read in full, exclusions listed with reasons, findings reported; 60 = the cores of all platforms read in full.
- **DONE (2026-11-29):** 806 project-owned files with the extensions h, m, swift, kt, kts, ets, ts, tsx, js, wxs, wxml, wxss, dart, rb, py, sh, ps1, yml, podspec and gradle (also mm and java, if any), 147,576 lines, were read at `1ab14227` by 12 read-only agents split mainly by platform. Each agent reported its listed files read in full; every file's line count in their coverage tables matches the real one (a consistency check, not independent proof of reading). Excluded: 118 vendored files (HarmonyOS `classifymenu`, `cylanimateditem*`, `cyldeallocblockexecutor`; mini program `cyl-animated-item`, `cyl-dealloc-block-executor`) and 39 generated files (header says do not edit). Not in scope: JSON, XML, plist, string tables, assets and Markdown (the folder `instructions.md` files were not read). The `.mjs` files, missed by the filter, are all vendored. No build or test was run. Score 100/100 against the criteria above.
- **TODO (defects checked again in the source by reading, not reproduced; not fixed):**
  1. `CYLRefreshComponent.swift` sets the trigger rate to 1 after `prepare()`, which overwrites the 0.7 of the Delivery header (and, by the same path, likely the 0.5 of the Fly header) set during `prepare()`.
  2. `CYLRefreshBackFooter.swift`: with `followsContentWhenNoMoreData`, the early return while the no-more-data state is held makes the `loadsAfterNoMoreData` pull unreachable.
  3. `CYLPlaceholderHUD.swift`: a same-kind show during the fade-out updates in place without a new generation, so the old fade still removes the HUD.
  4. Flutter on Android: Dart sends the title as `CYLTabBarItemTitle` (the iOS value), but the Android parser reads `CYLPlaceholderItemTitle`.
  5. Flutter on Android: a free-text `CYLPlaceholderItemMessage` is rejected because Android accepts only message names.
  6. `NSBundle+CYLRefresh.swift`: the language `zh` or `zh-CN` selects Traditional Chinese.
- **Other findings:** the agents reported more, not checked again; they are in the `notes-*.md` files in this folder.


Per-area notes: notes-*.md in this folder.
