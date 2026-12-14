---
name: cyl-scripts
description: Use before running, writing, editing, keeping or deleting any script in this repository. Read docs/instructions/scripts.md in full first, find an existing script in the catalog before creating one, save every script in the root scripts/ folder, and after the task decide keep or delete and document when, how and with which arguments a kept script is used.
---

# Scripts

Rule: `instructions.md`, "Tag: Scripts" (full text and the catalog of every script in `docs/instructions/scripts.md`).

## Steps

1. **Read `docs/instructions/scripts.md` in full** before any script operation (running, editing, writing, deleting).
2. **Look before you write:** search the catalog and `ls scripts/`; reuse or extend an existing script.
3. **Save every script in `scripts/`** (root of the repository), with a `Usage:` comment line (shell) or a docstring
   (Python). Run shell scripts with `bash`, Python with `python3`.
4. **Run it and record the result** in the task's `docs/Task-Log.md` entry.
5. **Decide keep or delete.** One-off: delete before the commit. Reusable (CI, tests, checks, releases): keep, and add
   a catalog row in `docs/instructions/scripts.md` with the scenario ("use when"), how to run it, the arguments, how
   to change it and what it prints; mention it in `scripts/instructions.md`.
6. A workflow and a local dry run call the same script (tag `ci`); workflow edits go in their own branch and pull
   request.
