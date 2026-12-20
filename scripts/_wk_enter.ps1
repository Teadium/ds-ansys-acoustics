Add-Type @"
using System;
using System.Runtime.InteropServices;
public class ENT {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
"@
[ENT]::keybd_event(0x0D, 0, 0, [UIntPtr]::Zero)
[ENT]::keybd_event(0x0D, 0, 2, [UIntPtr]::Zero)
Write-Output "enter"
