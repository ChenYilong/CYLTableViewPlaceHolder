# Codebase memory: learn-codebase notes and claude-mem

> **AI agents: read this whole file before running `learn-codebase`** (`AGENTS.md`, tag `memory`). It is written in English only, at the owner's request; this is an exception to the bilingual documentation rule.
>
> The claude-mem behaviour below was checked against **claude-mem 17.0.2 on Windows on 2026-11-29**, from its minified source, logs and one real setup. It is not official documentation. Check it again after an upgrade.

Placeholders: `<repo>` is the repository root, `<project>` the claude-mem project name, `<version>` the installed claude-mem version, `~` your home folder.

## 1. Notes in this folder

- `learn-codebase-2026-11-29/` holds notes from reading commit `1ab14227`, written by several AI agents, one area each. Start with `report.md`.
- **The notes are unverified.** Nothing was built, run or tested. Defect claims are leads (some are guesses). The ones listed in `docs/Task-Log.md` were checked again in the source but not reproduced. Check the current code before acting.
- `learn-codebase-2026-11-29/FAQ.md` is a historical question-and-answer record in Chinese; where it differs from this guide, this guide wins.
- The notes are a snapshot and are not kept up to date.

## 2. A new computer

If the notes are already committed, you do **not** need to run `learn-codebase` again to get them into claude-mem:

1. Install claude-mem and [Bun](https://bun.sh). The claude-mem worker needs Bun; without it the worker does not start (`~/.claude-mem/CAPTURE_BROKEN` records why).
2. Clone the repository and pull the branch that has this folder.
3. Add the watch root (section 4), restart the worker and verify.

Run `learn-codebase` again only when you want fresh notes for newer code.

**Project name.** By default claude-mem names a project after the git repository's root folder, so a session started inside `<repo>` uses `CYLTableViewPlaceHolder` if you kept that folder name. A session started in a non-git parent folder uses the parent folder's name (here it was `GitHub`). `CLAUDE_MEM_PROJECT_NAME_SOURCE=git-remote` uses `owner/repo` from the `origin` remote instead, and `CLAUDE_MEM_PROJECT_ENVIRONMENTS` can override the name. Start sessions in `<repo>`, and give the watch root the same project name. A session under another name does not see these records in its startup timeline; search with the `project` argument.

## 3. Running `learn-codebase`: where the output goes

The `learn-codebase` skill has no output path option, and no setting moves only the deliverables folder:

- claude-mem's deliverables bucket is `<data dir>/deliverables/<project>/`. The data folder is `CLAUDE_MEM_DATA_DIR` (default `~/.claude-mem`). Changing it moves **everything** (database, settings, logs), so do not change it for this.
- **So name the folder in your prompt.** For example:

```text
Read AGENTS.md and docs/learn-codebase/README.md, then run learn-codebase for this repository.
Write all notes and the report as Markdown files into docs/learn-codebase/learn-codebase-YYYY-MM-DD/.
Keep every file under 64 KB. Do not write into ~/.claude-mem/deliverables.
Do not commit the notes until I approve.
```

Rules for the output:

| Rule | Reason |
| --- | --- |
| Use a new dated folder for every run | Old notes stay as the record of their commit |
| Split files so each is at most 64 KB | The memory watcher skips larger files |
| Do not write into `~/.claude-mem/deliverables` yourself | Files written there are not recorded as deliverables: the Stop hook rejects paths outside the session folder and the temp folders, and nothing there is watched |
| Do not add this folder to `.gitignore` or `.git/info/exclude` | By the hook code, an ignored file inside the session folder counts as a deliverable and is copied into the bucket |
| Do not register the files as `work_product` (or as a work-state value that is just their path) | A registered file is copied into the bucket, which makes a second copy that does not stay in sync |
| Put the repository name in work-state list names | Sessions with the same project name share lists; a list named only `learn-codebase` was mistaken for another repository's |

How to run it:

- This repository is large (about 6.6 million characters of project-owned source on 2026-11-29). One context cannot hold it. Split it by platform among read-only agents.
- Check for saved progress first, and confirm it belongs to **this** repository.
- Leave out vendored copies and generated files, and list them with the reason. Check that the extension filter includes every source type (`.mjs` was missed once).
- Make each agent record, per file, the total lines and the lines read, and compare with the real line counts. This is a consistency check, not proof of reading.
- Read the newest code. If your checkout has unrelated uncommitted changes, leave them alone.
- Mark every defect claim as unverified, checked in the source, or reproduced.

## 4. Configure `CLAUDE_MEM_MEMORY_WATCH_ROOTS`

This setting makes claude-mem import the Markdown files of a folder as memory records. It is **per computer** and is never committed.

- File: `~/.claude-mem/settings.json` (or `settings.json` in your data folder).
- Value: a **string** that contains a JSON array, so it is JSON inside JSON:

```json
"CLAUDE_MEM_MEMORY_WATCH_ROOTS": "[{\"path\":\"~/code/CYLTableViewPlaceHolder/docs/learn-codebase\",\"project\":\"CYLTableViewPlaceHolder\"}]"
```

- Each entry needs `path` (absolute, or starting with `~/`) and `project`. At most **8** entries. Other projects may already have entries: **append, never replace**. Another session may edit the file at the same time, so read it right before you write.
- Point at `docs/learn-codebase`, not at all of `docs/`.
- Per root: only `.md` files, at most 64 KB each, up to 500 files, subfolders about 8 levels deep; symbolic links and names that start with a dot are skipped.

### 4.1 Add the entry

Save this as a temporary file outside the repository (for example `add_watch_root.py`) and run it **from inside `<repo>`**: `python3 <path>/add_watch_root.py` (on Windows `py -3`; plain `python3` may be a Microsoft Store stub). It backs the file up, keeps other entries and does nothing if the entry exists.

```python
import json, os, pathlib, re, subprocess, sys, time

repo = pathlib.Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True, encoding="utf-8").strip())
folder = repo / "docs" / "learn-codebase"
project = sys.argv[1] if len(sys.argv) > 1 else repo.name
data_dir = pathlib.Path(os.environ.get("CLAUDE_MEM_DATA_DIR") or pathlib.Path.home() / ".claude-mem")
settings = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else data_dir / "settings.json"
assert folder.is_dir(), f"missing folder: {folder}"

raw = settings.read_bytes()
text = raw.decode("utf-8-sig")
data = json.loads(text)
current = data.get("CLAUDE_MEM_MEMORY_WATCH_ROOTS") or ""
roots = json.loads(current) if current.strip() else []
if any(pathlib.Path(r["path"]).expanduser() == folder for r in roots):
    sys.exit("already configured")
assert len(roots) < 8, "claude-mem allows at most 8 watch roots"
roots.append({"path": str(folder), "project": project})
value = json.dumps(json.dumps(roots, separators=(",", ":")))

pattern = r'("CLAUDE_MEM_MEMORY_WATCH_ROOTS"\s*:\s*)"(?:[^"\\]|\\.)*"'
new_text, count = re.subn(pattern, lambda m: m.group(1) + value, text)
if count != 1:  # the key is missing: rewrite the whole file with it added
    data["CLAUDE_MEM_MEMORY_WATCH_ROOTS"] = json.loads(value)
    new_text = json.dumps(data, indent=2, ensure_ascii=False) + "\n"
json.loads(new_text)

backup = settings.with_name(f"{settings.name}.bak-watchroots-{time.strftime('%Y%m%d-%H%M%S')}")
backup.write_bytes(raw)
bom = b"\xef\xbb\xbf" if raw.startswith(b"\xef\xbb\xbf") else b""
settings.write_bytes(bom + new_text.encode("utf-8"))
for r in roots:
    print(r["project"], "->", r["path"])
print("backup:", backup.name)
```

The first argument sets another project name; the second sets another settings file (useful for a trial run on a copy).

### 4.2 Restart the worker

The worker reads watch roots only when it starts. The restart affects every session that uses claude-mem.

```sh
bun "$HOME/.claude/plugins/cache/thedotmack/claude-mem/<version>/scripts/worker-service.cjs" restart
```

This is the path of a Claude Code plugin install. If `CLAUDE_MEM_WORKER_URL` is set, restart the worker where it runs. Do not kill the process by hand.

### 4.3 Verify

1. `~/.claude-mem/worker.pid` shows a new process ID and a port.
2. `http://127.0.0.1:<port>/api/health` returns HTTP 200.
3. `~/.claude-mem/logs/claude-mem-<date>.log` (the date may be the UTC date) has one line per file: `Manual observation saved {... project=<project>, title=Memory file: ...}`.
4. A memory search with `project=<project>` finds the notes.

Every later edit of a watched file is saved as a **new revision**. We saw no step that replaces the older record, so expect older revisions in searches. This also happens when `git pull` changes the files. We did not test whether deleting a file removes its records, so do not assume it does. Moving or deleting the notes does not remove the observations claude-mem made while the agents were reading code.

### 4.4 What reads the notes

- The watcher imports them into claude-mem's database. We found no sign that claude-mem scans the deliverables folder.
- An AI agent does not read these files by itself: open them when the task needs them, or name the path in your prompt.

## 5. Remove private information, then commit

**This repository is public. Get the owner's approval before the notes are committed.** A push cannot be reliably taken back.

1. **Follow the repository rules first:** add the `TODO` entry in `docs/Task-Log.md` and push it, read `docs/instructions/git.md` in full, and check the open pull request. Leave machine paths out of a quoted prompt and say that you did.
2. **Leave out machine-specific files.** Anything about your computer's setup (claude-mem settings, database or log contents, other projects, session names) stays local unless the owner asks for it; then remove those details first. On 2026-11-29 the owner asked for the whole folder, so `FAQ.md` (a Chinese question-and-answer record of the first setup) was committed in cleaned form.
3. **Clean the text:**

| Remove | Replace with |
| --- | --- |
| Home folder paths, user name, cloud-drive folder names | `<home>`, or a path relative to the repository |
| Temporary folders, scratchpads, temporary worktree paths | Paths relative to the repository |
| Email addresses, tokens, keys, passwords | Remove them; a real secret that was already pushed must be revoked |
| Session IDs, local pipe or socket addresses, process IDs | Remove them |
| Names and details of unrelated private projects | Remove them |

4. **Scan.** Save this outside the repository as `scan_notes.py` and run `python3 <path>/scan_notes.py docs/learn-codebase`. It reads every file type and exits with 1 when something matches.

```python
import pathlib, re, sys

home_name = re.escape(pathlib.Path.home().name)
patterns = {
    "user name": rf"(?i)(?<![\w.]){home_name}(?![\w])",
    "home path": r"(?i)(?:[A-Z]:[\\/]+Users[\\/]|/(?:Users|home)/\w)",
    "drive path": r"(?<![A-Za-z])[A-Za-z]:(?:\\+|/)(?=\w)",
    "temp path": r"(?i)(?:AppData[\\/]|[\\/]scratchpad[\\/]|/private/var/\w|/tmp/\w)",
    "email": r"[\w.+-]+@[\w-]+\.[A-Za-z]{2,}",
    "secret": r"(?:ghp_[A-Za-z0-9]{20,}|github_pat_\w{20,}|(?<![A-Za-z])sk-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY)",
    "assignment": r"(?i)(?:password|passwd|secret|token)\s*[=:]\s*['\"]?[A-Za-z0-9+/_-]{8,}",
}
hits = 0
for path in sorted(pathlib.Path(sys.argv[1]).rglob("*")):
    if not path.is_file():
        continue
    for number, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
        for name, pattern in patterns.items():
            match = re.search(pattern, line)
            if match:
                hits += 1
                print(f"{name}: {path}:{number}: {line[max(0, match.start() - 60):match.end() + 40]}")
    if path.suffix == ".md" and path.stat().st_size > 64 * 1024:
        print(f"over 64 KB (not ingested): {path}")
print("hits:", hits)
sys.exit(1 if hits else 0)
```

Check every hit by reading it. If your home folder name is a common word or your public GitHub handle, expect extra hits. Looser patterns gave these **false positives** on 2026-11-29: the `sk-` inside `Task-Log.md`, the field name `restartToken:`, and the public package name `io.github.chenyilong`. A path that the code itself uses (for example a build script's mirror folder) may stay.

**A clean scan is not a review.** Patterns miss things; also read the files.

5. **Mark the notes.** Put a notice at the top of every note: the commit that was read, that nothing was built or tested, and that the claims are unverified. List what was checked and how.
6. **Commit and push** by the `git` rules (English Commitizen message, the owner's author line). Run `python3 scripts/update-docs-navigation.py --check`. Never use `git add -A` here: add the reviewed files by name, so local-only files stay out. Then mark the `TODO` done.

### Avoid the pull trap

Write and commit the notes **in the same checkout** that the watch root points at. On 2026-11-29 the notes stayed untracked in the main checkout while cleaned copies were committed from a temporary worktree: `git pull` then refuses to overwrite the untracked files. To recover:

1. Copy `docs/learn-codebase` to a backup folder outside the repository, check the copy, then remove the folder from the checkout.
2. Save or commit any other local changes without discarding them.
3. Pull.
4. Copy back only files that exist nowhere on the remote and must stay local, and keep them out of every commit.

## 6. Checklist

- [ ] Session started in `<repo>`; project name known.
- [ ] Output folder named in the prompt: `docs/learn-codebase/learn-codebase-YYYY-MM-DD/`.
- [ ] Every `.md` file is at most 64 KB; the folder is not git-ignored or registered as `work_product`.
- [ ] Watch root appended (not replaced), worker restarted, import verified in the log.
- [ ] Owner approved publishing; machine-specific files left out; scan run and files read.
- [ ] Every note marked unverified; `Task-Log.md` updated; committed and pushed.
