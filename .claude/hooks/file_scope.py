#!/usr/bin/env python3
"""PreToolUse hook for the `file-scope` rule in AGENTS.md (reads of files outside this repository).

One outside file per session needs no authorization. A second and every later one is denied until its exact path is
listed in the session's approvals file, which the agent writes after the advisor (or, if it cannot decide, the owner)
agrees. An outside directory (a search) always needs that line.

The hook only denies or says nothing: it never answers "allow", so the normal permission checks still apply.
It checks Read, Grep, Glob and NotebookRead; Bash is left to the written rule. It is a guard rail, not a security
boundary, and any internal error lets the call through with a warning on stderr (fail open).

Self-test: python3 .claude/hooks/file_scope.py --self-test
"""
import glob
import json
import os
import subprocess
import sys

TOOLS = ("Read", "Grep", "Glob", "NotebookRead")


def real(path):
    return os.path.normcase(os.path.realpath(path))


def inside(path, folder):
    return path == folder or path.startswith(folder.rstrip(os.sep) + os.sep)


def repository_roots(root):
    """This checkout and every linked worktree."""
    out = subprocess.run(["git", "-C", root, "worktree", "list", "--porcelain"],
                         capture_output=True, text=True, timeout=5, check=True).stdout
    return [real(root)] + [real(line[9:]) for line in out.splitlines() if line.startswith("worktree ")]


def state_folder(root):
    out = subprocess.run(["git", "-C", root, "rev-parse", "--git-common-dir"],
                         capture_output=True, text=True, timeout=5, check=True).stdout.strip()
    return os.path.join(out if os.path.isabs(out) else os.path.join(root, out), "file-scope")


def is_own_session_file(path, data):
    """The harness's own files: this session's scratchpad, outputs and transcript, its skills, the project memory."""
    transcript = data.get("transcript_path") or ""
    ids = {i for i in (data.get("session_id"), os.path.splitext(os.path.basename(transcript))[0]) if i}
    parts = path.split(os.sep)
    in_harness_tmp = any(p.startswith("claude-") for p in parts) and "tmp" in [p.lower() for p in parts]
    moved = os.environ.get("CLAUDE_CODE_TMPDIR")  # the harness's temporary folder when it is not under a "tmp" folder
    if moved and path.startswith(os.path.join(real(moved), "claude-")):
        in_harness_tmp = True
    if in_harness_tmp and (ids & set(parts) or "bundled-skills" in parts):
        return True
    if transcript:
        project = real(os.path.dirname(transcript))
        if inside(path, os.path.join(project, os.path.normcase("memory"))):
            return True
        return any(inside(path, os.path.join(project, os.path.normcase(i))) or
                   path == os.path.join(project, os.path.normcase(i + ".jsonl")) for i in ids)
    return False


def target_of(data):
    """The path a call reads, absolute; None when it names none."""
    tool_input = data.get("tool_input") or {}
    cwd = data.get("cwd") or os.getcwd()
    tool = data.get("tool_name")
    if tool in ("Read", "NotebookRead"):
        path = tool_input.get("file_path") or tool_input.get("notebook_path")
        return os.path.join(cwd, os.path.expanduser(path)) if path else None
    base = os.path.join(cwd, os.path.expanduser(tool_input.get("path") or "."))
    pattern = tool_input.get("pattern") or ""
    if tool == "Glob" and os.path.isabs(os.path.expanduser(pattern)):
        base = os.path.expanduser(pattern)
        while glob.has_magic(base):
            base = os.path.dirname(base)
    return base


def read_lines(path):
    try:
        with open(path, encoding="utf-8") as handle:
            return [line.rstrip("\n") for line in handle if line.strip()]
    except FileNotFoundError:
        return []


def decide(data, root, state):
    """None to stay silent, or the reason to deny."""
    if data.get("tool_name") not in TOOLS:
        return None
    target = target_of(data)
    if target is None:
        return None
    path = real(target)
    if any(inside(path, folder) for folder in repository_roots(root)) or is_own_session_file(path, data):
        return None
    session = "".join(c for c in str(data.get("session_id") or "none") if c.isalnum() or c == "-")
    approvals = os.path.join(state, f"approved-{session}.tsv")
    if path in [real(line.split("\t")[0]) for line in read_lines(approvals)]:
        return None
    first = os.path.join(state, f"first-{session}.txt")
    seen = read_lines(first)
    if not os.path.isdir(path):
        if not seen:
            os.makedirs(state, exist_ok=True)
            with open(first, "w", encoding="utf-8") as handle:
                handle.write(path + "\n")
            return None
        if seen[0] == path:
            return None
    kind = "a folder" if os.path.isdir(path) else "a second or later file"
    return (f"file-scope (AGENTS.md): {path} is outside this repository and is {kind}. Only one outside file per session is "
            "free. First ask the advisor whether the read is necessary, giving this exact path and why; if it says no, "
            "do not read it; only if it cannot decide, ask the owner. After a yes, append one line "
            f"'<exact path><TAB><advisor or owner><TAB><reason>' to {approvals}, record it in docs/Task-Log.md, and retry. "
            "Never read folders unrelated to this project.")


def self_test():
    import tempfile
    root = real(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
    with tempfile.TemporaryDirectory() as state:
        transcript = "/home/u/.claude/projects/p/abc.jsonl"

        def run(tool, tool_input, cwd=root):
            data = {"session_id": "s1", "transcript_path": transcript, "cwd": cwd, "tool_name": tool,
                    "tool_input": tool_input}
            return "deny" if decide(data, root, state) else "pass"

        one, two = "/nonexistent-scope/one.txt", "/nonexistent-scope/two.txt"
        moved = "/nonexistent-scope/caches"
        os.environ.pop("CLAUDE_CODE_TMPDIR", None)
        outside_folder = os.path.dirname(root)

        def run_moved(folder, path):
            """run() for a Read while CLAUDE_CODE_TMPDIR is folder."""
            os.environ["CLAUDE_CODE_TMPDIR"] = folder
            try:
                return run("Read", {"file_path": path})
            finally:
                del os.environ["CLAUDE_CODE_TMPDIR"]

        cases = [
            ("inside", run("Read", {"file_path": os.path.join(root, "AGENTS.md")}), "pass"),
            ("relative inside", run("Grep", {"pattern": "x"}), "pass"),
            ("scratchpad", run("Read", {"file_path": "/private/tmp/claude-501/p/abc/scratchpad/a.txt"}), "pass"),
            ("memory", run("Read", {"file_path": "/home/u/.claude/projects/p/memory/m.md"}), "pass"),
            ("first outside file", run("Read", {"file_path": one}), "pass"),
            ("same file again", run("Read", {"file_path": one}), "pass"),
            ("second file", run("Read", {"file_path": two}), "deny"),
            ("moved, not configured", run_moved("", moved + "/claude-501/p/abc/scratchpad/a.txt"), "deny"),
            ("moved scratchpad", run_moved(moved, moved + "/claude-501/p/abc/scratchpad/a.txt"), "pass"),
            ("moved, default folder", run_moved(moved, "/private/tmp/claude-501/p/abc/scratchpad/a.txt"), "pass"),
            ("moved, other session", run_moved(moved, moved + "/claude-501/p/other/scratchpad/a.txt"), "deny"),
            ("moved, other folder", run_moved(moved, moved + "/abc/a.txt"), "deny"),
            ("outside folder", run("Grep", {"pattern": "x", "path": outside_folder}), "deny"),
            ("search from outside cwd", run("Glob", {"pattern": "*.md"}, cwd=outside_folder), "deny"),
            ("absolute glob outside", run("Glob", {"pattern": outside_folder + "/**/*.md"}), "deny"),
            ("bash not checked", run("Bash", {"command": "cat " + two}), "pass"),
        ]
        with open(os.path.join(state, "approved-s1.tsv"), "w", encoding="utf-8") as handle:
            handle.write(two + "\tadvisor\ttest\n")
        cases.append(("approved second file", run("Read", {"file_path": two}), "pass"))
        failed = [case for case in cases if case[1] != case[2]]
        for name, got, want in cases:
            print("{:<26} {:<5} (want {}){}".format(name, got, want, "" if got == want else "  FAILED"))
        return 1 if failed else 0


def main():
    if "--self-test" in sys.argv:
        return self_test()
    try:
        # The input is UTF-8; the interpreter's default encoding is not on every system (gbk on Chinese Windows).
        data = json.loads(sys.stdin.buffer.read().decode("utf-8"))
        root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
        reason = decide(data, root, state_folder(root))
    except Exception as error:  # noqa: BLE001 - fail open: never block every read because the hook broke
        sys.stderr.write(f"file-scope hook skipped: {error}\n")
        return 1
    if reason:
        print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny",
                                                 "permissionDecisionReason": reason}}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
