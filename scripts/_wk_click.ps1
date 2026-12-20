param([int]$x, [int]$y)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class CK2 {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint dw, UIntPtr e);
}
"@
[CK2]::SetCursorPos($x, $y) | Out-Null
Start-Sleep -Milliseconds 150
[CK2]::mouse_event(2,0,0,0,[UIntPtr]::Zero)
[CK2]::mouse_event(4,0,0,0,[UIntPtr]::Zero)
Write-Output ("clicked " + $x + "," + $y)
