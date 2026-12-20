param([byte]$vk, [int]$times = 1)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class KK {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
"@
for ($i = 0; $i -lt $times; $i++) {
  [KK]::keybd_event($vk, 0, 0, [UIntPtr]::Zero)
  [KK]::keybd_event($vk, 0, 2, [UIntPtr]::Zero)
  Start-Sleep -Milliseconds 60
}
Write-Output ("keys " + $vk + " x" + $times)
