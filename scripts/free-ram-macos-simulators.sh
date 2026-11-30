#!/bin/bash
# iOS simulator handling for ../free-ram-macos.sh. It can also be run by hand. Documentation: docs/Free-RAM.md (macOS).
#
#   scripts/free-ram-macos-simulators.sh list                    booted simulators, marked active or idle
#   scripts/free-ram-macos-simulators.sh force-restart <UDID>... restart even while a test or tool is using it
#   scripts/free-ram-macos-simulators.sh cleanup [--keep a,b] [--restart a,b] [--max 2] [--dry-run]
#
# A simulator is "active" while an xcodebuild, xctest, simctl or axe process names it (by UDID, or by device name for
# xcodebuild). `cleanup` never stops an active simulator. Devices are always addressed by UDID: no `shutdown all`.
set -u

DRY_RUN=${DRY_RUN:-0}

# Runs a command with a time limit in seconds (macOS has no `timeout`).
run_timeout() { perl -e 'alarm shift @ARGV; exec @ARGV' "$@"; }

# "UDID<TAB>state<TAB>name" for every device, or only for those in the state given as $1.
sim_devices() {
  xcrun simctl list devices -j | /usr/bin/python3 -c '
import json, sys
want = sys.argv[1]
for devices in json.load(sys.stdin)["devices"].values():
    for d in devices:
        if not want or d["state"] == want:
            print("%s\t%s\t%s" % (d["udid"], d["state"], d["name"]))' "${1:-}"
}

sim_state() { sim_devices | awk -F'\t' -v u="$1" '$1==u {print $2}'; }
sim_name() { sim_devices | awk -F'\t' -v u="$1" '$1==u {print $3}'; }

# This shell and its parents: they are never signalled, even when their command line names a simulator.
own_pids() {
  local p=$$
  while [ -n "$p" ] && [ "$p" -gt 1 ]; do
    echo "$p"
    p=$(ps -o ppid= -p "$p" | tr -d ' ')
  done
}

# PIDs of the tools that are using the simulator $1. Only these executables count: a shell or an editor whose command
# line merely contains the UDID is not a user of the simulator.
sim_clients() {
  local udid=$1 name mine pid comm args
  name=$(sim_name "$udid")
  mine=" $(own_pids | tr '\n' ' ') "
  ps -axo pid=,comm= | while read -r pid comm; do
    case "${comm##*/}" in
      xcodebuild | xctest | simctl | axe) ;;
      *) continue ;;
    esac
    case "$mine" in *" $pid "*) continue ;; esac
    args=$(ps -o args= -p "$pid") || continue
    case "$args" in
      *"$udid"*) echo "$pid" ;;
      *"platform=iOS Simulator"*"name=$name,"* | *"platform=iOS Simulator"*"name=$name")
        [ "${comm##*/}" = xcodebuild ] && echo "$pid" ;;
    esac
  done
}

sim_is_active() { [ -n "$(sim_clients "$1")" ]; }

sim_describe_clients() {
  local pid
  for pid in $(sim_clients "$1"); do
    echo "      pid $pid: $(ps -o args= -p "$pid" | cut -c1-150)"
  done
}

sim_wait_state() { # udid state seconds
  local i=0
  while [ "$i" -lt "$3" ]; do
    [ "$(sim_state "$1")" = "$2" ] && return 0
    sleep 1
    i=$((i + 1))
  done
  return 1
}

sim_launchd_pid() {
  local pid comm
  ps -axo pid=,comm= | while read -r pid comm; do
    [ "${comm##*/}" = launchd_sim ] || continue
    case "$(ps -o args= -p "$pid")" in *"Devices/$1/"*) echo "$pid" ;; esac
  done
}

# Shuts one device down, escalating when it does not obey: simctl, then its own launchd_sim process.
sim_shutdown() {
  local udid=$1 pid
  [ "$(sim_state "$udid")" = Shutdown ] && return 0
  run_timeout 40 xcrun simctl shutdown "$udid" >/dev/null 2>&1
  sim_wait_state "$udid" Shutdown 10 && return 0
  for pid in $(sim_launchd_pid "$udid"); do
    echo "    simctl shutdown did not finish; killing launchd_sim $pid of this device only"
    kill -9 "$pid" 2>/dev/null
  done
  sim_wait_state "$udid" Shutdown 30
}

sim_boot() {
  local udid=$1
  [ "$(sim_state "$udid")" = Booted ] || run_timeout 60 xcrun simctl boot "$udid" || return 1
  run_timeout 300 xcrun simctl bootstatus "$udid" -b >/dev/null || return 1
  [ "$(sim_state "$udid")" = Booted ]
}

# Restarts a simulator even while it is in use: the processes using it are stopped first.
sim_force_restart() {
  local udid=$1 pids pid
  if [ -z "$(sim_state "$udid")" ]; then
    echo "  error: no simulator $udid" >&2
    return 1
  fi
  echo "  force restart $udid ($(sim_name "$udid"))"
  pids=$(sim_clients "$udid")
  if [ -n "$pids" ]; then
    sim_describe_clients "$udid"
    if [ "$DRY_RUN" = 1 ]; then
      echo "    [dry-run] would stop the processes above, shut the device down and boot it"
      return 0
    fi
    for pid in $pids; do kill -TERM "$pid" 2>/dev/null; done
    sleep 3
    for pid in $(sim_clients "$udid"); do kill -9 "$pid" 2>/dev/null; done
  elif [ "$DRY_RUN" = 1 ]; then
    echo "    [dry-run] would shut the device down and boot it"
    return 0
  fi
  if ! sim_shutdown "$udid"; then
    echo "  error: $udid did not shut down. If no other simulator is in use, run" >&2
    echo "    killall -9 com.apple.CoreSimulator.CoreSimulatorService   (it stops EVERY simulator)" >&2
    return 1
  fi
  if sim_boot "$udid"; then
    echo "    restarted: $udid is Booted"
  else
    echo "  error: $udid did not boot" >&2
    return 1
  fi
}

in_list() { case ",$1," in *",$2,"*) return 0 ;; esac; return 1; }

sim_list() {
  local udid state name
  sim_devices Booted | while IFS="$(printf '\t')" read -r udid state name; do
    if sim_is_active "$udid"; then
      echo "  active  $udid  $name"
      sim_describe_clients "$udid"
    else
      echo "  idle    $udid  $name"
    fi
  done
}

# Shuts down every idle simulator, then restarts the ones wanted afterwards, with at most $max running.
sim_cleanup() {
  local keep="" restart="" max=2 running=0 udid state name booted chosen="" force="${FORCE_RESTART:-}"
  while [ $# -gt 0 ]; do
    case $1 in
      --keep) keep=$2; shift ;;
      --restart) restart=$2; shift ;;
      --max) max=$2; shift ;;
      --dry-run) DRY_RUN=1 ;;
      *) echo "unknown option: $1" >&2; return 2 ;;
    esac
    shift
  done
  booted=$(sim_devices Booted)
  # Devices that stay as they are: in use (and not force restarted) or kept by request.
  for udid in $(echo "$booted" | cut -f1); do
    if in_list "$force" "$udid"; then
      continue
    elif sim_is_active "$udid" || in_list "$keep" "$udid"; then
      echo "  keep    $udid $(sim_name "$udid") (in use or --keep)"
      sim_describe_clients "$udid"
      running=$((running + 1))
    fi
  done
  for udid in $(echo "$force" | tr ',' ' '); do
    sim_force_restart "$udid" || return 1
    running=$((running + 1))
  done
  # Without --restart, the idle simulators that were running are the candidates to restart.
  if [ -z "$restart" ]; then
    restart=$(echo "$booted" | cut -f1 | tr '\n' ',')
  fi
  for udid in $(echo "$booted" | cut -f1); do
    in_list "$force" "$udid" && continue
    in_list "$keep" "$udid" && continue
    sim_is_active "$udid" && continue
    if [ "$DRY_RUN" = 1 ]; then
      echo "  [dry-run] would shut down idle $udid $(sim_name "$udid")"
    elif sim_shutdown "$udid"; then
      echo "  shut down idle $udid $(sim_name "$udid")"
    else
      echo "  error: could not shut down $udid" >&2
    fi
  done
  for udid in $(echo "$restart" | tr ',' ' '); do
    [ "$running" -ge "$max" ] && break
    in_list "$force" "$udid" && continue
    in_list "$keep" "$udid" && continue
    sim_is_active "$udid" && continue
    chosen="$chosen $udid"
    running=$((running + 1))
  done
  for udid in $chosen; do
    if [ "$DRY_RUN" = 1 ]; then
      echo "  [dry-run] would boot $udid $(sim_name "$udid")"
    elif sim_boot "$udid"; then
      echo "  restarted $udid $(sim_name "$udid")"
    else
      echo "  error: $udid did not boot" >&2
    fi
  done
  if [ "$running" -gt "$max" ]; then
    echo "  warning: $running simulators stay running (more than $max) because they are in use or kept"
  fi
  state=$(sim_devices Booted)
  name=$(printf '%s' "$state" | grep -c .)
  echo "  running simulators now: $name"
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  command=${1:-}
  [ $# -gt 0 ] && shift
  case $command in
    list) sim_list ;;
    force-restart)
      [ $# -gt 0 ] || { echo "usage: $0 force-restart <UDID>..." >&2; exit 2; }
      status=0
      for udid in "$@"; do
        [ "$udid" = --dry-run ] && { DRY_RUN=1; continue; }
        sim_force_restart "$udid" || status=1
      done
      exit $status ;;
    cleanup) sim_cleanup "$@" ;;
    *) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
  esac
fi
