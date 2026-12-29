# FAQ：learn-codebase 笔记与 claude-mem 的路径

> **历史问答（2026-11-29）。** 本文记录移动笔记之前的问答：下文提到的原路径、“未设置监听”和仓库状态描述的是当时的情况，之后文件夹已移到 `docs/learn-codebase/` 并加入监听，2026-12-28 又移到 `docs/instructions/learn-codebase/`。现行做法以 [`../README.md`](../README.md) 为准。提交到公开仓库前已删去本机路径、其他任务的文件名和本机记录编号。本文只有中文，是中英双语文档规则的例外。

> 编写日期：2026-11-29。依据：本机安装的 claude-mem 17.0.2 插件源码（压缩后的代码）、本机数据库（只读查询）和日志。没有做实际改配置的实验。标注“推断”的内容未经验证。

## Q1. 为什么 learn-codebase 的内容放在这个路径？

**不是 claude-mem 放的，是我（Claude 会话）自己写进去的。** 子代理先把笔记写在会话的临时目录，我再复制到这里，并写了 `report.md`。原因：临时目录可能被清理；claude-mem 注入给我的说明提到交付物目录是 `~/.claude-mem/deliverables/<项目名>/`，所以我选了这里。`learn-codebase` 技能本身没有规定任何保存路径。

我之前把 `report.md` 登记为 work_product，但 **claude-mem 数据库的 deliverables 表里没有本次任何文件的记录**。表中仅有的记录属于另一个任务，来源都在临时目录。所以这些文件目前只是该文件夹里的普通文件。

claude-mem 正常的交付物流程是反方向的（Stop 钩子 = 回合结束时）：

1. 找出本回合写的文件（`Write`/`Edit`/`MultiEdit`/`NotebookEdit`），以及 `work_state_write` 中登记的 `work_product`。
2. 只接受位于**会话工作目录或系统临时目录**内的文件。
3. git 仓库内未被忽略的文件视为源代码，不自动复制；但显式登记为 `work_product` 的不受此限制。
4. **复制**（不是移动）到 `<数据目录>/deliverables/<项目名>/`，并写入数据库。

因此，直接放在 `.claude-mem` 里的文件不在允许范围内。**日志确认了这一点**：钩子识别到了本次的 `report.md` 和各个 `notes-*.md`，并以 "A deliverable path is outside the checkout and the temp folders; not copied" 拒绝了它们。

**关于项目名（根据数据库记录推断，未针对本会话验证）：** 对工作目录是 GitHub 总文件夹的会话，claude-mem 使用的项目名是该上级文件夹的名字，它自己的 bucket 以此命名，文件名带短哈希。`deliverables\CYLTableViewPlaceHolder\` 这个按仓库名建的文件夹是会话手工创建的。

## Q2. claude-mem 什么时候读这个路径？学到的内容什么时候被用到？

**这个文件夹：没有发现 claude-mem 会扫描它。** 交付物功能依靠数据库记录；有记录的文件才会在 My Work 网页（本机 worker）里显示和打开。在注入会话上下文的代码（context-generator）和记忆搜索工具（mcp-server）里，没有发现对 deliverables 表的查询（依据是对压缩源码的搜索）。

**学到的内容：已经以观察记录（observation）的形式进入 claude-mem。** 子代理读代码期间是否生成观察记录受 `CLAUDE_MEM_SKIP_SUBAGENT_OBSERVATIONS` 控制；本次生成了观察记录。它们记录的是工具调用的摘要，不等于笔记全文，也不保证覆盖全部内容。读取途径：

1. **读文件时的提示**：Read 之前的钩子显示 "This file has prior observations"，并列出相关编号。本次会话中已实际出现。
2. **记忆搜索**（mem-search：search → timeline → get_observations）：有人或代理查询时使用。
3. **会话开始时的时间线**：条数和项目范围由 `CLAUDE_MEM_CONTEXT_OBSERVATIONS`、`CLAUDE_MEM_CONTEXT_PROJECTS` 控制；`CLAUDE_MEM_CONTEXT_MAIN_AGENT_ONLY` 开启时，按名称推断，子代理产生的观察可能不进入这条时间线（未验证）。

这些记录保存在数据库里，**不依赖笔记文件夹**：移动或删除笔记不会删掉它们。

## Q3. 这个路径可以自定义吗？

**没有找到单独设置交付物目录的选项。** 代码把它固定为数据目录下的 `deliverables`；数据目录取自 `CLAUDE_MEM_DATA_DIR`（环境变量或 `settings.json`），默认 `~/.claude-mem`。相关设置只找到：

| 设置 | 作用 |
| --- | --- |
| `CLAUDE_MEM_DATA_DIR` | 移动**整个**数据目录（数据库、设置、日志等），影响所有项目 |
| `CLAUDE_MEM_DELIVERABLES_ENABLED` | 开关交付物复制与记录；关闭后已有文件保留 |

不建议为此修改 `CLAUDE_MEM_DATA_DIR`：如果不完整迁移数据，原有记忆会看不到。也不建议用目录链接把 `deliverables` 指到仓库：它是所有项目共用的（未测试）。

## Q4. 能放到本仓库的 docs 文件夹吗？

**作为你自己的笔记位置：可以。作为 claude-mem 的交付物目录：不可以。** 建议放在子文件夹，例如 `docs/learn-codebase/`。注意：

1. **该 GitHub 仓库是公开的（PUBLIC）。** 提交并推送后任何人都能看到。笔记可能含本机路径（包括你的用户名），以及大量未经复核的缺陷判断。提交前应先检查和清理。
2. 这个路径目前没有被 `.gitignore` 忽略。
3. 仓库规则要求 `docs/` 文档中英双语；现在的笔记是英文。文档导航脚本说明里写的范围是 `README.md` 和 `docs/*.md`，子文件夹是否受 CI 检查未验证。
4. 放进仓库后，未登记的文件不会被自动复制到 bucket。若登记为 `work_product` 且文件在会话工作目录内，按代码逻辑会复制一份过去（两处副本，之后不会自动同步回仓库）。
5. 如果只想本机使用、不公开，可放在 docs 下并加入 `.gitignore`。注意按代码逻辑，工作目录内**被 git 忽略**的文件会被当作交付物：钩子识别到写入时，会复制一份到 bucket。

## Q5. 我（Claude）什么时候读这个路径下的文件？

**不会自动读。** 如果自动记忆索引里记有这个笔记路径，会话开始时能看到该条目。我只在任务相关（例如问到这个仓库的结构或之前发现的缺陷）或你要求时才打开笔记，且不保证每次都会打开。最可靠的方法是在提问时直接给出路径。从其他目录启动的会话可能使用另一套记忆目录，看不到该条目。

放到 `docs/` 也不会让我自动读：仓库的 `AGENTS.md`（docs-lookup 规则）要求不要扫描 `docs/`，除非你明确点名，否则不要通读其中的文档。

## Q6. 自定义路径会影响 claude-mem 的使用吗？

| 做法 | 影响 |
| --- | --- |
| 只把这些笔记移动或复制到别处 | 按以上发现，不影响记忆记录、搜索和上下文注入（本次文件没有数据库记录）。需要更新我记忆文件里的路径 |
| 移动**已有数据库记录**的交付物（如带哈希名的文件，不要移动） | My Work 里对应链接会找不到文件；程序还要求路径位于 bucket 内 |
| 修改 `CLAUDE_MEM_DATA_DIR` | 影响整个 claude-mem，需要完整迁移 |
| 关闭 `CLAUDE_MEM_DELIVERABLES_ENABLED` | 只停止交付物复制与记录 |

## 补充：如果想让 claude-mem 主动收录某个文件夹

可以用另一个功能：`CLAUDE_MEM_MEMORY_WATCH_ROOTS`（本机目前为空）。它是一个 JSON 数组的字符串，最多 8 项，每项含绝对路径 `path` 和项目名 `project`：

```json
[{"path": "~/code/CYLTableViewPlaceHolder/docs/instructions/learn-codebase", "project": "CYLTableViewPlaceHolder"}]
```

不想公开也不想移动文件时，`path` 可以直接指向现在这个笔记文件夹（现有笔记都小于 64 KB；路径中的 `.claude-mem` 不受“跳过点开头项目”影响，该规则只检查子项）。

写进 `settings.json` 时，这个值要作为字符串再转义一次。按代码：worker 启动时读取该设置（推断：修改后需重启 worker）；扫描子目录中的 `.md`，跳过符号链接、以点开头的项目和大于 64 KB 的文件；内容稳定后存为记忆，文件修改后会存为新版本。导入后可以被记忆搜索到。**不要直接指向整个 `docs/`**，否则会导入大量文档。此功能未实测。我没有修改任何设置。
