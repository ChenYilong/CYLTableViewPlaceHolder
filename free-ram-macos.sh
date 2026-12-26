#!/bin/bash
# Frees RAM on a macOS development machine. Documentation: docs/Free-RAM.md (macOS).
#
#   ./free-ram-macos.sh --dry-run                       list what would happen; change nothing
#   ./free-ram-macos.sh                                 the full cleanup
#   ./free-ram-macos.sh --force-restart <UDID>[,UDID]   also restart these simulators although something uses them
#
# Options:
#   --keep <UDID,...>      leave these simulators running, untouched
#   --restart <UDID,...>   boot these after the cleanup (default: the idle ones that were running); at most 2 run
#   --max-sims <n>         how many simulators may run afterwards (default 2)
#   --only <steps>         comma list of: apps,tools,simulators,lock,finder,display,system,terminal
#   --skip <steps>         the same names, to leave out
#   --brightness <0..1>    display brightness (default 0.1, ten percent)
#   --reset-lock           also reset the shared heavy-job lock (only when no session is building or debugging)
#
# It never stops Claude Code, iTerm2, Terminal, git, or node / java processes that are not developer-tool daemons.
set -u

ROOT=$(cd "$(dirname "$0")" && pwd)
DRY_RUN=0
KEEP=""
RESTART=""
FORCE=""
MAX_SIMS=2
BRIGHTNESS=0.1
ONLY=""
SKIP=""
RESET_LOCK=0

while [ $# -gt 0 ]; do
  case $1 in
    --dry-run) DRY_RUN=1 ;;
    --reset-lock) RESET_LOCK=1 ;;
    --keep) KEEP=${2:?--keep needs UDIDs}; shift ;;
    --restart) RESTART=${2:?--restart needs UDIDs}; shift ;;
    --force-restart) FORCE=${2:?--force-restart needs UDIDs}; shift ;;
    --max-sims) MAX_SIMS=${2:?--max-sims needs a number}; shift ;;
    --brightness) BRIGHTNESS=${2:?--brightness needs 0..1}; shift ;;
    --only) ONLY=${2:?--only needs step names}; shift ;;
    --skip) SKIP=${2:?--skip needs step names}; shift ;;
    -h | --help) sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $1 (see --help)" >&2; exit 2 ;;
  esac
  shift
done

# shellcheck source=scripts/free-ram-macos-simulators.sh
. "$ROOT/scripts/free-ram-macos-simulators.sh"

wanted() {
  [ -n "$ONLY" ] && { in_list "$ONLY" "$1"; return; }
  ! in_list "$SKIP" "$1"
}

# --- Applications ------------------------------------------------------------------------------------------------

# Bundle names (without .app) to quit, matched case-insensitively against the whole name.
APP_NAMES='wechatwebdevtools|wechatdevtools|微信开发者工具|deveco-studio|devecostudio|android studio|obsidian|xcode|xcode-beta|google chrome|(microsoft )?onedrive|deepl|typeless|strata|cleanmymac.*|bionic|opencode|minimax code|textexpander|llama'
# Keywords: an app is quit when its bundle name or bundle identifier contains one ("coplit" is a common misspelling).
APP_KEYWORDS='baidu|copilot|coplit|jetbrains'
# Never quit, whatever the lists above say.
APP_PROTECTED='iterm|iterm2|terminal|claude|finder'

lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

# The outermost .app bundle of every running program, from the executable path only (never from arguments).
running_bundles() {
  # pgrep cannot print the full executable path.
  # shellcheck disable=SC2009  # the comment above: pgrep cannot print the full executable path.
  ps -axo comm= | grep '\.app/' | sed 's#\.app/.*#.app#' | grep '^/' | sort -u
}

bundle_id() { /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$1/Contents/Info.plist" 2>/dev/null; }

target_bundles() {
  local bundle name id
  running_bundles | while IFS= read -r bundle; do
    case $bundle in /System/*) continue ;; esac
    name=$(lower "$(basename "$bundle" .app)")
    id=$(lower "$(bundle_id "$bundle")")
    printf '%s' "$name" | grep -Eqx "$APP_PROTECTED" && continue
    if printf '%s' "$name" | grep -Eqx "$APP_NAMES" || printf '%s %s' "$name" "$id" | grep -Eq "$APP_KEYWORDS"; then
      echo "$bundle"
    fi
  done
}

# PIDs that belong to a bundle. For Xcode only the IDE itself: xcodebuild, simctl and the simulators also live inside
# Xcode.app and may be running another session's tests.
# One awk over one `ps`: a subprocess per system process made this take about a minute with 1400 processes.
bundle_pids() {
  local bundle=$1 mode=all
  case $(lower "$(basename "$bundle" .app)") in xcode | xcode-beta) mode=ide ;; esac
  ps -axo pid=,comm= | BUNDLE=$bundle MODE=$mode awk '
    {
      pid = $1
      sub(/^[ \t]*[0-9]+[ \t]+/, "")
      if (ENVIRON["MODE"] == "ide") { if ($0 == ENVIRON["BUNDLE"] "/Contents/MacOS/Xcode") print pid }
      else if (index($0, ENVIRON["BUNDLE"] "/") == 1) print pid
    }'
}

wait_gone() { # bundle seconds
  local i=0
  while [ "$i" -lt "$2" ]; do
    [ -z "$(bundle_pids "$1")" ] && return 0
    sleep 1
    i=$((i + 1))
  done
  return 1
}

# Asks the app to quit (so it can save), then signals what is left.
quit_bundle() {
  local bundle=$1 id pid
  id=$(bundle_id "$bundle")
  [ -n "$(bundle_pids "$bundle")" ] || return 0
  if [ "$DRY_RUN" = 1 ]; then
    echo "  [dry-run] would quit $(basename "$bundle" .app) ($(bundle_pids "$bundle" | grep -c .) process(es))"
    return 0
  fi
  [ -n "$id" ] && run_timeout 15 osascript -e "tell application id \"$id\" to quit" >/dev/null 2>&1
  if ! wait_gone "$bundle" 8; then
    for pid in $(bundle_pids "$bundle"); do kill -TERM "$pid" 2>/dev/null; done
    if ! wait_gone "$bundle" 6; then
      for pid in $(bundle_pids "$bundle"); do kill -9 "$pid" 2>/dev/null; done
    fi
  fi
  if wait_gone "$bundle" 3; then
    echo "  quit $(basename "$bundle" .app)"
  else
    echo "  warning: $(basename "$bundle" .app) is still running"
  fi
}

step_apps() {
  echo "== applications"
  local bundles
  bundles=$(target_bundles)
  [ -n "$bundles" ] || { echo "  none of the listed applications is running"; return; }
  echo "$bundles" | while IFS= read -r bundle; do quit_bundle "$bundle"; done
}

# --- Command-line tools and emulators ----------------------------------------------------------------------------

# "pid<TAB>label" for the developer tools to stop. Programs are chosen by executable name; arguments are read only for
# the candidates themselves (java, node, llama), so a shell that merely mentions one of these words is never matched.
tool_processes() {
  local pid comm base args
  ps -axo pid=,comm= | while read -r pid comm; do
    base=${comm##*/}
    case $base in
      qemu-system-* | emulator | emulator64-* | emulator-crash-service | netsimd) printf '%s\tAndroid emulator\n' "$pid" ;;
      Emulator) case $comm in *[Dd]ev[Ee]co* | *[Hh]uawei* | *OpenHarmony*) printf '%s\tHarmonyOS emulator\n' "$pid" ;; esac ;;
      hdc) printf '%s\thdc\n' "$pid" ;;
      watchman) printf '%s\twatchman\n' "$pid" ;;
      llama-server) printf '%s\tllama-server\n' "$pid" ;;
      llama)
        args=$(ps -o args= -p "$pid")
        case $args in *" serve"*) printf '%s\tllama-server (llama serve)\n' "$pid" ;; esac ;;
      opencode | opencode-cli | opencode-pty) printf '%s\topencode\n' "$pid" ;;
      java)
        args=$(ps -o args= -p "$pid")
        case $args in
          *GradleDaemon* | *GradleWrapperMain* | *KotlinCompileDaemon* | *kotlin-daemon* | *[Hh]vigor*)
            printf '%s\tGradle / Kotlin / hvigor daemon\n' "$pid" ;;
        esac ;;
      node)
        args=$(ps -o args= -p "$pid")
        case $args in
          *hvigor* | *"react-native start"* | *"react-native/cli.js start"* | *"expo start"* | *"/metro/"* | *lmstudio/apps/bionic*)
            printf '%s\tdeveloper-tool node daemon\n' "$pid" ;;
        esac ;;
    esac
  done
}

step_tools() {
  echo "== command-line tools and emulators"
  local adb="${ANDROID_HOME:-$HOME/Library/Android/sdk}/platform-tools/adb" serial list pid label mine
  if [ -x "$adb" ]; then
    for serial in $(run_timeout 20 "$adb" devices 2>/dev/null | awk '/^emulator-[0-9]+/ {print $1}'); do
      if [ "$DRY_RUN" = 1 ]; then
        echo "  [dry-run] would stop Android emulator $serial"
      else
        run_timeout 20 "$adb" -s "$serial" emu kill >/dev/null 2>&1 && echo "  stopped Android emulator $serial"
      fi
    done
  fi
  if command -v watchman >/dev/null 2>&1 && [ "$DRY_RUN" = 0 ]; then
    run_timeout 20 watchman shutdown-server >/dev/null 2>&1 && echo "  watchman server shut down"
  fi
  list=$(tool_processes)
  [ -n "$list" ] || { echo "  no listed tool is running"; return; }
  mine=" $(own_pids | tr '\n' ' ') "
  echo "$list" | while IFS="$(printf '\t')" read -r pid label; do
    case $mine in *" $pid "*) continue ;; esac
    if [ "$DRY_RUN" = 1 ]; then
      echo "  [dry-run] would stop $label (pid $pid)"
    elif kill -TERM "$pid" 2>/dev/null; then
      echo "  stopped $label (pid $pid)"
    fi
  done
  [ "$DRY_RUN" = 1 ] && return
  sleep 5
  tool_processes | while IFS="$(printf '\t')" read -r pid label; do
    kill -9 "$pid" 2>/dev/null && echo "  force killed $label (pid $pid)"
  done
  sleep 2
  tool_processes | while IFS="$(printf '\t')" read -r pid label; do
    echo "  warning: $label is running again (pid $pid): something restarts it"
  done
}

# --- Simulators --------------------------------------------------------------------------------------------------

step_simulators() {
  echo "== iOS simulators (at most $MAX_SIMS running afterwards)"
  local args=(--max "$MAX_SIMS")
  [ -n "$KEEP" ] && args+=(--keep "$KEEP")
  [ -n "$RESTART" ] && args+=(--restart "$RESTART")
  FORCE_RESTART=$FORCE DRY_RUN=$DRY_RUN sim_cleanup "${args[@]}"
}

step_lock() {
  echo "== shared heavy-job lock"
  if [ "$RESET_LOCK" = 1 ]; then
    DRY_RUN=$DRY_RUN "$ROOT/scripts/free-ram-macos-lock.sh" reset
  else
    "$ROOT/scripts/free-ram-macos-lock.sh" status
    echo "  left as it is (add --reset-lock to reset it)"
  fi
}

# --- Finder, displays, system settings, terminal -----------------------------------------------------------------

close_finder_windows() { run_timeout 20 osascript -e 'tell application "Finder" to close every window' >/dev/null 2>&1; }

step_finder() {
  echo "== Finder"
  if [ "$DRY_RUN" = 1 ]; then echo "  [dry-run] would close every Finder window and restart Finder"; return; fi
  # Close before the restart, or Finder restores the windows.
  close_finder_windows || echo "  warning: could not close the windows (allow Automation access for your terminal)"
  killall Finder 2>/dev/null && echo "  Finder restarted"
  sleep 4
  close_finder_windows
  echo "  Finder windows open now: $(run_timeout 20 osascript -e 'tell application "Finder" to count windows' 2>/dev/null || echo unknown)"
}

step_display() {
  echo "== displays"
  local helper="$ROOT/scripts/free-ram-macos-display.swift"
  if [ "$DRY_RUN" = 1 ]; then
    echo "  [dry-run] would mirror all displays and set brightness $BRIGHTNESS; now:"
    swift "$helper" status
    return
  fi
  swift "$helper" mirror
  swift "$helper" dim "$BRIGHTNESS"
}

step_system() {
  echo "== reduce transparency"
  if [ "$DRY_RUN" = 1 ]; then echo "  [dry-run] would turn Reduce transparency on"; return; fi
  defaults write com.apple.universalaccess reduceTransparency -bool true 2>/dev/null
  if [ "$(defaults read com.apple.universalaccess reduceTransparency 2>/dev/null)" = 1 ]; then
    echo "  Reduce transparency is on (apps opened from now on follow it)"
  else
    echo "  NOT changed: macOS protects this setting. Turn on System Settings > Accessibility > Display > Reduce transparency,"
    echo "  or give your terminal Full Disk Access and run: $0 --only system"
  fi
}

step_terminal() {
  echo "== iTerm2"
  if [ "$DRY_RUN" = 1 ]; then echo "  [dry-run] would hide every iTerm2 window (iTerm2 keeps running)"; return; fi
  # -a: macOS pgrep leaves out its own ancestors, and the script is usually run from iTerm2.
  if ! pgrep -a -x iTerm2 >/dev/null; then echo "  iTerm2 is not running"; return; fi
  # Hides the application, as Command-H does. It is never quit: the sessions inside it keep running.
  if run_timeout 20 osascript -e 'tell application "System Events" to set visible of process "iTerm2" to false' >/dev/null 2>&1; then
    echo "  iTerm2 hidden; it keeps running"
  else
    echo "  warning: could not hide iTerm2 (allow Accessibility and Automation access), press Command-H in iTerm2"
  fi
}

[ "$DRY_RUN" = 1 ] && echo "Dry run: nothing is changed."
# The terminal step runs last, so the output above it can be read while it runs.
for step in apps tools simulators lock finder display system terminal; do
  wanted "$step" && "step_$step"
done
echo "Done. Tell the other sessions that the simulators were restarted (docs/Free-RAM.md)."
