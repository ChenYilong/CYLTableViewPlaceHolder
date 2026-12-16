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

## Agent skills (Claude Code)

```sh
claude plugin marketplace add ChenYilong/CYLTableViewPlaceHolder-Swift#<a tag of this mirror>
claude plugin install cyltableviewplaceholder-skills@cyltableviewplaceholder
```

The skills (API map, Xcode compatibility, accessibility, localization) match the tag you pin. Other agents can copy `.agents/skills/` from the same tag.
