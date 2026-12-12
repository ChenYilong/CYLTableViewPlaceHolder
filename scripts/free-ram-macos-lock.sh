#!/bin/bash
# The shared heavy-job lock of this Mac, with the same logic as the Windows sessions' C:/w/heavy.lock.
# Documentation: docs/Free-RAM.md (macOS).
#
#   scripts/free-ram-macos-lock.sh status
#   scripts/free-ram-macos-lock.sh acquire "<session>: <what>" [wait seconds, default 2700]
#   scripts/free-ram-macos-lock.sh release "<session>"
#   scripts/free-ram-macos-lock.sh reset            developer only, when nothing is running: removes anybody's lock
#
# The lock is a DIRECTORY taken with `mkdir` (atomic, no -p) holding one text file, `owner`:
#   "<session>: <what>, taken <date>"
# Held means the directory exists. A session releases only a lock whose owner line starts with its own name. No age
# makes a lock stale, and no session breaks another session's lock; only `reset` does, and it prints the owner first.
set -u

LOCK=${CYL_HEAVY_LOCK:-/tmp/cyl/heavy.lock}
OWNER=$LOCK/owner

owner_line() { if [ -f "$OWNER" ]; then cat "$OWNER"; else echo "(no owner file)"; fi; }

remove_lock() {
  rm -f "$OWNER" "$LOCK/._owner"
  rmdir "$LOCK"
}

case ${1:-} in
  status)
    if [ -d "$LOCK" ]; then echo "  held: $LOCK -- $(owner_line)"; else echo "  free: $LOCK"; fi
    ;;
  acquire)
    who=${2:?usage: acquire \"<session>: <what>\" [wait seconds]}
    wait=${3:-2700}
    waited=0
    mkdir -p "$(dirname "$LOCK")"
    until mkdir "$LOCK" 2>/dev/null; do
      if [ "$waited" -ge "$wait" ]; then
        echo "  gave up after ${waited} s; held by: $(owner_line)" >&2
        exit 1
      fi
      sleep 10
      waited=$((waited + 10))
    done
    printf '%s, taken %s\n' "$who" "$(date)" >"$OWNER"
    echo "  taken: $LOCK -- $(owner_line)"
    ;;
  release)
    who=${2:?usage: release \"<session>\"}
    [ -d "$LOCK" ] || { echo "  free already: $LOCK"; exit 0; }
    case $(owner_line) in
      "$who":* | "$who "*) remove_lock && echo "  released: $LOCK" ;;
      *) echo "  not released: held by $(owner_line)" >&2; exit 1 ;;
    esac
    ;;
  reset)
    mkdir -p "$(dirname "$LOCK")"
    if [ -d "$LOCK" ]; then
      echo "  resetting the lock held by: $(owner_line)"
      if [ "${DRY_RUN:-0}" = 1 ]; then
        echo "  [dry-run] would remove $LOCK"
      else
        remove_lock && echo "  reset: $LOCK is free"
      fi
    else
      echo "  nothing to reset: $LOCK is free"
    fi
    ;;
  *)
    sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'
    exit 2
    ;;
esac
