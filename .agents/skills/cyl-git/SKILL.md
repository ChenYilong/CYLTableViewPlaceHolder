---
name: cyl-git
description: Use before any git operation in this repository (commit, push, pull, branch, merge, rebase, tag, pull request) - read docs/instructions/git.md in full first, then follow it.
---

# Git operations in CYLTableViewPlaceHolder

1. **Read [docs/instructions/git.md](../../../docs/instructions/git.md) in full** before every git operation (owner's rule,
   2026-11-22): commit, push, pull, branch, merge, rebase, tag, cherry-pick, or a pull request. Do not rely on the
   one-line summaries in `AGENTS.md` / `instructions.md`.
2. Then run the git command following that file: among others, `touch .git/NO_AUTO_SYNC && mkdir -p .git/hooks &&
   touch .git/hooks/NO_AUTO_SYNC` before a commit, an English `git cz` message ending with the owner's
   `By @ChenYilong <luohanchenyilong@163.com>` line, an open pull request for the branch, and commit and push at the end of
   every turn on a non-default branch.
3. The rule's place: tag `git` in `AGENTS.md` and `instructions.md` (instruction files by tag: `docs/instructions/docs.md`).
4. **Transport (owner's rule, 2026-12-02): HTTP/1.1 first.** Run git over HTTP/1.1 (`git -c http.version=HTTP/1.1 ...`, or `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1` for a tool that starts git), because HTTP/2 streams are cancelled while a large repository (CYLTabBarController) is downloaded (`curl 92 HTTP/2 stream ... CANCEL`). No global git setting without the owner. Full text: `docs/instructions/git.md`, "Git transport: HTTP/1.1 first".
