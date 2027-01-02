# Free RAM on a development machine

How a developer frees RAM by hand: stop idle dev tools, idle emulators and heavy background apps, then restart only the
emulator the current task needs. This page has one section per operating system.

- [Windows](#windows) (written)
- [macOS](#macos) (written)

## Windows

Main script, in the repository root: [`free-ram-windows.ps1`](../free-ram-windows.ps1). It forwards its arguments to the
real script and a helper, which you can also run by hand:

| Script | What it does |
| --- | --- |
| [`scripts/free-ram-windows.ps1`](../scripts/free-ram-windows.ps1) | The cleanup itself (stop apps and daemons, stop idle emulators, restart File Explorer, restart the emulators a task needs) |
| [`scripts/free-ram-windows-display.ps1`](../scripts/free-ram-windows-display.ps1) | Set the brightness of every monitor through DDC/CI and print each old value |

### When to run it

Run it only when **no session is debugging on an emulator**. An emulator counts as active while any session installs,
runs or screenshots an app on it. Stopping an active emulator kills that session's test and its Gradle or hvigor build.
If one emulator is in use, keep it with `-KeepEmulator`.

### What it stops

| Group | Processes |
| --- | --- |
| WeChat mini program | WeChat devtools, the mini program IDE (all its processes; the WeChat chat app is not touched). Kept with `-KeepWeChat`; kept on 2027-01-03 because a live mini program session used it |
| HarmonyOS | DevEco Studio, the HarmonyOS emulator, `hdc`, hvigor `node` and `java` daemons. Skipped while another owner holds the heavy lock |
| Android | Android Studio, Gradle and Kotlin `java` daemons, every emulator not listed in `-KeepEmulator`, then the adb server. Skipped while another owner holds the heavy lock |
| React Native | watchman, Metro `node`, and whatever listens on the Metro ports 8081, 8097 and 8099. Skipped while another owner holds the heavy lock |
| Apps | Obsidian, Chrome and the Edge browser (not the WebView2 runtime that other apps use; Chrome is kept when a test browser runs: headless, remote debugging or a worktree profile), opencode, minimax, bionic, TextExpander, DeepL, Typeless, Strata, llama-server, Copilot (by name), JetBrains IDEs (by install folder), apps with "baidu" in the name or window title, the NVIDIA Overlay (`NVIDIA Share`), the OneDrive sync service |
| Windows shell | closes every File Explorer window, restarts `explorer.exe` (Windows starts it again; the script starts it only if it did not), then closes the windows Windows reopens |

`node` and `java` are matched by command line (DevEco, hvigor, Metro, Gradle, Kotlin), so Claude Code, git and unrelated
programs keep running.

### Run it by hand

Open PowerShell in the repository root.

1. Preview first. This stops nothing and lists what would be stopped:

   ```powershell
   powershell -ExecutionPolicy Bypass -File free-ram-windows.ps1 -DryRun
   ```

2. Clean up and boot the emulator the task needs (serial `emulator-5556`, AVD `Medium_Phone_API_37.0`). The script waits
   for boot and sets light mode (`uimode night no`):

   ```powershell
   powershell -ExecutionPolicy Bypass -File free-ram-windows.ps1 -Restart emulator-5556:Medium_Phone_API_37.0
   ```

3. Tell the other sessions the emulators were restarted, so a session that was waiting can start its debugging again.

### Options

| Option | Meaning |
| --- | --- |
| `-DryRun` | List what would be stopped; stop nothing. |
| `-KeepEmulator emulator-5556,emulator-5558` | These serials stay running; every other emulator is stopped. |
| `-Restart serial:Avd[,serial:Avd]` | Boot these emulators after the cleanup. |
| `-Dim 1` | Set every display to 1 %: a laptop panel through WMI, other monitors through DDC/CI (each old value is printed). A monitor without DDC/CI is reported and left as it is. |
| `-NoExplorerRestart` | Close the File Explorer windows but do not restart `explorer.exe`. |
| `-SkipBrowsers` | Keep Chrome and Edge running. |
| `-KeepGradle` | Keep Gradle and Kotlin daemons, for example while a build is running (hvigor daemons are still stopped). |
| `-KeepHeavy` | Keep every heavy process: DevEco Studio, the HarmonyOS emulator, `hdc`, Android Studio, watchman, the Android emulators and adb, Gradle, Kotlin and hvigor daemons, Metro. Set by the script itself while another owner holds the lock. |
| `-KeepWeChat` | Keep the WeChat devtools (the mini program IDE), for example while a live mini program session uses it. |
| `-LockOwner <prefix>` | The start of the owner line of the lock this session holds. While the lock starts with it, the heavy stops and `-Restart` run. |
| `-ResetLock` | Print the owner of `C:/w/heavy.lock`, then remove it. Nothing else runs. Use it only when the owner is gone. |
| `-FreeDisk` | PREVIEW ONLY: sizes of the LM Studio, model, Downloads and Chrome cache folders. Deletes nothing. |
| `-OneDrive` | PREVIEW ONLY: sizes of the OneDrive folders except `Documents\GitHub` (logical size and size stored on this PC). Deletes nothing. |

### Notes

- **Brightness:** a laptop panel accepts WMI; other monitors need DDC/CI, which some do not offer or have switched off in
  their menu. The script then says "not supported" and does nothing; dim that monitor with its buttons. To restore, run
  `scripts/free-ram-windows-display.ps1 -Percent 70`. On the test PC the one monitor ("Generic PnP Monitor") offered neither.
- **Emulator paths:** the script uses `ANDROID_HOME`, or `%LOCALAPPDATA%\Android\Sdk` when it is not set. Find AVD names
  with `emulator -list-avds`.
- **Emulator run rules:** stop the app and the emulator after every test; see
  [Testing, emulator run rules](instructions/testing.md).
- **Restart only what you need:** do not start `emulator-5558` or the HarmonyOS emulator unless the task uses it.
- **Restarting an emulator that is in use:** `-Restart` always ends the emulator first, whatever is running on it (a test, a
  screen recording, an `adb shell`). Before booting, it also stops any `emulator.exe` or `qemu-system-*.exe` that still
  holds the console port, so the same serial comes back. This is what the test record below exercises. Without `-Restart`
  an emulator not named in `-KeepEmulator` is stopped and stays stopped.
- **Shared lock:** the script never takes `C:/w/heavy.lock`; it reads the owner line. While another owner holds it, the heavy
  stops (see the table above) and `-Restart` are skipped, `-KeepHeavy` is set, and the script prints the owner. That owner
  is building or debugging: wait, or ask it. `-ResetLock` removes the lock, printing the owner first: use it only when the
  owner is gone. Orca and Claude sessions and the terminals that run the script are never stopped. See
  [Testing, emulator run rules](instructions/testing.md).
- **Encoding:** `scripts/free-ram-windows.ps1` is ASCII only on purpose (Windows PowerShell 5 reads a file without a
  byte order mark as ANSI); the Chinese process name of WeChat devtools is written as regex escapes.

### Test record (2026-12-02, Windows 11, Windows PowerShell 5.1, emulator API 37)

| Test | Result |
| --- | --- |
| Dry run (`-DryRun -Dim 1 -Restart ...`) | The old script did not list WeChat devtools (47 processes), but would have stopped 20 `msedgewebview2` processes of other apps; fixed, then the list matched the task |
| Force restart of `emulator-5556` while a screen recording and an endless `adb shell` ran on it (full cleanup, `-Restart`) | Pass: 34 s; old `qemu-system` process gone, both occupying `adb` processes ended, the same serial back, `sys.boot_completed=1`, light mode |
| Same, with `-KeepEmulator emulator-5556 -Restart emulator-5556:...` (adb is not asked to kill it) | Pass: 33 s; `emulator.exe` and `qemu-system` that held port 5556 were stopped by the script, the same serial came back |
| Full cleanup | Done: WeChat devtools (47 processes), DevEco Studio and `hdc`, Bionic, DevEco/hvigor/Metro `node`, Gradle and Kotlin `java` daemons stopped; File Explorer windows closed and the shell restarted by Windows with 0 windows left. Obsidian, Android Studio, Chrome and Edge were not running, so stopping them is not exercised |
| Dimming | Not verified: the monitor offers neither WMI nor DDC/CI |

Both test runs took `C:/w/heavy.lock` themselves and released only their own lock; the script does not use it.

### Task of 2027-01-02 (Windows)

The owner's task for this Windows PC, run on 2027-01-03. The coordinator session holds the verbatim text; the
requirements are listed here:

1. Record the task here, and extend the Windows tooling: the repository script, and helpers in `scripts/` if one script
   is not enough.
2. Run the Windows section on this machine. Do not run `..\CYLDeallocBlockExecutor\Free-RAM.ps1 -FreeDisk -Yes`: it does
   not exist here (checked `C:\Users\Chen Yilong\Documents\GitHub`, the OneDrive GitHub folder and `.orca\bots`). Use
   [`free-ram-windows.ps1`](../free-ram-windows.ps1).
3. Force-restart test: occupy an emulator on purpose, run the force-restart path, and verify that `adb devices` lists the
   serial again and `sys.boot_completed` is `1`. Use only an emulator that no live session uses.
4. Cleanup after the test: close the apps and services listed in the table above (each one after a check for a live job),
   stop the inactive emulators, restart the emulators the task needs, set every monitor to 10 %, and reset the emulator lock
   only when its owner is gone.
5. Disk previews (`-FreeDisk`, `-OneDrive`): preview only. The owner confirms any deletion; nothing is deleted.

Safety rules applied: no user file is deleted. Before each stop, the shared lock and the live Orca workers are checked.
While another owner holds the lock, the emulator, IDE, Gradle, hvigor, Metro and watchman stops are skipped and `-Restart`
is skipped. Orca, Claude, claude-mem and the terminals that run the script are never stopped.

Results (2027-01-03, by item):

| Item | Result |
| --- | --- |
| 1. Record the task; extend the tooling | Done. One script: `-KeepHeavy`, `-LockOwner`, `-KeepWeChat`, `-ResetLock`, `-FreeDisk`, `-OneDrive`, the new app stops, and the held-port list in the `-Restart` dry run. No helper file. Draft pull request [#151](https://github.com/ChenYilong/CYLTableViewPlaceHolder/pull/151), base `master`. |
| 2. Run the Windows section here | Done: dry runs, the force-restart test and the cleanup run. The command `..\CYLDeallocBlockExecutor\Free-RAM.ps1 -FreeDisk -Yes` was not used (it does not exist here). |
| 3. Force-restart test | Pass (test record below). The lock was free for this task from 06:34 to about 06:58 (the poll took it; the owner line was ours). Only `emulator-5556` was touched. |
| 4. Apps: closed | Chrome and Edge: 26 Chrome processes stopped (Edge not running). Copilot (`copilot-runtime`): 2 stopped. opencode: 3 stopped (no opencode agent was live in `orca worktree ps`). OneDrive: the sync service `OneDrive.Sync.Service` (1 process) stopped; the OneDrive app itself was not running, so it is not reported as closed. |
| 4. Apps: skipped | WeChat devtools: kept, a live mini program session (`Miniprogram liquid glass tabbar`) was active. DevEco Studio (5 processes), the HarmonyOS emulator, `hdc`, Android Studio, watchman, the Gradle/Kotlin/hvigor daemons, Metro and the Android emulators and adb: kept with `-KeepHeavy`, because live Windows workers were active and the lock had just been released. Closing them needs the owner's confirmation. The NVIDIA App (5 processes) is running and was not on the list; it may start the NVIDIA Overlay again. |
| 4. Apps: not running | DeepL, Typeless, llama-server, bionic, MiniMax, TextExpander, Obsidian, Edge, the NVIDIA Overlay (`NVIDIA Share`), baidu apps and JetBrains IDEs. Their stops are untested (TODO). Strata: no process named Strata; the folder `OneDrive\Documents\Strata` exists (0.00 GB, empty), so the app could not be identified. |
| 5. Emulators | Before the test: no emulator was attached (`adb devices` empty) and port 5556 was free. The test emulator (`emulator-5556`, `Medium_Phone_API_37.0`) was stopped after the test, as the emulator run rules require. No other emulator was stopped, and no emulator was restarted for the task beyond the test. |
| 6. Brightness 10 % | `display 1 (Generic PnP Monitor)`: was 100, set 10, read back 10 (verified). The built-in panel: no software brightness (WMI not supported). |
| 7. Lock | Taken by this task at 06:34:32 (owner line `free-ram-windows (orca task_8e38e4dc7f40)`), released at the end. Only this task's own lock was removed. Owners seen: `pr915-flutter-test2` (05:53:42), then `pr912-tests4` (06:10:53). `-ResetLock` was not used. |
| 8. Disk previews | Done, preview only (table above). Nothing deleted. |

#### Disk previews (2027-01-03, preview only, nothing deleted)

Sizes come from the script (`-FreeDisk -OneDrive -DryRun`): "logical" is the file size; "stored here" leaves out the
cloud-only OneDrive files.

| Folder | Result | Note for the owner |
| --- | --- | --- |
| LM Studio models (`~\.lmstudio\models`) | 0.00 GB (1 placeholder file) | No model files on this PC. |
| LM Studio (`~\.lmstudio`) | 6.30 GB | Mostly `extensions` (5.89 GB, 7,000 files) and `apps` (0.30 GB): runtime plugins, not models. Removing them breaks LM Studio; keep them unless the owner says otherwise. |
| LM Studio cache, `AppData\Local\LM-Studio`, `AppData\Roaming\LM Studio` | not present | - |
| Hugging Face cache (`~\.cache\huggingface`), Ollama models (`~\.ollama\models`) | 0.00 GB each | Empty. |
| Downloads (`~\Downloads`) | 0.00 GB (1 file) | - |
| Chrome caches (`User Data\Default`, `Guest Profile`: `Cache`, `Code Cache`, `GPUCache`) | Default: 0.25 + 0.31 + 0.01 GB; Guest: 0.00 GB | Only the cache folders; the profile is not touched. |
| OneDrive, all folders except `Documents\GitHub` | logical 234.51 GB, stored here 190.94 GB | Largest: `ai` 133.21 GB; `AUT Class` 82.52 GB logical (45.66 GB here); `Documents\AI-SOFTWARE` 7.67 GB; `Documents\linux` 6.07 GB logical, 0.00 GB here (cloud-only); `Documents\WeChat Files` 1.04 GB (chat data). |

Every OneDrive folder except `Documents\GitHub` (logical size / stored on this PC, GB):

| Folder | Logical | Stored here |
| --- | --- | --- |
| OneDrive root (files directly in it) | 0.02 | 0.00 |
| `ai` | 133.21 | 133.21 |
| `AUT Class` | 82.52 | 45.66 |
| `Microsoft Teams Chat Files` | 0.41 | 0.29 |
| `personal` | 0.89 | 0.45 |
| `Pictures` | 0.01 | 0.01 |
| `TC` | 0.06 | 0.00 |
| `文档` (folder name in Chinese) | 0.54 | 0.54 |
| `Apps`, `Attachments`, `Desktop`, `Documents - Cloud Computing`, `Microsoft Copilot Chat Files`, `Microsoft Teams` (Chinese-named folder), `Recordings` | 0.00 each | 0.00 each |
| `Documents` (files directly in it) | 0.06 | 0.06 |
| `Documents\adhd` | 1.65 | 1.65 |
| `Documents\AI-SOFTWARE` | 7.67 | 7.67 |
| `Documents\az204` | 0.02 | 0.00 |
| `Documents\linux` | 6.07 | 0.00 (cloud-only) |
| `Documents\Math` | 0.01 | 0.01 |
| `Documents\PowerShell` | 0.28 | 0.28 |
| `Documents\WeChat Files` | 1.04 | 1.04 |
| `Documents\win-x64-OpenRive-Setup` and ` (1)` | 0.06 each | 0.06 each |
| `Documents\Default Project`, `My Digital Editions`, `Python Scripts`, `READING`, `Strata` | 0.00 each | 0.00 each |
| Total (folders; loose files counted above) | 234.51 | 190.94 |

Deleting a file inside the OneDrive folder also deletes it from the cloud. To free the local space without losing data,
use "Free up space" in File Explorer (it makes the files cloud-only). The local figure is the one that "Free up space"
would free.

### Test record (2027-01-03, Windows 11, Windows PowerShell 5.1 and PowerShell 7.6)

| Check | Result |
| --- | --- |
| Script parses (PowerShell 7.6 and Windows PowerShell 5.1), all ASCII | Pass |
| `-DryRun -Dim 10` with the lock held by `pr915-flutter-test2`, then `pr912-tests4` | Pass: the heavy stops and `-Restart` were skipped, the lock owner was printed, nothing stopped |
| `-DryRun -LockOwner pr915-flutter-test2 -Restart emulator-5556:Medium_Phone_API_37.0` | Pass: the owner's own lock allows the restart; "would stop 0 process(es) that hold port 5556" (no emulator on port 5556) |
| `-DryRun -FreeDisk -OneDrive` | Pass: sizes printed above, nothing deleted |
| Force-restart test, before: `emulator-5556` booted with `emulator.exe -port 5556` (PID 254100, qemu PID 254736), occupied by an endless `adb -s emulator-5556 shell` loop (PID 260440); `adb devices` listed it | Set up. A `screenrecord` was started too, but it wrote no file, so the occupation is the `adb shell` loop only |
| Force-restart test, command: `free-ram-windows.ps1 -KeepHeavy -KeepWeChat -SkipBrowsers -NoExplorerRestart -LockOwner 'free-ram-windows (orca task_8e38e4dc7f40)' -Restart emulator-5556:Medium_Phone_API_37.0` | Pass in 65 s. The script stopped the launcher and qemu that held port 5556 (PIDs 254100 and 254736), booted the same serial, and set light mode. |
| Force-restart test, after: `adb devices` | Pass: `emulator-5556 device`; `sys.boot_completed` = `1`; new PIDs (emulator 206740, qemu 236000); the occupying `adb shell` loop (260440) had ended; `cmd uimode night` = `Night mode: no` |
| Emulator stopped after the test (run rules): `adb -s emulator-5556 emu kill`, then qemu exit | Pass: no emulator or qemu on port 5556 left; `adb devices` empty |
| Cleanup run: dry run, then `-KeepHeavy -KeepWeChat -Dim 10` | Pass: Chrome and Edge 26 processes stopped; File Explorer windows 0 after the restart; display 1 set to 10 (verified); the heavy group and WeChat devtools kept (reasons above) |

Force-restart test: pass (above). Score 100 for the restart path on an occupied emulator; the heavy-group stops stay TODO
(see the list at the end). Commands of the run, in order:

```powershell
# 1. Take the lock (only when mkdir succeeds; never remove another owner's lock):
New-Item -ItemType Directory 'C:/w/heavy.lock'
Set-Content 'C:/w/heavy.lock/owner' 'free-ram-windows (orca task_8e38e4dc7f40): emulator force-restart test, taken <date>'
# 2. Boot the test emulator (no cleanup), occupy it with adb, then force-restart it with the script:
Start-Process "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" '-avd','Medium_Phone_API_37.0','-port','5556','-no-snapshot-load','-no-boot-anim'
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" -s emulator-5556 shell 'while true; do sleep 1; done'   # keep running in its own terminal
powershell -ExecutionPolicy Bypass -File free-ram-windows.ps1 -KeepHeavy -KeepWeChat -SkipBrowsers -NoExplorerRestart -LockOwner 'free-ram-windows (orca task_8e38e4dc7f40)' -Restart emulator-5556:Medium_Phone_API_37.0
# 3. Verify: adb devices lists emulator-5556; getprop sys.boot_completed prints 1; the qemu process id changed.
# 4. Stop the test emulator (emulator run rules), then release only your own lock:
adb -s emulator-5556 emu kill
Remove-Item -Recurse 'C:/w/heavy.lock'   # only if the owner file is yours
```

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
| `apps` | Quits WeChat DevTools, DevEco Studio, Android Studio, Obsidian, Xcode (the IDE only), Chrome, OneDrive, DeepL, Typeless, Strata, CleanMyMac, Bionic, OpenCode, MiniMax Code, TextExpander, Llama, and every app whose name or bundle identifier contains `baidu`, `copilot` (also `coplit`) or `jetbrains` |
| `tools` | Android emulators (`adb emu kill`), HarmonyOS emulator, `hdc`, watchman, `llama-server` (also `llama serve`), OpenCode processes, Gradle / Kotlin / hvigor `java` daemons, Metro / hvigor / Bionic `node` daemons |
| `simulators` | Shuts down idle iOS simulators by UDID, then boots again up to 2 of the ones that were running; at most 2 run unless more are in use |
| `lock` | Shows the shared lock; resets it only with `--reset-lock` |
| `finder` | Closes every Finder window and restarts Finder |
| `display` | Mirrors every display to the main one and sets brightness to 10 % |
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
| `--brightness <0..1>` | Display brightness (default `0.1`, since 2026-12-12; it was `0.01`) |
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

### Task of 2026-12-12 (macOS)

The owner's task, as run on a Mac (the verbatim Chinese text is in [Task log](Task-Log.md)): with no session debugging on
a simulator, quit WeChat DevTools, DevEco Studio and its emulator, watchman, Gradle, Obsidian, Xcode, Android Studio and
its emulators, Chrome, CleanMyMac, OneDrive, DeepL, Typeless, Strata, Bionic, OpenCode, MiniMax Code, TextExpander,
`llama-server` and every app matching `baidu`, `copilot` or `jetbrains`; close the idle simulators and keep at most two
running; close all Finder windows and restart Finder; mirror the displays; reduce transparency; dim every display to 10 %;
reset the heavy-job lock; hide every iTerm2 window and keep iTerm2 running; then tell every Windows and macOS session that
the simulators were restarted.

```sh
./free-ram-macos.sh --dry-run --reset-lock     # check the list first
./free-ram-macos.sh --reset-lock               # run it (add --keep <UDID> for a simulator that is still needed)
```

- **Executable bit:** the four shell scripts were committed as `100644`, so `./free-ram-macos.sh` failed with "permission
  denied" and the lock step could not start. They are `100755` since 2026-12-12; `bash free-ram-macos.sh` always works.
- **OneDrive:** the app is `Microsoft OneDrive.app`; the old pattern `onedrive` matched only a bundle named exactly that.
- **Not covered:** apps that were not running on 2026-12-12 (Android Studio, DevEco Studio, Xcode and others) are matched
  by name only; their quitting stays untested, as in the 2026-11-30 record.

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

### Test record (2026-12-12, macOS 27.3, Xcode 27.2)

| Test | Result |
| --- | --- |
| Forced restart of a simulator held by a screen recording (`simctl io recordVideo`) and a console launch (`simctl launch --console-pty`) | Pass: 21 s; both holder processes stopped, `Booted` again; the other booted simulators were not touched |
| Full run (`./free-ram-macos.sh --reset-lock`, 19:00 to 19:04) | Done in 3.5 min: CleanMyMac X, Chrome, Obsidian, TextExpander, WeChat DevTools quit; watchman, `hdc`, three Android emulator processes and opencode stopped; five idle simulators shut down (one needed its `launchd_sim` killed after `simctl shutdown` hung), two booted again; Finder restarted with 0 windows; displays mirrored; the built-in display at 10 %, the external one not verified; Reduce transparency on; iTerm2 hidden and running; the lock was free |
| Dry run before it | The list matched the task. First finding: `./free-ram-macos.sh` failed with "permission denied" (mode `100644`); fixed |

All sessions on macOS and Windows were told the simulators were restarted. Not exercised again: quitting Android Studio,
DevEco Studio, Xcode, OneDrive, DeepL, Typeless, Strata, Bionic, MiniMax Code and apps matching `baidu`, `copilot` or
`jetbrains`, because none was running.

## TODO: Windows script gaps

Added to [`scripts/free-ram-windows.ps1`](../scripts/free-ram-windows.ps1) on 2027-01-03 (code, dry runs, the force-restart test and the cleanup run): apps
containing `baidu` (name or window title), OneDrive (the sync service), DeepL, Typeless, Strata, `Copilot`, JetBrains IDEs
(by install folder), `llama-server`, the NVIDIA Overlay, and `-ResetLock` with the owner printed first. Dimming every
display (`-Dim`) was already there. Score 60 for each until it is run.

TODO: none of DeepL, Typeless, Strata, `llama-server`, the NVIDIA Overlay, `baidu` or JetBrains was running on 2027-01-03, so
their stops are untested (score 60).
TODO: the OneDrive stop matched only the sync service (`OneDrive.Sync.Service.exe`); the OneDrive app was not running, so
the app itself is untested (score 60).
TODO: dimming is unverified on a monitor without DDC/CI (the test PC's only monitor). Check on a laptop panel or a monitor
with DDC/CI switched on.
TODO: the heavy group (DevEco Studio, the HarmonyOS emulator, `hdc`, Android Studio, watchman, Gradle, Kotlin, hvigor, Metro,
the Android emulators and adb) was kept on 2027-01-03 because live workers were active. Its stops are untested (score 60);
stop it when the owner confirms no HarmonyOS or Android job is running.
TODO: WeChat devtools was kept for a live mini program session. `-KeepWeChat` is its only guard, and its stop is untested (score 60).
TODO: Strata could not be identified (only an empty folder). The NVIDIA App was running; it may start the NVIDIA Overlay again (score 60).
TODO: `-FreeDisk` and `-OneDrive` are preview-only; any deletion waits for the owner's confirmation in a later round.
