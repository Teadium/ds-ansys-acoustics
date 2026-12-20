param([long]$h)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class GR { [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r); public struct RECT { public int L, T, R, B; } }
"@
$r = New-Object GR+RECT
[GR]::GetWindowRect([IntPtr]$h, [ref]$r) | Out-Null
Write-Output ($r.L.ToString() + "," + $r.T.ToString() + "," + $r.R.ToString() + "," + $r.B.ToString())
