param([int]$x1, [int]$y1, [int]$x2, [int]$y2)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class DR {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint dw, UIntPtr e);
}
"@
[DR]::SetCursorPos($x1, $y1) | Out-Null
Start-Sleep -Milliseconds 200
[DR]::mouse_event(2,0,0,0,[UIntPtr]::Zero)
Start-Sleep -Milliseconds 150
for ($i=1; $i -le 20; $i++) {
  $x = [int]($x1 + ($x2-$x1)*$i/20)
  $y = [int]($y1 + ($y2-$y1)*$i/20)
  [DR]::SetCursorPos($x, $y) | Out-Null
  Start-Sleep -Milliseconds 40
}
Start-Sleep -Milliseconds 300
[DR]::mouse_event(4,0,0,0,[UIntPtr]::Zero)
Write-Output ("dragged " + $x1 + "," + $y1 + " -> " + $x2 + "," + $y2)
