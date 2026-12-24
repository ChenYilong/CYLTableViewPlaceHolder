---
name: cyl-release
description: Use before any release, version bump, release tag or registry publish (iOS tag, Android, HarmonyOS, Mini Program, Flutter, React Native): the version must be at least CYLTabBarController master's s.version; run scripts/check-min-version.sh first. Read docs/instructions/ci.md in full before any CI/CD operation.
---

# Release version floor

Rule (owner, 2026-12-16), tag `ci`; full text: `docs/instructions/ci.md`, "Release version floor: never below CYLTabBarController master". Read that file in full first.

1. **Read the floor:** `s.version` on line 3 of https://github.com/ChenYilong/CYLTabBarController/blob/master/CYLTabBarController.podspec. Never copy it into a file; the script reads it live.
2. **Check the version you plan to release**, on every platform you touch: `scripts/check-min-version.sh <version> "<platform>"`. Exit 0 = allowed; exit 1 = lower or floor unreadable (the release is refused); exit 2 = not an `x.y[.z]` number.
3. **A lower version is raised, not waved through.** Raising a registry version is the owner's decision; ask before bumping a package, and never publish below the floor.
4. **Release tags only through `scripts/release-tag.sh <x.y.z>`**, which runs the check first; `release.yml` (job `version-gate`) and `scripts/publish-platforms.sh` run it again. Before it, follow `docs/Publishing-Platforms.md`, "Release order", row 2 (Android first: both Android POMs return 200, nothing merged to master meanwhile, then the tag `rn-<version>`, the one tag pushed by hand).
5. **After changing the script, run** `bash scripts/test-check-min-version.sh` and `shellcheck scripts/*.sh`.
