param(
  [string]$Out = "clip.mp4",
  [int]$Seconds = 20,
  [int]$PreWait = 3,
  # schedule: "t:key:holdMs,t:key:holdMs" t in seconds after record start. keys: ENTER,UP,DOWN,LEFT,RIGHT, or a letter
  [string]$Keys = "",
  [string]$Snap = "",
  [string]$Ares = "C:/Users/Byron/Downloads/ares-v148/ares.exe"   # comma list of seconds at which to save PNG snapshots
)
$ErrorActionPreference = "Continue"
Add-Type @"
using System; using System.Runtime.InteropServices;
public class K {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint code, uint type);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  public static void Down(byte vk, bool ext){ keybd_event(vk,(byte)MapVirtualKey(vk,0), ext?1u:0u, UIntPtr.Zero); }
  public static void Up(byte vk, bool ext){ keybd_event(vk,(byte)MapVirtualKey(vk,0), (ext?1u:0u)|2u, UIntPtr.Zero); }
}
"@
$vk = @{ ENTER=0x0D; UP=0x26; DOWN=0x28; LEFT=0x25; RIGHT=0x27 }
$rom = "C:\Users\Byron\.gemini\antigravity\scratch\mandy\sgdk-build\out\rom.bin"
$p = Start-Process $Ares -ArgumentList "--system `"Mega Drive`" `"$rom`"" -PassThru
Start-Sleep -Milliseconds 1500
$p.Refresh(); [K]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
Start-Sleep -Seconds $PreWait
$p.Refresh(); $title = "hwnd=" + $p.MainWindowHandle
$ff = Start-Process ffmpeg -ArgumentList "-y -loglevel error -f gdigrab -draw_mouse 0 -framerate 30 -t $Seconds -i $title -vf crop=trunc(iw/2)*2:trunc(ih/2)*2 -c:v libx264 -pix_fmt yuv420p -crf 20 `"$Out`"" -PassThru -NoNewWindow
$start = Get-Date
$events = @()
if ($Keys) { foreach ($e in $Keys.Split(',')) { $a = $e.Split(':'); $events += [pscustomobject]@{t=[double]$a[0]; k=$a[1]; h=[int]$a[2]; done=$false} } }
$snaps = @(); if ($Snap) { $snaps = $Snap.Split(',') | ForEach-Object { [pscustomobject]@{t=[double]$_; done=$false} } }
while (((Get-Date) - $start).TotalSeconds -lt $Seconds + 0.5) {
  $now = ((Get-Date) - $start).TotalSeconds
  foreach ($ev in $events) { if (-not $ev.done -and $now -ge $ev.t) {
      $ev.done = $true; $code = if ($vk.ContainsKey($ev.k)) { $vk[$ev.k] } else { [byte][char]$ev.k.ToUpper() }
      $ext = $ev.k -in 'UP','DOWN','LEFT','RIGHT'
      [K]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
      [K]::Down([byte]$code, $ext); Start-Sleep -Milliseconds $ev.h; [K]::Up([byte]$code, $ext) } }
  foreach ($sn in $snaps) { if (-not $sn.done -and $now -ge $sn.t) { $sn.done = $true
      $png = [IO.Path]::ChangeExtension($Out, $null).TrimEnd('.') + "_t$([int]$sn.t).png"
      Start-Process ffmpeg -ArgumentList "-y -loglevel error -f gdigrab -draw_mouse 0 -i $title -frames:v 1 `"$png`"" -NoNewWindow } }
  Start-Sleep -Milliseconds 30
}
$ff.WaitForExit(15000) | Out-Null
Stop-Process -Id $p.Id -ErrorAction SilentlyContinue
"title=$title"
