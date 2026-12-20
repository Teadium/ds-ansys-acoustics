Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WHU {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, int dw, UIntPtr e);
}
"@
[WHU]::SetCursorPos(400, 320) | Out-Null
Start-Sleep -Milliseconds 200
for ($i = 0; $i -lt 15; $i++) { [WHU]::mouse_event(0x0800, 0, 0, 120, [UIntPtr]::Zero); Start-Sleep -Milliseconds 100 }
Write-Output "wheelup done"
