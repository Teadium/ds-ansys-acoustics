Add-Type @"
using System;
using System.Runtime.InteropServices;
public class DK2 {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
"@
[DK2]::keybd_event(0x2E, 0, 0, [UIntPtr]::Zero)
[DK2]::keybd_event(0x2E, 0, 2, [UIntPtr]::Zero)
Write-Output "del key"
