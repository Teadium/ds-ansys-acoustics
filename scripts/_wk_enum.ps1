param([uint32]$targetPid)
Add-Type @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public class EW3 {
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr l);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr h, StringBuilder sb, int max);
  [DllImport("user32.dll")] public static extern int GetClassName(IntPtr h, StringBuilder sb, int max);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  public static System.Collections.Generic.List<string> Dump(uint target) {
    var res = new System.Collections.Generic.List<string>();
    EnumWindows((h, l) => {
      uint pid; GetWindowThreadProcessId(h, out pid);
      if (pid == target) {
        var t = new StringBuilder(512); GetWindowText(h, t, 512);
        var c = new StringBuilder(256); GetClassName(h, c, 256);
        res.Add(h.ToInt64() + " vis=" + IsWindowVisible(h) + " class=" + c.ToString() + " title=" + t.ToString());
      }
      return true;
    }, IntPtr.Zero);
    return res;
  }
}
"@
[EW3]::Dump($targetPid) | ForEach-Object { Write-Output $_ }
