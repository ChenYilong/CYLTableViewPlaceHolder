<#
.SYNOPSIS
  Frees RAM on a Windows development machine by stopping dev tools, idle emulators and heavy background apps.
  Documentation: docs/Free-RAM.md (Windows section).

.DESCRIPTION
  Stops: WeChat devtools (the mini program IDE, not the WeChat chat app), DevEco Studio (+ HarmonyOS emulator, hdc,
  hvigor), Android Studio, Gradle/Kotlin daemons, Android emulators that no session is using, watchman, Obsidian,
  Chrome, the Edge browser, opencode, minimax, bionic, TextExpander. It closes every File Explorer window and restarts
  explorer.exe (the shell), then closes the windows Windows reopens.
  It never stops claude / Claude Code, git, or unrelated node/java processes: node and java are matched by command line.

  Run it ONLY when no session is debugging on an emulator. Use -KeepEmulator for an emulator a session is using.

.PARAMETER DryRun         List what would be stopped; stop nothing.
.PARAMETER KeepEmulator   Serials (for example emulator-5556) that stay running. All other Android emulators are stopped.
.PARAMETER Restart        Serial:AvdName pairs to boot after the cleanup, for example emulator-5556:Medium_Phone_API_37.0.
                          A restarted emulator is set to light mode (uimode night no).
.PARAMETER Dim            Set the brightness of every display to this percent (default: leave unchanged). A laptop panel is set
                          through WMI, other monitors through DDC/CI (scripts/free-ram-windows-display.ps1); a monitor without
                          DDC/CI is reported as not changed (use its buttons). Each display's old value is printed.
.PARAMETER NoExplorerRestart  Close the File Explorer windows but do not restart explorer.exe.
.PARAMETER SkipBrowsers   Keep Chrome and Edge running.
.PARAMETER KeepGradle     Keep Gradle/Kotlin java daemons (use while a build is running; stop idle ones with `gradlew --stop`-like tools by hand).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/free-ram-windows.ps1 -DryRun
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/free-ram-windows.ps1 -Restart emulator-5556:Medium_Phone_API_37.0 -Dim 1
#>
[CmdletBinding()]
param(
  [switch]$DryRun,
  [string[]]$KeepEmulator = @(),
  [string[]]$Restart = @(),
  [int]$Dim = -1,
  [switch]$SkipBrowsers,
  [switch]$KeepGradle,
  [switch]$NoExplorerRestart
)

$ErrorActionPreference = 'Continue'
# `powershell -File` passes "a,b" as one string: split the list parameters on commas.
$KeepEmulator = @($KeepEmulator | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
$Restart = @($Restart | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
$adb = Join-Path $sdk 'platform-tools\adb.exe'
$emulatorExe = Join-Path $sdk 'emulator\emulator.exe'

function Stop-Matching([string]$label, [scriptblock]$filter) {
  $found = @(Get-Process -ErrorAction SilentlyContinue | Where-Object $filter)
  if (-not $found) { return }
  foreach ($p in $found) {
    if ($DryRun) { "[dry-run] would stop $label : $($p.ProcessName) ($($p.Id))" }
    else { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
  }
  if (-not $DryRun) { "stopped $label ($($found.Count) process(es))" }
}

function Get-CommandLine([int]$id) {
  (Get-CimInstance Win32_Process -Filter "ProcessId=$id" -ErrorAction SilentlyContinue).CommandLine
}

# 1. Apps by name.
# The mini program IDE only. The Chinese name is written as regex escapes so the file does not depend on its encoding.
# Not a bare 'wechat': that would also close the WeChat chat app.
Stop-Matching 'WeChat devtools' { $_.ProcessName -match '^(wechatdevtools|\u5fae\u4fe1\u5f00\u53d1\u8005\u5de5\u5177)$' }
# -cmatch: the HarmonyOS emulator is Emulator.exe; a case-insensitive match would also stop Android's emulator.exe,
# whatever -KeepEmulator says.
Stop-Matching 'DevEco Studio and the HarmonyOS emulator' { $_.ProcessName -cmatch '^(devecostudio64|Emulator|hdc)$' }
Stop-Matching 'Android Studio' { $_.ProcessName -match '^studio(64)?$' }
Stop-Matching 'watchman' { $_.ProcessName -match 'watchman' }
Stop-Matching 'Obsidian' { $_.ProcessName -match '^obsidian$' }
Stop-Matching 'opencode / minimax / bionic / TextExpander' { $_.ProcessName -match 'opencode|minimax|bionic|textexpander' }
if (-not $SkipBrowsers) { Stop-Matching 'Chrome and Edge' { $_.ProcessName -match '^(chrome|msedge)$' } }

# 2. node and java: only the dev-tool daemons (matched by command line), never Claude Code or unrelated tools.
Stop-Matching 'DevEco/hvigor node' { $_.ProcessName -eq 'node' -and ((Get-CommandLine $_.Id) -match 'DevEco|hvigor|metro|react-native') }
if (-not $KeepGradle) { Stop-Matching 'Gradle/Kotlin/hvigor java daemons' { $_.ProcessName -eq 'java' -and ((Get-CommandLine $_.Id) -match 'gradle|kotlin|hvigor') } } else { 'kept Gradle/Kotlin daemons (-KeepGradle)'; Stop-Matching 'hvigor java daemons' { $_.ProcessName -eq 'java' -and ((Get-CommandLine $_.Id) -match 'hvigor') } }

# Metro bundler (react-native start): kill the listeners of its ports.
foreach ($port in 8081, 8097, 8099) {
  foreach ($c in @(Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue)) {
    if ($DryRun) { "[dry-run] would stop Metro listener on port $port (pid $($c.OwningProcess))" }
    else { Stop-Process -Id $c.OwningProcess -Force -ErrorAction SilentlyContinue; "stopped Metro listener on port $port" }
  }
}

# 3. Android emulators: stop every serial that is not in -KeepEmulator.
if (Test-Path $adb) {
  $serials = @(& $adb devices 2>$null | Select-String '^(emulator-\d+)\s+device' | ForEach-Object { $_.Matches[0].Groups[1].Value })
  foreach ($s in $serials) {
    if ($KeepEmulator -contains $s) { "kept $s (in -KeepEmulator)"; continue }
    if ($DryRun) { "[dry-run] would kill $s" } else { & $adb -s $s emu kill 2>$null | Out-Null; "killed $s" }
  }
  if (-not $DryRun) {
    Start-Sleep -Seconds 3
    # Leftovers of an emulator that did not exit (skipped when an emulator was kept).
    if ($KeepEmulator.Count -eq 0) { Stop-Matching 'emulator leftovers' { $_.ProcessName -match '^(emulator|emulator-crash-service|qemu-system-.*)$' }; & $adb kill-server 2>$null | Out-Null }
  }
}

# 4. Close every File Explorer window (the shell itself keeps running).
if ($DryRun) { "[dry-run] would close all File Explorer windows" }
else {
  function Close-ExplorerWindows {
    try { $shell = New-Object -ComObject Shell.Application; foreach ($w in @($shell.Windows())) { try { $w.Quit() } catch { Write-Verbose "window already closed" } } } catch { Write-Verbose "no shell windows" }
    Start-Sleep -Seconds 1
    try { @((New-Object -ComObject Shell.Application).Windows()).Count } catch { -1 }
  }
  $left = Close-ExplorerWindows
  "closed File Explorer windows (left: $left)"
  if (-not $NoExplorerRestart) {
    # Restart the shell: Windows normally starts it again by itself; start it only when it did not.
    Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 4
    if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe; Start-Sleep -Seconds 4; "explorer.exe started by the script" } else { "explorer.exe restarted by Windows" }
    # "Restore previous folder windows" may reopen folders: close them again.
    $left = Close-ExplorerWindows
    "File Explorer windows after the restart: $left"
  }
}

# 5. Optional: dim every display. A laptop panel through WMI, every monitor through DDC/CI.
if ($Dim -ge 0) {
  $pct = [Math]::Max(0, [Math]::Min(100, $Dim))
  if ($DryRun) { "[dry-run] would set every display to $pct%" }
  else {
    try {
      Get-CimInstance -Namespace root/WMI -ClassName WmiMonitorBrightnessMethods -ErrorAction Stop |
        Invoke-CimMethod -MethodName WmiSetBrightness -Arguments @{ Timeout = 0; Brightness = $pct } | Out-Null
      "built-in panel brightness set to $pct%"
    } catch { "built-in panel: no software brightness (WMI: not supported)" }
    & (Join-Path $PSScriptRoot 'free-ram-windows-display.ps1') -Percent $pct
  }
}

# 6. Restart the emulators this task needs, then wait for boot and force light mode.
foreach ($pair in $Restart) {
  $serial, $avd = $pair -split ':', 2
  if (-not $avd) { "skip '$pair': use serial:AvdName"; continue }
  if ($DryRun) { "[dry-run] would start $avd as $serial"; continue }
  $port = ($serial -replace 'emulator-', '')
  # Force the serial free first: an emulator that is in use, hung, or that adb no longer lists keeps its port, and a new
  # one would then take another serial. Only processes started with this console port are stopped.
  for ($try = 0; $try -lt 12; $try++) {
    $held = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(emulator|qemu-system-.*)\.exe$' -and $_.CommandLine -match "-ports?\s+$port\b" })
    if (-not $held) { break }
    foreach ($h in $held) { Stop-Process -Id $h.ProcessId -Force -ErrorAction SilentlyContinue; "stopped $($h.Name) ($($h.ProcessId)) that held port $port" }
    Start-Sleep -Seconds 2
  }
  Start-Process -FilePath $emulatorExe -ArgumentList '-avd', $avd, '-port', $port, '-no-snapshot-load', '-no-boot-anim' -WindowStyle Minimized
  & $adb start-server 2>$null | Out-Null
  $booted = $false
  for ($i = 0; $i -lt 60; $i++) {
    Start-Sleep -Seconds 5
    if (((& $adb -s $serial shell getprop sys.boot_completed 2>$null) -join '').Trim() -eq '1') { $booted = $true; break }
  }
  if ($booted) { & $adb -s $serial shell cmd uimode night no | Out-Null; "$serial booted ($avd), light mode" } else { "$serial did not finish booting in 5 minutes" }
}

"Done. Tell the other sessions the emulators were restarted (see docs/Free-RAM.md)."
