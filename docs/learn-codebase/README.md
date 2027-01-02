# learn-codebase 文件：是什么、在哪里 / learn-codebase files: what they are and where they are

| 中文 | English |
|:---|:---|
| learn-codebase 文件是本仓库的代码库记忆：claude-mem 的 `learn-codebase` 命令完整读取每个源文件后写下的笔记，以及运行该命令、在提交笔记前去除隐私信息的指南。 | The learn-codebase files are the repository's codebase memory: the notes written by claude-mem's `learn-codebase` command, which reads every source file in full, and the guide for running it and for removing private information before the notes are committed. |
| 2026-12-28，它们从本文件夹移到了 [`docs/instructions/learn-codebase/`](../instructions/learn-codebase/)： | On 2026-12-28 they moved from this folder to [`docs/instructions/learn-codebase/`](../instructions/learn-codebase/): |

| 内容 / What | 现在的位置 / Where it is now |
|:---|:---|
| 指南（运行 `learn-codebase` 前请完整阅读） / The guide (read it in full before running `learn-codebase`) | [../instructions/learn-codebase/README.md](../instructions/learn-codebase/README.md) |
| 笔记：一套固定文件，原地更新，含 `report.md` 和 `CHANGES.md` / The notes, one stable set updated in place, with `report.md` and `CHANGES.md` | [../instructions/learn-codebase/notes/](../instructions/learn-codebase/notes/) |

| 中文 | English |
|:---|:---|
| 不要向本文件夹添加笔记。如果你的 claude-mem 设置监听 `<repo>/docs/learn-codebase`（`~/.claude-mem/settings.json` 中的 `CLAUDE_MEM_MEMORY_WATCH_ROOTS`），请把该路径改为 `<repo>/docs/instructions/learn-codebase`。 | Do not add notes to this folder. If your claude-mem settings watch `<repo>/docs/learn-codebase` (`CLAUDE_MEM_MEMORY_WATCH_ROOTS` in `~/.claude-mem/settings.json`), change that path to `<repo>/docs/instructions/learn-codebase`. |
