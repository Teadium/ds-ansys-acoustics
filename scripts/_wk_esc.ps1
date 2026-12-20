Add-Type @"
using System;
using System.Runtime.InteropServices;
public class ES {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
"@
[ES]::keybd_event(0x1B, 0, 0, [UIntPtr]::Zero)
[ES]::keybd_event(0x1B, 0, 2, [UIntPtr]::Zero)
Write-Output "esc"
