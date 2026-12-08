<#
  Visual verification capture: launches the release build once per screen at a 1440x900 logical client
  area, waits for data to load, and saves design/actual/<screen>.png scaled to exactly 1440x900.

  Usage (from the repo root, API running, already signed in once so the session is stored):
    powershell -ExecutionPolicy Bypass -File design\capture.ps1
    powershell -ExecutionPolicy Bypass -File design\capture.ps1 -Only dashboard,stores
  The login screen is captured with -Only login while signed out.
#>
param(
  [string]$Exe = "$PSScriptRoot\..\app\build\windows\x64\runner\Release\mrj.exe",
  [string]$OutDir = "$PSScriptRoot\actual",
  [string]$Api = 'http://localhost:8080',
  [string[]]$Only = @(),
  [int]$WaitSeconds = 7
)
$ErrorActionPreference = 'Stop'
$Only = @($Only | ForEach-Object { $_ -split ',' } | Where-Object { $_ })   # -File passes "a,b" as one string
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class Win {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
  [DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetProcessDpiAwarenessContext(IntPtr ctx);
}
'@
# Measure in physical pixels (per-monitor aware v2), not the 96-dpi virtualised values.
[Win]::SetProcessDpiAwarenessContext([IntPtr](-4)) | Out-Null

Add-Type -AssemblyName System.Windows.Forms

# Client area of a window as a physical-pixel bitmap, plus its on-screen top edge.
function Get-ClientShot([IntPtr]$h) {
  $wr = New-Object Win+RECT; [Win]::GetWindowRect($h, [ref]$wr) | Out-Null
  $cr = New-Object Win+RECT; [Win]::GetClientRect($h, [ref]$cr) | Out-Null
  $o = New-Object Win+POINT; [Win]::ClientToScreen($h, [ref]$o) | Out-Null
  $full = New-Object System.Drawing.Bitmap ($wr.R - $wr.L), ($wr.B - $wr.T)
  $g = [System.Drawing.Graphics]::FromImage($full)
  $hdc = $g.GetHdc(); [Win]::PrintWindow($h, $hdc, 2) | Out-Null; $g.ReleaseHdc($hdc); $g.Dispose()
  $src = New-Object System.Drawing.Rectangle ($o.X - $wr.L), ($o.Y - $wr.T), $cr.R, $cr.B
  $bmp = $full.Clone($src, $full.PixelFormat); $full.Dispose()
  [pscustomobject]@{ Bitmap = $bmp; ScreenY = $o.Y }
}

if (-not (Test-Path $Exe)) { throw "Release build not found: $Exe (run flutter build windows --release)" }
New-Item -ItemType Directory -Force $OutDir | Out-Null

# Pick a real rep for the profile and new-task screens.
function Get-RepId {
  $envFile = "$PSScriptRoot\..\server\.env"
  $pw = (Select-String -Path $envFile -Pattern '^ADMIN_PASSWORD=(.*)$').Matches[0].Groups[1].Value
  $body = @{ username = 'admin'; password = $pw; device_id = 'capture-script' } | ConvertTo-Json
  $tok = (Invoke-RestMethod -Method Post -Uri "$Api/api/v1/auth/login" -Body $body -ContentType 'application/json').access_token
  $users = Invoke-RestMethod -Uri "$Api/api/v1/users?role=rep&q=rep01&limit=10" -Headers @{ Authorization = "Bearer $tok" }
  $list = if ($users.items) { $users.items } else { $users }
  return ($list | Where-Object { $_.username -eq 'rep01' } | Select-Object -First 1).id
}

$rep = Get-RepId
$screens = [ordered]@{
  login           = '/'
  dashboard       = '/dashboard'
  stores          = '/stores'
  duplicates      = '/stores/duplicates'
  map             = "/map?rep=$rep"
  reps            = '/reps'
  rep_profile     = "/reps/$rep"
  tasks           = '/tasks'
  tasks_new_modal = "/tasks?new_for=$rep"
  targets         = '/targets'
  reports         = '/reports'
  settings        = '/settings'
  components      = '/settings/gallery'
}

foreach ($name in $screens.Keys) {
  if ($Only.Count -gt 0 -and $Only -notcontains $name) { continue }
  if ($Only.Count -eq 0 -and $name -eq 'login') { continue }
  $p = Start-Process $Exe -ArgumentList "--route=$($screens[$name])" -PassThru
  $deadline = (Get-Date).AddSeconds(30)
  while ($p.MainWindowHandle -eq 0 -and (Get-Date) -lt $deadline) { Start-Sleep -Milliseconds 200; $p.Refresh() }
  $h = $p.MainWindowHandle
  if ($h -eq 0) { $p.Kill(); throw "No window for $name" }
  # The app opens maximized on screens smaller than 1440x900 logical; restore it and size the client area exactly.
  [Win]::ShowWindow($h, 9) | Out-Null   # SW_RESTORE
  $scale = [Win]::GetDpiForWindow($h) / 96.0
  $wr = New-Object Win+RECT; [Win]::GetWindowRect($h, [ref]$wr) | Out-Null
  $cr = New-Object Win+RECT; [Win]::GetClientRect($h, [ref]$cr) | Out-Null
  $w = [int][Math]::Round(1440 * $scale) + ($wr.R - $wr.L) - $cr.R
  $hh = [int][Math]::Round(900 * $scale) + ($wr.B - $wr.T) - $cr.B
  [Win]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, $w, $hh, 0x0004) | Out-Null   # SWP_NOZORDER
  [Win]::SetForegroundWindow($h) | Out-Null
  Start-Sleep -Seconds $WaitSeconds

  # On small screens the window extends past the bottom edge, and that part isn't always repainted.
  # Take one shot with the window flush to the top and one flush to the bottom, then stitch them.
  $client = Get-ClientShot $h
  $cw = $client.Bitmap.Width; $ch = $client.Bitmap.Height
  $screenH = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds.Height
  $split = $screenH - $client.ScreenY            # client rows below this were off-screen
  if ($split -lt $ch) {
    $wr = New-Object Win+RECT; [Win]::GetWindowRect($h, [ref]$wr) | Out-Null
    [Win]::SetWindowPos($h, [IntPtr]::Zero, $wr.L, $wr.T - ($ch - $split), 0, 0, 0x0001 -bor 0x0004) | Out-Null
    Start-Sleep -Milliseconds 2500
    $lower = Get-ClientShot $h
    $g = [System.Drawing.Graphics]::FromImage($client.Bitmap)
    $band = New-Object System.Drawing.Rectangle 0, $split, $cw, ($ch - $split)
    $g.DrawImage($lower.Bitmap, $band, $band, [System.Drawing.GraphicsUnit]::Pixel)
    $g.Dispose(); $lower.Bitmap.Dispose()
  }
  $out = New-Object System.Drawing.Bitmap 1440, 900
  $g = [System.Drawing.Graphics]::FromImage($out)
  $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
  $g.DrawImage($client.Bitmap, (New-Object System.Drawing.Rectangle 0, 0, 1440, 900), (New-Object System.Drawing.Rectangle 0, 0, $cw, $ch), [System.Drawing.GraphicsUnit]::Pixel)
  $g.Dispose(); $client.Bitmap.Dispose()
  $file = Join-Path $OutDir "$name.png"
  $out.Save($file, [System.Drawing.Imaging.ImageFormat]::Png); $out.Dispose()
  "{0,-16} client {1}x{2} -> {3}" -f $name, $cw, $ch, $file

  $p.CloseMainWindow() | Out-Null
  if (-not $p.WaitForExit(4000)) { $p.Kill() }
}
