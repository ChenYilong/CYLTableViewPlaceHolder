# PR #31 merge readiness: can it go into `master`?

- **Assessed:** 2026-11-30, macOS session, with an advisor review of the method and findings.
- **Pull request:** [#31](https://github.com/ChenYilong/CYLTableViewPlaceHolder/pull/31), `feat/android-refresh-port-followup` into `master`.
- **Code assessed:** `03ca784a` (1253 commits ahead of `master`, 0 behind; 3629 files, +207282 / -72280).
- **Focus:** the CYLTabBarController repin and the CYLBadge migration.
- **Language:** English only, as the owner asked.
- **Status of this document:** the gates, weights and thresholds are a **proposal**. The owner can change them.

## 1. Verdict

**Not ready to merge. Score: 55 / 100** (30 at the first assessment on `03ca784a`; 40, 47, 50, then 52 on 2026-11-30, sections 10 and 12; 55 on 2026-12-01, section 14; unchanged in section 15). The proposed threshold is 85 with every hard gate passed.

- Four of the five hard gates are not met: G1, G3 and G5 are pending on the final head, G2 is not met. G4 is met.
- The CYLTabBarController pin is `9cb6a1b3` (section 13). The Android launch crash (M18) is fixed. iOS, Android and HarmonyOS badge pages have captures; the mini program has none (updated 2026-12-01; the older state is in sections 10 and 12).
- This PR **introduces** dependencies that are not on CocoaPods trunk. `master` has none of them today.

## 2. Merge and release are different decisions

| Decision | Gated by | State |
| --- | --- | --- |
| Merge into `master` | Repository rules: green `iOS` workflow and the owner's approval | Neither met |
| Release (tag, `release.yml` runs `pod trunk push`) | Every dependency published on trunk, a new version number | Would fail today |

Why a release would fail:

| Dependency of `Core` | On CocoaPods trunk (checked 2026-11-30 on `cdn.cocoapods.org`) |
| --- | --- |
| `CYLAnimatedItem` | No |
| `CYLBadge` | No |
| `CYLUtils` (needed by `CYLBadge`) | No |
| `CYLDeallocBlockExecutor` `~> 1.4` (needed by `CYLUtils`) | Only up to 1.3.0 |

- `CYLTableViewPlaceHolder.podspec` still says `1.1.0`, which is already on trunk. The CHANGELOG announces a next major version with breaking changes, so the next release should be `2.0.0`.
- `master`'s podspec depends only on third-party animation libraries and its own subspecs. After the merge, an app that tracks `master` by `:git` must also pin four more pods by commit. `master` stays unreleasable until they are published. **Whether this blocks the merge is the owner's decision.**

## 3. Hard gates

Any failed or pending gate means "do not merge", whatever the score is.

| Gate | Requirement | State on `03ca784a` | Result |
| --- | --- | --- | --- |
| G1 | `iOS` workflow green on the final head | Queued on the latest code head; no finished run on `5ef485a5` | Pending |
| G2 | Owner approves the merge | No review, no approval. Since 2026-11-30 `master` requires 19 status checks (not `Android unit tests`, which has a path filter; no review requirement; administrators can bypass) | Not met |
| G3 | `Android` and `iOS 15 runtime` workflows green | Not finished on the final head | Pending |
| G4 | PR is mergeable and is the only open PR | `MERGEABLE` (state `UNSTABLE` while checks run); #31 is the only open PR | Met |
| G5 | Every pin file names one reachable CYLTabBarController commit, and `android.yml` is green on the newest upstream commit (redefined by the owner, 2026-11-30) | All pin files name `5ef485a5`; the Android run of the final head has not finished | Pending. Update 2026-12-01: the iOS, HarmonyOS and Flutter pins name `9cb6a1b3` (owner's decision, section 13) |

## 4. Scoring rubric and current score

Rules: a pending or unverified item scores 0. A local pass counts only where the row says so. A run recorded in the Task-Log with its commit counts as verified, whichever session ran it.

| Area | Max | Now | How the points are earned |
| --- | ---: | ---: | --- |
| A. CI on the final head | 25 | 0 | All jobs of `iOS`, `iOS 15 runtime` and `Android` green. Pending on the final head; on `755f7d7c` three `iOS` jobs never got a runner (section 15) |
| B. CYLBadge repin and migration | 35 | 29 | See the breakdown below |
| C. Packaging | 10 | 5 | Framework build and analyze 3/3 (local, on `5ef485a5`); `pod lib lint` 0/3 (pending on the final head; passed on GitHub on `755f7d7c`, run 46432842808); Carthage 0/2 (pending); clean consumer install following the README 2/2 (new app, simulator build, with `:branch => 'master'` replaced by `:commit` `59e4268d` because the PR is not merged) |
| D. Docs and public API | 10 | 10 | API maps and doc comment check 2/2 (comment check rerun on `45fe45cb`); CHANGELOG 3/3; README integration 3/3 (the consumer install); PR description and migration notes 2/2 |
| E. Accessibility, localization, RTL | 5 | 3 | Accessibility tests 2/2 (local, 4 of 4 on `5ef485a5`); localization check 1/1 (local); RTL badge position 0/2 (pending on the final head; `testBadgeSitsAtTheTopTrailingCornerInRightToLeft` passed in the GitHub `Unit tests` job on `755f7d7c`, 422 of 422; screenshot from the local run) |
| F. Known limits and TODO triage | 10 | 5 | MJRefresh #1610 back to 100: 0/3; no unexplained flaky test: 0/2; Task-Log TODO triage 3/3 and open issue triage 2/2 (the owner accepted section 11 on 2026-11-30) |
| G. Process | 5 | 3 | Only one open PR 2/2; tasks logged 1/1; review 0/2. The PR author is the owner, so GitHub allows no self-approval: the owner decided that an approval comment on the PR, written after CI is green, counts as the review |
| **Total** | **100** | **55** | 0 + 29 + 5 + 10 + 3 + 5 + 3 |

### 4.1 CYLBadge breakdown (area B)

| Item | Max | Now | Evidence |
| --- | ---: | ---: | --- |
| Pins | 5 | 5 | `Cartfile`, iOS example Podfiles, Flutter `pubspec.yaml` files, HarmonyOS modules and mini program copies name `5ef485a5`. Android CI follows the newest commit instead (gap M4) **2026-12-01:** the pin is now `9cb6a1b3` (iOS, HarmonyOS, Flutter, mini program); the Android workflow takes the newest commit, which G5 covers. |
| Lock files | 3 | 0 | The three `Podfile.lock` files name `5ef485a5` and all five examples build locally; step 3 also needs the Demo jobs, which are pending **2026-12-01:** on `755f7d7c` four of the five Demo jobs passed on GitHub; `Examples/Example-objc-02` never got a runner |
| iOS | 7 | 7 | On `5ef485a5`, local: 416 unit tests, 4 accessibility tests and the new right-to-left test, 0 failures; badge pages checked by screenshot in light, dark and right-to-left **2026-12-01:** at `9cb6a1b3` (`6a90432a`, local): 422 unit tests and 4 accessibility tests, 0 failures (section 14). |
| Android | 5 | 5 | `:placeholder` draws with CYLBadge and the `Android` workflow passes, but the merged example **crashes at launch** at `5ef485a5` on an API 37 emulator (gap M18; Task-Log, Windows entry), so no badge page was shown **2026-12-01:** Windows: the crash is fixed, the badge page was captured in light, dark and right to left, and right to left mirroring was fixed (`7c6a77cb`); [sheet](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/android-17-api37-x86_64-emulator-ph-badge-sheet-7c6a77cb-20261201.png). |
| HarmonyOS | 5 | 4 | On `5ef485a5` (Windows): builds, host tests 144/144 with localized "new" / "NEW" wording (`c91ce2e8`), entry 3/3, emulator badge page captured (dot, number, text; sheet below). Open: a visible gap between badge and drawing, not compared with iOS **2026-12-01:** Windows: the badge's center is 2 vp outside the top trailing corner of the icon frame and mirrors in right to left (UI test bounds); the gap is the empty margin of the HarmonyOS bell asset. iOS looks tighter, but its frame was not measured. New: in right to left the capped number reads "+99" (gap M21), so the point stays open. [Sheet](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-6.0.1-api21-mate70pro-emulator-x86_64-ph-badge-anchor-sheet-49f24324-20261201.png) |
| Mini program and other ports | 3 | 2 | Mini program copies at `5ef485a5` and a CYLBadge placeholder badge, `npm test` 98/98 (Task-Log, Windows entry); not run in the developer tools, no right-to-left mirroring. React Native and Flutter: no placeholder badge API found by text search |
| Screenshots | 4 | 3 | iOS sheets (light, right-to-left, dark) and the HarmonyOS sheet (light) below. No Android or mini program badge capture |
| Gap list | 3 | 3 | Gaps M1-M21 (sections 6, 12, 13 and 15). The mini program draws "new" / "NEW" as given, without localized words (Windows review) |
| **Subtotal** | **35** | **29** | |

![iOS placeholder badges drawn by CYLBadge](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/ios-27.2-iphone18pro-badge-sheet-cc93d542-20261130.png)

![iOS placeholder badges in dark appearance](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/ios-27.2-iphone18pro-badge-dark-sheet-8071b36a-20261130.png)

![HarmonyOS placeholder badges](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/harmonyos-6.0.1-api21-mate70pro-emulator-x86_64-badge-sheet-light-03305866-20261130.png)

## 5. Acceptance criteria

| Level | Meaning | Criteria |
| --- | --- | --- |
| 60 (pass) | The repin is usable | CI green on the final head; iOS, Android and HarmonyOS badges drawn by CYLBadge with passing tests; every gap listed |
| 85 (merge recommended) | Safe to merge | All five hard gates met; score at least 85; every row below full marks is a TODO the owner has accepted |
| 100 | Complete | Every row of section 4 at full marks |

**Current level: below 60**, because CI has not finished on the current code.

## 6. Gaps and missing points

Severity: **Blocker** (a gate fails), **Major** (must be fixed or accepted before the merge), **Minor** (may follow the merge).

| ID | Severity | Gap | Evidence | Owner | Suggested fix |
| --- | --- | --- | --- | --- | --- |
| M1 | Blocker | CI not finished on the head | `gh pr checks 31`: 16 code jobs pending | Mac, Windows | Step 1 |
| M2 | Blocker | No owner approval or review | `reviewDecision` empty, 0 reviews | Project owner | Step 14 |
| M3 | Blocker | Mini program copies are stale | `UPSTREAM_COMMIT` says `b0887513`. Re-syncing to the `Cartfile` commit changed 12 files (+801 / -262) and added `cyl_animated_item_contrast.js`. The sync script ignores `--check` and overwrites files (seen during this assessment; the changes were reverted) | Windows | Step 2 |
| M4 | Blocker | iOS and Android CI follow two different pin rules | iOS uses the exact pinned commit (the owner's 2026-11-24 decision, quoted in the `scripts/ci-build-example.sh` comment). Android follows the written rule "newest commit on any branch" (`AGENTS.md`, tag `code`; `android/instructions.md`). So Android CI does not test the pin, and by the written rule `e7bb672e` is already out of date: the newest commit seen is `8753fb3b`, 32 commits later on `feat/firebase-remote-config` | Project owner | Decision 2, then step 4 |
| M5 | Major | The pinned commit is fragile | `e7bb672e` has no tag (`git ls-remote --tags` shows none) and is 2190 commits ahead of upstream `master`; if its branch is removed, the `:commit` pins can break | Project owner, upstream | Step 4. Recommendation: stay on the tested `e7bb672e` and tag it upstream |
| M6 | Major | README integration is out of date | It shows `pod 'CYLTableViewPlaceHolder', '~> 1.1.0'` and mentions only `CYLAnimatedItem` by commit. `Core` also needs `CYLBadge`, `CYLUtils` and `CYLDeallocBlockExecutor` | Mac | Step 5 |
| M7 | Major | Two CHANGELOG bullets disagree | The newer bullet changes `badgeLabel` and says it replaces the older note; the older bullet still says `badgeLabel` is unchanged. Fold them into one | Mac | Step 6 |
| M8 | Major | Stale lock files | Three `Podfile.lock` files name `b0887513` | Mac | Step 3 |
| M9 | Major | No visual proof of the badge | No badge screenshot on any platform; HarmonyOS never ran on an emulator; iOS RTL position not checked | Mac, Windows | Steps 7 to 9 |
| M10 | Major | Dependencies not publishable | Section 2 | Project owner, upstream | Step 15 |
| M11 | Major | Open TODOs not triaged | 26 level-2 headings in `docs/Task-Log.md` contain "(TODO" (some may be finished); open issues #8, #10, #11, #16 | Project owner, Mac | Step 12 |
| M12 | Major | MJRefresh #1610 reopened (95) | Fix `5b0cff32` has a unit test; the CI cause is inferred from the same 44 pt offset, not observed | Mac | Steps 1 and 13 |
| M13 | Major | Possible flaky tests | `testPlaceholderElementAnnouncesBadgeOnce` failed once on `f9bf1bdf` (87 s) and passed locally; the new Rive stop test needs a hold under 6 s on CI runners | Mac, Windows | Step 1 |
| M14 | Minor | A copied module draws its own badge | HarmonyOS `classifymenu` `CYLTagButton.ets` has its own badge code (upstream code). iOS and Android ClassifyMenu were not checked. No use of a tag badge was found by text search in the Android and HarmonyOS examples or `Examples/` | Upstream ClassifyMenu | Step 11 |
| M15 | Minor | Mini program has no placeholder badge | The `badge_new_content` string appears only in locale files | Project owner | Step 10 |
| M16 | Minor | CYLBadge cannot do some old effects | See section 6.1 | Project owner, upstream | Step 11 |
| M17 | Minor | PR title and description | The title says "feat(miniprogram)" for a 1253-commit change; merge strategy not decided | Mac, project owner | Step 14 |

### 6.1 Behaviour changes and CYLBadge limits

| Change | Platform | Note |
| --- | --- | --- |
| `badgeLabel` is optional, read-only, deprecated; not necessarily a `UILabel` | iOS (Android: optional `CYLBadgeView`) | Source-breaking |
| VoiceOver reads CYLBadge's wording, for example "3 new messages" | iOS | Android keeps the library's wording |
| A color set directly on the badge view is replaced at the next value | iOS | Use `CYLPlaceholderBadgeAppearance` |
| "0" shows no badge | iOS, Android, HarmonyOS | |
| Above 99 shows "99+" | Android, HarmonyOS | iOS `placeholderBadgeValue` keeps the digits; `showBadge(with: .number)` shows "99+" |
| One `margin` instead of separate `contentInsets` | Android (no effect), HarmonyOS | |
| No square corners (0 is a capsule) | HarmonyOS | |
| The pop animation has its own timing | HarmonyOS | `animationDuration` only switches it on or off |
| Badge center moved to the icon's top right corner | Android | |

The owner accepted CYLBadge's behaviour on every platform in the Windows session ("accept all", recorded in the Task-Log). In the macOS session the approval was read from the prompt "continue the repin cylbadge TODO"; the hidden "0" and the removal of the old `badgeLabel` type were not asked about one by one.

## 7. Steps to reach merge

Do them in this order. "Points" is what the step can recover; steps that change code restart CI, so batch them and finish with step 1 again.

| # | Step | Owner | Command or action | Done when | Points |
| ---: | --- | --- | --- | --- | --- |
| 1 | Collect CI and diagnose every failure from its log | Mac (iOS), Windows (other) | `gh pr checks 31`; `gh run view <run-id> --log-failed`. Rerun a known flaky job once at most. Never loosen an assertion | All jobs of the three workflows green on the final head | A 25; C `pod lib lint` 3, Carthage 2; F flaky 2 |
| 2 | Re-sync the mini program copies to the pin and give the script a real `--check` | Windows | `CYL_TABBAR_DIR=<checkout> npm run sync-animated-item`, run the package tests, add `--check` that writes nothing | `UPSTREAM_COMMIT` names `e7bb672e`; tests pass | B pins 1 |
| 3 | Regenerate the three example lock files | Mac | `pod install` in each of the three example folders; commit only intended lock and project changes | `git grep b0887513 -- '*.lock'` is empty and the Demo jobs pass | B lock 3 |
| 4 | Decide the pin policy and make it hold in CI | Project owner, then Windows | Recommended: tag `e7bb672e` upstream; make `android.yml` use the `Cartfile` commit; record the exception to "newest commit" in the instructions. Otherwise repin every platform to one newer commit and retest all of them | Android CI log names the same commit as the `Cartfile` | B pins 1; gate G5 |
| 5 | Update the README integration section (both languages) | Mac | List all four `:git` + `:commit` pods and the Carthage notes; remove the `~> 1.1.0` example or mark it as the old release | A new project in a scratch folder installs and builds by following only the README | C install 2; D README 3 |
| 6 | Fix the CHANGELOG and add badge migration notes | Mac | Correct the older "`badgeLabel` is unchanged" bullet without deleting its history; add one table: old API, new API | No two bullets disagree | D CHANGELOG 2 |
| 7 | iOS badge screenshots and example check | Mac | Own simulator; dot, number, text, light and dark; `python3 scripts/screenshot_sheet.py`; `python3 scripts/check_screenshots.py`; shut the simulator down | Sheet in `docs/assets/`, checker passes, examples checked | B iOS 1, screenshots 2 |
| 8 | iOS right-to-left badge test | Mac | Add a unit test: in a right-to-left layout the badge sits at the icon's top trailing corner, which is its top-left corner on screen; add one RTL screenshot | Test passes on CI | E RTL 2 |
| 9 | Android and HarmonyOS emulator runs and screenshots | Windows | Run both examples' badge pages; check how "new" / "NEW" are localized on HarmonyOS; stop the emulators afterwards | Screenshots in `docs/assets/`, checker passes | B Android 1, HarmonyOS 2, screenshots 2 |
| 10 | Decide the mini program badge | Project owner | Either add a placeholder badge based on the copied component, or record "no placeholder badge on the mini program" and remove the unused string | Decision in the Task-Log and parity docs | B other ports 3 (with step 2) |
| 11 | File upstream requests | Mac or Windows, upstream | CYLTagButton to draw tag badges with CYLBadge; CYLBadge options for `contentInsets`, square corners, animation duration. Never edit copied modules here | Issue links in section 6 | B gap list 1 |
| 12 | Triage open TODOs and issues | Mac, project owner | One table: every "(TODO" Task-Log heading and issues #8, #10, #11, #16 marked blocking, after merge, or done | Owner accepts the table | F triage 3 and 2 |
| 13 | Rescore MJRefresh #1610 and the badge task | Mac | After green CI, update `docs/issue-progress.md`, the Example-objc-02 table and the Task-Log | Scores match the evidence | F #1610 3 |
| 14 | Update the PR title and description, request review, get the merge decision | Mac, project owner | Describe scope, breaking changes, the unpublished dependencies, and this document. Merge with a merge commit (recommended, keeps the history of 1253 commits); enable required checks on `master`; when merging, replace GitHub's default message with an English `git cz` subject and the `By @ChenYilong <luohanchenyilong@163.com>` line | Owner approval recorded; gates G1 to G5 met | D PR 2; G review 2; gate G2 |
| 15 | Release plan, after the merge | Project owner, upstream | Publish in this order: CYLDeallocBlockExecutor 1.4, CYLUtils, CYLBadge, CYLAnimatedItem; then set `s.version` to `2.0.0`, run `scripts/pod-lint.sh lib`, tag | A clean `pod install` works from trunk without `:git` pins | Release only |

After steps 1 to 14 are done as described, every row of section 4 is at full marks. That is a plan, not a result: each score is updated only from evidence.

## 8. Decisions the owner has to make

1. May `master` depend on pods that are not on trunk (section 2)?
2. Keep `e7bb672e` and tag it, or repin to a newer commit (step 4)?
3. Does the mini program need a placeholder badge (step 10)?
4. Confirm the two behaviour changes not asked about one by one (section 6.1).
5. Merge commit or squash (step 14)?

## 9. What this assessment did not verify

- No CI result for the code jobs of `03ca784a`.
- Android and HarmonyOS test results come from the Windows session's Task-Log entries; they were not rerun here.
- The upstream CYLTabBarController and ClassifyMenu sources were not reviewed.
- Findings made by text search ("no badge found") can miss badges that use other names.
- No clean consumer install was tried.
- The PR's 3629 changed files were not code-reviewed; this assessment covers merge readiness and the CYLBadge repin.

## 10. Re-score of 2026-11-30 (macOS and Windows work)

Sections 3, 4 and 4.1 show the new state. Sections 6, 7 and 9 keep the first assessment on `03ca784a`; this table says what changed.

| Item | State now |
| --- | --- |
| Pin policy (decision 2) | The owner chose "repin to the newest commit": `5ef485a5`. Upstream has since moved to `afcc3f69`; the pins stay on the tested `5ef485a5`. `e7bb672e` statements in sections 6 and 7 are history |
| Unpublished pods on `master` (decision 1) | Accepted: merge first, publish later |
| Mini program badge (decision 3) | Added in this PR |
| Behaviour changes (decision 4) | Accepted: "0" hides the badge; `badgeLabel` changes type |
| Merge method (decision 5) | Merge commit. The merge itself is still not approved |
| Gaps closed | M3, M6, M7, M8, M15, M17 (title and description; the review is still open) |
| Gaps partly closed | M9 (iOS light and right-to-left only), M13 (longer `pod install` retry delays; the flaky tests are not explained) |
| Gaps open | M1, M2, M5, M10, M12, M14, M16 |
| Owner decisions, second round | G5 redefined (closes M4); the owner's approval comment counts as the review; section 11 accepted (closes M11); the example's preview background changed from `.white` to `.systemBackground` for the dark captures |
| CI evidence | On `03ca784a` before it was superseded: the iOS jobs pod lib lint, Carthage, Framework build and analyze, iOS 15 deployment build, Animation static PAG and one demo passed; Unit tests failed in `pod install` (four anonymous clones refused; no test ran). That code is older, so it scores nothing here |
| Screenshot checker | `scripts/check_screenshots.py` passes on `03305866` plus this change (the Windows session fixed the 7 older HarmonyOS images in `923a85dc`) |
| New scope | The `resources` rule and port image copies joined the PR (Windows session, owner's request there); they add code that CI has to verify |

Not reachable by an agent session: owner approval and review (G2, G 2/2), upstream tags, issues and releases.

## 11. Triage of open TODOs and issues (accepted by the owner on 2026-11-30)

Classified **from the title only**; the entry bodies were not reviewed. 36 level-2 headings of [Task-Log.md](Task-Log.md) contained "TODO" on `45fe45cb`; one of them is marked DONE in its title, and two more only quote the word. An entry added later (the same launch screen in every example) is not part of the accepted table.

| Group (heading dates and topics) | Proposal |
| --- | --- |
| CI watch and CI failure entries (11-26, 11-28 to 11-30), including the `f9bf1bdf` Accessibility failure | Blocking until the final head is green (gates G1, G3), then done |
| CYLBadge and repin entries (11-29, 11-30), the Windows share, the `resources` rule | Blocking until rows B and E of section 4 are settled |
| Rive END animation decisions (11-25), example tag lists (11-25), tab bar dark mode (11-27), React Native second-floor race (11-27), Android compile clash on an old commit (11-27), earlier mini program sync (11-27) | After merge |
| Hand-over document and PR merge entries (11-26, 11-27), API score review (11-27), `CYL` prefix naming, document TODO collection, iOS defect TODOs (11-29), reply greeting and reading scope rules (11-29) | After merge |
| Open issues #8, #10, #11, #16 | After merge: all concern the Objective-C placeholder usage; none was reproduced here |

## 12. Re-score of 2026-11-30, second pass (macOS, head after `5bfa1d62`)

| Item | State now |
| --- | --- |
| M18 (new, Blocker) | The Android merged example crashes at launch at `5ef485a5`: `PatternSyntaxException` in upstream `CYLRemoteConfigReader` (Windows). `android.yml` (unit tests and assemble) does not catch it. The fix is two lines upstream, verified locally by Windows, not pushed: it waits for a merge into CYLTabBarController's PR branch that may also change iOS and HarmonyOS sources |
| M19 (new, Major) | No `iOS` run has finished on any recent head: runs of superseded commits queued ahead of the newest one. Cancel superseded runs after each push, and push in batches |
| Final head | **Not final until the repin.** The repin changes pins, so the iOS local runs (unit, accessibility, five example builds, consumer install) and all CI must be repeated on it |
| G3 evidence so far | `Android` and `iOS 15 runtime` passed on `83b50ea3` (not the final head) |
| M13 (flaky tests) | `testFullScreenRowsStartLoadingWhenReleasedPastTheBackFooterOnEveryScreenSize` failed once on `77cef51b` (iOS 15, run 46333040218, 22.6 s; passed in about 3 s in two later runs). Cause from the log: only "the block ran" failed, so the footer was refreshing but its animation had not completed within the fixed 0.5 s. The test now waits for the block (limit 10 s) and still requires exactly one run; the class passed 5/5 on iOS 27.2, and the `iOS 15 runtime` run of `2389a316` passed with this test in 4.7 s (run 46346104489). `testPlaceholderElementAnnouncesBadgeOnce` stays unexplained, so F "no unexplained flaky test" stays 0. The Rive stop test is a timing risk not yet seen on a CI runner (its one recorded failure, local, was a wrong fixture name, fixed) |
| Scenarios example, cut-off band | Fixed (`c52eed54`), an example-only bug: the example raised its list 40 pt above the tab bar, although the bottom safe area already includes the bar (83 pt, measured). The cut needs no library change and no repin. **Correction:** the plus button bulges 30 pt above the safe area (element y 761, bar y 791), which the removed 40 pt had also cleared. At the end of Scenarios and Animations the last row's tap frame ends at y 769 and overlaps the button's frame by 8 pt, although no tag is visibly covered. Whether pages' safe area should include the bulge was asked of the CYLTabBarController session; it is not changing this now (it would change behaviour for every app) and will ask its owner, so no SHA is awaited. The `c52eed54` message does not mention the bulge. [Sheet](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/ios-27.2-iphone18pro-sim-ph-fullscreen-sheet-c52eed54-20261130.png) |
| Line icon color | `f35eddce`, a second core behaviour change in this PR (CHANGELOG): built-in line icons take the app's icon color, else their animation stays gray. iOS only, 421/421 unit tests. [Sheet](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/ios-27.2-iphone18pro-sim-ph-lineicon-sheet-f35eddce-20261130.png) |
| Plus button safe area | Closed: the CYLTabBarController session reports that its owner said to ignore it |
| Cactus color | The one-color asset fix is in (`fa4664a8`). The owner chose label color (black in light, white in dark): `3c196dd9`, iOS only, 418/418 unit tests. A behaviour change for every untinted placeholder icon, in the CHANGELOG. [Sheet](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/ios-27.2-iphone18pro-sim-ph-iconlabel-sheet-3c196dd9-20261130.png) |
| Repin scope | The owner chose a commit with only the Android crash fix on top of `5ef485a5`, not the 478-file merge under `8ef055f0` |
| Repin verified on iOS | `9f3e8b0d` (pin `b3ac9633`): 421 / 421 unit and 4 / 4 accessibility tests, five demo builds, locks unchanged, installed iOS pod sources identical to `5ef485a5`. CI on `9f3e8b0d` finished later: iOS, iOS 15 runtime and Android all concluded success. Later commits are newer than that run, so the score stays 52 until CI is green on the final head |

What blocks the merge, in order: (1) the repin with the Android fix (Windows, waiting upstream), (2) the retest and green CI on that final head (A 25, lock files 3, `pod lib lint` 3, Carthage 2, RTL 2, flaky 2, then #1610 3), (3) Android and mini program badge captures, (4) the owner's approval comment.

Update later on 2026-11-30:

- M18 closed: the pin is `b3ac9633`; the Windows Task-Log records the Android example of `10675e71` on an API 37 emulator without a crash (not rerun by the macOS session).
- M13 (flaky tests) has a second case: `testCollectionWithContentInsetsMovesSmoothlyIntoAndOutOfRefreshing` failed on `f20de6e3` (iOS 15, passed on the second attempt) and on `3a05c17d` (iOS unit tests).

What blocks the merge after this update (it replaces the list above): (1) green CI on the final head, starting with that refresh test (A 25, lock files 3, `pod lib lint` 3, Carthage 2, RTL 2, flaky 2, then #1610 3), (2) Android and mini program badge captures, (3) the owner's approval comment.

## 13. Update of 2026-12-01 (macOS: one pin, Reduce Motion, refresh test)

| Item | State now |
| --- | --- |
| G5 one pin | The owner chose one commit for every platform: `9cb6a1b3`. iOS (`Cartfile`, Podfiles, locks) moved here; HarmonyOS and Flutter already name it; the mini program follows the `Cartfile` (Windows, after this push). It is not the newest upstream commit (`b611aaf2` on 2026-11-30): that is the owner's choice, and `android.yml` still checks the newest one, as G5 asks |
| M13, refresh test | Cause shown: the header moves a collection view with a background view frame by frame. A 0.6 s main thread stall injected early in the move made the unchanged test fail (offset -107.3 instead of -74 after 3 samples); the next frame then ended the move at -74. The test now also waits for the target (limit 10 s), assertions unchanged, and passes with the same stall, then 25 of 25 without it. `testPlaceholderElementAnnouncesBadgeOnce` stays unexplained (passed locally, 129 s) |
| M20 (new, Major) | `Accessibility` on CI hit the 45 minute job limit on `3a05c17d` and `947f4626` (runs 46373511324, 46384966378): the host app timed out at launch and the next launch hung. The same job passed in 12 minutes on `9f3e8b0d`; locally 4 of 4 pass at `9cb6a1b3`. Cause on the runner not known |
| Success icon, Reduce Motion | Fixed in the core (iOS), CHANGELOG, a regression test that forces no layout. [Sheet](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/ios-27.2-iphone18pro-sim-rm-sheet-e70d64c7-20261201.png). iOS 15 to 25 not run on screen |
| Local iOS runs at `9cb6a1b3` | 422 of 422 unit tests (before the later test-only change, whose one test was rerun and passes), 5 of 5 animation tests with static and with dynamic linkage (PAG), 4 of 4 accessibility tests, 25 of 25 refresh repeats, `pod install` in the four examples with a Podfile |
| Score | Unchanged (52) until CI is green on the final head |
| What blocks the merge | (1) green CI on the final head (including M13 and M20), (2) Android and mini program badge captures, (3) the owner's approval comment, asked for once CI is green |

## 14. CI results of the final head `49f24324` (2026-12-01, local first)

Rule: tag `ci`, "CI results: local first, GitHub CI last" (owner, 2026-12-01). The iOS jobs ran on this Mac (macOS 27, Xcode 27.2, iPhone 18 Pro simulator iOS 27.2, APFS worktree) at `6a90432a`; `6a90432a..49f24324` changes only `android/` and `docs/`, so no iOS file differs for the build and test jobs (the docs and localization jobs also read the Android core, so they ran again on the newest commit). CI itself runs on macOS 26.

| CI job | Local command | Result | Commit | Who |
| --- | --- | --- | --- | --- |
| Localization files | the three `check_*.py` scripts of the job | Pass | `6ae91c44` | macOS |
| shellcheck | `shellcheck scripts/*.sh` | Pass | `6a90432a` | macOS |
| Docs navigation | the five checks of the job | Pass at `6a90432a`; **failed on GitHub at `49f24324`**: the Android right to left fix changed a doc comment, so `iOS-API-Map.md` and `iOS-Android-Parity.md` were stale. Regenerated (2 lines); all five checks pass | `6ae91c44` | macOS |
| pod lib lint | `scripts/pod-lint.sh lib` | Pass on the second run (819 s). The first ended with exit 137 (killed, cause not known) after 262 s | `6a90432a` | macOS |
| Carthage | `scripts/pod-lint.sh xcframework` and the job's two zip checks | Pass | `6a90432a` | macOS |
| Demo (5 jobs) | `scripts/ci-build-example.sh <demo>` | 5 of 5 build and write screenshots; the UI tests of `Example-objc-02` and `Example-SwiftUI` pass; tracked lock files unchanged | `6a90432a` | macOS |
| Unit tests | `scripts/unit-tests.sh` | 422 of 422 | `6a90432a` | macOS |
| Accessibility | `scripts/accessibility-tests.sh` | 4 of 4 | `6a90432a` | macOS |
| Animation (static PAG, dynamic PAG, static PAGEnterprise) | `scripts/animation-tests.sh` | 14 of 14 in each | `6a90432a` | macOS |
| Framework build and analyze | `scripts/framework-build.sh` | Pass | `6a90432a` | macOS |
| iOS 15 deployment build | `scripts/ios15-build.sh` | Pass | `6a90432a` | macOS |
| iOS 15 runtime | not possible here: the iOS 15.0 simulator runtime does not run on hosts after macOS 14.99 | GitHub: success (run 46418962756) | `49f24324` | GitHub |
| Android | `android.yml` steps, with the pinned CYLTabBarController `9cb6a1b3` (the workflow takes the newest commit) and Android Studio's JDK (not Temurin 17) | Pass: 81 + 82 + 14 and React Native 34 tests. GitHub: success (run 46418962584) | `49f24324` | Windows, GitHub |
| Other platforms (not CI jobs) | Flutter, mini program, HarmonyOS host tests and emulator build, Python checks | Pass (Flutter 209 + 18, mini program 103, HarmonyOS 145 + 3; HarmonyOS UI tests not rerun) | `49f24324` | Windows |
| Example screenshots | none: the job only publishes the demos' screenshots on the pull request | Not run locally | | GitHub |

`testPlaceholderElementAnnouncesBadgeOnce` (M13) passed here in 12 s; the 129 s of the earlier local run did not repeat, and its cause and that of the CI launch timeout (M20) are still not known.

Score: 55 (was 52). B pins 4 to 5 (the iOS, HarmonyOS, Flutter and mini program pins name `9cb6a1b3`; G5 already covers the Android workflow). B Android 3 to 5 (Windows: the crash is fixed, the badge page was captured in light, dark and right to left, [sheet](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/android-17-api37-x86_64-emulator-ph-badge-sheet-7c6a77cb-20261201.png); right to left mirroring fixed in `7c6a77cb`). Rows A, C and E stay as they were: section 4 counts a local pass only where a row says so, and the new `ci` rule is about how to get results, not about this rubric. Open: the GitHub `iOS` run of the final head (the merge gate), mini program badge capture (WeChat DevTools `APPID_ERROR`, the owner checks the AppID), lock files row, MJRefresh #1610 rescore, the unexplained flaky test, the owner's approval comment.

## 15. Update of 2026-12-01: GitHub runs of `755f7d7c`

Runs [46432842808](https://github.com/ChenYilong/CYLTableViewPlaceHolder/actions/runs/46432842808) (`iOS`), 46432842978 (`iOS 15 runtime`) and 46432842938 (`Android`).

| Item | State |
| --- | --- |
| `Android`, `iOS 15 runtime` | Passed (`iOS 15 runtime` on the second attempt) |
| `iOS` | 16 of 19 jobs passed, among them `pod lib lint`, `Unit tests` (422 of 422), `Accessibility` (second attempt), the three animation jobs, `iOS 15 deployment build` and four of the five Demo jobs. The run concluded `failure` |
| Not run on GitHub | `Carthage`, `Framework build and analyze`, `Demo Examples/Example-objc-02`: cancelled in both attempts with "The job was not acquired by Runner of type hosted even after multiple attempts". They passed locally at `6a90432a` (section 14); outside the documents, `6a90432a..755f7d7c` changes only two Android Kotlin files. `Example screenshots` passed without an `Example-objc-02` artifact |
| M19, more evidence | Three runs of superseded heads were still queued ahead of the newest one after about four hours and were cancelled. In the first attempt five macOS jobs waited about two hours and were dropped; in the second, three were dropped after 45 to 55 minutes (macOS arm64 capacity, per the job annotations) |
| M13 | `testPlaceholderElementAnnouncesBadgeOnce` passed on GitHub in this run, which does not explain the earlier failure. The test now also checks that the tap reached the button (no assertion removed; 4 of 4 locally). Row F stays 0 |
| M21 (new, Minor) | HarmonyOS, right to left: the capped number reads "+99" (iOS and Android: "99+"). It is built and drawn in `cylbadge/src/main/ets/CYLBadge.ets`, copied from CYLTabBarController and not edited here; the text direction cause is inferred. Also seen in right to left: the Liquid Glass tab bar's selection pill stays under the leftmost tab (`cyltabbar`, cause not examined). Windows observations |

Score: 55, unchanged. Sections 12 and 13 count `pod lib lint` (3) and the right-to-left badge test (2) only with green CI on the final head, and `755f7d7c` is no longer the final head; its passes are earlier evidence. The score becomes 60 when `pod lib lint` and `Unit tests` pass on the final head. The run of the final head also decides A (25), Carthage (2), lock files (3) and MJRefresh #1610 (3).

**Where the final result is recorded:** any new commit restarts every `iOS` job, so the run IDs and the score after the final run go in the description of PR #31 (editing it starts no workflow), not in another commit.
