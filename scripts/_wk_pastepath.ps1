Add-Type @"
using System;
using System.Runtime.InteropServices;
public class PP {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint dw, UIntPtr e);
}
"@
Set-Clipboard -Value 'D:dshansys_workmuffler1_air.stp'
[PP]::SetCursorPos(600, 515) | Out-Null
Start-Sleep -Milliseconds 150
[PP]::mouse_event(2,0,0,0,[UIntPtr]::Zero); [PP]::mouse_event(4,0,0,0,[UIntPtr]::Zero)
Start-Sleep -Milliseconds 200
[PP]::keybd_event(0x11,0,0,[UIntPtr]::Zero)
[PP]::keybd_event(0x41,0,0,[UIntPtr]::Zero); [PP]::keybd_event(0x41,0,2,[UIntPtr]::Zero)
[PP]::keybd_event(0x56,0,0,[UIntPtr]::Zero); [PP]::keybd_event(0x56,0,2,[UIntPtr]::Zero)
[PP]::keybd_event(0x11,0,2,[UIntPtr]::Zero)
Write-Output "pasted"
