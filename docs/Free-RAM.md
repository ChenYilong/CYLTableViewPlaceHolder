# Free RAM on a development machine

How a developer frees RAM by hand: stop idle dev tools, idle emulators and heavy background apps, then restart only the
emulator the current task needs. This page has one section per operating system.

- [Windows](#windows) (written)
- [macOS](#macos) (written)

## Windows

Script: [`scripts/free-ram-windows.ps1`](../scripts/free-ram-windows.ps1)

### When to run it

Run it only when **no session is debugging on an emulator**. An emulator counts as active while any session installs,
runs or screenshots an app on it. Stopping an active emulator kills that session's test and its Gradle or hvigor build.
If one emulator is in use, keep it with `-KeepEmulator`.

### What it stops

| Group | Processes |
| --- | --- |
| WeChat mini program | WeChat devtools (all processes) |
| HarmonyOS | DevEco Studio, the HarmonyOS emulator, `hdc`, hvigor `node` and `java` daemons |
| Android | Android Studio, Gradle and Kotlin `java` daemons, every emulator not listed in `-KeepEmulator`, then the adb server |
| React Native | watchman, Metro `node`, and whatever listens on the Metro ports 8081, 8097 and 8099 |
| Apps | Obsidian, Chrome, Edge (and WebView2), opencode, minimax, bionic, TextExpander |
| Windows shell | closes every File Explorer window (`explorer.exe` is not killed) |

`node` and `java` are matched by command line (DevEco, hvigor, Metro, Gradle, Kotlin), so Claude Code, git and unrelated
programs keep running.

### Run it by hand

Open PowerShell in the repository root.

1. Preview first. This stops nothing and lists what would be stopped:

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/free-ram-windows.ps1 -DryRun
   ```

2. Clean up and boot the emulator the task needs (serial `emulator-5556`, AVD `Medium_Phone_API_37.0`). The script waits
   for boot and sets light mode (`uimode night no`):

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/free-ram-windows.ps1 -Restart emulator-5556:Medium_Phone_API_37.0
   ```

3. Tell the other sessions the emulators were restarted, so a session that was waiting can start its debugging again.

### Options

| Option | Meaning |
| --- | --- |
| `-DryRun` | List what would be stopped; stop nothing. |
| `-KeepEmulator emulator-5556,emulator-5558` | These serials stay running; every other emulator is stopped. |
| `-Restart serial:Avd[,serial:Avd]` | Boot these emulators after the cleanup. |
| `-Dim 1` | Set the built-in display brightness to 1 %. |
| `-SkipBrowsers` | Keep Chrome and Edge running. |
| `-KeepGradle` | Keep Gradle and Kotlin daemons, for example while a build is running (hvigor daemons are still stopped). |

### Notes

- **Brightness:** only laptop panels accept software brightness. An external monitor answers "Not supported"; dim it
  with the monitor buttons.
- **Emulator paths:** the script uses `ANDROID_HOME`, or `%LOCALAPPDATA%\Android\Sdk` when it is not set. Find AVD names
  with `emulator -list-avds`.
- **Emulator run rules:** stop the app and the emulator after every test; see
  [Testing, emulator run rules](instructions/testing.md).
- **Restart only what you need:** do not start `emulator-5558` or the HarmonyOS emulator unless the task uses it.

## macOS

Main script, in the repository root: [`free-ram-macos.sh`](../free-ram-macos.sh). It calls three helpers that you can
also run by hand:

| Script | What it does |
| --- | --- |
| [`scripts/free-ram-macos-simulators.sh`](../scripts/free-ram-macos-simulators.sh) | List simulators as active or idle, force restart one that is in use, shut down idle ones |
| [`scripts/free-ram-macos-lock.sh`](../scripts/free-ram-macos-lock.sh) | The shared heavy-job lock: status, acquire, release, reset |
| [`scripts/free-ram-macos-display.swift`](../scripts/free-ram-macos-display.swift) | Mirror or separate the displays, set their brightness |

### When to run it

Run it only when **no session is debugging on a simulator or emulator**. It closes apps and developer-tool daemons that
other sessions on this Mac may be using, including every Gradle, Kotlin and hvigor daemon. Save your work in the apps
first: each app is asked to quit, and is terminated, then killed, if it has not quit within a few seconds, so unsaved
changes can be lost.

A simulator is **active** while an `xcodebuild`, `xctest`, `simctl` or `axe` process names it. The script never stops
an active simulator unless you name it in `--force-restart`. **Limit:** a session that is between two commands has no
such process, so its simulator looks idle. Protect it with `--keep`.

### What it stops and changes

| Step (`--only` / `--skip` name) | Action |
| --- | --- |
| `apps` | Quits WeChat DevTools, DevEco Studio, Android Studio, Obsidian, Xcode (the IDE only), Chrome, OneDrive, CleanMyMac, Bionic, OpenCode, MiniMax Code, TextExpander, Llama, and every app whose name or bundle identifier contains `baidu`, `copilot` (also `coplit`) or `jetbrains` |
| `tools` | Android emulators (`adb emu kill`), HarmonyOS emulator, `hdc`, watchman, `llama-server` (also `llama serve`), OpenCode processes, Gradle / Kotlin / hvigor `java` daemons, Metro / hvigor / Bionic `node` daemons |
| `simulators` | Shuts down idle iOS simulators by UDID, then boots again up to 2 of the ones that were running; at most 2 run unless more are in use |
| `lock` | Shows the shared lock; resets it only with `--reset-lock` |
| `finder` | Closes every Finder window and restarts Finder |
| `display` | Mirrors every display to the main one and sets brightness to 1 % |
| `system` | Turns on Reduce transparency |
| `terminal` | Hides every iTerm2 window (like Command-H). iTerm2 and its sessions keep running |

It never stops Claude Code, iTerm2, Terminal, git, or other `node` and `java` programs. Apps are found by the path of the
running program, not by searching command lines, so a shell whose command mentions one of these words is left alone.
Only `Xcode.app/Contents/MacOS/Xcode` counts as Xcode: `xcodebuild` and the simulators keep running. Ollama is not on
the list.

### Run it by hand

Open a terminal and go to the repository root.

1. Preview. This changes nothing:

   ```sh
   ./free-ram-macos.sh --dry-run
   ```

2. See which simulators are in use:

   ```sh
   scripts/free-ram-macos-simulators.sh list
   ```

3. Run the cleanup. Add `--keep <UDID>` for a simulator another session still needs, and `--reset-lock` only when
   nothing is building or debugging:

   ```sh
   ./free-ram-macos.sh --reset-lock
   ```

4. Tell the other sessions on macOS and Windows that the simulators were restarted, so a session that was waiting can
   debug again.

The first run may ask you to allow your terminal to control Finder and System Events (System Settings > Privacy &
Security > Automation and Accessibility). A sandboxed agent shell cannot run the script: it needs to signal other
processes and send Apple events.

### Force restart a simulator that is in use

```sh
scripts/free-ram-macos-simulators.sh force-restart <UDID>
# or as part of the full cleanup
./free-ram-macos.sh --force-restart <UDID>
```

This **kills whatever is using that simulator**, for example a running test. In order, it:

1. stops the `xcodebuild`, `xctest`, `simctl` and `axe` processes that name the UDID (TERM, then KILL);
2. runs `simctl shutdown` with a time limit;
3. if that hangs, kills only that device's `launchd_sim`;
4. boots it and waits for `simctl bootstatus`.

Other simulators are not touched. If the device still does not shut down, the script stops and prints the command that
restarts CoreSimulatorService; it does not run it, because that stops every simulator.

### Options

| Option | Meaning |
| --- | --- |
| `--dry-run` | List what would happen; change nothing |
| `--keep <UDID,...>` | Leave these simulators running |
| `--restart <UDID,...>` | Boot these after the cleanup |
| `--force-restart <UDID,...>` | Restart these even while they are in use |
| `--max-sims <n>` | How many simulators may run afterwards (default 2) |
| `--reset-lock` | Reset the shared heavy-job lock |
| `--brightness <0..1>` | Display brightness (default `0.01`) |
| `--only <steps>`, `--skip <steps>` | Run, or leave out, some steps |

### Shared heavy-job lock

Same logic as the Windows sessions' `C:/w/heavy.lock` (written rule: "Heavy Gradle/hvigor jobs take the lock
C:/w/heavy.lock (mkdir); never remove a lock you did not create", in the
[hand-over document](todo/20261104/Handover-Merge-Open-PRs-Publish-Packages-Close-Port-Gaps.md); the other details are
the Windows session's practice, as it described them on 2026-11-30). The macOS path is `/tmp/cyl/heavy.lock`
(override: `CYL_HEAVY_LOCK`).

- The lock is a **directory** created with `mkdir` (no `-p`), with one text file `owner`:
  `<session>: <what>, taken <date>`.
- Held means the directory exists. A waiting session retries every 10 seconds, for about 45 minutes by default.
- A session releases only its own lock. No age makes a lock stale.
- `reset` removes anybody's lock and prints the owner first. It is a developer's action, for the moment when nothing
  is running, so the cleanup does it only with `--reset-lock`.

```sh
scripts/free-ram-macos-lock.sh acquire "my session: iOS tests"
scripts/free-ram-macos-lock.sh release "my session"
scripts/free-ram-macos-lock.sh status
```

### Notes

- **Brightness:** it uses a private macOS interface. The built-in display accepts it. An external monitor may accept
  the call without reporting its brightness; the script then says "NOT verified": check it and use its buttons.
- **Mirroring:** it lasts for the login session. Undo it with
  `swift scripts/free-ram-macos-display.swift unmirror`. Restore brightness with the keyboard keys.
- **Reduce transparency:** macOS may protect the setting. The script reads it back and tells you when it did not change.
- **Services that come back:** `opencode serve --service` is a background service that `launchd` starts again right
  after it is stopped. The script does not uninstall services; turn it off in OpenCode if you want it gone.
- **Simulator limit:** simulators in use are never stopped to reach the limit of 2; the script warns instead.

### Test record (2026-11-30, macOS 27.3, Xcode 27.2)

| Test | Result |
| --- | --- |
| Forced restart of a simulator held by a screen recording, a console app launch and a running `xcodebuild test` | Pass: about 20 s; all three stopped (the test ended with `BUILD INTERRUPTED`); `Booted` again; another simulator in use was not touched |
| Forced restart while `simctl shutdown` hangs (a stand-in `xcrun`) | Pass: 65 s; only that device's `launchd_sim` was killed; `Booted` again |
| Lock: second acquire, release by another name or by a prefix of the owner's name, reset | Pass: only the owner releases; reset prints the owner |
| Full run | Done: listed apps quit, Finder restarted with 0 windows, displays mirrored, built-in display at 1 %, Reduce transparency on, iTerm2 hidden and running (after the `pgrep` fix below, by rerunning that step). The run ended with 3 simulators running and a warning: the forced one and two in use by other sessions; one of those had stopped a few minutes later, leaving 2. External display brightness not verified. `opencode serve --service` came back |

The first full run was stopped after about 11 minutes: finding an app's processes started several subprocesses for each
of about 1,400 system processes. It now uses one `awk` (about 1 second). The full run also showed that macOS `pgrep`
hides the iTerm2 that the script runs in; it now uses `pgrep -a`. No app matching `baidu`, `copilot` or `jetbrains`,
no OneDrive, CleanMyMac, WeChat DevTools, Android Studio, Obsidian, Xcode, Android emulator or HarmonyOS emulator was
seen running, so quitting those has not been exercised.

## TODO: Windows script gaps

The task of 2026-11-30 lists these for every machine; [`scripts/free-ram-windows.ps1`](../scripts/free-ram-windows.ps1)
does not have them yet (owner of the file: a Windows session): apps containing `baidu`, OneDrive, apps containing
`Copilot`, apps containing `jetbrains` (beyond Android Studio), `llama-server`, dimming every display, and an explicit
lock reset for `C:/w/heavy.lock` with the owner line printed first.
