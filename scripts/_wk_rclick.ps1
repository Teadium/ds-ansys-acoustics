param([int]$x, [int]$y)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class RCK2 {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint dw, UIntPtr e);
}
"@
[RCK2]::SetCursorPos($x, $y) | Out-Null
Start-Sleep -Milliseconds 120
[RCK2]::mouse_event(8,0,0,0,[UIntPtr]::Zero)
Start-Sleep -Milliseconds 60
[RCK2]::mouse_event(16,0,0,0,[UIntPtr]::Zero)
Write-Output ("rclick " + $x + "," + $y)
