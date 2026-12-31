# learn-codebase files: what they are and where they are

The learn-codebase files are the repository's codebase memory: the notes written by claude-mem's `learn-codebase`
command, which reads every source file in full, and the guide for running it and for removing private information
before the notes are committed.

On 2026-12-28 they moved from this folder to [`docs/instructions/learn-codebase/`](../instructions/learn-codebase/):

| What | Where it is now |
|:---|:---|
| The guide (read it in full before running `learn-codebase`) | [../instructions/learn-codebase/README.md](../instructions/learn-codebase/README.md) |
| The notes, one stable set updated in place, with `report.md` and `CHANGES.md` | [../instructions/learn-codebase/notes/](../instructions/learn-codebase/notes/) |

Do not add notes to this folder. If your claude-mem settings watch `<repo>/docs/learn-codebase`
(`CLAUDE_MEM_MEMORY_WATCH_ROOTS` in `~/.claude-mem/settings.json`), change that path to
`<repo>/docs/instructions/learn-codebase`.
