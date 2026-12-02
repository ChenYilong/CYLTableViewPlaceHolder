# Attachments and images (`assets`)

Full text of the `assets` rules. Summaries: [instructions.md](../../instructions.md) and [AGENTS.md](../../AGENTS.md), heading "Tag: Attachments and images". English only.

## Owner's rule, verbatim (2026-12-02, third wording, the final one)

"为agent 文档英文增加或者更新如下tag：assets。遵循如下原则：在下载、加载附件尤其是图片时，优先使用本地路径  ../ChenYilong/CYLTableViewPlaceHolder/docs/assets/ 路径替代https://github.com/ChenYilong/ChenYilong/blob/master/CYLTableViewPlaceHolder/docs/assets/  ，你应默认在本项目同级别目录下已经有https://github.com/ChenYilong/ChenYilong 仓库，如果无法在本地找到附件，对https://github.com/ChenYilong/ChenYilong 执行git pull 再次寻找附件，如果还是没有，再加载https://github.com/ChenYilong/ChenYilong的网络资源。"

The two earlier wordings of the same message used `../CYLTableViewPlaceHolder/docs/assets/` and `https://github.com/ChenYilong/ChenYilong/CYLTableViewPlaceHolder/docs/assets/`; the third corrects both (the clone is `../ChenYilong`, the web address has `blob/master`).

## Loading an attachment, in this order

1. **The local clone:** `../ChenYilong/CYLTableViewPlaceHolder/docs/assets/<file>` (a sibling of this project's folder). Assume `https://github.com/ChenYilong/ChenYilong` is already cloned there; do not create the clone on your own.
2. **`git pull` in that clone** (`git -C ../ChenYilong pull --rebase`), then look again.
3. **The network:** `https://github.com/ChenYilong/ChenYilong/blob/master/CYLTableViewPlaceHolder/docs/assets/<file>` to browse, `https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/<file>` to fetch the bytes.

## Adding an attachment

- Never commit a screenshot, sheet, video or `.sheet.json` sidecar to this repository; `docs/assets/screenshot-legacy.txt` is the only file left in `docs/assets/` here.
- Write it into the clone (`scripts/screenshot_sheet.py` does, through `CYL_ASSETS_DIR` or the sibling path), commit and push it in the image repository first (`git pull --rebase`, then a normal push; commit subject `CYLTableViewPlaceHolder: ...`), check that the raw URL answers, then embed the raw URL in the Markdown: `![caption](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/<file>)`.
- `python3 scripts/check_screenshots.py` checks the clone's folder before every commit that adds an image.

## History

On 2026-12-02 about 640 MB of screenshots (1427 files) moved to the image repository and left this repository's history (force push; every commit hash changed). Never pull or merge a branch that predates the rewrite. Details: `docs/Task-Log.md`, "Move screenshots to the image repository and rewrite history".
