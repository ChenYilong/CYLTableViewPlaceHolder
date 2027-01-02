<#
.SYNOPSIS
  Frees RAM on a Windows development machine by stopping dev tools, idle emulators and heavy background apps.
  Documentation: docs/Free-RAM.md (Windows section).

.DESCRIPTION
  Stops: WeChat devtools (the mini program IDE, not the WeChat chat app), DevEco Studio (+ HarmonyOS emulator, hdc,
  hvigor), Android Studio, Gradle/Kotlin daemons, Android emulators that no session is using, watchman, Obsidian,
  Chrome, the Edge browser, opencode, minimax, bionic, TextExpander, DeepL, Typeless, Strata, llama-server, Copilot,
  JetBrains IDEs (matched by name or install folder), apps with "baidu" in the name or window title, the NVIDIA Overlay
  and the OneDrive sync. It closes every File Explorer window and restarts explorer.exe (the shell), then closes the
  windows Windows reopens.
  It never stops claude / Claude Code, Orca, git, or unrelated node/java processes: node and java are matched by command line.

  Shared lock: while another owner holds C:/w/heavy.lock (a directory with one text file "owner"), the emulator, IDE,
  Gradle/Kotlin/hvigor, Metro and watchman stops are skipped (-KeepHeavy is set for you) and -Restart is skipped too.
  The script never removes the lock. -ResetLock removes it, after it prints the owner.

  Run it ONLY when no session is debugging on an emulator. Use -KeepEmulator for an emulator a session is using.

.PARAMETER DryRun         List what would be stopped; stop nothing.
.PARAMETER KeepEmulator   Serials (for example emulator-5556) that stay running. All other Android emulators are stopped.
.PARAMETER Restart        Serial:AvdName pairs to boot after the cleanup, for example emulator-5556:Medium_Phone_API_37.0.
                          A restarted emulator is set to light mode (uimode night no). Before booting, any process that holds
                          the serial's console port is stopped, even one that -KeepEmulator kept.
.PARAMETER Dim            Set the brightness of every display to this percent (default: leave unchanged). A laptop panel is set
                          through WMI, other monitors through DDC/CI (scripts/free-ram-windows-display.ps1); a monitor without
                          DDC/CI is reported as not changed (use its buttons). Each display's old value is printed.
.PARAMETER NoExplorerRestart  Close the File Explorer windows but do not restart explorer.exe.
.PARAMETER SkipBrowsers   Keep Chrome and Edge running.
.PARAMETER KeepGradle     Keep Gradle/Kotlin java daemons (use while a build is running; stop idle ones with `gradlew --stop`-like tools by hand).
.PARAMETER KeepHeavy      Keep every heavy process: DevEco Studio, the HarmonyOS emulator, hdc, Android Studio, watchman, the Android
                          emulators and adb, Gradle/Kotlin/hvigor daemons, Metro. Set automatically while another owner holds the lock.
.PARAMETER KeepWeChat     Keep the WeChat devtools (the mini program IDE), for example while a live mini program session uses it.
.PARAMETER LockOwner      Prefix of the owner line of the lock this session holds, for example "free-ram-windows (orca task ...)".
                          The heavy stops and -Restart run while the lock starts with it.
.PARAMETER ResetLock      Print the owner of C:/w/heavy.lock and remove it. Nothing else runs. Use it only when the owner is gone.
.PARAMETER FreeDisk       PREVIEW ONLY: sizes of the model, LM Studio, Downloads and Chrome cache folders. Deletes nothing.
.PARAMETER OneDrive       PREVIEW ONLY: sizes of the OneDrive folders except Documents\GitHub (logical size and size stored on
                          this PC). Deletes nothing.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/free-ram-windows.ps1 -DryRun
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/free-ram-windows.ps1 -Restart emulator-5556:Medium_Phone_API_37.0 -Dim 1
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/free-ram-windows.ps1 -FreeDisk -OneDrive
#>
[CmdletBinding()]
param(
  [switch]$DryRun,
  [string[]]$KeepEmulator = @(),
  [string[]]$Restart = @(),
  [int]$Dim = -1,
  [switch]$SkipBrowsers,
  [switch]$KeepGradle,
  [switch]$NoExplorerRestart,
  [switch]$KeepHeavy,
  [switch]$KeepWeChat,
  [string]$LockOwner = '',
  [switch]$ResetLock,
  [switch]$FreeDisk,
  [switch]$OneDrive
)

$ErrorActionPreference = 'Continue'
# `powershell -File` passes "a,b" as one string: split the list parameters on commas.
$KeepEmulator = @($KeepEmulator | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
$Restart = @($Restart | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
$adb = Join-Path $sdk 'platform-tools\adb.exe'
$emulatorExe = Join-Path $sdk 'emulator\emulator.exe'

# Never stopped, whatever the rules below match: the sessions and the terminals that run this script.
$neverStop = @('Orca', 'claude', 'WindowsTerminal', 'mintty', 'bash', 'sh', 'pwsh', 'powershell', 'conhost')

# Shared heavy-job lock: a directory with one text file "owner" (docs/Free-RAM.md, "Shared heavy-job lock").
# PowerShell variable names are case-insensitive, so the owner text has its own name ($lockHolder).
$lockDir = 'C:/w/heavy.lock'
$lockHolder = $null
if (Test-Path -LiteralPath $lockDir) {
  $lockText = Get-Content -LiteralPath (Join-Path $lockDir 'owner') -Raw -ErrorAction SilentlyContinue
  $lockHolder = if ($lockText -and $lockText.Trim()) { $lockText.Trim() } else { '(no owner file)' }
}
$ownLock = [bool]($lockHolder -and $LockOwner -and $lockHolder.StartsWith($LockOwner, [StringComparison]::Ordinal))

# -ResetLock: print the owner, then remove the lock. Nothing else runs.
if ($ResetLock) {
  if (-not $lockHolder) { 'no heavy lock: nothing to reset'; exit 0 }
  "heavy lock $lockDir, owner: $lockHolder"
  if ($DryRun) { '[dry-run] would remove the lock'; exit 0 }
  Remove-Item -LiteralPath $lockDir -Recurse -Force
  'removed the heavy lock (its owner is printed above)'
  exit 0
}

# Another owner's lock: its job may be using the heavy processes and emulators, so they are kept.
if ($lockHolder -and -not $ownLock) {
  $KeepHeavy = $true
  "heavy lock held by another owner: $lockHolder"
  '  -> emulator, IDE, Gradle/Kotlin/hvigor, Metro and watchman stops are skipped; -Restart is skipped'
}

function Stop-Matching([string]$label, [scriptblock]$filter) {
  $found = @(Get-Process -ErrorAction SilentlyContinue | Where-Object $filter | Where-Object { $neverStop -notcontains $_.ProcessName })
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
if ($KeepWeChat) { 'kept WeChat devtools (-KeepWeChat: a live mini program session uses it)' } else {
  Stop-Matching 'WeChat devtools' { $_.ProcessName -match '^(wechatdevtools|\u5fae\u4fe1\u5f00\u53d1\u8005\u5de5\u5177)$' }
}
# IDEs, the HarmonyOS emulator and watchman: skipped while another owner holds the lock (-KeepHeavy).
if ($KeepHeavy) { 'kept DevEco Studio, the HarmonyOS emulator, hdc, Android Studio and watchman (heavy lock or -KeepHeavy)' } else {
  Stop-Matching 'DevEco Studio' { $_.ProcessName -cmatch '^devecostudio64$' }
  # -cmatch: the HarmonyOS emulator is Emulator.exe; a case-insensitive match would also stop Android's emulator.exe,
  # whatever -KeepEmulator says.
  Stop-Matching 'HarmonyOS emulator' { $_.ProcessName -cmatch '^Emulator$' }
  Stop-Matching 'hdc' { $_.ProcessName -cmatch '^hdc$' }
  Stop-Matching 'Android Studio' { $_.ProcessName -match '^studio(64)?$' }
  Stop-Matching 'watchman' { $_.ProcessName -match 'watchman' }
}
Stop-Matching 'Obsidian' { $_.ProcessName -match '^obsidian$' }
Stop-Matching 'opencode / minimax / bionic / TextExpander' { $_.ProcessName -match 'opencode|minimax|bionic|textexpander' }
Stop-Matching 'DeepL, Typeless, llama-server' { $_.ProcessName -match '^(deepl|typeless|llama-server)$' }
Stop-Matching 'Strata' { $_.ProcessName -match 'strata' }
Stop-Matching 'Copilot' { $_.ProcessName -match 'copilot' }
Stop-Matching 'JetBrains IDEs (by name or install folder)' { $_.ProcessName -match 'jetbrains' -or $_.Path -match '\\JetBrains\\' }
Stop-Matching 'apps with baidu in the name or window title' { $_.ProcessName -match 'baidu' -or $_.MainWindowTitle -match 'baidu' }
Stop-Matching 'NVIDIA Overlay' { $_.ProcessName -match '^NVIDIA (Overlay|Share)$' }
if (Get-Process -Name 'NVIDIA App' -ErrorAction SilentlyContinue) { 'note: NVIDIA App is running and was not stopped; it may start the NVIDIA Overlay again' }
Stop-Matching 'OneDrive (app and sync service)' { $_.ProcessName -match '^OneDrive' }
if (-not $SkipBrowsers) {
  # A browser a test uses (headless, remote debugging, or a profile under a worktree) is kept, and the Edge browser with it.
  $testBrowsers = @(Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -notmatch '--type=' -and $_.CommandLine -match '--headless|--remote-debugging-port|--user-data-dir=\S*(orca|workspaces|worktree)' })
  if ($testBrowsers) { "kept Chrome and Edge: $($testBrowsers.Count) browser(s) used by a test (headless, remote debugging or a worktree profile)" }
  else { Stop-Matching 'Chrome and Edge' { $_.ProcessName -match '^(chrome|msedge)$' } }
}

# 2. node and java: only the dev-tool daemons (matched by command line), never Claude Code or unrelated tools.
if ($KeepHeavy) { 'kept node, Gradle, Kotlin and hvigor daemons (heavy lock or -KeepHeavy)' } else {
  Stop-Matching 'DevEco/hvigor node' { $_.ProcessName -eq 'node' -and ((Get-CommandLine $_.Id) -match 'DevEco|hvigor|metro|react-native') }
  if (-not $KeepGradle) { Stop-Matching 'Gradle/Kotlin/hvigor java daemons' { $_.ProcessName -eq 'java' -and ((Get-CommandLine $_.Id) -match 'gradle|kotlin|hvigor') } } else { 'kept Gradle/Kotlin daemons (-KeepGradle)'; Stop-Matching 'hvigor java daemons' { $_.ProcessName -eq 'java' -and ((Get-CommandLine $_.Id) -match 'hvigor') } }
}

# Metro bundler (react-native start): kill the listeners of its ports (none with -KeepHeavy or the heavy lock).
if ($KeepHeavy) { 'kept Metro listeners (heavy lock or -KeepHeavy)' }
foreach ($port in $(if ($KeepHeavy) { @() } else { 8081, 8097, 8099 })) {
  foreach ($c in @(Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue)) {
    if ($DryRun) { "[dry-run] would stop Metro listener on port $port (pid $($c.OwningProcess))" }
    else { Stop-Process -Id $c.OwningProcess -Force -ErrorAction SilentlyContinue; "stopped Metro listener on port $port" }
  }
}

# 3. Android emulators: stop every serial that is not in -KeepEmulator.
if ($KeepHeavy) { 'kept Android emulators and adb (heavy lock or -KeepHeavy)' } elseif (Test-Path $adb) {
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
# Skipped while another owner holds the heavy lock: its job may be using the emulator.
foreach ($pair in $Restart) {
  $serial, $avd = $pair -split ':', 2
  if (-not $avd) { "skip '$pair': use serial:AvdName"; continue }
  if ($lockHolder -and -not $ownLock) { "skip restart of ${serial}: the heavy lock is held by $lockHolder"; continue }
  $port = ($serial -replace 'emulator-', '')
  if ($DryRun) {
    $holders = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(emulator|qemu-system-.*)\.exe$' -and $_.CommandLine -match "-ports?\s+$port\b" })
    "[dry-run] would start $avd as $serial and stop $($holders.Count) process(es) that hold port $port"
    continue
  }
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

# 7. PREVIEW ONLY (-FreeDisk, -OneDrive): sizes of folders that a later round may remove. This script deletes nothing here.
# "Logical" is the size of the files; "stored here" leaves out the cloud-only OneDrive files (attribute Offline).
function Get-FolderRow([string]$folder, [string]$path, [switch]$Flat) {
  if (-not (Test-Path -LiteralPath $path)) { return [pscustomobject]@{ Folder = $folder; Exists = 'no'; Logical = '-'; StoredHere = '-'; Path = $path } }
  $files = if ($Flat) { @(Get-ChildItem -LiteralPath $path -Force -File -ErrorAction SilentlyContinue) } else { @(Get-ChildItem -LiteralPath $path -Recurse -Force -File -ErrorAction SilentlyContinue) }
  $logical = ($files | Measure-Object -Property Length -Sum).Sum
  $stored = ($files | Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::Offline) } | Measure-Object -Property Length -Sum).Sum
  [pscustomobject]@{ Folder = $folder; Exists = 'yes'; Logical = ('{0:N2} GB' -f ($logical / 1GB)); StoredHere = ('{0:N2} GB' -f ($stored / 1GB)); Path = $path }
}

if ($FreeDisk) {
  'PREVIEW (-FreeDisk): nothing is deleted. Sizes per folder:'
  $rows = @(
    Get-FolderRow 'LM Studio models' "$HOME\.lmstudio\models"
    Get-FolderRow 'LM Studio (.lmstudio, includes the models above)' "$HOME\.lmstudio"
    Get-FolderRow 'LM Studio cache' "$HOME\.cache\lm-studio"
    Get-FolderRow 'LM Studio app data (Local)' "$env:LOCALAPPDATA\LM-Studio"
    Get-FolderRow 'LM Studio app data (Roaming)' "$env:APPDATA\LM Studio"
    Get-FolderRow 'Hugging Face cache (models)' "$HOME\.cache\huggingface"
    Get-FolderRow 'Ollama models' "$HOME\.ollama\models"
    Get-FolderRow 'Downloads' "$HOME\Downloads"
  )
  # Chrome: only the cache folders of each profile under User Data, never the profile itself.
  $chromeData = "$env:LOCALAPPDATA\Google\Chrome\User Data"
  foreach ($profileDir in @(Get-ChildItem -LiteralPath $chromeData -Directory -Force -ErrorAction SilentlyContinue)) {
    foreach ($cache in 'Cache', 'Code Cache', 'GPUCache') {
      $cachePath = Join-Path $profileDir.FullName $cache
      if (Test-Path -LiteralPath $cachePath) { $rows += Get-FolderRow "Chrome $cache ($($profileDir.Name))" $cachePath }
    }
  }
  $rows | Format-Table -AutoSize Folder, Exists, Logical, StoredHere, Path | Out-String -Width 300
}

if ($OneDrive) {
  'PREVIEW (-OneDrive): nothing is deleted. Every OneDrive folder except Documents\GitHub:'
  $od = $env:OneDrive
  if ($od -and (Test-Path -LiteralPath $od)) {
    $rows = @()
    $rows += Get-FolderRow 'OneDrive root (files directly in it)' $od -Flat
    foreach ($d in @(Get-ChildItem -LiteralPath $od -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'Documents' })) {
      $rows += Get-FolderRow "OneDrive\$($d.Name)" $d.FullName
    }
    $docs = Join-Path $od 'Documents'
    $rows += Get-FolderRow 'OneDrive\Documents (files directly in it)' $docs -Flat
    foreach ($d in @(Get-ChildItem -LiteralPath $docs -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'GitHub' })) {
      $rows += Get-FolderRow "OneDrive\Documents\$($d.Name)" $d.FullName
    }
    $rows | Format-Table -AutoSize Folder, Exists, Logical, StoredHere, Path | Out-String -Width 300
  } else { 'OneDrive folder not found ($env:OneDrive is not set or missing)' }
}

"Done. Tell the other sessions the emulators were restarted (see docs/Free-RAM.md)."
