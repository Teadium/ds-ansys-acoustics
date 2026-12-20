param([int]$x, [int]$y, [int]$waitMs = 1200)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class HV { [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y); }
"@
[HV]::SetCursorPos($x, $y) | Out-Null
Start-Sleep -Milliseconds $waitMs
Write-Output ("hover " + $x + "," + $y)
