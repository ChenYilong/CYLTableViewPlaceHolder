# PR #31 merge readiness: can it go into `master`?

- **Assessed:** 2026-11-30, macOS session, with an advisor review of the method and findings.
- **Pull request:** [#31](https://github.com/ChenYilong/CYLTableViewPlaceHolder/pull/31), `feat/android-refresh-port-followup` into `master`.
- **Code assessed:** `03ca784a` (1253 commits ahead of `master`, 0 behind; 3629 files, +207282 / -72280).
- **Focus:** the CYLTabBarController repin and the CYLBadge migration.
- **Language:** English only, as the owner asked.
- **Status of this document:** the gates, weights and thresholds are a **proposal**. The owner can change them.

## 1. Verdict

**Not ready to merge. Score: 30 / 100.** The proposed threshold is 85 with every hard gate passed.

- Four of the five hard gates are not met: G1 and G3 are pending, G2 and G5 are not met.
- The CYLBadge repin is **not complete**: the mini program copy is still at the old commit, three lock files are stale, and no platform has a badge screenshot.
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
| G1 | `iOS` workflow green on the final head | Run `46320988152` queued; only Changes, Docs navigation, Localization files and shellcheck have passed | Pending |
| G2 | Owner approves the merge | No review, no approval. `master` has no branch protection, so nothing enforces this gate | Not met |
| G3 | `Android` and `iOS 15 runtime` workflows green | Android running (`46320988053`), iOS 15 runtime queued (`46320987966`) | Pending |
| G4 | PR is mergeable and is the only open PR | `MERGEABLE` (state `UNSTABLE` while checks run); #31 is the only open PR | Met |
| G5 | Every platform builds and is tested against one reachable CYLTabBarController commit | Mini program copy is at `b0887513`; the iOS and Android CI follow different pin rules; `e7bb672e` has no tag | Not met |

## 4. Scoring rubric and current score

Rules: a pending or unverified item scores 0. A local pass counts only where the row says so. A run recorded in the Task-Log with its commit counts as verified, whichever session ran it.

| Area | Max | Now | How the points are earned |
| --- | ---: | ---: | --- |
| A. CI on the final head | 25 | 0 | All jobs of `iOS`, `iOS 15 runtime` and `Android` green. All code jobs are pending |
| B. CYLBadge repin and migration | 35 | 18 | See the breakdown below |
| C. Packaging | 10 | 3 | Framework build and analyze 3/3 (local, `ab5fd16e`); `pod lib lint` 0/3 (pending); Carthage 0/2 (pending); clean consumer install following the README 0/2 |
| D. Docs and public API | 10 | 3 | API maps and doc comment check 2/2; CHANGELOG 1/3 (two bullets disagree); README integration 0/3; PR description and migration notes 0/2 |
| E. Accessibility, localization, RTL | 5 | 3 | Accessibility tests 2/2 (local, 4 of 4 on `ab5fd16e`); localization job 1/1; RTL badge position 0/2 |
| F. Known limits and TODO triage | 10 | 0 | MJRefresh #1610 back to 100: 0/3; no unexplained flaky test: 0/2; Task-Log TODO triage: 0/3; open issue triage: 0/2 |
| G. Process | 5 | 3 | Only one open PR 2/2; tasks logged 1/1; review 0/2 |
| **Total** | **100** | **30** | 0 + 18 + 3 + 3 + 3 + 0 + 3 |

### 4.1 CYLBadge breakdown (area B)

| Item | Max | Now | Evidence |
| --- | ---: | ---: | --- |
| Pins | 5 | 3 | `Cartfile`, the four example Podfiles, the Flutter `pubspec.yaml` files and the HarmonyOS modules name `e7bb672e`; the Flutter and React Native iOS Podfiles read the `Cartfile`. The mini program differs (gap M3); Android CI follows another rule (gap M4) |
| Lock files | 3 | 0 | `Examples/Example-SwiftUI`, `Example-objc-01` and `Example-objc-02` `Podfile.lock` still name `b0887513` |
| iOS | 7 | 6 | Badge drawn only through CYLBadge; `badgeLabel` forwards to CYLBadge's view. Local: 416 unit tests (`03ca784a`), 4 accessibility tests (`ab5fd16e`), 0 failures. Example apps not checked by eye |
| Android | 5 | 4 | `:placeholder` draws with CYLBadge; 76 unit tests, 0 failures, against `e7bb672e` on Windows (`c8de9632`, from the Task-Log). Example app and emulator not run there |
| HarmonyOS | 5 | 3 | `CYLPlaceholderView.ets` draws with `CYLBadgeView`; host tests 143/143 and 3/3 on Windows (from the Task-Log). No emulator run |
| Mini program and other ports | 3 | 0 | Mini program copy not at the pin; no badge rendering found in its placeholder by text search. React Native and Flutter: no placeholder badge API found by text search |
| Screenshots | 4 | 0 | No badge screenshot under `docs/assets/` |
| Gap list | 3 | 2 | Listed in section 5; HarmonyOS localization of "new" / "NEW" and the mini program files were not reviewed |
| **Subtotal** | **35** | **18** | |

## 5. Acceptance criteria

| Level | Meaning | Criteria |
| --- | --- | --- |
| 60 (pass) | The repin is usable | CI green on the final head; iOS, Android and HarmonyOS badges drawn by CYLBadge with passing tests; every gap listed |
| 85 (merge recommended) | Safe to merge | All five hard gates met; score at least 85; every row below full marks is a TODO the owner has accepted |
| 100 | Complete | Every row of section 4 at full marks |

**Current level: below 60**, because CI is not green on the assessed code.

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
| 14 | Update the PR title and description, request review, get the merge decision | Mac, project owner | Describe scope, breaking changes, the unpublished dependencies, and this document. Merge with a merge commit (recommended, keeps the history of 1253 commits); enable required checks on `master` | Owner approval recorded; gates G1 to G5 met | D PR 2; G review 2; gate G2 |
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
