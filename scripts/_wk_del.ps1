param([int]$x, [int]$y)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class DELK {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint dw, UIntPtr e);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
"@
[DELK]::SetCursorPos($x, $y) | Out-Null
Start-Sleep -Milliseconds 150
[DELK]::mouse_event(2,0,0,0,[UIntPtr]::Zero); [DELK]::mouse_event(4,0,0,0,[UIntPtr]::Zero)
Start-Sleep -Milliseconds 300
[DELK]::keybd_event(0x2E, 0, 0, [UIntPtr]::Zero)
[DELK]::keybd_event(0x2E, 0, 2, [UIntPtr]::Zero)
Write-Output ("clicked-deleted " + $x + "," + $y)
