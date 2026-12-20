Add-Type @"
using System;
using System.Runtime.InteropServices;
public class CA {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
"@
[CA]::keybd_event(0x11,0,0,[UIntPtr]::Zero)
[CA]::keybd_event(0x41,0,0,[UIntPtr]::Zero); [CA]::keybd_event(0x41,0,2,[UIntPtr]::Zero)
[CA]::keybd_event(0x11,0,2,[UIntPtr]::Zero)
Write-Output "ctrl+a"
