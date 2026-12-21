param(
  [string]$Out = "clip.mp4",
  [int]$Seconds = 20,
  [int]$PreWait = 3,
  # schedule: "t:keyOrChord:holdMs,..." where keyOrChord can use '+' for simultaneous chords (e.g. Z+X, X+C).
  # t is seconds after record start. Named keys: ENTER,UP,DOWN,LEFT,RIGHT; or single letters A-Z.
  [string]$Keys = "",
  [string]$Snap = "",
  [string]$Ares = "C:/Users/Byron/Downloads/ares-v148/ares.exe",
  [string]$Rom = "C:\Users\Byron\.gemini\antigravity\scratch\mandy\sgdk-build\out\rom.bin"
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
$actions = New-Object System.Collections.Generic.List[object]
if ($Keys) {
  foreach ($e in $Keys.Split(',')) {
    $e = $e.Trim(); if (-not $e) { continue }
    $a = $e.Split(':')
    $t0 = [double]$a[0]
    $hold = [int]$a[2] / 1000.0
    foreach ($kn in $a[1].Split('+')) {
      $kUpper = $kn.Trim().ToUpper()
      $code = if ($vk.ContainsKey($kUpper)) { [byte]$vk[$kUpper] } else { [byte][char]$kUpper }
      $ext = $kUpper -in 'UP','DOWN','LEFT','RIGHT'
      $actions.Add([pscustomobject]@{ t = $t0; down = $true; code = $code; ext = $ext; name = $kUpper; done = $false })
      $actions.Add([pscustomobject]@{ t = ($t0 + $hold); down = $false; code = $code; ext = $ext; name = $kUpper; done = $false })
    }
  }
}
$actions = @($actions | Sort-Object t, @{ Expression = { -not $_.down } })
$snaps = @(); if ($Snap) { $snaps = $Snap.Split(',') | ForEach-Object { [pscustomobject]@{ t = [double]$_; done = $false } } }

$p = Start-Process $Ares -ArgumentList "--system `"Mega Drive`" `"$Rom`"" -PassThru
Start-Sleep -Milliseconds 1500
$p.Refresh(); [K]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
Start-Sleep -Seconds $PreWait
$p.Refresh(); $title = "hwnd=" + $p.MainWindowHandle
$ff = Start-Process ffmpeg -ArgumentList "-y -loglevel error -f gdigrab -draw_mouse 0 -framerate 30 -t $Seconds -i $title -vf crop=trunc(iw/2)*2:trunc(ih/2)*2 -c:v libx264 -pix_fmt yuv420p -crf 20 `"$Out`"" -PassThru -NoNewWindow
$start = Get-Date
$held = @{}

try {
  while (((Get-Date) - $start).TotalSeconds -lt $Seconds + 0.5) {
    $now = ((Get-Date) - $start).TotalSeconds
    $due = @($actions | Where-Object { -not $_.done -and $now -ge $_.t })
    if ($due.Count -gt 0) {
      [K]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
      foreach ($act in $due) {
        $act.done = $true
        if ($act.down) {
          [K]::Down($act.code, $act.ext)
          $held[$act.name] = $act
        } else {
          [K]::Up($act.code, $act.ext)
          $held.Remove($act.name) | Out-Null
        }
      }
    }
    foreach ($sn in $snaps) {
      if (-not $sn.done -and $now -ge $sn.t) {
        $sn.done = $true
        $png = [IO.Path]::ChangeExtension($Out, $null).TrimEnd('.') + "_t$([int]$sn.t).png"
        Start-Process ffmpeg -ArgumentList "-y -loglevel error -f gdigrab -draw_mouse 0 -i $title -frames:v 1 `"$png`"" -NoNewWindow
      }
    }
    Start-Sleep -Milliseconds 15
  }
} finally {
  foreach ($act in @($held.Values)) {
    [K]::Up($act.code, $act.ext)
  }
  $ff.WaitForExit(15000) | Out-Null
  Stop-Process -Id $p.Id -ErrorAction SilentlyContinue
}
"title=$title"
