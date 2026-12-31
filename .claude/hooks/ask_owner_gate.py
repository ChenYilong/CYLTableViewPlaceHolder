#!/usr/bin/env python3
"""Stop hook for the `ask-owner` rule: questions for the owner go to the advisor first.

When the final message of a turn asks the owner something, the stop is blocked once with the instruction to review the
questions with the advisor against the owner's earlier instructions and decisions. A hook cannot call the advisor
itself. The second stop of the same turn (`stop_hook_active`) is never blocked, so this cannot loop. It only reads the
hook input and the end of this session's transcript, and fails open.

Self-test: python3 .claude/hooks/ask_owner_gate.py --self-test
"""
import json
import re
import sys

ASKING = re.compile(
    r"[?？]\s*($|[)）」』”\"*|])|请(你)?(确认|决定|选择|回复|定一下)|需要你(确认|决定|选择|拍板)|(待|等)你(确认|决定|回复)|由你(决定|定)"
    r"|\b(should i|shall i|do you want|would you like|please (confirm|decide|choose)|your (call|decision))\b",
    re.IGNORECASE | re.MULTILINE)

REASON = (
    "ask-owner (docs/instructions/workflow.md): this reply asks the owner something. Before ending: (1) check the "
    "owner's explicit instructions and earlier decisions in this task's documents (docs/Task-Log.md and the documents "
    "of the task), this project's memory, and the vault's Context/ folder; (2) call the advisor with each question and "
    "what you found, and ask it to decide from that record or to say that it cannot; (3) act on what it decides, within "
    "your permissions (it grants none, and it cannot stand in for an action the record reserves for the owner); "
    "(4) ask the owner only what it could not decide, and report what it decided and on what basis. Record the "
    "decisions in docs/Task-Log.md. If you already did all of this for these questions, say so and end.")


def asks_owner(message):
    text = re.sub(r"```.*?```", " ", message or "", flags=re.DOTALL)
    text = re.sub(r"`[^`\n]*`|https?://\S+", " ", text)
    return bool(ASKING.search(text))


def last_message(data):
    if data.get("last_assistant_message"):
        return data["last_assistant_message"]
    last = ""
    with open(data["transcript_path"], encoding="utf-8") as handle:
        for line in handle:
            entry = json.loads(line)
            if entry.get("type") == "assistant":
                content = (entry.get("message") or {}).get("content") or []
                text = "\n".join(p.get("text", "") for p in content if isinstance(p, dict) and p.get("type") == "text")
                last = text or last
    return last


def decide(data):
    """None to let the turn end, or the reason to block once."""
    if data.get("stop_hook_active") or not asks_owner(last_message(data)):
        return None
    return REASON


def self_test():
    cases = [
        ("Chinese question", "要保留这个颜色吗？", False, True),
        ("English question", "Should I merge it", False, True),
        ("asks to confirm", "请确认是否保留。", False, True),
        ("plain report", "测试通过：422/422。", False, False),
        ("question mark in code", "Run `grep 'a?' f` now.\n```\nwhy?\n```\nDone.", False, False),
        ("URL query", "See https://example.com/a?b=1 for details.", False, False),
        ("second stop passes", "要保留吗？", True, False),
    ]
    failed = 0
    for name, message, active, want in cases:
        got = decide({"last_assistant_message": message, "stop_hook_active": active}) is not None
        failed += got != want
        print("{:<24} block={!s:<5} (want {}){}".format(name, got, want, "" if got == want else "  FAILED"))
    return 1 if failed else 0


def main():
    if "--self-test" in sys.argv:
        return self_test()
    try:
        # The input is UTF-8; the interpreter's default encoding is not on every system (gbk on Chinese Windows).
        reason = decide(json.loads(sys.stdin.buffer.read().decode("utf-8")))
    except Exception as error:  # noqa: BLE001 - fail open: never trap a session because the hook broke
        sys.stderr.write(f"ask-owner hook skipped: {error}\n")
        return 1
    if reason:
        print(json.dumps({"decision": "block", "reason": reason}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
