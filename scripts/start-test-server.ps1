# Runs the MRJ API on this PC and opens a temporary public HTTPS address for test phones
# (Cloudflare quick tunnel, no account). The address changes every time this script starts:
# send the new one to the testers, who enter it on the app's sign-in screen (Server button).
# Stop with Ctrl+C or by closing this window. Steps: docs/test-release.md
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

$cloudflared = Join-Path $env:LOCALAPPDATA 'Programs\cloudflared\cloudflared.exe'
if (-not (Test-Path $cloudflared)) { throw "cloudflared not found at $cloudflared" }

$port = 8080
$envFile = Join-Path $root 'server\.env'
if (Test-Path $envFile) {
  $line = Get-Content $envFile | Where-Object { $_ -match '^\s*PORT\s*=\s*(\d+)' } | Select-Object -First 1
  if ($line -match '(\d+)') { $port = [int]$Matches[1] }
}
$local = "http://localhost:$port"

function Test-Api { try { Invoke-RestMethod "$local/health" -TimeoutSec 3 | Out-Null; $true } catch { $false } }

# 1. API server: reuse one that is already running, otherwise start it in its own minimised window.
if (Test-Api) {
  Write-Host "API already running on $local"
} else {
  Write-Host "Starting the API on $local ..."
  Start-Process powershell -WindowStyle Minimized -WorkingDirectory (Join-Path $root 'server') `
    -ArgumentList '-NoProfile', '-Command', "`$host.UI.RawUI.WindowTitle = 'MRJ API'; npx tsx src/index.ts"
  $deadline = (Get-Date).AddSeconds(60)
  while (-not (Test-Api)) {
    if ((Get-Date) -gt $deadline) { throw 'The API did not start within 60 s. Is PostgreSQL running? See the "MRJ API" window.' }
    Start-Sleep -Seconds 2
  }
  Write-Host 'API is up.'
}

# 2. Tunnel: cloudflared prints the public address on stderr.
$log = Join-Path $env:TEMP 'mrj-tunnel.log'
Remove-Item $log -ErrorAction SilentlyContinue
$tunnel = Start-Process $cloudflared -ArgumentList 'tunnel', '--no-autoupdate', '--url', $local `
  -RedirectStandardError $log -NoNewWindow -PassThru
$url = $null
$deadline = (Get-Date).AddSeconds(60)
while (-not $url) {
  if ($tunnel.HasExited) { throw "cloudflared stopped. Log: $log" }
  if ((Get-Date) -gt $deadline) { throw "No tunnel address after 60 s. Log: $log" }
  Start-Sleep -Seconds 1
  if (Test-Path $log) {
    $m = Select-String -Path $log -Pattern 'https://[a-z0-9-]+\.trycloudflare\.com' | Select-Object -First 1
    if ($m) { $url = $m.Matches[0].Value }
  }
}
Set-Clipboard -Value $url
Write-Host ''
Write-Host "Server address for the phones (copied to the clipboard):" -ForegroundColor Yellow
Write-Host "  $url" -ForegroundColor Yellow
Write-Host ''
Write-Host 'Keep this window open while testing. Ctrl+C stops the tunnel.'
try { $tunnel.WaitForExit() } finally { if (-not $tunnel.HasExited) { $tunnel.Kill() } }
