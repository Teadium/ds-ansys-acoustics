Add-Type @"
using System;
using System.Runtime.InteropServices;
public class CZ {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
"@
[System.Windows.Forms.SendKeys]::SendWait("^z")
Write-Output "ctrl+z"
