param([int]$x, [int]$y)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class DCK {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint dw, UIntPtr e);
}
"@
[DCK]::SetCursorPos($x, $y) | Out-Null
Start-Sleep -Milliseconds 120
[DCK]::mouse_event(2,0,0,0,[UIntPtr]::Zero); [DCK]::mouse_event(4,0,0,0,[UIntPtr]::Zero)
Start-Sleep -Milliseconds 90
[DCK]::mouse_event(2,0,0,0,[UIntPtr]::Zero); [DCK]::mouse_event(4,0,0,0,[UIntPtr]::Zero)
Write-Output ("dbl " + $x + "," + $y)
