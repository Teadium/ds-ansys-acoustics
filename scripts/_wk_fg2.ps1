param([long]$h)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class FGX {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
}
"@
$p = [FGX]::GetForegroundWindow()
$pidv = 0; [FGX]::GetWindowThreadProcessId($p, [ref]$pidv) | Out-Null
Write-Output ("before fg hwnd=" + $p.ToInt64() + " pid=" + $pidv)
[FGX]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero)
[FGX]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)
[FGX]::ShowWindow([IntPtr]$h, 9) | Out-Null
[FGX]::BringWindowToTop([IntPtr]$h) | Out-Null
[FGX]::SetForegroundWindow([IntPtr]$h) | Out-Null
Start-Sleep -Milliseconds 300
$p2 = [FGX]::GetForegroundWindow()
Write-Output ("after fg hwnd=" + $p2.ToInt64())
