<#
.SYNOPSIS
  Sets the brightness of every monitor through DDC/CI (the monitor's own brightness control), and prints each old value.
  Helper of free-ram-windows.ps1; documentation: docs/Free-RAM.md (Windows section).

.PARAMETER Percent  0 to 100 of each monitor's own range (the monitor's minimum is not always black).
.PARAMETER DryRun   Only list the monitors and their current brightness.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/free-ram-windows-display.ps1 -DryRun
  powershell -ExecutionPolicy Bypass -File scripts/free-ram-windows-display.ps1 -Percent 1
  powershell -ExecutionPolicy Bypass -File scripts/free-ram-windows-display.ps1 -Percent 70   # restore
#>
[CmdletBinding()]
param([int]$Percent = 1, [switch]$DryRun)

Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class CylMonitors {
  [StructLayout(LayoutKind.Sequential)] struct RECT { public int l, t, r, b; }
  [StructLayout(LayoutKind.Sequential, Pack = 1, CharSet = CharSet.Unicode)]
  struct PHYS { public IntPtr h; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string desc; }
  delegate bool EnumProc(IntPtr m, IntPtr dc, ref RECT r, IntPtr d);
  [DllImport("user32.dll")] static extern bool EnumDisplayMonitors(IntPtr dc, IntPtr clip, EnumProc cb, IntPtr d);
  [DllImport("dxva2.dll")] static extern bool GetNumberOfPhysicalMonitorsFromHMONITOR(IntPtr m, out uint n);
  [DllImport("dxva2.dll")] static extern bool GetPhysicalMonitorsFromHMONITOR(IntPtr m, uint n, [Out] PHYS[] a);
  [DllImport("dxva2.dll")] static extern bool GetMonitorBrightness(IntPtr h, out uint min, out uint cur, out uint max);
  [DllImport("dxva2.dll")] static extern bool SetMonitorBrightness(IntPtr h, uint v);
  [DllImport("dxva2.dll")] static extern bool DestroyPhysicalMonitor(IntPtr h);

  public static List<string> Run(int percent, bool dry) {
    var lines = new List<string>(); int index = 0;
    EnumDisplayMonitors(IntPtr.Zero, IntPtr.Zero, delegate (IntPtr m, IntPtr dc, ref RECT r, IntPtr d) {
      uint n;
      if (!GetNumberOfPhysicalMonitorsFromHMONITOR(m, out n) || n == 0) { lines.Add("display " + (++index) + ": no physical monitor handle"); return true; }
      var a = new PHYS[n];
      if (!GetPhysicalMonitorsFromHMONITOR(m, n, a)) { lines.Add("display " + (++index) + ": cannot read the physical monitor"); return true; }
      foreach (var p in a) {
        index++; uint min, cur, max;
        string name = "display " + index + " (" + p.desc + ")";
        if (!GetMonitorBrightness(p.h, out min, out cur, out max)) { lines.Add(name + ": DDC/CI brightness not supported, use the monitor's buttons"); DestroyPhysicalMonitor(p.h); continue; }
        uint want = min + (uint)Math.Round((max - min) * percent / 100.0);
        if (dry) { lines.Add(name + ": now " + cur + " of " + min + ".." + max + " (dry run)"); DestroyPhysicalMonitor(p.h); continue; }
        bool ok = SetMonitorBrightness(p.h, want);
        uint after, x, y; GetMonitorBrightness(p.h, out x, out after, out y);
        lines.Add(name + ": was " + cur + ", set " + want + " of " + min + ".." + max + ", read back " + after + (ok && after == want ? " (verified)" : " (NOT verified)"));
        DestroyPhysicalMonitor(p.h);
      }
      return true;
    }, IntPtr.Zero);
    if (index == 0) lines.Add("no displays found");
    return lines;
  }
}
'@
[CylMonitors]::Run([Math]::Max(0, [Math]::Min(100, $Percent)), [bool]$DryRun)
