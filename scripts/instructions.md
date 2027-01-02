# Folder instructions

## Tag: CI/CD scenario (`ci`)

This folder contains project build and verification configuration. It inherits
the repository and vault root instructions. `update-docs-navigation.py` regenerates (or, with
`--check`, verifies) the navigation and binding tables of the bilingual README and docs; see "Bilingual
documentation" in the root `instructions.md`. `resolve-cyltabbarcontroller-commit.sh` finds the newest
CYLTabBarController commit on any branch (and with `--write` puts it into Podfiles); see "Depending on
CYLTabBarController" in the root `instructions.md`.

`check_package_licenses.py` checks that every package published to an external registry (CocoaPods, Carthage, Maven,
ohpm, npm) carries the root `LICENSE` in its resource folder, that the third-party licenses it must ship are there, and
that the manifests declare MIT; see "License in every published package" in the root `instructions.md`.
`check_resources.py` checks that every port's core images are byte-identical to the iOS core bundle (`--sync` copies
them); see "Resource files" in the root `instructions.md`.
`cyltabbarcontroller-checkout.sh` / `cyltabbarcontroller-xcframework.sh` check out and build the CYLTabBarController
dependency the Cartfile pins.

## Tag: Scripts (`scripts`)

Every script of this project is saved in this folder. Read `docs/instructions/scripts.md` in full before running,
writing, editing or deleting one: it holds the catalog (what each script is for, when to use it, its arguments, how to
change it) and the keep-or-delete rule. Skill: `cyl-scripts`.
`conflict-gate.sh <base branch>` is the CI merge conflict gate; `test-conflict-gate.sh` tests it.
`test-ci-publish-screenshots.sh` tests `ci-publish-screenshots.sh`; `test-pod-lint-fallback.sh` tests the copy step of `pod-lint.sh xcframework`. Both run in the `shellcheck` job of `ios.yml`, with stubs for `gh` and Carthage.
`codegraph-rebuild.sh [repo root]` rebuilds the CodeGraph indexes of the root and each platform folder.

`check-lint.sh` runs every language's linters (helpers `lint-tool.sh`, `lint_gate.py`); rules and profiles are in
`lint/README.md`.
