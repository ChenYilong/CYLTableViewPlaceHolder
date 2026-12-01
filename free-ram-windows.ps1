<#
.SYNOPSIS
  Main entry for freeing RAM on a Windows development machine. It only forwards its arguments to
  scripts/free-ram-windows.ps1 (the macOS counterpart is free-ram-macos.sh). Documentation: docs/Free-RAM.md.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File free-ram-windows.ps1 -DryRun
#>
& (Join-Path $PSScriptRoot 'scripts/free-ram-windows.ps1') @args
exit $LASTEXITCODE
