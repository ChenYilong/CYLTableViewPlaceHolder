#!/bin/bash
# Decides whether a push changed only documents, so that CI needs no new run (owner, 2026-12-02).
#   scripts/ci-docs-only.sh <before commit> <head commit>
# Prints `docs_only=true` when every file changed between the two commits is a document, otherwise `docs_only=false`.
# A document is: any Markdown file, anything under docs/, LICENSE, the README images in the top-level assets/ folder, and the
# Obsidian index files (*.base). Workflows, scripts, sources, resources, build files and lock files are code.
# A missing, all-zero or unknown <before> (first push, force push, manual run) means `false`: CI runs.
set -euo pipefail
BEFORE="${1:-}"
HEAD_SHA="${2:-HEAD}"
if [ -z "$BEFORE" ] || [ "$BEFORE" = "0000000000000000000000000000000000000000" ] || ! git cat-file -e "$BEFORE^{commit}" 2> /dev/null; then
  echo "docs_only=false"
  exit 0
fi
# --no-renames: a rename lists both paths, so moving code into docs/ or renaming it to .md still counts as code.
CHANGED="$(git diff --no-renames --name-only "$BEFORE" "$HEAD_SHA")"
CODE="$(printf '%s\n' "$CHANGED" | grep -v -E '(\.md$|\.base$|^docs/|^assets/|^LICENSE$|^$)' || true)"
if [ -z "$CODE" ] && [ -n "$CHANGED" ]; then
  echo "docs_only=true"
else
  echo "docs_only=false"
fi
