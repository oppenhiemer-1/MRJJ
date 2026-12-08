<#
  Builds the release app and packs dist/MRJ-Admin.msix.
  The msix package generates the manifest, images and resources.pri; packing uses the Windows SDK makeappx
  (the copy bundled with the msix package fails to start on some machines).

  powershell -ExecutionPolicy Bypass -File app\tool\build_msix.ps1 -ApiBase https://api.example.com
#>
param([string]$ApiBase = 'http://localhost:8080')
$ErrorActionPreference = 'Stop'
$app = Split-Path $PSScriptRoot -Parent
Push-Location $app
try {
  flutter build windows --release --dart-define=API_BASE=$ApiBase
  if ($LASTEXITCODE -ne 0) { throw 'flutter build failed' }
  dart run msix:create --build-windows false   # writes AppxManifest.xml etc.; its own packing step may fail
  $makeappx = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\makeappx.exe" |
    Sort-Object FullName -Descending | Select-Object -First 1
  if (-not $makeappx) { throw 'Windows SDK makeappx.exe not found (install the Windows 11 SDK)' }
  if (-not (Test-Path build\windows\x64\runner\Release\AppxManifest.xml)) { throw 'AppxManifest.xml was not generated' }
  New-Item -ItemType Directory -Force ..\dist | Out-Null
  & $makeappx.FullName pack /o /d build\windows\x64\runner\Release /p ..\dist\MRJ-Admin.msix
  if ($LASTEXITCODE -ne 0) { throw 'makeappx failed' }
  Get-Item ..\dist\MRJ-Admin.msix
} finally { Pop-Location }
