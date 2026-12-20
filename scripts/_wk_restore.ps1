param([long]$h)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class RS {
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
}
"@
[RS]::ShowWindow([IntPtr]$h, 9) | Out-Null
[RS]::BringWindowToTop([IntPtr]$h) | Out-Null
[RS]::SetForegroundWindow([IntPtr]$h) | Out-Null
Write-Output "restored"
