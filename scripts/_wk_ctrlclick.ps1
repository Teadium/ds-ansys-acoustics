param([int]$x, [int]$y)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class CCK {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint dw, UIntPtr e);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
"@
[CCK]::SetCursorPos($x, $y) | Out-Null
Start-Sleep -Milliseconds 120
[CCK]::keybd_event(0x11, 0, 0, [UIntPtr]::Zero)
Start-Sleep -Milliseconds 80
[CCK]::mouse_event(2,0,0,0,[UIntPtr]::Zero); [CCK]::mouse_event(4,0,0,0,[UIntPtr]::Zero)
Start-Sleep -Milliseconds 80
[CCK]::keybd_event(0x11, 0, 2, [UIntPtr]::Zero)
Write-Output ("ctrl-clicked " + $x + "," + $y)
