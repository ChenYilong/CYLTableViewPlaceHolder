# CYLTableViewPlaceHolder for Swift Package Manager (source mirror)

This repository is a **source mirror** of [ChenYilong/CYLTableViewPlaceHolder](https://github.com/ChenYilong/CYLTableViewPlaceHolder),
made for Swift Package Manager (SwiftPM). It holds `Package.swift`, the library in `CYLTableViewPlaceHolder/`, its `Tests/`, `Package.resolved`, the `LICENSE` and the agent skills (`.agents/skills/`, `.claude-plugin/`),
so adding it to a project downloads about one megabyte, not the 1.1 GB of the whole repository (its pull request refs and screenshots history stay behind). Do not edit it: every file is replaced when the mirror is
synced (`scripts/sync-spm-mirror.sh` in the source repository). Issues and pull requests belong to the source repository.

This copy: branch `@BRANCH@`, source commit `@SHA@`.

```swift
dependencies: [
    .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git", revision: "<a tag or commit of this mirror>"),
],
targets: [
    .target(name: "YourApp", dependencies: [
        .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder-Swift"),
    ]),
]
```

Use `revision:` (a tag name works), not `from:`: this package depends on the CYLTabBarController-Swift mirror by revision, and SwiftPM
refuses a version-resolved package with revision-based dependencies. iOS 15 or later; Swift tools 6.1 (Xcode 16.3) or later.

## Integrate with the agent skills

The skills in `.agents/skills/` of this tag tell your coding agent how to integrate CYLTableViewPlaceHolder and keep to its rules. Use the same tag for the library and the skills.

1. **Install the skills (Claude Code):**

   ```sh
   claude plugin marketplace add ChenYilong/CYLTableViewPlaceHolder-Swift#<a tag of this mirror>
   claude plugin install cyltableviewplaceholder-skills@cyltableviewplaceholder
   ```

   Restart the session. Other agents: copy `.agents/skills/` from the same tag into your project.
2. **Add the package** with the Swift snippet above (`revision:` set to the same tag), and set the app's deployment target to iOS 15 or later.
3. **Ask the agent**, naming the skill (Claude Code shows them as `/cyltableviewplaceholder-skills:<skill>`):

   | Task | Skill | Example request |
   | --- | --- | --- |
   | Find the API for a placeholder or refresh feature | `cyl-api-map` | "Use cyl-api-map: which API shows an empty-state placeholder on my table view?" |
   | Check project settings, deployment target, schemes, CocoaPods | `cyl-xcode-compat` | "Use cyl-xcode-compat to check my project can take this package." |
   | Make the placeholder views accessible | `ios-accessibility`, `accessibility-audit` | "Audit the placeholder screens with accessibility-audit." |
   | Localize the placeholder texts | `ios-localization` | "Use ios-localization to localize the placeholder titles." |
4. **Update:** when you move to a new tag of the library, move the skills with it: `claude plugin marketplace update cyltableviewplaceholder`, then `claude plugin update cyltableviewplaceholder-skills@cyltableviewplaceholder`.

The skills are guidance for an agent, written from reading the source (`docs/learn-codebase/` in the source repository); check what an agent does against the headers and the source repository's README.
